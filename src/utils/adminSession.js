import { createHash, randomBytes, timingSafeEqual } from "node:crypto";

const digest = (value) => createHash("sha256").update(value, "utf8").digest();

// POC: sessions live only in this backend process, never in the database.
export function createAdminSessions(username, password, { ttlSeconds = 3600, now = Date.now } = {}) {
  const configured = Boolean(username?.trim() && password);
  const expectedUser = digest(username ?? "");
  const expectedPassword = digest(password ?? "");
  const sessions = new Map();
  const cleanup = () => {
    const current = Math.floor(now() / 1000);
    for (const [key, expiry] of sessions) if (expiry <= current) sessions.delete(key);
    return current;
  };
  return {
    configured,
    matches(user, pass) {
      if (!configured || typeof user !== "string" || typeof pass !== "string") return false;
      const userMatches = timingSafeEqual(digest(user), expectedUser);
      const passwordMatches = timingSafeEqual(digest(pass), expectedPassword);
      return userMatches && passwordMatches;
    },
    issue() {
      if (!configured) throw new Error("Administration is not configured.");
      const current = cleanup();
      // Bound memory even if a legitimate account repeatedly creates sessions.
      if (sessions.size >= 1000) sessions.delete(sessions.keys().next().value);
      const accessToken = randomBytes(32).toString("hex");
      const expiresAt = current + ttlSeconds;
      sessions.set(digest(accessToken).toString("hex"), expiresAt);
      return { accessToken, expiresAt };
    },
    valid(token) {
      if (!configured || typeof token !== "string" || !/^[a-f0-9]{64}$/.test(token)) return false;
      return (sessions.get(digest(token).toString("hex")) ?? 0) > cleanup();
    },
    revoke(token) {
      if (typeof token === "string") sessions.delete(digest(token).toString("hex"));
    },
  };
}
