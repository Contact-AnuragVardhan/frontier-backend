import { test } from 'node:test';
import assert from 'node:assert/strict';
import { normalizeChoiceCategory, policyCollectionLabel } from '../src/services/policyScope.js';
test('ESA aliases resolve to the actual school choice category without relabeling AI categories', () => {
  for (const term of ['ESA', 'Education Savings Accounts', 'school choice', 'Find Choice', 'School Vouchers']) assert.equal(normalizeChoiceCategory(term), 'Universal School Choice');
  assert.equal(normalizeChoiceCategory('Student Privacy'), 'Student Privacy');
});
test('retained policies are not cited as public Find Choice records', () => {
  assert.equal(policyCollectionLabel({category: 'Universal School Choice'}), 'Find Choice');
  assert.equal(policyCollectionLabel({category: 'AI Literacy', categories: ['AI Literacy']}), 'Retained policy record');
});
