const HOUR = 3600 * 1000;
const DAY = 24 * HOUR;

const toDate = value => (value?.toDate ? value.toDate() : (value ?? null));
const olderThan = (value, ms, now) => !value || now - toDate(value) > ms;
const isoDay = date => date.toISOString().slice(0, 10);

module.exports = { HOUR, DAY, toDate, olderThan, isoDay };
