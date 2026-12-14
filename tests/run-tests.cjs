/* Run the actual model/parser/state-holder sources without a UI runtime.
 * ArkUI decorators are no-ops here: native reactivity, HTTP and SQLite are verified on the emulator separately.
 */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { test } = require('node:test');

const sdkHome = process.env.DEVECO_SDK_HOME || 'D:/DevEco Studio/sdk';
const typescriptPath = process.env.ARKMOVIE_TYPESCRIPT_PATH || path.join(sdkHome,
  'default/openharmony/ets/build-tools/ets-loader/node_modules/typescript/lib/typescript.js');
const ts = require(typescriptPath);
const root = path.resolve(__dirname, '../entry/src/main/ets');
const modules = new Map();

function load(relativePath) {
  const filename = path.resolve(root, relativePath.endsWith('.ets') ? relativePath : `${relativePath}.ets`);
  if (modules.has(filename)) return modules.get(filename).exports;
  const module = { exports: {} };
  modules.set(filename, module);
  const source = fs.readFileSync(filename, 'utf8');
  const compiled = ts.transpileModule(source, {
    fileName: filename.replace(/\.ets$/, '.ts'),
    compilerOptions: {
      target: ts.ScriptTarget.ES2021,
      module: ts.ModuleKind.CommonJS,
      experimentalDecorators: true
    }
  }).outputText;
  const requireSource = (name) => {
    if (name === '@kit.NetworkKit') return { http: { createHttp() { throw new Error('Unexpected real HTTP in unit test'); } } };
    if (!name.startsWith('.')) throw new Error(`Unexpected import: ${name}`);
    return load(path.relative(root, path.resolve(path.dirname(filename), name)));
  };
  vm.runInNewContext(compiled, {
    module, exports: module.exports, require: requireSource,
    ObservedV2: (target) => target, Trace: () => {},
    Computed: (_target, _key, descriptor) => descriptor,
    Monitor: () => (_target, _key, descriptor) => descriptor,
    setTimeout, clearTimeout,
    Error, Date, Set, Map, Promise, Number, Array, JSON, encodeURIComponent
  }, { filename });
  return module.exports;
}

const { MovieSummary, MovieDetail, SearchResult, HistoryRecord } = load('model/MovieModels');
const { PageDone, PageFailed, PageLoading, SearchIdle, SearchLoading, SearchReady } = load('model/SearchState');
const { parseSearchResponse, parseDetailResponse } = load('data/OmdbClient');
const { SearchViewModel } = load('viewmodel/SearchViewModel');
const { DetailViewModel } = load('viewmodel/DetailViewModel');
const { HistoryViewModel } = load('viewmodel/HistoryViewModel');

function readyOf(state) { return state.state instanceof SearchReady ? state.state : undefined; }
function moviesOf(state) { return state.resultMovies; }

function deferred() {
  let resolve;
  let reject;
  const promise = new Promise((yes, no) => { resolve = yes; reject = no; });
  return { promise, resolve, reject };
}

function movie(id, title = id) { return new MovieSummary(id, title, '2026', '', 'movie'); }
function result(ids, total = ids.length) { return new SearchResult(ids.map((id) => movie(id)), total); }
function source(search, detail = async () => new MovieDetail()) { return { search, detail }; }

test('search parses string counts, missing posters, year ranges and duplicate IDs', () => {
  const parsed = parseSearchResponse(JSON.stringify({ Response: 'True', totalResults: '52', Search: [
    { imdbID: 'tt0000001', Title: 'One', Year: '2020–2026', Poster: 'N/A' },
    { imdbID: 'tt0000001', Title: 'Duplicate' },
    { imdbID: 'tt0000002', Title: 'Two', Poster: 'https://example.com/poster.jpg' },
    { Title: 'Missing ID' }, null
  ] }));
  assert.equal(parsed.total, 52);
  assert.equal(parsed.movies.length, 2);
  assert.equal(parsed.movies[0].year, '2020–2026');
  assert.equal(parsed.movies[0].poster, '');
  assert.equal(parsed.movies[1].poster, 'https://example.com/poster.jpg');
});

test('not-found response is empty; malformed responses and invalid keys are errors', () => {
  assert.equal(parseSearchResponse('{"Response":"False","Error":"Movie not found!"}').total, 0);
  assert.throws(() => parseSearchResponse('not json'), /无法解析/);
  assert.throws(() => parseSearchResponse('null'), /格式不正确/);
  assert.throws(() => parseSearchResponse('{"Response":"True"}'), /有效的影片列表/);
  assert.throws(() => parseSearchResponse('{"Response":"False","Error":"Invalid API key!"}'), /API Key/);
});

test('detail preserves full text and normalizes missing information', () => {
  const parsed = parseDetailResponse(JSON.stringify({ Response: 'True', imdbID: 'tt0000001', Title: 'One',
    Plot: 'Full plot.', Runtime: 'N/A', Ratings: [{ Source: 'IMDb', Value: '8/10' }, { Source: 'Missing' }] }));
  assert.equal(parsed.plot, 'Full plot.');
  assert.equal(parsed.runtime, '');
  assert.equal(parsed.ratings.length, 1);
  assert.throws(() => parseDetailResponse('{"Response":"True"}'), /影片编号/);
});

test('a slower old search cannot replace the newest results', async () => {
  const old = deferred();
  const current = deferred();
  const state = new SearchViewModel(source((keyword) => keyword === 'old' ? old.promise : current.promise));
  const first = state.search('old');
  const second = state.search('new');
  current.resolve(result(['tt0000002']));
  await second;
  old.resolve(result(['tt0000001']));
  await first;
  assert.equal(moviesOf(state)[0].imdbID, 'tt0000002');
  assert.equal(state.keyword, 'new');
  assert.ok(state.state instanceof SearchReady);
});

test('an old search failure cannot change a new search error or loading state', async () => {
  const old = deferred();
  const current = deferred();
  const state = new SearchViewModel(source((keyword) => keyword === 'old' ? old.promise : current.promise));
  const first = state.search('old');
  const second = state.search('new');
  old.reject(new Error('Old failure'));
  await first;
  assert.ok(state.state instanceof SearchLoading);
  current.resolve(result(['tt0000002']));
  await second;
});

test('submitting blank input invalidates a pending search', async () => {
  const pending = deferred();
  const state = new SearchViewModel(source(() => pending.promise));
  const first = state.search('old');
  await state.search('  ');
  pending.resolve(result(['tt0000001']));
  await first;
  assert.ok(state.state instanceof SearchIdle);
  assert.equal(moviesOf(state).length, 0);
});

test('repeated bottom events produce only one request and deduplicate results', async () => {
  const pending = deferred();
  const calls = [];
  const state = new SearchViewModel(source((keyword, page) => {
    calls.push(page);
    return page === 1 ? Promise.resolve(result(['tt0000001'], 3)) : pending.promise;
  }));
  await state.search('batman');
  const first = state.loadMore();
  await state.loadMore();
  assert.deepEqual(calls, [1, 2]);
  pending.resolve(result(['tt0000001', 'tt0000002'], 3));
  await first;
  assert.equal(moviesOf(state).length, 2);
  assert.equal(state.page, 2);
});

test('a failed page preserves the list and retries the same page', async () => {
  const calls = [];
  let fail = true;
  const state = new SearchViewModel(source(async (keyword, page) => {
    calls.push(page);
    if (page === 1) return result(['tt0000001'], 2);
    if (fail) throw new Error('Offline');
    return result(['tt0000002'], 2);
  }));
  await state.search('batman');
  await state.loadMore();
  assert.equal(moviesOf(state).length, 1);
  assert.equal(state.page, 1);
  assert.ok(state.pageState instanceof PageFailed);
  assert.equal(state.pageState.message, 'Offline');
  fail = false;
  await state.loadMore();
  assert.deepEqual(calls, [1, 2, 2]);
  assert.equal(moviesOf(state).length, 2);
  assert.ok(state.pageState instanceof PageDone);
});

test('a pending page from another keyword cannot contaminate a new search', async () => {
  const pending = deferred();
  const state = new SearchViewModel(source(async (keyword, page) => {
    if (page === 2) return pending.promise;
    return keyword === 'old' ? result(['tt0000001'], 20) : result(['tt0000003'], 1);
  }));
  await state.search('old');
  const oldPage = state.loadMore();
  await state.search('new');
  pending.resolve(result(['tt0000002'], 20));
  await oldPage;
  assert.equal(moviesOf(state).length, 1);
  assert.equal(moviesOf(state)[0].imdbID, 'tt0000003');
  assert.equal(state.page, 1);
  assert.equal(readyOf(state).total, 1);
  assert.ok(!(state.pageState instanceof PageLoading));
});

test('pagination stops at the provider limit and on a duplicate-only page', async () => {
  const pages = [];
  const state = new SearchViewModel(source(async (_, page) => {
    pages.push(page);
    return result([`tt${String(page).padStart(7, '0')}`], 10000);
  }));
  await state.search('movie');
  for (let page = 2; page <= 101; page++) await state.loadMore();
  assert.equal(state.page, 100);
  assert.equal(pages.length, 100);
  assert.ok(state.pageState instanceof PageDone);
  const duplicate = new SearchViewModel(source(async () => result(['tt0000001'], 100)));
  await duplicate.search('movie');
  await duplicate.loadMore();
  assert.equal(moviesOf(duplicate).length, 1);
  assert.ok(duplicate.pageState instanceof PageDone);
});

test('detail supports retry and ignores results after navigation disposal', async () => {
  const pending = deferred();
  let calls = 0;
  const state = new DetailViewModel(source(async () => result([]), async () => {
    if (++calls === 1) throw new Error('Offline');
    return pending.promise;
  }));
  await state.load('tt0000001');
  assert.equal(state.error, 'Offline');
  const retry = state.load('tt0000001');
  state.dispose();
  pending.resolve(new MovieDetail());
  await retry;
  assert.equal(state.detail, undefined);
});

test('history creates ordered unique views and reloads them through the storage boundary', async () => {
  const saved = new Map();
  const storage = {
    async record(item, time) { saved.set(item.imdbID, new HistoryRecord(item, time)); },
    async all() { return [...saved.values()].sort((a, b) => b.viewedAt - a.viewedAt); },
    async clear() { saved.clear(); }
  };
  const state = new HistoryViewModel(storage);
  await state.record(movie('tt0000001'));
  await state.record(movie('tt0000002'));
  await state.record(movie('tt0000001'));
  // A new state holder must load from storage, not from the old state holder's memory.
  const reloaded = new HistoryViewModel(storage);
  await reloaded.refresh();
  assert.equal(reloaded.records.length, 2);
  assert.equal(reloaded.records[0].imdbID, 'tt0000001');
  assert.ok(reloaded.records[0].viewedAt > reloaded.records[1].viewedAt);
  await reloaded.clear();
  assert.equal(reloaded.records.length, 0);
});

test('history surfaces persistence failures instead of claiming a saved view', async () => {
  const state = new HistoryViewModel({
    async record() { throw new Error('Disk full'); }, async all() { throw new Error('Cannot read'); }, async clear() {}
  });
  await assert.rejects(state.record(movie('tt0000001')), /保存失败/);
  await state.refresh();
  assert.ok(state.error.includes('读取失败'));
  assert.equal(state.loading, false);
});

test('a slower history refresh cannot overwrite a newer refresh', async () => {
  const old = deferred();
  let calls = 0;
  const state = new HistoryViewModel({
    async record() {}, async clear() {},
    all() { return ++calls === 1 ? old.promise : Promise.resolve([new HistoryRecord(movie('tt0000002'), 2)]); }
  });
  const first = state.refresh();
  await state.refresh();
  old.resolve([new HistoryRecord(movie('tt0000001'), 1)]);
  await first;
  assert.equal(state.records[0].imdbID, 'tt0000002');
});
