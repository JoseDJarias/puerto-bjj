# Choreography Recipes (CSS / Stimulus / WAAPI)

Copy-ready patterns for the relationships in [SKILL.md](SKILL.md). The values are starting points, so tune them on a recording.

## Overlap: CSS stagger with a delay variable

For one-shot entrances (a hero intro). Each element carries its own delay in a custom property, so you don't need one class per item. The gaps shrink as the group goes on (120ms, then 80ms), so it reads as a wave, not a metronome.

```erb
<div class="stagger">
  <h1 style="--delay: 0ms"><%= t(".title") %></h1>
  <p style="--delay: 0ms"><%= t(".lead") %></p>
  <p style="--delay: 120ms"><%= t(".subtitle") %></p>
  <div style="--delay: 200ms"><%= link_to t(".cta"), new_booking_path %></div>
</div>
```

```css
.stagger > * {
  animation: enter 550ms var(--ease-out) both;
  animation-delay: var(--delay, 0ms);
}

@keyframes enter {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
}

@media (prefers-reduced-motion: reduce) {
  .stagger > * {
    animation-name: fade;
    animation-delay: 0ms;
  }
  @keyframes fade {
    from { opacity: 0; }
  }
}
```

- `both` is required. `backwards` applies the first keyframe during the delay, so later items don't flash their final state before they animate. `forwards` keeps the end state.
- Omitting `to` makes the keyframe animate to the element's own styles.
- Changing a custom property on a parent recalculates styles for every descendant. That's fine for a one-shot entrance, but never drive per-frame values (a drag) through an inherited variable on a large tree.
- For long lists, cap items beyond the 5th at the same delay so the group finishes within ~300ms (and never stagger operational lists seen daily).

---

## Together: remove an exiting element from the flow

Siblings close the gap *while* the removed item fades, not after.

```js
// Inside a Stimulus controller before removing/hiding an item in a relative container:
const rect = item.getBoundingClientRect();
const parentRect = item.parentElement.getBoundingClientRect();
item.style.position = "absolute";
item.style.top = `${rect.top - parentRect.top}px`;
item.style.left = `${rect.left - parentRect.left}px`;
item.style.width = `${rect.width}px`;

const anim = item.animate(
  [
    { opacity: 1, transform: "scale(1)" },
    { opacity: 0, transform: "scale(0.95)" },
  ],
  { duration: 200, easing: "cubic-bezier(0.23, 1, 0.32, 1)", fill: "forwards" }
);
anim.finished.then(() => item.remove());
```

---

## Together: crossfade views in a resizing container

The container's height and the content swap are one object: same timing family, duration scaled to the height delta.

```js
// Inside a Stimulus step/view switcher controller:
const delta = Math.abs(nextHeight - prevHeight);
const durationMs = Math.round(Math.min(Math.max(delta / 0.5, 150), 270));
```

- Use a strong `ease-out` (`cubic-bezier(0.23, 1, 0.32, 1)`) for the container height and a matching `ease-out` fade (`opacity` + `scale(0.96)` → `1`) for the incoming content so the swap stays visible without falling out of sync.
- Cancel any in-flight `animate()` handles before starting a new swap so rapid clicks remain interruptible.

---

## Direction-aware wizard steps (Stimulus + WAAPI)

Direction follows the user's mental model: forward (`direction = 1`) brings new content in from the right; back (`direction = -1`) brings it in from the left.

```js
// Inside a Stimulus wizard controller:
animateStepSwap(outgoingEl, incomingEl, direction) {
  const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const easing = "cubic-bezier(0.23, 1, 0.32, 1)";
  const duration = 240;

  this.activeAnimations?.forEach((a) => a.cancel());

  if (reduce) {
    outgoingEl.hidden = true;
    incomingEl.hidden = false;
    this.activeAnimations = [
      incomingEl.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 150, easing }),
    ];
    return;
  }

  // For small containers or similar steps, replace 24px/110% with an 8px shift + subtle blur
  const offset = 24 * direction;
  incomingEl.hidden = false;

  const outAnim = outgoingEl.animate(
    [
      { opacity: 1, transform: "translateX(0)" },
      { opacity: 0, transform: `translateX(${-offset}px)` },
    ],
    { duration, easing }
  );
  outAnim.finished.then(() => { outgoingEl.hidden = true; }).catch(() => {});

  const inAnim = incomingEl.animate(
    [
      { opacity: 0, transform: `translateX(${offset}px)` },
      { opacity: 1, transform: "translateX(0)" },
    ],
    { duration, easing }
  );

  this.activeAnimations = [outAnim, inAnim];
}
```

Clean up `this.activeAnimations` in Stimulus `disconnect()` so Turbo Drive caching never restores a half-finished transition.

---

## Sequence: one SVG draw after another

```css
.square {
  animation: draw 0.6s cubic-bezier(0.645, 0.045, 0.355, 1) forwards;
}

.checkmark {
  animation: draw 0.4s cubic-bezier(0.645, 0.045, 0.355, 1) forwards;
  animation-delay: 0.5s; /* just before the square's 0.6s ends */
}

@keyframes draw {
  to { stroke-dashoffset: 0; }
}
```

With `pathLength="100"` on both paths, `stroke-dasharray: 100; stroke-dashoffset: 100` hides each one with round numbers. Starting the checkmark 0.1s before the square finishes makes the handoff read as one gesture.

---

## Imperative orchestration with WAAPI (Stimulus)

Use this only when several elements coordinate across several events (hover, click, idle timer) and you need `Promise.all` completion + cancellation.

```js
// Inside a Stimulus controller
connect() {
  this.running = [];
}

disconnect() {
  this.stopRunning();
}

stopRunning() {
  this.running.forEach((a) => a.cancel());
  this.running = [];
}

play(animations) {
  this.stopRunning(); // never stack sequences
  this.running = animations;
  return Promise.all(animations.map((a) => a.finished)).catch(() => {});
}
```

- Target elements with `data-choreograph-target` or `[data-animate]` selectors inside `this.element`.
- Await `Promise.all` when durations differ so an idle loop never resumes while a reset animation is still playing.
