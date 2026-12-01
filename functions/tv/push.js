const { getMessaging } = require('firebase-admin/messaging');
const { FieldValue } = require('firebase-admin/firestore');

const CHANNEL_ID = 'watchlstgo_notifications';
const BATCH_SIZE = 500;
const UNREGISTERED = new Set([
  'messaging/installation-id-not-registered',
  'messaging/registration-token-not-registered',
]);

async function followerFids(db, kind, tmdbId, include) {
  const snap = await db
    .collectionGroup(kind)
    .where('tmdbId', '==', tmdbId)
    .where('removed', '==', false)
    .get();
  const uids = [
    ...new Set(
      snap.docs.filter(d => include(d.data())).map(d => d.ref.parent.parent.id),
    ),
  ];
  if (!uids.length) return [];
  const users = await db.getAll(...uids.map(uid => db.doc(`users/${uid}`)));
  return users.map(u => u.get('fid')).filter(Boolean);
}

const notDropped = record => record.status !== 'dropped';

const seriesFollowerFids = (db, tmdbId) =>
  followerFids(db, 'series', tmdbId, notDropped);

const backdropUrl = path =>
  path ? `https://image.tmdb.org/t/p/w500${path}` : null;

const unregisteredFids = (fids, responses) =>
  fids.filter((_, i) => UNREGISTERED.has(responses[i].error?.code));

async function clearFids(db, fids) {
  for (const fid of fids) {
    const snap = await db.collection('users').where('fid', '==', fid).get();
    await Promise.allSettled(
      snap.docs.map(d =>
        d.ref.update(
          { fid: FieldValue.delete() },
          { lastUpdateTime: d.updateTime },
        ),
      ),
    );
  }
}

async function sendPush(
  { db, fids, title, body, type, id, imagePath },
  messaging = getMessaging(),
) {
  const imageUrl = backdropUrl(imagePath);
  let sent = 0;
  const stale = [];
  for (let i = 0; i < fids.length; i += BATCH_SIZE) {
    const batch = fids.slice(i, i + BATCH_SIZE);
    const { successCount, responses } = await messaging.sendEachForMulticast({
      fids: batch,
      notification: { title, body, ...(imageUrl && { imageUrl }) },
      data: { type, id: String(id) },
      android: { notification: { channelId: CHANNEL_ID } },
    });
    sent += successCount;
    stale.push(...unregisteredFids(batch, responses));
  }
  try {
    await clearFids(db, stale);
  } catch (e) {
    console.log(`Failed to clear stale FIDs: ${e.message}`);
  }
  return sent;
}

async function pushAndLog({ label, logBody, log, ...push }) {
  const sent = await sendPush(push);
  log(`${label}: ${logBody ?? push.body} (${sent}/${push.fids.length})`);
  return sent;
}

module.exports = {
  pushAndLog,
  followerFids,
  seriesFollowerFids,
  notDropped,
  unregisteredFids,
  sendPush,
};
