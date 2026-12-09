import { Router } from "express";
import { createAdminSessions } from "../utils/adminSession.js";
import { supabase } from "../supabase.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { readContent } from "./content.js";

export const adminRouter = Router();
const sessions = createAdminSessions(process.env.SITE_ADMIN_USERNAME, process.env.SITE_ADMIN_PASSWORD);
const failures = new Map();
const windowMs = 15 * 60 * 1000;
const maxAttempts = 10;

adminRouter.use((_req, res, next) => {
  res.set("Cache-Control", "no-store");
  if (!sessions.configured) return res.status(503).json({ error: "Website administration is not configured." });
  next();
});

adminRouter.post("/login", asyncHandler(async (req, res) => {
  // Basic in-process login throttle for the POC.
  const now = Date.now();
  for (const [ip, entry] of failures) if (entry.until <= now) failures.delete(ip);
  const ip = req.ip || "unknown";
  let entry = failures.get(ip);
  if (!entry) { entry = { count: 0, until: now + windowMs }; failures.set(ip, entry); }
  if (entry.count >= maxAttempts) return res.status(429).json({ error: "Too many login attempts. Try again later." });
  entry.count += 1;
  const { username, password } = req.body ?? {};
  if (typeof username !== "string" || typeof password !== "string" || !username.trim() || !password || username.length > 254 || password.length > 1024) {
    return res.status(400).json({ error: "Enter a valid username and password." });
  }
  if (!sessions.matches(username, password)) {
    return res.status(401).json({ error: "Invalid administrator credentials." });
  }
  failures.delete(ip);
  res.json(sessions.issue());
}));

adminRouter.use((req, res, next) => {
  const token = /^Bearer ([^\s]+)$/i.exec(req.get("Authorization") ?? "")?.[1];
  if (!sessions.valid(token)) return res.status(401).json({ error: "Invalid or expired session. Sign in again." });
  res.locals.adminToken = token;
  next();
});

adminRouter.post("/logout", (_req, res) => {
  sessions.revoke(res.locals.adminToken);
  res.json({ success: true });
});

adminRouter.get("/content", asyncHandler(async (_req, res) => {
  res.json({ fields: await readContent() });
}));

adminRouter.put("/content", asyncHandler(async (req, res) => {
  const updates = req.body?.updates;
  if (!Array.isArray(updates) || updates.length < 1 || updates.length > 300) {
    return res.status(400).json({ error: "Provide between 1 and 300 content updates." });
  }
  const keys = new Set();
  for (const row of updates) {
    if (!row || typeof row.key !== "string" || row.key.length > 160 || typeof row.value !== "string" || row.value.length > 10000 || row.value.includes("\u0000") || keys.has(row.key)) {
      return res.status(400).json({ error: "Invalid or duplicate content field. Text must be at most 10,000 characters." });
    }
    keys.add(row.key);
  }
  // The database function validates that every key exists and commits all changes atomically.
  const { data, error } = await supabase.rpc("update_site_content", { p_updates: updates.map(({ key, value }) => ({ key, value })) });
  if (error) {
    if (error.code === "22023") return res.status(400).json({ error: "One or more content fields are invalid. Reload the editor." });
    console.error("Content update failed:", error.message);
    return res.status(500).json({ error: "Unable to publish content. No partial update was committed." });
  }
  res.json({ fields: data });
}));
