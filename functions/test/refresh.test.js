const test = require('node:test');
const assert = require('node:assert/strict');
const { refreshDue, anilistDue, resolveNewFollow } = require('../tv/refresh');

const now = new Date('2026-11-26T12:00:00Z');
const recent = new Date('2026-11-26T10:00:00Z');
const fresh = {
  tvmazeIds: [1],
  refreshedAt: recent,
  next: null,
  backdropPath: '/b.jpg',
  episodesSavedAt: recent,
};

const dbWithInfo = info => ({
  doc: () => ({ get: async () => ({ exists: !!info, data: () => info }) }),
});

test('removing or keeping a show does not resolve it', async () => {
  const db = dbWithInfo(undefined);
  const following = { removed: false };
  const removed = { removed: true };
  const call = (before, after) =>
    resolveNewFollow({ db, tmdbId: 1, before, after });
  assert.equal(await call(following, removed), false);
  assert.equal(await call(following, undefined), false);
  assert.equal(await call(following, following), false);
});

async function followAsked(info) {
  let asked = false;
  const resolved = await resolveNewFollow({
    db: dbWithInfo(info),
    tmdbId: 1,
    before: { removed: true },
    after: { removed: false },
    now,
    allowed: async () => {
      asked = true;
      return false;
    },
  });
  assert.equal(resolved, false);
  return asked;
}

test('a new show is not resolved once the hourly cap is used up', async () => {
  assert.equal(await followAsked(undefined), true);
});

test('following an up-to-date known show does not refresh it', async () => {
  assert.equal(await followAsked(fresh), false);
});

test('following a known show with no episode list refreshes it', async () => {
  const { episodesSavedAt, ...old } = fresh;
  assert.equal(await followAsked(old), true);
});

const none = new Set();

test('a show seen for the first time is due', () => {
  assert.equal(refreshDue(undefined, none, now), true);
});

test('an unchanged, recently refreshed show is skipped', () => {
  assert.equal(refreshDue(fresh, none, now), false);
});

test('a show TVmaze reports as updated is due', () => {
  assert.equal(refreshDue(fresh, new Set(['1']), now), true);
});

test('a show saved before backdrops were stored is due', () => {
  const { backdropPath, ...old } = fresh;
  assert.equal(refreshDue(old, none, now), true);
});

test('a show saved before episode lists were stored is due', () => {
  const { episodesSavedAt, ...old } = fresh;
  assert.equal(refreshDue(old, none, now), true);
});

test('a show with a mapping warning is retried every run', () => {
  const flagged = { ...fresh, mappingWarning: 'episodeCountMismatch' };
  assert.equal(refreshDue(flagged, none, now), true);
});

test('a show whose next date has passed is due', () => {
  const next = { kind: 'episode', date: '2026-11-26', precision: 'day' };
  assert.equal(refreshDue({ ...fresh, next }, none, now), true);
});

test('a show not refreshed for a week is due', () => {
  const old = { ...fresh, refreshedAt: new Date('2026-11-18T12:00:00Z') };
  assert.equal(refreshDue(old, none, now), true);
});

test('anime with an undated announcement checks AniList every run', () => {
  const next = { kind: 'season', date: '2027', precision: 'year' };
  const prev = { anime: true, anilistCheckedAt: recent, next };
  assert.equal(anilistDue(prev, now), true);
});

test('other anime check AniList at most daily', () => {
  const prev = { anime: true, anilistCheckedAt: recent, next: null };
  assert.equal(anilistDue(prev, now), false);
});
