import { Router } from "express";
import { supabase } from "../supabase.js";
import { asyncHandler } from "../utils/asyncHandler.js";

export const contentRouter = Router();
export const contentColumns = "key,group,label,value,updated_at";
export async function readContent() {
  const { data, error } = await supabase.from("site_content").select(contentColumns).order("display_order").order("key");
  if (error) { console.error("Content read failed:", error.message); throw new Error("Unable to load site content."); }
  return data;
}
contentRouter.get("/", asyncHandler(async (_req, res) => {
  res.set("Cache-Control", "no-store");
  const fields = await readContent();
  res.json({ content: Object.fromEntries(fields.map(({ key, value }) => [key, value])) });
}));
