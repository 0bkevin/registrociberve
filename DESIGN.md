# Design System

## Theme
A calm, authoritative registry that reads like a trustworthy public record, built
to product-grade craft (Linear, Stripe, Notion as the bar). Clear enough for an
anxious citizen, dense enough for an analyst. Both light and dark are first-class:
light is the document/citation mode, dark is the low-light operations mode. The
same single design system carries every surface; no page invents its own look.

## Color Strategy
**Restrained, single-accent.** Vinotinto (deep Venezuelan wine-red) is the only
brand/interactive color, on tinted black/white neutrals. Feedback colors appear
only for functional states, never decoration. No third palette, no neon, no
hardcoded hex in components: everything is a token.

### Palette (seed values, OKLCH with hex notes; recapture exact tokens later via `document`)
Neutrals are faintly tinted toward the vinotinto hue (chroma ~0.006), never pure #000/#fff.

**Vinotinto (primary + accent)**
- Light: `oklch(0.40 0.13 16)` ~ `#7A1228` (deep wine; white text on fills)
- Dark fills: keep the deep wine with white text; as text/icon on dark, lift to `oklch(0.66 0.12 14)` ~ `#C66076`

**Neutral foundation**
- Light bg `oklch(0.99 0.004 20)` ~ `#FDFCFC` · fg `oklch(0.21 0.012 20)` ~ `#231D1F` · muted-fg `oklch(0.50 0.012 20)` · border `oklch(0.90 0.006 20)`
- Dark bg `oklch(0.155 0.006 20)` ~ `#0C0A0B` · fg `oklch(0.97 0.004 20)` ~ `#F8F7F7` · muted-fg `oklch(0.70 0.01 20)` · border `white / 12%`

**Feedback (functional only)**
- Success: light `oklch(0.50 0.09 150)` ~ `#3E7A57` · dark `oklch(0.72 0.10 150)` ~ `#74C394`

## Typography
- **Inter Variable**, one family for headings, UI, labels, body, and data.
- Fixed rem scale, tight ratio (1.125–1.2); hierarchy via size + weight (regular / medium / semibold / bold), not color.
- Slight negative tracking on large headings; uppercase + wide tracking for small metadata labels only.
- Prose capped at 65–75ch; tables and dense data may run denser.

## Components & Layout
- **One app shell**: a single sticky top nav + footer, mounted in the layout; mobile collapses to a sheet. Persisted, SSR-safe theme toggle (no flash) on every surface, statistics included. On phones held upright the footer is exactly one screen tall, with the spare room between its parts; its links are small and quiet under a bold heading, and brighten on hover without an underline.
- **Radius**: controls 6–10px, cards and sheets 14–18px, pills full.
- **Elevation**: borders-first (1px tinted borders). Shadows only for true overlays (menus, sheets, sticky-on-scroll). No decorative card/timeline shadows.
- **Separator lines**: only where the eye needs one: between rows read across (tables, timelines, lists with something at the far end), as the axis of a chart, under a bar that stays while the page scrolls, and inside menus and dialogs. Never above the first row or below the last. Where a heading, a card, a change of background or space already separates, there is no line.
- **Feedback messages**: icon + label, color-independent and scoped to the action.
- **Buttons**: vinotinto primary (filled, white text); neutral secondary (outline); ghost. Same vocabulary everywhere. Compact: 36px for actions and filters, 32px for sharing and secondary actions, 28px for chips and the footer switches. On touch screens the `tap` utility extends only the touch area to 44px; never enlarge the button itself.
- **Interactions keep the layout still**: pressing, pointing or filtering never resizes or moves what surrounds the control. Mark the active state with color, not weight. Reserve room for counts, chips and readings. A filtered figure keeps its frame, and a ranking keeps its other rows at zero. Menus, search and dialogs keep one size while their content changes.
- **Ink follows evidence**: confirmed is solid wine, corroborated tinted, unverified light or outlined, disputed hatched. Always with its letter or name, never by color alone. Amounts of data follow it too: rings for what is claimed, tinted dots for what a third party counted, solid for what is confirmed. Claims outside the registry stay off the registry's ink.
- **Type motifs**: each of the eight incident types has a 9×9 dot motif (`TypeGlyph`). It identifies the type; do not use it as decoration.
- **Mark**: an open register, one page solid and the other of dots, whose cut opens as a V (`Brandmark`, and the same shapes in `static/brand`). One ink, never outlined or tilted. The social image is the archive: one wine folder per year with one dot per incident in it, and in front the light page with the headline, the name and the eight type motifs. When a year closes or its count changes, redraw it. Always a PNG, because social networks do not draw SVG.
- **Dots count**: in lists, directories and activity, one dot is one incident. Bars in rankings use the same dots at scale.
- **Directories**: they open on wine with the title, the search and the whole collection drawn in dots beside it (`DirectoryHero`): incidents by year, actors from most to least active, organizations by sector. When a filter applies, the drawing keeps its shape and only its ink changes. What is left out fades in its dots, never in its words. Search, filters with counts, removable chips, order, and page all live in the URL. Shared by `EntityDirectory` and `ListFilters`.
- **Lists that are compared share one axis**: on wide screens every actor is a line over the same years, solid for verified incidents and pale for claims. Never give each row its own scale.
- **Up to 3 linked incidents are cards; more are lines** (`LinkedIncidents`, `IncidentRow`), grouped by year.
- **Error page**: the plain large status, message, path and three links. Keep it bare.
- **Lists on phones**: below 640px, directory cards become compact rows, about 80 to 150px tall: date or mark on the left, essentials on the right, 8px apart. Leave the summary to the record at every width, but always keep the evidence level in words on incidents.
- **Records**: the header answers who, whom, when, how sure and on how many sources, and the page does not repeat it. Then a sticky section bar (`SectionNav`, also in statistics and in the criteria page, where wide screens have it as a list at the side: it follows the site's bar through `--nav`, so it is never left floating when that one hides), the content and a rail. Sources go by origin, strongest first, each a row that opens on what it supports, its limits and its assessment, one label and one text per line (`SourceList`). The technical classification comes last and folded. Folding never removes evidence: a link to a folded source opens it.
- **Actor and target records** open with the shape of their activity (`Footprint`), only when there is more than one incident. Show only the profile fields that are known: no rows of "Unknown".
- **Back to the list**: a record returns to its list with the filters, page and position the reader left (`trail.ts`).
- **No filler text**: a subtitle, caption or hint stays only if it gives a finding, a definition, a unit that is not obvious or a warning against misreading the data. Never explain how to look at a chart, repeat the title or a label, announce what comes next, or say that a control can be pressed. An empty state is its title and its button.
- **Statistics are a guided path**: a one-sentence summary, then one chapter per plain question (when, what, to whom, by whom, how sure, did they answer, how we know), with technical detail last. Each chapter opens with its answer, computed from the incidents on screen (`findings.ts`); a clause that a filter leaves without meaning is dropped. A figure earns its place by answering a question a newcomer would ask: no decorative chart types, no period-over-period deltas, no KPI row.
- **Statistics figures**: one idea and one scale each, readable without a tooltip, drawn in HTML with `--brand` and the evidence inks. Rates print their base (`32 de 40`), and groups under 10 incidents get no rate while larger ones exist. Pressing a mark filters the page and never moves what was pressed. Each figure carries the finding it shows as a sentence and offers its table as CSV, with the filters applied (`figures.ts`).
- **Shared picture of a figure**: always 2400 by 1350, so every one looks the same in a feed. The words, the filters (only when there are any), the source and the code go on the wine field at the left, and the same figure the page draws goes at the right (`ShareCard.svelte` on `ShareFrame.svelte`, drawn by `picture.ts`). The code is drawn straight on the field in its ink, without a box. It carries less than the page: at most six rows of a ranking, no explanations of each name and nothing that is there to be pressed (`data-screen`). A figure adapts under `:global([data-print])`. No text may touch another in any language, theme or filter, in Chrome and in Safari.
- **Shared picture of a record**: the same frame and size (`RecordShareCard.svelte`), made of the pieces its own page has. An incident shows its type motif on the wine, as rings when it is a claim or disputed, and at the right its title, who and whom, one figure or a few lines, and its evidence, date and sources, on the ground of its evidence level. An actor or a target shows the whole registry in dots with its own lit, then its name and its incidents: by name up to three, in time when there are more. No grid, no boxes, no border at the top, no long address.
- **Expanded figures**: every figure opens on its own window from the button beside its share menu, larger and with all its rows. On a desktop that window takes about two thirds of the width and three quarters of the height, with the page still around it, never the whole screen; what depends on its width asks the window (`@container sheet`), not the viewport. Its filters start as the page's and stay in that window: marks, menus and chips there never change the page or its URL. A `?chart=` link opens that window with the link's filters and leaves the page behind it whole. Link, image and CSV follow the filters and the view on screen, and the image prints them. A new figure goes in `names.ts`, `figures.ts` and `FigureView.svelte`, and gets all of this. The figure fills the height of its window: the marks grow or the rows share it out (`data-fill`, `packed.ts`), so that a clean window never reads as a half-empty one.
- **The actor → sector → type flow stays**: bands as thick as their incidents, by kind of actor or by the most active ones. Following a name dims the rest and reads it out in words; phones read it as two steps. Criminals in `--brand`, hacktivists in gray, `--chart-5` only for what needs a third ink.
- **Categorical ramp**: `--chart-1..6` (vinotinto, rose, brick, plum, amber, mauve), stepped per theme and CVD-validated (adjacent-pair ΔE and ≥3:1 surface contrast), only for multi-category charts on the home page. No rainbow grab-bag, and no colors outside the tokens.
- **Mobile-first**: every layout designed small-screen-first, then scaled.

## Motion
- 150–250ms, ease-out (quart/expo), state changes and feedback only. No bounce, no orchestrated page-load sequences. Respect `prefers-reduced-motion`.
- One exception, at the foot of the page: under the mouse, each dot of the footer wordmark lights and swells on its own, then goes out at its own pace (`Wordmark.svelte`). Nothing moves, touch does not trigger it, and under reduced motion the dots only change color. Keep it the only effect that follows the pointer.

## Anti-Patterns (Bans)
- Playful/whimsical SaaS, neon/Web3 "hacker" looks, generic stock dashboards.
- Side-stripe borders (colored `border-left/right` > 1px), gradient text, glassmorphism-as-default, the big-number hero template, identical card grids, modal-as-first-thought.
- Bright neon crimson (e.g. `#ff4d6d`). Vinotinto is wine, not neon.
- Hardcoded hex in components, or any second/competing palette. One token system, everywhere.
