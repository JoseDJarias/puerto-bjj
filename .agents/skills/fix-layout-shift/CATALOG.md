# Layout Shift Catalog

Causes of layout shift, grouped by what arrives or changes late. Each row says how the shift shows up, why it happens, and the fix. Every fix follows the same rule: make the final size known before the content arrives.

The measurement names the element that *moved*. The cause is usually something above it or beside it that *changed size*. Look up the cause, not the element that moved.

---

## Fonts

| You see | Cause | Fix |
| --- | --- | --- |
| Every page shifts a few pixels at once, early in the load; text reflows and lines break in different places | Web font swaps in over a fallback with different metrics (`font-display: swap`) | A fallback `@font-face` that matches the web font's metrics (see below), or self-host/preload `.woff2` files |
| Headings shift, body text doesn't | Display font loads later than the body font, or isn't preloaded | `<link rel="preload" as="font" type="font/woff2" crossorigin>` for the one or two fonts used above the fold, plus a matched fallback |
| Text appears late, then pushes content when it does | `font-display: block` or a long invisible-text period, then layout with the real font | Matched fallback with `swap`, or `font-display: optional` for fonts where any swap is unacceptable |
| Bold or italic text jumps separately from regular text | Only the regular weight is preloaded; other weights are synthesized, then swapped | Use a variable font file for all weights, or preload the weights used above the fold |
| Icons render as letters, squares, or nothing, then pop in | Icon font | Inline SVG icons with `width` and `height` attributes |

A matched fallback, so the swap changes the letterforms but not the layout:

```css
@font-face {
  font-family: "Inter Fallback";
  src: local("Arial");
  size-adjust: 107%;      /* generated values from actual font metrics; don't guess them */
  ascent-override: 90%;
  descent-override: 22%;
  line-gap-override: 0%;
}

body {
  font-family: Inter, "Inter Fallback", system-ui, sans-serif;
}
```

Generate the numbers from the actual font files. Guessed overrides move the shift instead of removing it.

## Images, video, and embeds

| You see | Cause | Fix |
| --- | --- | --- |
| Content below an image jumps down when the image loads | `<img>` without `width` and `height` | `width` and `height` attributes with the intrinsic size, plus `height: auto; max-width: 100%` in CSS. The browser derives the aspect ratio before a single byte arrives |
| Same, but for user-uploaded or Active Storage images | Dimensions unknown at render | Read metadata (`blob.metadata[:width]` / `[:height]`) or wrap in an explicit `aspect-*` box (`aspect-square`, `aspect-video`) |
| Avatar slot is 0×0, then 32×32 | Avatar `<img>` with no size, or size only on the loaded image | Size the avatar's wrapper, not the image; the fallback (initials, icon) takes the same box |
| Video or iframe pops from 300×150 to its real size | Default replaced-element size | `aspect-ratio: 16 / 9; width: 100%` on the element or its wrapper |
| Map or third-party embed grows in steps | Embed script injects content of unknown height | A wrapper with a `min-height` matching the typical rendered height, and the embed loaded inside it |
| SVG shows huge, then shrinks | Inline SVG with no `width`/`height` attributes renders at 300×150 or full width until CSS arrives | `width` and `height` attributes on every inline SVG |
| Carousel height changes from slide to slide | Each slide is a different height | Fix the carousel's height to the tallest slide, or use `aspect-ratio` on the track |

## Async data & Turbo Frames / Streams

| You see | Cause | Fix |
| --- | --- | --- |
| A section appears between existing ones after load, pushing everything down | Conditional block rendered only once data arrives | Decide where it goes before you know if it exists: reserve its space, move it where it pushes nothing (the end of the page, an overlay), or render it on the server |
| The list area is a small spinner, then a tall list | Loading state much smaller than the content | A skeleton at the content's size (see Skeletons) |
| Filtering, sorting, or paginating collapses the list to a spinner and back | Turbo Frame clears content while loading | Keep the previous data on screen while the next loads with a quiet pending indicator (`aria-busy="true"` opacity cue) |
| A lazy `<turbo-frame loading="lazy">` pops content in | Fallback inside the Turbo Frame has no size | Give the frame placeholder content or `min-h-[...]` matching the rendered content's size |
| Table columns re-flow when rows arrive or sort changes | Auto table layout recomputes column widths from content | `table-fixed` (`table-layout: fixed`) with explicit column widths, and `tabular-nums` on numeric columns |
| Count in a header ("Reservas (12)") appears, shifting the title's siblings | Count renders/updates asynchronously | Reserve its width, or render it where growth pushes nothing |

## Skeletons

A skeleton that's the wrong size is a layout shift with extra steps.

| You see | Cause | Fix |
| --- | --- | --- |
| Rows grow slightly when real content replaces the skeleton | Text skeleton sized to `font-size` instead of `line-height` | Skeleton bars sit inside a box of the line's full `line-height` |
| The list grows or shrinks when it loads | Skeleton shows a fixed 3 rows, data has 10 (or 1) | Skeleton count from the page size or expected count |
| Spacing between items changes on load | Skeleton partial has different padding, margins, or gaps than the real partial | Reuse the exact spacing/card classes of the real partial |
| Card heights change on load | Skeleton missing an optional line the real card has | Skeleton includes every line the typical item has |

## Text and numbers

| You see | Cause | Fix |
| --- | --- | --- |
| Text next to a number jitters when it updates (timers, prices in `₡`/`USD`, counters) | Proportional digits: "1" is narrower than "0" | `tabular-nums` (`font-variant-numeric: tabular-nums`) |
| A count going from 9 to 10, or a timer from "9m" to "10m", pushes its neighbors | The string gets longer | `min-width` in `ch` for the realistic maximum, or place it where growth pushes nothing (right-aligned at the end of a row) |
| A button resizes when its label changes (Save → Saving…, Copy → Copied!) | Button width comes from the current label | Stack every label in the same grid cell and hide the inactive ones with `visibility: hidden`, so the button is always as wide as its longest label (see below) |
| A button resizes when a spinner replaces its label | Spinner is narrower than the text | Keep the text in place with `visibility: hidden` and lay the spinner over it |
| Text shifts when it turns bold on hover or selection | Bold text is wider | Reserve the bold width with a hidden bold copy (see below) |
| A whole line reflows when a variable font's weight animates | Weight changes width | Same as bold; or animate something that doesn't change width |

The widest-label button:

```css
.button-labels {
  display: inline-grid;
}

.button-labels > * {
  grid-area: 1 / 1;
}

.button-labels > [data-hidden] {
  visibility: hidden;
}
```

The hidden bold copy, for tabs and nav links:

```css
.tab::after {
  content: attr(data-text);
  font-weight: 600;
  visibility: hidden;
  display: block;
  height: 0;
  overflow: hidden;
}
```

## Interaction states

| You see | Cause | Fix |
| --- | --- | --- |
| A card or tab nudges 1–2px on hover, focus, or selection | A border appears only in that state | A transparent border in every state, colored in the active one, or `box-shadow`/`outline` instead of `border` |
| The submit button moves down when an error appears | Error message rendered into the flow below the input | Reserve one line for the message under each input, or show errors where they push nothing (a summary above the form, before the user is about to click) |
| A "Saved" or "Copied" label appears next to a button and pushes it | Inline status inserted into the flow | Reserve its space, or show it as a tooltip or toast |
| A flash message / toast pushes page content | Toast rendered in the document flow | Flash/toasts are fixed-position overlays |
| A row of items rearranges when one expands | Expanding inline | Expected when the user clicked it. If it happens on its own, reserve the space or use an overlay |
| Content moves a second after a click, not during it | The Turbo/fetch response arrived late and was inserted | Expected-movement doesn't cover late results: show the pending state at the final size immediately, then fill it |

## Overlays and scrollbars

Test these with scrollbars always visible (macOS: System Settings → Appearance → Show scroll bars → Always). Overlay scrollbars hide this whole class of bug from you, not from all users.

| You see | Cause | Fix |
| --- | --- | --- |
| The whole page shifts left by ~15px when data arrives | The page became long enough to scroll, so a scrollbar appeared | `scrollbar-gutter: stable` on `html` |
| The page shifts right when a dialog or menu opens | Scroll lock sets `overflow: hidden` on `body`, removing the scrollbar | `scrollbar-gutter: stable` on `html`, or compensate with `padding-right` equal to the scrollbar width (check fixed headers too) |
| A flash banner slides in at the top and pushes the page | Banner inserted in flow after load | Render it as a fixed overlay (see `_flash_messages.html.erb`) |

## Viewport units on mobile

| You see | Cause | Fix |
| --- | --- | --- |
| Full-height sections resize while scrolling on a phone | `dvh` tracks the browser toolbar as it collapses, so the layout recomputes mid-scroll | `svh` (`min-h-svh`) for layout/hero heights; `dvh` (`h-dvh`) only for full-screen overlays/drawers that should follow the toolbar |
| The bottom of a `100vh` hero hides behind the toolbar | `vh` is the large viewport on mobile | `svh` |
| Content shifts sideways by the scrollbar's width | `100vw` includes the scrollbar | `w-full` (`width: 100%`) |

## Server rendering vs client JS

| You see | Cause | Fix |
| --- | --- | --- |
| Header shows guest controls, then swaps after JS runs | State read only on the client | Render session/role state on the server in ERB |
| Sidebar/tab state renders open, then flips after Stimulus `connect()` | State stored only in `localStorage` | Store state in URL params, session, or cookie read by Rails, or render initial state cleanly |
| Mobile layout flashes desktop layout (or vice versa) | JS media query runs after first paint | Use Tailwind responsive CSS classes (`sm:`, `lg:`) for layout; JS only for behavior |
| Dates or numbers change length after Stimulus runs | Server rendered one format, Stimulus overwrote with another | Match Rails I18n / `America/Costa_Rica` formatting across ERB and Stimulus |

## Scroll position

| You see | Cause | Fix |
| --- | --- | --- |
| Content you're reading moves when something loads above it | Items inserted above the viewport via Turbo Streams | Prefer appending below or showing a pill ("N updates") and inserting on click |
| Loading older messages at the top jumps the view | Content prepended without keeping the position | Measure `scrollHeight` before inserting and add the difference to `scrollTop` after |
| A link to `#section` lands in the wrong place | Content above the target loaded after the scroll | Reserve space for content above, and keep `scroll-padding-top` on `html` / `scroll-margin-top` for sticky headers |
| Back navigation (Turbo cache) restores to the wrong position | Dynamic height not ready on restore | Keep heights deterministic and clean up transient animations before `turbo:before-cache` |

## Third-party content

| You see | Cause | Fix |
| --- | --- | --- |
| Chat widget, consent manager, or embed pushes content | Widget injected into the flow | Fixed-position overlay |
| Embedded third-party content shifts internally | Shifts inside cross-origin iframes aren't reported to the page | Watch visually; reserve the iframe's size from outside |

## Animation

| You see | Cause | Fix |
| --- | --- | --- |
| Elements around an animating element move during the animation | Animating `height`, `width`, `top`, `margin`, or `padding` moves its neighbors | `transform` and `opacity` for motion that shouldn't affect layout. If the neighbors *should* move (an accordion), that's expected movement, not a shift |
| A sticky header changes height when it becomes sticky, shifting content under it | Header shrinks or grows on scroll | Keep the header's in-flow height constant; scale its contents with `transform` |

## What the measurement misses

The Layout Instability API reports elements whose start position changed between frames. It does not report:

- movement done with `transform` (by design: transforms don't affect layout),
- shifts inside cross-origin iframes,
- an element that grows without moving anything (a box growing at the bottom of the page),
- shifts entirely outside the viewport.

Watch every flow visually for movement the API doesn't list. Text whose width changes in place is the most common miss: if nothing beside it moves, the API sees nothing, but the user sees the text jitter.
