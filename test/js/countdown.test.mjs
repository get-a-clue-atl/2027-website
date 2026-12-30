import { test } from "node:test";
import assert from "node:assert/strict";
import { daysUntil, countdownText } from "../../assets/js/countdown.mjs";

test("counts calendar days, ignoring time of day", () => {
  assert.equal(daysUntil("2027-04-03", new Date(2027, 3, 1, 12)), 2);
  assert.equal(daysUntil("2027-04-03", new Date(2027, 3, 2, 23, 59)), 1);
  assert.equal(daysUntil("2027-04-03", new Date(2027, 3, 3, 18)), 0);
  assert.equal(daysUntil("2027-04-03", new Date(2027, 3, 5, 9)), -2);
  assert.equal(daysUntil("2027-03-15", new Date(2027, 2, 13, 12)), 2); // across the DST change
});

test("rejects missing or impossible dates", () => { // Review Focus 1
  for (const bad of ["TBD", "", undefined, "2027-02-30", "2027-13-01", "April 3"]) {
    assert.equal(daysUntil(bad, new Date(2027, 0, 1)), null);
  }
});

test("labels", () => {
  assert.equal(countdownText(null), "SOON!");
  assert.equal(countdownText(0), "TODAY!");
  assert.equal(countdownText(1), "1 DAY");
  assert.equal(countdownText(12), "12 DAYS");
  assert.equal(countdownText(-3), "DONE!");
});
