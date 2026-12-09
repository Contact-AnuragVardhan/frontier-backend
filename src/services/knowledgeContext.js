export const SUPERSEDED_SOURCE_KEYS = new Set([
  "frontier-about", "frontier-edtech-map", "frontier-overall-goal",
  "new-school-choice-staff", "new-school-choice-commentary", "frontier-brief",
]);
export const HISTORICAL_SOURCE_KEYS = new Set([
  "frontier-parent-research", "frontier-ai-tools", "ai-choice-parent-chapters",
]);
export const isLiveWebsite = match => match.source_key?.startsWith("live-website-") &&
  match.metadata?.provenance === "admin_published_website";
export const provenanceForMatch = match => isLiveWebsite(match) ? "admin_published_website" :
  HISTORICAL_SOURCE_KEYS.has(match.source_key) || match.metadata?.historical ? "historical_approved_document" : "approved_document";
const stop = new Set("what who where when why how is are was were the a an of in on to for and or about tell me can you please new school choice current latest does do it its their with from have has".split(" "));
function words(text) { return new Set((String(text).toLowerCase().match(/[\p{L}\p{N}]+/gu) || []).filter(w => w.length > 1 && !stop.has(w))); }
export function rankWebsiteMatches(matches, queries) {
  const terms = words(queries.join(" "));
  const score = m => { const title = words(m.source_title); const content = words(m.content); return [...terms].reduce((n,w)=>n+(title.has(w)?3:0)+(content.has(w)?1:0),0); };
  return [...matches].sort((a,b)=>score(b)-score(a));
}

// Keep an independent document budget. For the current small site every live
// section fits; if editors create very long text, prioritize relevant sections.
// Never return citations for material not actually passed to the model.
export function selectKnowledgeContext(matches, maxChars, format) {
  const separator = "\n\n---\n\n";
  const live = matches.filter(isLiveWebsite);
  const docs = matches.filter(m => !isLiveWebsite(m) && !SUPERSEDED_SOURCE_KEYS.has(m.source_key));
  const selected = [];
  const sections = [];
  let used = 0;
  const note = "Some retrieved context was omitted due to the context budget. Do not assume completeness or infer omitted facts.";
  const limit = Math.max(0, maxChars - note.length - separator.length);
  function append(items, budget) {
    let groupUsed = 0;
    for (const match of items) {
      const section = format(match, selected.length + 1);
      const cost = section.length + (sections.length ? separator.length : 0);
      if (groupUsed + cost > budget || used + cost > limit) continue;
      selected.push(match); sections.push(section); groupUsed += cost; used += cost;
    }
  }
  append(live, docs.length ? Math.floor(limit * 0.6) : limit);
  append(docs, limit - used);
  // Use any spare capacity for relevant website sections not already included.
  append(live.filter(m => !selected.includes(m)), limit - used);
  const omitted = selected.length < live.length + docs.length;
  if (omitted && sections.length) sections.push(note);
  return { context: sections.join(separator), matches: selected };
}

export async function combineKnowledge(queries, readLive, readDocuments) {
  const [live, documents] = await Promise.all([readLive(), readDocuments(queries)]);
  return [...rankWebsiteMatches(live, queries), ...documents.filter(m => !SUPERSEDED_SOURCE_KEYS.has(m.source_key))];
}
