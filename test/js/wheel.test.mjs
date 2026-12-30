import { test } from "node:test";
import assert from "node:assert/strict";
import { initWheel } from "../../assets/js/wheel.mjs";

// Just enough DOM for the wheel: elements are EventTargets with the fields wheel.mjs reads.
class El extends EventTarget {
  constructor(props = {}) { super(); Object.assign(this, { style: {}, dataset: {}, textContent: "" }, props); }
  getAttribute(name) { return this.attrs?.[name]; }
  matches(selector) { return selector === ":focus-visible" && Boolean(this.focusVisible); }
}

function fakeWheel(angles = [11.25, 168.75]) {
  const icos = angles.map((a) => new El({ attrs: { "aria-label": `Show at ${a}` }, parentElement: new El({ dataset: { angle: String(a) } }) }));
  const wheel = new El({ dataset: { step: "22.5" }, querySelectorAll: () => icos });
  const parts = { ".wheel": wheel, ".sun-label": new El({ textContent: "SPIN THE WHEEL!" }), ".arrow-left": new El(), ".arrow-right": new El(), ".sun": new El() };
  initWheel(new El({ querySelector: (s) => parts[s] }));
  return { wheel, icos, label: parts[".sun-label"], right: parts[".arrow-right"], sun: parts[".sun"] };
}

test("the sun spins the wheel twice round and lands a slot at the top", () => {
  const { wheel, sun, label } = fakeWheel();
  sun.dispatchEvent(new Event("click"));
  assert.equal(wheel.style.transform, "rotate(1068.75deg)"); // 720 + 348.75 puts the 11.25° slot on top
  assert.equal(wheel.style.transitionDuration, "2.4s");
  assert.equal(label.textContent, "SPIN THE WHEEL!", "no spoilers mid-spin");
  wheel.dispatchEvent(new Event("transitionend"));
  assert.equal(label.textContent, "SHOW AT 11.25");
  assert.equal(wheel.style.transitionDuration, "");
});

test("each spin lands somewhere new, with no randomness", () => {
  const { wheel, sun } = fakeWheel();
  sun.dispatchEvent(new Event("click"));
  wheel.dispatchEvent(new Event("transitionend"));
  sun.dispatchEvent(new Event("click")); // three slots on, mod 2 slots: the 168.75° one
  assert.equal(wheel.style.transform, "rotate(1991.25deg)"); // 1068.75 + 720 + 202.5; 1991.25 + 168.75 = 6 turns
});

test("arrows turn the wheel one slot", () => {
  const { wheel, right } = fakeWheel();
  right.dispatchEvent(new Event("click"));
  right.dispatchEvent(new Event("click"));
  assert.equal(wheel.style.transform, "rotate(45deg)");
});

test("keyboard focus turns the slot to the top and names it", () => {
  const { wheel, icos, label } = fakeWheel();
  icos[1].focusVisible = true;
  icos[1].dispatchEvent(new Event("focus"));
  assert.equal(wheel.style.transform, "rotate(-168.75deg)");
  assert.equal(label.textContent, "SHOW AT 168.75");
});

test("mouse focus leaves the wheel still, so the click lands on the link", () => { // review finding 1
  const { wheel, icos } = fakeWheel();
  icos[1].dispatchEvent(new Event("focus")); // a click focuses without :focus-visible
  assert.equal(wheel.style.transform, undefined);
});

test("keyboard focus takes the short way round", () => {
  const { wheel, icos, right } = fakeWheel();
  for (let i = 0; i < 8; i++) right.dispatchEvent(new Event("click")); // turned 180°
  icos[1].focusVisible = true;
  icos[1].dispatchEvent(new Event("focus"));
  assert.equal(wheel.style.transform, "rotate(191.25deg)"); // same spot as -168.75, 11.25° away
});
