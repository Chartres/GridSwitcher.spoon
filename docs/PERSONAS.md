# PERSONAS.md — GridSwitcher.spoon

Personas with concrete journeys, built by the flywheel recipe
(`flywheel/docs/standards/persona-journeys.md`). Each one is defined by a trigger, a
constraint and a finish line. They are the script for the hand check in `AGENTS.md` and the
lens for feature selection: a change names the journey and step it improves.

**Automation, honestly:** every journey here is `manual`. The switcher needs Hammerspoon,
Accessibility and Screen Recording permissions and a real desktop; CI can only check that
`init.lua` parses (`luac5.4 -p`). There are no committed screenshots: a shot of the switcher
shows whatever windows are open on the machine that takes it, so it has to be staged by
hand on a clean desktop (see Gaps).

**Evidence:** the README, `init.lua`, and the portfolio record
(`flywheel/data/products/gridswitcher.json`). The only known user is the author: the repo has
0 stars, no issues, and is not in the official Spoons registry. P1, P2 and P4 are the
author's own daily use. P3 is a hypothesis from the record's 2026-06-26 positioning (AltTab
moved features to a paid Pro tier); no such user has been observed yet. Four personas, not
five to eight, because there is no evidence for more.

---

## P1 · The author — Cmd+Tab to a window, many times a day (anchor)

A working day with a browser, two editors, a terminal and chat open across apps. He wants
the window he means, not the app: the stock macOS switcher brings forward every window of
an app, GridSwitcher picks one window.

- **Trigger:** habit; dozens of switches a day (record: natural frequency daily).
- **Constraint:** speed. The grid must appear at once and the previews must be recognisable.
- **Journey (manual):**
  1. Six or more standard windows open across at least four apps.
  2. Hold Cmd, press Tab once: the grid opens on the main screen, the second window (the
     previous one) is highlighted.
  3. Press Tab twice more to move to the fourth preview; check its icon badge and title.
  4. Release Cmd.
- **Done:** that one window is frontmost and focused, and he carries on typing in it.
- **Watch for:** the first open after start shows app icons instead of previews until the
  async refresh lands (`snapTTL` 8 s cache); minimized windows are absent from Cmd+Tab
  (they only appear under Option+Tab); an app with no open window (Finder with every window
  closed) cannot be reached, unlike the stock switcher; with two displays the grid opens on
  the main screen only.

## P2 · The author — one app, many windows, one minimized

Three Terminal windows, one minimized to the Dock an hour ago. He needs that one back
without the mouse.

- **Trigger:** "where did that window go?" inside one app.
- **Constraint:** the minimized window must be in the list; nothing from other apps.
- **Journey (manual):**
  1. Terminal frontmost, three Terminal windows, one minimized.
  2. Hold Option, press Tab: the grid shows only Terminal windows, the minimized one last.
  3. Tab to the minimized one; release Option.
- **Done:** the minimized window is restored and focused.
- **Watch for:** the minimized window's preview may be the app icon (no live snapshot of a
  minimized window); Option+Tab is taken from every app while the Spoon runs, so an app that
  uses Option+Tab itself loses it.

## P3 · A Hammerspoon user leaving AltTab's free tier (hypothesis)

Already runs Hammerspoon for window tiling. AltTab moved search, styles and more shortcuts
to a paid Pro tier on 2026-06-26 (portfolio record, verified on alt-tab.app that day). He
wants a previews grid without another menu-bar app.

- **Trigger:** a paywall in the tool he used; looks for a free alternative inside what he
  already runs.
- **Constraint:** install must be minutes, inside `~/.hammerspoon`; two privacy permissions
  he has to understand.
- **Journey (manual, on a Mac without the Spoon):**
  1. README → Install: download the `main` zip, unzip, rename the folder to
     `GridSwitcher.spoon`, double-click it.
  2. Add `hs.loadSpoon('GridSwitcher')` and `spoon.GridSwitcher:start()` to
     `~/.hammerspoon/init.lua`; reload.
  3. Grant Accessibility and Screen Recording in System Settings → Privacy & Security.
  4. Hold Cmd, press Tab.
- **Done:** the grid shows live previews of his windows, and he quits AltTab.
- **Watch for:** the README links the zip at `github.com/Chartres/GridSwitcher.spoon`; the
  repo now lives at `letokruh/GridSwitcher.spoon` and the old URL works only through a 301
  redirect (checked 2026-12-08); the unzipped folder is named `GridSwitcher.spoon-main` and
  must be renamed; without Screen Recording he sees icons only, with no message saying why;
  `docs.json` is missing, which blocks the registry route this persona would arrive by.

## P4 · Overshoot — step back, use the mouse, or cancel

Fifteen windows open; Tab went one past the target, or he changed his mind.

- **Trigger:** a correction mid-switch.
- **Constraint:** no release-and-restart; the grid must stay open.
- **Journey (manual):**
  1. Hold Cmd, press Tab four times.
  2. Press Shift+Tab once: the highlight moves back one.
  3. Tap Shift alone: back one more. Hold Shift: it keeps stepping back after 0.35 s, every
     0.28 s.
  4. Move the mouse over a preview: it highlights; click it.
  5. Repeat from 1, then press Esc instead.
- **Done:** step 4 focuses the clicked window; step 5 closes the grid and focus stays where
  it was.
- **Watch for:** stepping wraps at both ends; the held-Shift timer stops when Shift is
  released; with many windows the grid wraps into rows and must still fit the screen
  (`maxWFrac` 0.92).

---

## Journey ↔ automation map

| Persona | Journey | Where it runs |
|---------|---------|---------------|
| P1 author | Cmd+Tab to one window | manual, AGENTS.md hand check |
| P2 author | Option+Tab, minimized window | manual |
| P3 AltTab leaver | fresh install to first grid | manual, on a Mac without the Spoon |
| P4 overshoot | Shift back, mouse, Esc | manual |

## Gaps

- No screenshot in the repo. Taking one needs Hammerspoon running with both permissions on
  a desktop staged with harmless windows; a shot of a working desktop would publish whatever
  is open. Stage one by hand and commit it under `screenshots/`.
- No user besides the author: P3 stays a hypothesis until one shows up (a star, an issue, a
  registry listing).
