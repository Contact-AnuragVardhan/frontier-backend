import test from "node:test";
import assert from "node:assert/strict";
import { createAdminSessions } from "../src/utils/adminSession.js";

test("credentials are exact; missing configuration fails closed", () => {
  const session = createAdminSessions("admin", "example-only-password");
  assert.equal(session.matches("admin", "example-only-password"), true);
  assert.equal(session.matches("admin", "wrong"), false);
  assert.equal(session.matches("Admin", "example-only-password"), false);
  const disabled = createAdminSessions("admin", "");
  assert.equal(disabled.configured, false);
  assert.equal(disabled.matches("admin", ""), false);
  assert.throws(() => disabled.issue());
});

test("tokens are unique, expire, revoke, and cannot survive a process restart", () => {
  let time = 1_000_000;
  const session = createAdminSessions("admin", "example-only-password", { now: () => time });
  const first = session.issue(), second = session.issue();
  assert.notEqual(first.accessToken, second.accessToken);
  assert.equal(first.expiresAt, 4600);
  assert.equal(session.valid(first.accessToken), true);
  assert.equal(session.valid("a".repeat(64)), false);
  assert.equal(createAdminSessions("admin", "example-only-password").valid(first.accessToken), false);
  session.revoke(first.accessToken);
  assert.equal(session.valid(first.accessToken), false);
  assert.equal(session.valid(second.accessToken), true);
  time += 3600_000;
  assert.equal(session.valid(second.accessToken), false);
});
