---
target: linked-incidents toolbar on attacker/victim detail pages
total_score: 32
p0_count: 0
p1_count: 0
timestamp: 2026-07-08T15-32-39Z
slug: src-routes-atacantes-id-page-svelte
---
## Linked-incidents toolbar (attacker & victim detail pages)

### Design Health Score

| # | Heuristic | Score | Key Issue |
|---|-----------|-------|-----------|
| 1 | Visibility of System Status | 4 | Live "N / total" count + clear empty state |
| 2 | Match System / Real World | 4 | Domain labels (Tipo, Impacto, Objetivo/Actor A–Z) |
| 3 | User Control and Freedom | 3 | Reset only reachable from the empty state |
| 4 | Consistency and Standards | 3 | Empty-state dashed box + count format diverge from directory |
| 5 | Error Prevention | 4 | n/a, nothing destructive |
| 6 | Recognition Rather Than Recall | 4 | Current selection shown in each control |
| 7 | Flexibility and Efficiency | 3 | No dropdown keyboard nav; filter state not in URL |
| 8 | Aesthetic and Minimalist | 4 | Progressive disclosure >5 incidents; clean |
| 9 | Error Recovery | 3 | Clear-filters only in empty branch |
| 10 | Help and Documentation | n/a | Self-evident controls |
| **Total** | | **32/36 scored** | **Strong** |

### Anti-Patterns Verdict
No AI-slop tells. No side-stripe borders, gradient text, glass, hero-metric template, or identical card grids introduced. Faithful reuse of the existing directory control vocabulary. Deterministic scan unavailable (detector not bundled in this skill copy).

### Priority Issues
- **[P2] Empty-state treatment diverges.** New `border-dashed` box vs the directory's borderless `py-24 text-center`. Match the established pattern.
- **[P2] No reset while results are showing.** `resetIncidentFilters` renders only in the empty branch; a user filtering Type=DDoS with results has no one-click reset (must reselect "Cualquiera"). Mirrors the list page, but still a gap.
- **[P3] Mobile facet wrap is 1+2.** Tipo wraps to its own line, Impacto+Sort share the next. Slightly unbalanced.
- **[P3] Search input lacks an accessible name.** Placeholder only, no aria-label. Mirrors existing convention but fails WCAG name requirement.
- **[P3] Filter/sort state is ephemeral.** Not in the URL, so a filtered view isn't shareable/bookmarkable and resets on navigation.

### Strengths
- Earned familiarity: controls are identical in shape to the directory, exactly right for the product register.
- Progressive disclosure: the toolbar only appears past 5 incidents, so small records stay clean.
- Live result count + on-brand, token-only styling (no hardcoded color).
