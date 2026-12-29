---
name: gestures
description: >-
  Build drag, swipe, and sheet interactions in Stimulus + CSS that track the
  finger 1:1 and stay interruptible. Use when building or fixing anything the
  user drags, swipes, flings, holds, or dismisses with a gesture — drawers,
  sheets, carousels, lightboxes, swipe-to-dismiss toasts and cards,
  hold-to-confirm — or when a gesture feels laggy, disconnected from the
  finger, jumps on release, or can't be caught mid-animation.
---

# Gesture-Driven UI

## Puerto BJJ Stack & Guardrails

- **Frontend stack**: Rails 8 ERB views, Hotwire (Turbo Frames/Streams), Stimulus controllers (`app/javascript/controllers/*`), Tailwind CSS v4 (`app/assets/tailwind/application.css`), and `importmap-rails`.
- **Implementation target**: Implement gestures in **Stimulus controllers using Pointer Events (`pointerdown`, `pointermove`, `pointerup`, `pointercancel`, `setPointerCapture`) and native Touch support (`touchstart` / `touchend`), CSS `touch-action`, and WAAPI / damped rAF release physics**. Never install React, Motion, or Vaul.
- **Check existing controllers first**: Inspect `carousel_controller.js`, `menu_controller.js`, `mobile_menu_controller.js`, and `section_toggle_controller.js` before creating new gesture code.
- **Importmap safety**: Never run `bin/rails stimulus:manifest:update`.
- **Project rules (`AGENTS.md`)**:
  - Any interactive component supporting mouse interaction MUST support native touch swiping on mobile screens.
  - Enforce `overscroll-none` on modals/drawers and `overscroll-x-none` on horizontal scroll containers.
  - Clean up pointer captures, rAF handles, and window listeners in Stimulus `disconnect()`.
  - Dual-mode microcopy: never instruct mobile users to "use a mouse" (`hidden sm:inline` vs `sm:hidden` via I18n `t(...)`).

## Initial Response

If the user runs this skill on its own, with no request attached, reply only with:

> I'm ready to build touch and drag gestures that track 1:1 and feel physical, my standards come from Emil Kowalski's design engineering philosophy.

Otherwise, start on the request.

How to build gestures that feel physical. A gesture is direct manipulation: while the finger is down, the UI is the finger; the moment it lifts, physics takes over. Every rule below follows from that split.

## First decision: native scroll snap vs custom Stimulus gesture

- For horizontal carousels or snap galleries where native browser scroll works, prefer CSS **`scroll-snap-type: x mandatory`** + **`scroll-snap-align: start`** — the browser's own inertia and bounce beat hand-rolled JS physics.
- Build a custom Stimulus pointer/touch gesture when the interaction truly needs it (swipe-to-dismiss sheets/toasts, custom lightboxes/zoom, hold-to-confirm, custom drag).

## The two phases of every gesture

Walk this split for any gesture you build. Mixing the phases up is the #1 cause of gestures that feel wrong.

```
Is the pointer currently down?
├── Yes → TRACK phase: position maps 1:1 to the pointer.
│         No easing. No duration. No transition. The element IS the finger.
└── No  → RELEASE phase: physics/transition finishes the motion.
          Velocity-aware snap/dismiss via WAAPI or damped rAF (or CSS transition
          for simple CSS-only sheets / hold-to-confirm). Never a keyframe.
```

### Track phase rules

- **1:1 means 1:1.** While dragging, remove any CSS `transition` on the dragged element (e.g. `data-swiping="true"` with `[data-swiping="true"] { transition: none; }`). A transition during tracking makes the element trail the finger and feel like dragging through syrup.
- **Write `transform` directly on the dragged element.** Never update a CSS variable on a parent to move children: CSS variables are inheritable, so every change recalculates styles for all descendants.
- **Pointer capture and multi-touch protection.** Call `element.setPointerCapture(event.pointerId)` on `pointerdown` so tracking continues if the pointer leaves bounds, and track `this.activePointerId` so a second finger doesn't make the element jump.
- **Rubber-band at the edges.** Dragging past a boundary (e.g. pulling a bottom sheet up past its top limit) should move the element a fraction of the distance (`delta * 0.2`), not stop dead — hard stops feel like hitting a wall; resistance communicates "there's nothing further" physically.

### Release phase rules

- **Dismiss on distance OR velocity.** Passing a distance threshold (~40–50% of travel) dismisses, but so does a fast flick over a short distance (`Math.abs(distance) / elapsedMs > 0.11`). Distance-only thresholds make flicks feel ignored.
- **Seed release motion with velocity.** When releasing into a snap-back or dismiss, either carry the release velocity in a damped rAF spring or scale the CSS/WAAPI duration inversely with release speed so a fast flick finishes crisply.
- **Bounce belongs only at the end of a drag.** A drag applies force, so a slight bounce (`0.1–0.2`) on snap-back feels physical. The same element closed by a button press gets **zero** bounce: no force was applied.
- **Snap-back is fast.** If the gesture doesn't pass the threshold, return quickly (`~200–300ms` `var(--ease-out)` or snappy damped settle) — a slow snap-back feels like the UI is disagreeing with the user in slow motion.

## Interruptibility is non-negotiable

The user must be able to catch a sheet or carousel mid-close and drag it back. Cancel any active release WAAPI/rAF animation immediately on `pointerdown`, read the current computed transform (e.g. `new DOMMatrix(getComputedStyle(el).transform).m42`), and continue tracking 1:1 from that exact coordinate. **Never use `@keyframes` on anything a gesture can touch.**

## Linked values

The dragged element is rarely alone — a backdrop fades, a zoom indicator updates. Derive these directly from drag progress inside the same `pointermove` / rAF frame rather than running disconnected animations:

```js
// Inside Stimulus pointermove handler:
const progress = Math.min(Math.max(dragY / drawerHeight, 0), 1);
this.element.style.transform = `translateY(${dragY}px)`;
this.backdropTarget.style.opacity = String(1 - progress);
```

One source of truth means the backdrop is always exactly as faded as the drawer is dismissed — including mid-gesture and when the user reverses.

## Sheets with CSS transitions: the iOS sheet curve

For button-opened sheets or CSS-only transitions on full-width edge-attached drawers, use `cubic-bezier(0.32, 0.72, 0, 1)` over **500ms** (`--ease-drawer`). Three rules for it:

- A **small floating drawer** (not touching the screen edge) should override to ~200ms (`cubic-bezier(0.23, 1, 0.32, 1)`).
- **The component must feel like a single entity.** Keep height changes and content crossfades in the same timing family.
- **No transition while the finger is down.** Set `data-swiping="true"` on `pointerdown` and `.drawer[data-swiping="true"] { transition: none; }` so the drawer never trails the finger.

Provide a `data-swipe-ignore` escape hatch (or check `event.target.closest("button, a, input, select, textarea, [data-swipe-ignore]")`) so pressing interactive controls or scrolling inner horizontal chips doesn't hijack the user's tap.

## Spatial consistency

**An element dismisses in the direction it entered.** A sheet that slides up from the bottom dismisses downward — enter and exit share one axis, which makes the gesture discoverable without instruction.

## Hold gestures are asymmetric

Hold-to-delete and similar press-and-hold interactions use **`linear`** during the hold — the animation visualizes time passing, and time passes linearly; any other curve lies about how long is left. On release before completion, snap back fast with `ease-out` (`200ms`). Symmetric timing here is a bug.

## Touch checklist

Run through this for every gesture you ship:

- **Test on a real phone** — run `bin/dev` bound to `0.0.0.0` and hit it by LAN IP. Trackpad simulation lies about touch, and a 60Hz desktop monitor hides roughness that a 120Hz phone shows.
- **Hit targets ≥ 44×44px.** Enlarge small visual targets with an invisible `::after` / `::before` hitbox instead of growing the layout.
- **`touch-action`** on the drag axis (`touch-action: pan-y` for a horizontal carousel; `touch-action: pan-x` for a vertical drag handle) so the browser doesn't fight the gesture with native scrolling.
- **Gate hover effects** behind `@media (hover: hover) and (pointer: fine)` — touch fires phantom hovers on tap.

## Reduced motion

Tracking is direct manipulation — the user is producing the motion — so it stays. What reduces: momentum flings, bounce, and any decorative motion around the gesture. On release under `prefers-reduced-motion`, settle with a short opacity/position change instead of a bouncy spring.

## When it still feels wrong

A bouncy/oscillating release is fixed by increasing damping. A gesture that stutters is a performance problem — check the track-phase rules above first, then use `../animation-performance/SKILL.md`. To diagnose a feeling you can't name, record the gesture and scrub it frame by frame.

---

Adapted from Emil Kowalski's skills (`emilkowalski/skills`, MIT License). Original docs: https://aiforui.dev/skills/gestures
