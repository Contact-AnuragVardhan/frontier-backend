import { test } from "node:test";
import assert from "node:assert/strict";
import { combineKnowledge, rankWebsiteMatches, selectKnowledgeContext, provenanceForMatch, SUPERSEDED_SOURCE_KEYS } from "../src/services/knowledgeContext.js";
const live = (id, content) => ({source_key: `live-website-${id}`, source_title: `Website — ${id}`, content, metadata:{provenance:"admin_published_website"}});
const doc = (key, content) => ({source_key:key, source_title:key, content});
const format = (m, n) => `${n}: ${m.source_key}\n${m.content}`;

test("each question reads current website; excludes every retired source and retains SETDA", async () => {
  let published = "First biography", reads = 0;
  const readLive = async () => { reads++; return [live("staff-1", published)]; };
  const readDocs = async () => [...Array.from(SUPERSEDED_SOURCE_KEYS, k => doc(k, "Stale")), doc("setda-state-edtech-trends-2025", "Research")];
  const first = await combineKnowledge(["biography"], readLive, readDocs);
  published = "Corrected biography";
  const next = await combineKnowledge(["biography"], readLive, readDocs);
  assert.equal(reads, 2);
  assert.equal(first[0].content, "First biography");
  assert.equal(next[0].content, "Corrected biography");
  assert.equal(next.length, 2);
  assert.equal(next[1].source_key,"setda-state-edtech-trends-2025");
});

test("failed live retrieval does not silently return stale docs", async () => {
  await assert.rejects(combineKnowledge(["staff"], async()=>{throw Error("DB unavailable")}, async()=>[]), /DB unavailable/);
});

test("blank field preserved; historical provenance distinguished", async () => {
  const results = await combineKnowledge(["bio"], async()=>[live("staff-1",'{"Biography":""}')], async()=>[doc("ai-choice-parent-chapters", "old")]);
  assert.equal(results[0].content,'{"Biography":""}');
  assert.equal(provenanceForMatch(results[1]),"historical_approved_document");
});

test("relevant sections first and independent budget keeps document context", () => {
  const ranked = rankWebsiteMatches([live("home","Mission"),live("staff-1","Updated Julia biography")],["Julia biography"]);
  assert.equal(ranked[0].source_key,"live-website-staff-1");
  const matches = [...ranked,live("huge","x".repeat(10000)),doc("setda-state-edtech-trends-2025","Research"),doc("frontier-about","Old tagline")];
  const result = selectKnowledgeContext(matches, 800, format);
  assert.ok(result.context.length <= 800);
  assert.ok(result.context.includes("Updated Julia biography"));
  assert.ok(result.context.includes("Research"));
  assert.ok(result.context.includes("omitted"));
  assert.ok(!result.context.includes("Old tagline"));
  assert.ok(!result.matches.some(m=>m.source_key==="live-website-huge"));
});
