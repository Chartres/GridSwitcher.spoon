# AGENTS.md — GridSwitcher.spoon

The build/test/release contract for this repo. Keep every command copy-pasteable and current.
Taste rules for every flywheel product: `flywheel/docs/standards/taste.md`.

> One-liner: AltTab-style window switcher for Hammerspoon: a grid of live window previews.
> Stack: one Lua file (`init.lua`), Hammerspoon's Lua 5.4 · Portfolio record: `flywheel/data/products/gridswitcher.json`

## Build
Nothing to build. The Spoon is the folder: `init.lua` plus this README.

## Test
```bash
luac -p init.lua             # syntax (CI runs luac5.4 on Ubuntu, .github/workflows/ci.yml)
lua test/place_test.lua      # cell placement for keepCells, runs without Hammerspoon
lua test/stock_test.lua      # keys, windowless apps, display choice (stock-switcher parity)
```
Everything else needs Hammerspoon, Accessibility and Screen Recording permissions on a Mac.

## Run / verify a change in the real app
```bash
ln -sfn "$PWD" ~/.hammerspoon/Spoons/GridSwitcher.spoon
```
Then in `~/.hammerspoon/init.lua`: `hs.loadSpoon('GridSwitcher'); spoon.GridSwitcher:start()`, and
reload Hammerspoon. Check Cmd+Tab (all windows, then windowless apps with Finder first), Cmd+`
(current app, minimized included), Option+Tab reaching the app, the grid on the Dock's display,
the Screen Recording notice with the permission off,
Shift stepping backwards, mouse hover and click, Esc.

## Release
Users install from the `main` zip (README, Install). "Released" = the change is on `main` with
green CI.

## Done means
Green CI · checked by hand in Hammerspoon · README updated if a key, option or install step changed.

## Personas
`docs/PERSONAS.md` holds the persona journeys; the hand check above walks P1, P2 and P4. A
feature is buildable only when it names the persona journey it serves and the step it improves.
`FOUNDER-CASES.md` lists real cases with known answers; the hand check covers them too.
