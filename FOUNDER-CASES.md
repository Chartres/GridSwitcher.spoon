# Founder cases

Real behaviours with known right answers, checked by hand in Hammerspoon before a change lands on `main` (there are no automated behaviour tests; see AGENTS.md). Drafted 2026-12-08 from the repo's history; none is confirmed yet. A row becomes binding when Pavol marks it confirmed, and changes only with a written reason.

| # | Situation | Known right answer | Source | Checked by | Confirmed |
|---|---|---|---|---|---|
| 1 | Cmd+Tab over windows with rounded, transparent corners (a standard macOS window). | Each thumbnail keeps the transparent corners. Before the fix the corners filled white, and the previews had white "ears". | commit a5b9379; `init.lua:79` `w:snapshot(true)` | manual (Cmd+Tab with six or more windows open) | no |
| 2 | Any cell in the grid. | The app icon and the window title sit in a header row above the thumbnail: icon on the left, title left-aligned and cut at the end when too long, header 30 px tall (`titleH`). The icon is no longer a badge on the thumbnail. | commits bdd4b49, a5b9379 | manual | no |

Only two exist: the repo has eight commits, no issues and no user besides the author (docs/PERSONAS.md).
