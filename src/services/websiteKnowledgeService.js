import { supabase } from "../supabase.js";

export async function retrieveWebsiteKnowledge() {
  // No caching and no fallback to original text: a published change is read on
  // the next request. A DB failure must not silently revive obsolete facts.
  const { data, error } = await supabase.rpc("get_live_website_knowledge");
  if (error) throw new Error(`Unable to read current website knowledge: ${error.message}`);
  return data || [];
}
