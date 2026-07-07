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
- **One app shell**: a single sticky top nav + footer, mounted in the layout; mobile collapses to a sheet. Persisted, SSR-safe theme toggle (no flash) on every surface, statistics included.
- **Radius**: softly rounded, ~6–10px (base ~`0.5rem`). One scale (sm/md/lg + full for pills); no mixing md/lg/xl/full ad hoc.
- **Elevation**: borders-first (1px tinted borders). Shadows only for true overlays (menus, sheets, sticky-on-scroll). No decorative card/timeline shadows.
- **Feedback messages**: icon + label, color-independent and scoped to the action.
- **Buttons**: vinotinto primary (filled, white text); neutral secondary (outline); ghost. Same vocabulary everywhere.
- **Tables / rows**: dense, bordered, hover-tint; the directory list is the canonical pattern.
- **Records**: content + sticky-rail grid (incident detail pattern).
- **Charts (statistics)**: a wine-family categorical ramp, `--chart-1..6` (vinotinto, rose, brick, plum, amber, mauve), stepped per theme and CVD-validated (adjacent-pair ΔE and ≥3:1 surface contrast). Single-series marks stay plain vinotinto (`--brand`); the ramp exists only for multi-category charts. Still no rainbow grab-bag, and no colors outside the tokens.
- **Mobile-first**: every layout designed small-screen-first, then scaled.

## Motion
- 150–250ms, ease-out (quart/expo), state changes and feedback only. No bounce, no orchestrated page-load sequences. Respect `prefers-reduced-motion`.

## Anti-Patterns (Bans)
- Playful/whimsical SaaS, neon/Web3 "hacker" looks, generic stock dashboards.
- Side-stripe borders (colored `border-left/right` > 1px), gradient text, glassmorphism-as-default, the big-number hero template, identical card grids, modal-as-first-thought.
- Bright neon crimson (e.g. `#ff4d6d`). Vinotinto is wine, not neon.
- Hardcoded hex in components, or any second/competing palette. One token system, everywhere.
