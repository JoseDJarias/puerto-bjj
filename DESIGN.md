# Puerto BJJ — Design System & UI/UX Specification

Single source of truth for visual tokens, typography, standardized buttons, header/eyebrow discipline, motion, and mobile-native craft across Puerto BJJ.

---

## 1. Palette & Typography

Tokens live in `app/assets/tailwind/application.css`:

| Token | Value | Usage |
| --- | --- | --- |
| `--color-ink` (`bg-ink`, `text-ink`) | `#0a0a0a` | Primary dark canvas |
| `--color-bone` (`bg-bone`, `text-bone`) | `#f2f0eb` | Primary light ink & button surfaces |
| `--color-blood` (`bg-blood`, `text-blood`) | `#d7261e` | Surgical accent (badges, hairlines, headline accent) |

- **Display headings (`.display`)**: `Anton` uppercase, tight leading (`0.92`) and tracking.
- **UI & body (`font-sans`)**: `Inter`. Use `tabular-nums` on prices and times.
- Never invent new font families, arbitrary colors, or ad-hoc button heights/paddings in `.erb` templates.

---

## 2. Button System (Direction C — Pill Editorial)

All public CTAs and buttons use **Sentence case** (`font-semibold tracking-[-0.01em]`), `rounded-full`, and fixed heights from `app/assets/tailwind/application.css`. Never override button heights with ad-hoc `py-*` classes or use `uppercase tracking-wider` on CTAs.

| Class | Height | Role | Structure |
| --- | --- | --- | --- |
| `.btn-primary` | `48px` (`h-12`) | Primary section & hero CTAs | `bg-bone text-ink pl-6 pr-1.5` + `.btn-badge` (`36×36px` `bg-blood text-bone` circle with icon) |
| `.btn-ghost` | `48px` (`h-12`) | Secondary CTA beside a primary | Borderless (`border-0 bg-transparent text-bone/85 px-5`); subtle `bg-bone/[0.08]` on fine-pointer hover |
| `.btn-nav` | `40px` (`h-10`) | Desktop navbar CTA (`Contáctanos`) | Compact `bg-bone text-ink px-5 text-[13px]` |
| `.btn-card-primary` | `44px` (`h-11`) | Highlighted plan & mobile teaser CTA | Full-width `bg-bone text-ink pl-5 pr-1.5` + `.btn-badge-sm` (`32×32px` `bg-blood text-bone` circle) |
| `.btn-card-secondary` | `44px` (`h-11`) | Standard plan card, `/programs` card & close button | `border border-bone/20 bg-transparent px-5 text-bone/90` |

### Craft & Micro-Interaction Rules
- Press feedback: `transform: scale(0.97)` on `:active` (`120ms var(--ease-out)` where `--ease-out: cubic-bezier(0.23, 1, 0.32, 1)`).
- Icon glide: add `.pb-btn-arrow` for diagonal `arrow-up-right` (`translate(2px, -2px)`) and `.pb-btn-arrow-x` for horizontal `arrow-right` (`translateX(2px)`).
- Wrap every `:hover` visual shift inside `@media (hover: hover) and (pointer: fine)` so touch devices never get sticky hover states.
- Keep `user-select: none` and `touch-action: manipulation` on controls (never on body text).
- Keep `-webkit-tap-highlight-color: transparent` and `overscroll-behavior: none` on `html`.
- Respect `prefers-reduced-motion: reduce` (disable spatial transforms while preserving color/opacity feedback).

---

## 3. Headers, Eyebrows & Surfaces

- **Explicit page `<h1>` titles; context lives in the guide paragraph.** Never add repetitive location eyebrows (`El Roble, Puntarenas`) on page headers, preloader, `/programs` cards, `/program/:id`, `/about-us`, or `#delta-orionis`. Keep section eyebrows only on the Home's `_section_heading` blocks (`Disciplinas`, `Horarios`, `Precios`, `Ubicación`).
- **Keep `/programs` clean**: photo → explicit `<h2>` → concise `card_description` (do not repeat location in every card) → `.btn-card-secondary`.
- **No solid red CTA walls**: replace full-width `bg-blood` sections with dark editorial surfaces (`border border-bone/15 border-l-2 border-l-blood bg-bone/[0.02]`).
- **No box-over-box on mobile**: editorial and CTA banners (`#delta-orionis`, `/about-us` CTA) flow open on mobile (`border-t border-bone/15 pt-10`) and apply bordered card framing from `md:` upward (`md:border md:bg-bone/[0.02] md:p-8 lg:p-12`).
- **Zero slop**: no decorative dots on headers/nav/pills, no client-visible `<!-- ... -->` HTML comments (use `<%# ... %>`), no hardcoded user strings (use `t(...)` backed by `config/locales/es.yml`).

---

## 4. Motion & LCP Guardrails

- Preloader (`.pb-preloader`) lives on `/` only, defaults to `opacity: 0; visibility: hidden; pointer-events: none` in CSS so initial SSR paint is never blocked, runs once per `sessionStorage` session, and animates hero `media` with `transform` only (never `opacity: 0`).
- Scroll-driven animations use `@supports ((animation-timeline: ...) and (animation-range: entry))` inside `@media (prefers-reduced-motion: no-preference)` with `IntersectionObserver` fallback (`reveal_controller.js`).
- Any element inside a scroll parallax container must use `overflow-hidden` on its slide/frame wrapper so scaled neighbors never bleed into adjacent slides.
