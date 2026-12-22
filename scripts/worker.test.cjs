const { test } = require('node:test');
const assert = require('node:assert/strict');
const { readFileSync, existsSync } = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.join(__dirname, '..');
const scope = 'https://example.org/one/';
const read = file => readFileSync(path.join(root, file), 'utf8');

function worker(names = []) {
  const opened = [];
  const deleted = [];
  const listeners = {};
  const self = {
    registration: { scope },
    clients: { claim: async () => {} },
    addEventListener: (type, handle) => { listeners[type] = handle; }
  };
  const caches = {
    keys: async () => names,
    delete: async name => { deleted.push(name); },
    open: async name => { opened.push(name); return { keys: async () => [] }; }
  };
  const context = vm.createContext({ self, caches, URL });
  const { version, urls } = vm.runInContext(
    read('sw.js') + '\n({ version: CACHE_VERSION, urls: CORE_CACHE_URLS });', context
  );
  return { opened, deleted, listeners, version, urls };
}

test('offline app shell contains every script reachable from the entry point', () => {
  const { urls } = worker();
  const core = new Set(urls.map(s => s.replace(/^\.\//, '')));
  assert.equal(core.size, urls.length);
  for (const file of core) assert.ok(existsSync(path.join(root, file)), file);
  const pending = new Set(Array.from(read('index.html').matchAll(
    /<script\b[^>]*?\bsrc=["']?([^"'\s>]+)/gi
  ), match => match[1].replace(/^\.\//, '')));
  assert.ok(pending.has('js/app.js'));
  for (const file of pending) {
    assert.ok(core.has(file), 'missing offline module ' + file);
    for (const match of read(file).matchAll(/(?:from\s+|import\s*\(?\s*)['"](\.\.?\/[^'"]+\.js)['"]/g)) {
      pending.add(path.posix.normalize(path.posix.join(path.posix.dirname(file), match[1])));
    }
  }
});

test('activation only cleans previous versions belonging to this registration', async () => {
  const { version } = worker();
  const stale = 'zth:' + scope + ':core-v0';
  const { listeners, opened, deleted } = worker([
    'core-v0', 'zth:https://example.org/two/:data-v0', 'offline-category-v1-art',
    'offline-category-' + scope + ':v1-art', stale, 'zth:' + scope + ':core-' + version
  ]);
  let activation;
  listeners.activate({ waitUntil: work => { activation = work; } });
  await activation;
  assert.deepEqual(deleted, [stale]);
  assert.ok(opened.every(name => name.startsWith('zth:' + scope + ':')));
  listeners.fetch({
    request: { method: 'GET', url: 'https://example.org/two/app.js' },
    respondWith: () => assert.fail('intercepted a different Pages app')
  });
});

test('cache quota errors cannot discard an online response', async () => {
  const self = { registration: { scope }, addEventListener() {} };
  const response = new Response('current');
  const caches = { open: async () => ({ put: async () => { throw Error('quota'); } }) };
  const context = vm.createContext({ self, caches, URL, fetch: async () => response });
  const get = vm.runInContext(read('sw.js') + '\nnetworkFirst', context);
  assert.equal(await get(new Request(scope), 'full'), response);
});
