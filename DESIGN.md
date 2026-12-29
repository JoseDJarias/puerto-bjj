# Puerto BJJ — Design System & UI/UX Specification

Single source of truth for visual tokens, typography, tonal rhythm, column architecture, standardized buttons, header/eyebrow discipline, motion, and mobile-native craft across Puerto BJJ.

---

## 1. Tonal Palette & Typography

Tokens live in `app/assets/tailwind/application.css`:

| Token | Value | Usage |
| --- | --- | --- |
| `--color-ink` (`bg-ink`, `text-ink`) | `#070709` | Obsidian primary dark plane (Hero, Disciplinas, Contacto, Footer) |
| `--color-graphite` (`bg-graphite`) | `#121217` | Alternating dark plane for interactive/card sections (Explora, Horarios) |
| `--color-card-dark` (`bg-card-dark`) | `#09090D` | Floating card surface inside Graphite bands (`border-white/[0.12]`) |
| `--color-warm-bone` (`bg-warm-bone`) | `#F3F1EC` | Single light editorial relief band on Home (Precios) |
| `--color-warm-card` (`bg-warm-card`) | `#EBE7DF` | Card surface inside Warm Bone (`border-warm-ink/[0.08]`) |
| `--color-warm-ink` (`text-warm-ink`) | `#0A0A0C` | Primary ink on Warm Bone (body `#3F3F46`, metadata `#52525B`) |
| `--color-colophon` (`bg-colophon`) | `#111116` | Closing colophon surface (`#delta-orionis`, `/about-us` CTA) with static radial wash |
| `--color-bone` (`bg-bone`, `text-bone`) | `#f2f0eb` | Primary light ink & bone pill surfaces |
| `--color-blood` (`bg-blood`, `text-blood`) | `#d7261e` | Surgical accent (badges, hairlines, headline accent) |

- **Display headings (`.display`)**: `Anton` uppercase, tight leading (`0.92`) and tracking.
- **UI & body (`font-sans`)**: `Inter`. Use `tabular-nums` on prices, schedules, and numeric indices.
- Never invent new font families, arbitrary colors, or ad-hoc button heights/paddings in `.erb` templates.

---

## 2. Tonal Rhythm & Column Architecture

- **Full-bleed `<section class="w-full">` bands**: `<main id="main" class="w-full flex-1">` in `application.html.erb` is always full-bleed (no `content_for` branching). Standalone form views (`feedbacks/new`, `passwords/new`, `passwords/edit`) wrap their own `max-w-5xl` section container. Helpers in `app/helpers/pages_helper.rb` (`editorial_band_classes`, `editorial_container_classes`, `adaptive_grid_classes`) own all surface, height, width, and adaptive grid classes.
- **Master widths**: `max-w-6xl mx-auto px-4 sm:px-6 lg:px-8` on Home/Header/Footer; `max-w-5xl` on detail pages (`/programs`, `/program/:id`, `/about-us`).
- **Never repeat two identical tonal planes consecutively**:
  - Home alternates: Hero (`#070709` + static radial at `72% 50%`) → Explora (`#121217`) → Disciplinas (`#070709`) → Horarios (`#121217`, visible directly on mobile) → Precios (`#F3F1EC`, single light band, progressive disclosure on mobile showing `Paquete Completo` + `Jiujitsu Kids` first) → Contacto (`#070709`) → Colofón Delta Orionis (`#111116` + static radial at `25% 50%`) → Footer (`#070709`, rounded pill-harmonized social links, left-aligned on mobile).
  - Subpages (`max-w-5xl`) follow the exact same single-light-band rule: `/about-us` uses **Valores** (`#F3F1EC`), `/programs` uses **Clases Privadas** (`#F3F1EC`, `7/5` split via `program_band_surface`), and `/program/:id` uses **Lo que ganas** (`#F3F1EC`), each ending with a monumental `#111116` Colofón `6/6` split aligned at `W / 2`.
- **Heights**:
  - Monumental bands (Hero, Contacto, Colofón): `min-h-[600px] sm:min-h-[640px] lg:min-h-[660px] py-14 sm:py-16 flex items-center`.
  - Reading/list bands: `py-12 sm:py-16` (or `py-14 sm:py-16` for feature bands).
- **Splits & adaptive grids**:
  - Panoramic **6/6 split** (`md:col-span-6` / `md:col-span-6`, `gap-y-10 md:gap-x-0` + `md:pr-12` left) on neighboring `#contacto` and `#delta-orionis` so both right-column CTA groups start at exact `W / 2`.
  - Asymmetric **5/7 split** (`lg:col-span-5` / `lg:col-span-7`, `aspect-[16/10]`) on `/programs`.
  - Adaptive item grids via `adaptive_grid_classes(count)`: `1` → 5/7 editorial split, `2` → `sm:grid-cols-2`, `3+` → `sm:grid-cols-2 lg:grid-cols-3`.
  - `<dl>` inside mid-width columns (`#contacto`) stays `grid-cols-2 gap-x-6 lg:gap-x-10 gap-y-5`.
- **Scroll-reveal guardrail**: Apply `pb-reveal` (`data-controller="reveal"`) on the **inner** container inside each band, never on the `<section>` wrapper, so full-bleed backgrounds never gap during reveal motion.
- **Zero divider slop & no box-in-box mobile teasers**: No `border-t`/`border-b` between sections; internal lists use `divide-y divide-white/[0.07]` (or `divide-warm-ink/[0.10]`) only; zero `mt-*` before `<footer>`; zero decorative dots in footer or pricing cards; zero `transition-all`. On mobile, `#schedule-section` renders all 6 compact cards directly, and `#precios` uses progressive disclosure (2 real featured packages visible + 1 single toggle pill) instead of a clickable box wrapping a second button.

---

## 3. Button System (Direction C — Pill Editorial)

All public CTAs and buttons use **Sentence case** (`font-semibold tracking-[-0.01em]`), `rounded-full`, and fixed heights from `app/assets/tailwind/application.css`. On mobile (`< md`), primary CTAs stretch `w-full md:w-auto min-h-11`. Never override button heights with ad-hoc `py-*` classes or use `uppercase tracking-wider` on CTAs.

| Class | Height | Role | Structure |
| --- | --- | --- | --- |
| `.btn-primary` | `48px` (`h-12`) | Primary dark-surface CTAs | `bg-bone text-ink pl-6 pr-1.5` + `.btn-badge` (`36×36px` `bg-blood text-bone` circle) |
| `.btn-primary-dark` | `48px` (`h-12`) | Primary Warm Bone CTAs | `bg-warm-ink text-warm-bone pl-6 pr-1.5` + `.btn-badge` |
| `.btn-colophon-primary` | `48px` (`h-12`) | Understated colophon CTA (`#delta-orionis`) | Clean `bg-bone text-ink px-6` pill without red badge |
| `.btn-ghost` | `48px` (`h-12`) | Secondary CTA beside a primary | Borderless (`border-0 bg-transparent text-bone/85 px-5`); subtle `bg-bone/[0.08]` on fine-pointer hover |
| `.btn-nav` | `40px` (`h-10`) | Desktop navbar CTA (`Contáctanos`) | Compact `bg-bone text-ink px-5 text-[13px]` |
| `.btn-card-primary` | `44px` (`h-11`) | Highlighted plan & mobile teaser CTA | Full-width `bg-bone text-ink pl-5 pr-1.5` + `.btn-badge-sm` (`32×32px` `bg-blood text-bone` circle) |
| `.btn-card-secondary` | `44px` (`h-11`) | Standard dark card & `/programs` card CTA | `border border-bone/20 bg-transparent px-5 text-bone/90` |
| `.btn-card-secondary-light` | `44px` (`h-11`) | Standard Warm Bone pricing card CTA | Full-width `border border-warm-ink/20 bg-transparent px-5 text-warm-ink` |

### Craft & Micro-Interaction Rules
- Press feedback: `transform: scale(0.97)` on `:active` (`120ms var(--ease-out)` where `--ease-out: cubic-bezier(0.23, 1, 0.32, 1)`).
- Icon glide: add `.pb-btn-arrow` for diagonal `arrow-up-right` (`translate(2px, -2px)`) and `.pb-btn-arrow-x` for horizontal `arrow-right` (`translateX(2px)`).
- Wrap every `:hover` visual shift inside `@media (hover: hover) and (pointer: fine)` so touch devices never get sticky hover states.
- Keep `user-select: none` and `touch-action: manipulation` on controls (never on body text).
- Keep `-webkit-tap-highlight-color: transparent` and `overscroll-behavior: none` on `html`.
- Respect `prefers-reduced-motion: reduce` (disable spatial transforms while preserving color/opacity feedback).

---

## 4. Headers, Eyebrows & Surfaces

- **Explicit page `<h1>` titles; context lives in the guide paragraph.** Never add repetitive location eyebrows (`El Roble, Puntarenas`) on page headers, preloader, `/programs` cards, `/program/:id`, `/about-us`, or `#delta-orionis`. Keep section eyebrows only on the Home's section headings (`Disciplinas`, `Horarios`, `Tarifas y Membresías`, `Visítanos`).
- **Keep `/programs` clean**: photo (`aspect-[16/10]`) → explicit `<h2>` → concise `card_description` → `.btn-card-secondary`.
- **No solid red CTA walls or boxed colophons**: closing banners (`#delta-orionis`, `/about-us` CTA) live full-bleed on `.pb-surface-colophon` (`#111116` + static radial wash), and schedule/pricing callout notes use `border-l-2 border-l-blood`.
- **Understated colophon typography**: `#delta-orionis` uses two-tone `Inter` (`font-bold text-bone` + `font-normal text-bone/50`) in sentence case so it complements rather than shouts over the academy's `Anton` display headings.
- **Zero slop**: no decorative dots on headers/nav/pills/footer/pricing, no client-visible `<!-- ... -->` HTML comments (use `<%# ... %>`), no hardcoded user strings (use `t(...)` backed by `config/locales/es.yml`).

---

## 5. Motion & LCP Guardrails

- Preloader (`.pb-preloader`) lives on `/` only, defaults to `opacity: 0; visibility: hidden; pointer-events: none` in CSS so initial SSR paint is never blocked, runs once per `sessionStorage` session, and animates hero `media` with `transform` only (never `opacity: 0`).
- Scroll-driven animations use `@supports ((animation-timeline: ...) and (animation-range: entry))` inside `@media (prefers-reduced-motion: no-preference)` with `IntersectionObserver` fallback (`reveal_controller.js`).
- Any element inside a scroll parallax container must use `overflow-hidden` on its slide/frame wrapper so scaled neighbors never bleed into adjacent slides.
