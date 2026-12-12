const { test } = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const { localLink } = require('./local-link.cjs');
const root = path.resolve(__dirname, '..');
const from = path.join(root, 'guides', 'index.html');
const target = link => localLink(root, from, link);

test('file paths are relative to the referring page and exclude URL suffixes', () => {
  for (const link of ['item.html#part', './item.html?q=a#part', '/guides/item.html', 'item.html']) {
    assert.equal(target(link), path.join(root, 'guides/item.html'));
  }
  assert.equal(target('../a%20b.css'), path.join(root, 'a b.css'));
  assert.equal(target('missing.html#part'), path.join(root, 'guides/missing.html'));
});

test('non-file links are skipped, invalid local targets are rejected', () => {
  for (const link of ['https://example.org', '//example.org', '#a', '?q=1', 'mailto:x@example.org']) {
    assert.equal(target(link), null);
  }
  assert.equal(target('../../outside'), false);
  assert.equal(target('%ZZ'), false);
});
