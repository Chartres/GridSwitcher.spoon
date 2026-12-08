# Founder cases

Real behaviours with known right answers, checked by hand in Hammerspoon before a change lands on `main` (there are no automated behaviour tests; see AGENTS.md). Drafted 2026-12-08 from the repo's history, the README, `docs/PERSONAS.md` and `init.lua`; none is confirmed yet. A row becomes binding when Pavol marks it confirmed, and changes only with a written reason.

| # | Situation | Known right answer | Source | Checked by | Confirmed |
|---|---|---|---|---|---|
| 1 | Cmd+Tab over windows with rounded, transparent corners (a standard macOS window). | Each thumbnail keeps the transparent corners. Before the fix the corners filled white, and the previews had white "ears". | commit a5b9379; `init.lua:79` `w:snapshot(true)` | manual (Cmd+Tab with six or more windows open) | no |
| 2 | Any cell in the grid. | The app icon and the window title sit in a header row above the thumbnail: icon on the left, title left-aligned and cut at the end when too long, header 30 px tall (`titleH`). The icon is no longer a badge on the thumbnail. | commits bdd4b49, a5b9379 | manual | no |
| 3 | Two editors and a browser open; Cmd+Tab pressed once and released. | The previous window comes to the front, that one window and not every window of its app. | `docs/PERSONAS.md` P1; `init.lua:108` (`sel` starts at 2) | manual | no |
| 4 | Three Terminal windows, one minimized an hour ago; Option+Tab to the minimized one, release. | The grid shows Terminal windows only, the minimized one last. On release it is restored and focused. | README Features; `docs/PERSONAS.md` P2; `init.lua:221-223`, `init.lua:94` | manual | no |
| 5 | Tab went one past the target, with fifteen windows open. | Shift+Tab or a tap on Shift steps back one; holding Shift keeps stepping after 0.35 s, every 0.28 s, and stops on release. Stepping wraps at both ends. Cmd+Shift+Tab from a closed grid opens on the last window. | README Features; `docs/PERSONAS.md` P4; `init.lua:33-34`, `init.lua:102`, `init.lua:250` | manual | no |
| 6 | Mid-switch the user changes their mind and presses Esc. | The grid closes and focus stays on the window that had it. | README Features; `docs/PERSONAS.md` P4; `init.lua:235` | manual | no |
| 7 | First Cmd+Tab after start, or after more than 8 s, when no preview is cached. | The grid appears at once with app icons in place of previews, and the live previews replace them one by one; the open does not wait for snapshots. | README "Snapshot caching + async refresh for fast open"; `init.lua:69-86`, `init.lua:165` | manual | no |
| 8 | A Hammerspoon user without the Spoon follows README → Install on a fresh Mac. | After the four steps (unzip, rename the folder to `GridSwitcher.spoon`, two lines in `init.lua`, both permissions) Cmd+Tab shows live previews. | README Install; `docs/PERSONAS.md` P3 | manual, on a Mac without the Spoon | no |

Considered and left out, because no commit, doc or word of Pavol's gives the right answer yet:

- Screen Recording not granted: the grid shows icons only, with no message (`docs/PERSONAS.md` P3). Whether it should say why is his call.
- An app with no open window (Finder with every window closed) cannot be reached, unlike the stock switcher (P1).
- Two displays: the grid opens on the main screen only (P1).
- An app that uses Option+Tab itself loses the shortcut while the Spoon runs (P2).
