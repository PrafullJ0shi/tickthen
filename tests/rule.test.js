const test = require("node:test");
const assert = require("node:assert/strict");
const R = require("../docs/rule.js");

test("8-decimal conversion", () => {
  assert.equal(R.toPrice("1680"), 1680n * 100000000n);
  assert.equal(R.toPrice("1680.00"), 1680n * 100000000n);
  assert.equal(R.toPrice("1696.07330656"), 169607330656n);
  assert.equal(R.formatPrice(1680n * 100000000n), "1680");
  assert.equal(R.formatPrice(169607330656n), "1696.07330656");
});

test("below stop fires on or under the threshold, once", () => {
  const r = R.simulate(["1800", "1750", "1720", "1690", "1680", "1650", "1640"], "1680", false);
  assert.equal(r.firedAt, 4);
  assert.deepEqual(r.rows.map((x) => x.fires), [false, false, false, false, true, false, false]);
  assert.equal(R.formatPrice(r.rows[4].price), "1680");
});

test("above stop fires on or over the threshold, once", () => {
  const r = R.simulate(["1600", "1670", "1680", "1700"], "1680", true);
  assert.equal(r.firedAt, 2);
  assert.equal(r.rows[1].fires, false);
  assert.equal(r.rows[2].fires, true);
  assert.equal(r.rows[3].fires, false);
});

test("a series that never crosses does not fire", () => {
  const r = R.simulate(["1800", "1750", "1720"], "1680", false);
  assert.equal(r.firedAt, -1);
  assert.ok(r.rows.every((x) => !x.fires));
});

test("rejects bad input", () => {
  assert.throws(() => R.toPrice(""));
  assert.throws(() => R.toPrice("12.3.4"));
  assert.throws(() => R.toPrice("abc"));
});
