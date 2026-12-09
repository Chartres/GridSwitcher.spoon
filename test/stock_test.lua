-- Runs without Hammerspoon: `lua test/stock_test.lua` (CI: lua5.4). Checks the pure parts that
-- make GridSwitcher behave like the stock macOS switcher: which keys it takes, which windowless
-- apps it lists, which display it opens on.
local gs = dofile('init.lua')

-- keys: Cmd+Tab and Cmd+` are taken, Option+Tab is left to the app
assert(gs._kind('tab', {cmd=true}) == 'cmd', 'Cmd+Tab opens all windows')
assert(gs._kind('tab', {cmd=true, shift=true}) == 'cmd', 'Cmd+Shift+Tab opens all windows')
assert(gs._kind('`', {cmd=true}) == 'app', 'Cmd+` opens the current app')
assert(gs._kind('tab', {alt=true}) == nil, 'Option+Tab passes through')
assert(gs._kind('tab', {alt=true, shift=true}) == nil, 'Option+Shift+Tab passes through')
assert(gs._kind('tab', {cmd=true, alt=true}) == nil, 'Cmd+Option+Tab passes through')
assert(gs._kind('`', {}) == nil, 'bare ` passes through')

-- windowless apps: those without a window cell, Finder first, then by name
local apps = {
  {name='Notes',  pid=3, bundleID='com.apple.Notes'},
  {name='Safari', pid=2, bundleID='com.apple.Safari'},
  {name='Finder', pid=1, bundleID='com.apple.finder'},
  {name='Mail',   pid=4, bundleID='com.apple.mail'},
}
local got = {}
for i, a in ipairs(gs._windowless(apps, {[2]=true})) do got[i] = a.name end
assert(table.concat(got, ',') == 'Finder,Mail,Notes', 'windowless: got ' .. table.concat(got, ','))
assert(#gs._windowless(apps, {[1]=true, [2]=true, [3]=true, [4]=true}) == 0, 'all shown: none added')

-- display: the one with the Dock (frame cut at bottom/left/right), else the primary
local function scr(x, y, w, h, cut)
  local full = {x=x, y=y, w=w, h=h}
  local f = {x=x, y=y+25, w=w, h=h-25}  -- menu bar
  if cut == 'bottom' then f.h = f.h - 70 elseif cut == 'left' then f.x = f.x + 70; f.w = f.w - 70
  elseif cut == 'right' then f.w = f.w - 70 end
  return {frame=f, full=full}
end
assert(gs._dockScreen({scr(0,0,1440,900), scr(1440,0,2560,1440,'bottom')}) == 2, 'Dock at bottom of display 2')
assert(gs._dockScreen({scr(0,0,1440,900), scr(-1920,0,1920,1080,'left')}) == 2, 'Dock on the left of display 2')
assert(gs._dockScreen({scr(0,0,1440,900,'right'), scr(1440,0,1920,1080)}) == 1, 'Dock on the right of display 1')
assert(gs._dockScreen({scr(0,0,1440,900), scr(1440,0,1920,1080)}) == 1, 'hidden Dock: primary display')

print('stock_test: ok')
