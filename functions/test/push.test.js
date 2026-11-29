const test = require('node:test');
const assert = require('node:assert/strict');
const { notDropped } = require('../tv/push');

test('a followed series still gets notifications', () => {
  assert.equal(notDropped({ status: 'following' }), true);
});

test('a record without a status is treated as followed', () => {
  assert.equal(notDropped({}), true);
});

test('a dropped series gets no notifications', () => {
  assert.equal(notDropped({ status: 'dropped' }), false);
});
