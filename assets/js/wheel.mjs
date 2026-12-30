// Homepage wheel: the orange arrows turn it one slot, the sun spins it, and the sun names
// the door you point at or land on.
export function initWheel(hub) {
  const wheel = hub.querySelector(".wheel");
  const label = hub.querySelector(".sun-label");
  const idle = label.textContent;
  const step = Number(wheel.dataset.step);
  const icos = [...wheel.querySelectorAll("a.ico")];
  const slotAngle = (ico) => Number(ico.parentElement.dataset.angle);
  const nameOf = (ico) => ico.getAttribute("aria-label").toUpperCase();
  let turn = 0;
  let landed = -1;
  let landing = null;
  const spin = (deg) => {
    turn = deg;
    wheel.style.transform = `rotate(${deg}deg)`;
  };

  hub.querySelector(".arrow-left").addEventListener("click", () => spin(turn - step));
  hub.querySelector(".arrow-right").addEventListener("click", () => spin(turn + step));

  // SPIN THE WHEEL!: two full turns clockwise, then on to the slot three past the last landing,
  // so every spin lands somewhere new without randomness. The sun names it once it stops.
  hub.querySelector(".sun").addEventListener("click", () => {
    landed = (landed + 3) % icos.length;
    landing = icos[landed];
    wheel.style.transitionDuration = "2.4s";
    wheel.style.transitionTimingFunction = "cubic-bezier(.15, .7, .2, 1)";
    spin(turn + 720 + ((((-slotAngle(landing) - turn) % 360) + 360) % 360));
  });
  wheel.addEventListener("transitionend", () => {
    wheel.style.transitionDuration = "";
    wheel.style.transitionTimingFunction = "";
    if (landing) label.textContent = nameOf(landing);
    landing = null;
  });

  for (const ico of icos) {
    const name = () => { label.textContent = nameOf(ico); };
    const reset = () => { label.textContent = idle; };
    ico.addEventListener("mouseenter", name);
    ico.addEventListener("mouseleave", reset);
    ico.addEventListener("blur", reset);
    ico.addEventListener("focus", () => {
      name();
      // Keyboard focus turns the slot to the top, out from under the bar, the short way round.
      // A mouse click also focuses the link; turning then would pull it out from under the pointer.
      if (!ico.matches(":focus-visible")) return;
      const target = -slotAngle(ico);
      spin(turn + ((((target - turn) % 360) + 540) % 360) - 180);
    });
  }
}

if (typeof document !== "undefined") {
  const hub = document.querySelector(".hub");
  if (hub) initWheel(hub);
}
