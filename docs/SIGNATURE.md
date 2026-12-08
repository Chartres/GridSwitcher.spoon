# Signature of GridSwitcher.spoon

The part of GridSwitcher that could only have come from Pavol. Standard: flywheel
`docs/standards/signature.md`. Drafted 8 Dec 2026 from `init.lua`, the README, `docs/PERSONAS.md`
and eight commits. Pavol has not reviewed this file yet.

There is little to draw on. GridSwitcher is a window switcher for Hammerspoon, parked in
maintain since 25 Oct 2026, with one known user, its author. Its one stated position is the
README's: free and open source, every feature in the box, at a time when AltTab moved features
to a paid tier (26 Jun 2026). No live behaviour comes from a classic or from research, and no
commit, issue or note records a conversation with Pavol about what makes it his. This draft says
so, and offers one move to choose or decline.

## Lineage

| Source | Year | changes: |
|---|---|---|
| Cicero, *De Oratore* II, the method of loci ([link](https://en.wikipedia.org/wiki/Method_of_loci)) | 55 BC | Memory holds things by their place. Proposal 1, option B: each window keeps its cell in the grid, so the hand learns where a window lives. |
| Joey Scarr, Andy Cockburn and Carl Gutwin, "Supporting and Exploiting Spatial Memory in User Interfaces", *Foundations and Trends in HCI* 6 ([link](https://doi.org/10.1561/1100000046)) | 2013 | The research case for stable positions: people find items faster where the layout does not move. The same proposal. |
| Max Wertheimer, "Untersuchungen zur Lehre von der Gestalt II", *Psychologische Forschung* 4 ([link](https://en.wikipedia.org/wiki/Principles_of_grouping)) | 1923 | Things near each other are seen as one group. Proposal 1, option C: the windows of one app share a row. |

## Refused

- Tiers, trials and a paid unlock. Every feature is MIT-licensed and in the one file.
- Telemetry. A Spoon has no channel for it, and the record's adoption proxy is stars and the
  official Spoons registry.
- A separate app or menu-bar utility. It runs inside the Hammerspoon the user already has.

## Signature moves

| Move | What the user sees | From | Metric | Status |
|---|---|---|---|---|
| Everything in the box | All features free, one `init.lua`, MIT (README "Why GridSwitcher", 8785432) | the open-source Spoons tradition | stars, registry acceptance | live, pending review |
| A window keeps its place | See proposal 1 | Cicero; Scarr, Cockburn and Gutwin | none | proposed |

### Proposal 1: A window keeps its place

The grid lists windows front to back (`hs.window.orderedWindows()`), so Cmd+Tab once picks the
previous window. Every switch reorders the grid.

- **Option A:** no signature move. GridSwitcher stays a utility with the position "free, in the
  box", and this file records that. Cost: none.
- **Option B:** an option `obj.order = 'stable'`: a window keeps the cell it first got until it
  closes; new windows take the next free cell; the highlight still starts on the previous
  window. Default stays front to back. Cost: about 30 lines in `init.lua` and a hand check in
  P1's journey.
- **Option C:** an option `obj.order = 'byApp'`: the windows of one app share a row, apps in
  the order they were last used; the highlight still starts on the previous window. Cost: about
  20 lines in `init.lua`. It helps P1, who thinks in windows of apps, and leaves P4's stepping as it is.
- **Recommendation:** A while it is parked. B is the move to pick if Pavol reopens it: a hand can
  learn where a window lives without looking, and the default order stays for everyone else.

Considered and dropped, one line each:

- Fewer cells, only the last nine windows (Hick, 1952): the reason to use the grid is the
  window he means, which may be the tenth.
- Typed search: AltTab Pro sells it (README, "Why GridSwitcher"); a copy of it would not be his.
- Book-face titles: the panel sits on macOS chrome, and the system font is the convention there.
- Hiding chat windows during focus hours: the switcher would decide what the user may reach.

## Visual signature

None chosen. The switcher is a dark rounded panel (`bgColor` 0.08 grey at 96 %), a blue
highlight (`hiliteColor`), rounded cells, 12.5 pt titles in white; all are settings at the top of
`init.lua`. The look has not been reviewed against `taste.md`.

## Founder lens

Constitution articles that bind it: VI, VIII.

- VI: It reaches Hammerspoon users once `docs.json` is generated and the Spoons registry PR is
  opened; that step waited on Pavol from June and was closed as an ask on 25 Oct.
- VIII: "MIT-licensed, forever" in the README is a promise; the licence file keeps it.

## Decision log

| Date | Options shown | Pavol chose | Note |
|---|---|---|---|
| 2026-06-26 | soft-launch gate | Advance; position as the free alternative now that AltTab is freemium; publish to the Spoons registry | product record |
| 2026-10-25 | soft-launch gate | Kill to maintain (not in the registry, 0 stars) | product record |
| 2026-12-08 | the drafted file | "founder cases and signatures look ok"; refine through divergence, taste, precedents and the constitution, then merge | Proposal 1 stays proposed; option C and the dropped list added in that pass |
| open | proposal 1 | not yet reviewed | this draft |
