// Days until the hunt. Every [data-countdown="YYYY-MM-DD"] element gets the label on load.

// Whole calendar days from now's local date to dateISO's; negative after it.
// null unless dateISO is a real YYYY-MM-DD date ("TBD", "2027-02-30" and friends).
export function daysUntil(dateISO, now) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(dateISO ?? "")) return null;
  const [y, m, d] = dateISO.split("-").map(Number);
  const target = new Date(y, m - 1, d);
  if (target.getFullYear() !== y || target.getMonth() !== m - 1 || target.getDate() !== d) return null;
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  return Math.round((target - today) / 86_400_000); // rounding absorbs DST's 23- and 25-hour days
}

export function countdownText(days) {
  if (days === null) return "SOON!";
  if (days < 0) return "DONE!";
  if (days === 0) return "TODAY!";
  return days === 1 ? "1 DAY" : `${days} DAYS`;
}

if (typeof document !== "undefined") {
  for (const el of document.querySelectorAll("[data-countdown]")) {
    el.textContent = countdownText(daysUntil(el.dataset.countdown, new Date()));
  }
}
