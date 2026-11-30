const { resolveNewFollow, refreshDue, anilistDue } = require('./refresh');
const { takeQuota } = require('./quota');
const { tvmaze } = require('./providers');

const HOUR = 3600 * 1000;
const MAX_IDS = 500;
const MAX_NEW_PER_CALL = 10;
const REQUEST_REFRESH_AGE = 20 * HOUR;

function validIds(value) {
  if (!Array.isArray(value)) return [];
  const ids = value.filter(id => Number.isInteger(id) && id > 0);
  return [...new Set(ids)].slice(0, MAX_IDS);
}

function changedSince(prev, shows) {
  const refreshed = prev?.refreshedAt?.toDate?.() ?? prev?.refreshedAt;
  if (!(refreshed instanceof Date)) return new Set();
  return new Set(
    shows
      .filter(show => show && show.updated * 1000 > refreshed.getTime())
      .map(show => String(show.id)),
  );
}

async function tvmazeChanges(prev, fetchShow) {
  const shows = await Promise.all((prev?.tvmazeIds ?? []).map(fetchShow));
  return changedSince(prev, shows);
}

async function requestSeries({
  db,
  tmdbIds,
  track = true,
  now = new Date(),
  log = console.log,
  fetchShow = id => tvmaze(`/shows/${id}`),
}) {
  const ids = validIds(tmdbIds).slice(0, track ? MAX_IDS : MAX_NEW_PER_CALL);
  if (!ids.length) return { resolved: 0, deferred: 0 };

  const infos = await db.getAll(...ids.map(id => db.doc(`seriesInfo/${id}`)));
  if (track) {
    const requests = await db.getAll(
      ...ids.map(id => db.doc(`seriesRequests/${id}`)),
    );
    const batch = db.batch();
    let touched = 0;
    ids.forEach((_, i) => {
      const last = requests[i].get('requestedAt')?.toDate();
      if (last && now - last < REQUEST_REFRESH_AGE) return;
      batch.set(requests[i].ref, { requestedAt: now });
      touched++;
    });
    if (touched) await batch.commit();
  }

  const checked = await Promise.all(
    ids.map(async (tmdbId, i) => {
      const prev = infos[i].data();
      const updatedIds =
        track || !prev ? new Set() : await tvmazeChanges(prev, fetchShow);
      const due =
        refreshDue(prev, updatedIds, now) || (!track && anilistDue(prev, now));
      return { tmdbId, updatedIds, due };
    }),
  );
  const due = checked.filter(c => c.due);
  const wanted = Math.min(due.length, MAX_NEW_PER_CALL);
  const granted = wanted ? await takeQuota(db, wanted, now) : 0;
  let resolved = 0;
  for (const { tmdbId, updatedIds } of due.slice(0, granted)) {
    try {
      const after = { removed: false };
      const done = await resolveNewFollow({
        db,
        tmdbId,
        after,
        now,
        updatedIds,
        checkAnilist: !track,
      });
      if (done) resolved++;
    } catch (e) {
      log(`Failed to resolve requested series ${tmdbId}: ${e.message}`);
    }
  }
  return { resolved, deferred: due.length - resolved };
}

module.exports = { requestSeries, validIds, changedSince };
