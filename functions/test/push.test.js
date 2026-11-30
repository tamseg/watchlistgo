const test = require('node:test');
const assert = require('node:assert/strict');
const { notDropped, unregisteredFids, sendPush } = require('../tv/push');

const failure = code => ({ success: false, error: { code } });
const success = { success: true };

function fakeDb(fidsByUser) {
  const cleared = [];
  return {
    cleared,
    collection: () => ({
      where: (_, __, fid) => ({
        get: async () => ({
          docs: Object.entries(fidsByUser)
            .filter(([, f]) => f === fid)
            .map(([uid]) => ({
              ref: { update: async () => cleared.push(uid) },
            })),
        }),
      }),
    }),
  };
}

const fakeMessaging = responses => ({
  sendEachForMulticast: async ({ fids }) => ({
    successCount: fids.filter((_, i) => responses[i].success).length,
    responses,
  }),
});

test('only unregistered FIDs count as stale', () => {
  const stale = unregisteredFids(
    ['a', 'b', 'c', 'd'],
    [
      success,
      failure('messaging/installation-id-not-registered'),
      failure('messaging/server-unavailable'),
      failure('messaging/registration-token-not-registered'),
    ],
  );
  assert.deepEqual(stale, ['b', 'd']);
});

test('sending clears stale FIDs and returns the delivered count', async () => {
  const db = fakeDb({ alice: 'a', bob: 'b', carol: 'c' });
  const sent = await sendPush(
    { db, fids: ['a', 'b', 'c'], title: 't', body: 'b', type: 'tv', id: 1 },
    fakeMessaging([
      success,
      failure('messaging/installation-id-not-registered'),
      failure('messaging/server-unavailable'),
    ]),
  );
  assert.equal(sent, 1);
  assert.deepEqual(db.cleared, ['bob']);
});

test('sending to nobody sends nothing', async () => {
  const messaging = {
    sendEachForMulticast: async () => assert.fail('should not send'),
  };
  const sent = await sendPush(
    { db: fakeDb({}), fids: [], title: 't', body: 'b', type: 'tv', id: 1 },
    messaging,
  );
  assert.equal(sent, 0);
});

test('a followed series still gets notifications', () => {
  assert.equal(notDropped({ status: 'following' }), true);
});

test('a record without a status is treated as followed', () => {
  assert.equal(notDropped({}), true);
});

test('a dropped series gets no notifications', () => {
  assert.equal(notDropped({ status: 'dropped' }), false);
});
