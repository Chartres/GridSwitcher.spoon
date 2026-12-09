-- Runs without Hammerspoon: `lua test/place_test.lua` (CI: lua5.4). Checks GridSwitcher._place,
-- the cell assignment behind the keepCells setting.
local place = dofile('init.lua')._place

local function eq(got, want, what)
  local g, w = {}, {}
  for i = 1, #got do g[i] = tostring(got[i]) end
  for i = 1, #want do w[i] = tostring(want[i]) end
  assert(table.concat(g, ',') == table.concat(w, ','), what .. ': got {' .. table.concat(g, ',') .. '}')
end

-- first open: cells follow front-to-back order
local s = place({}, {'a', 'b', 'c'})
eq(s, {'a', 'b', 'c'}, 'first open')

-- switching reorders the front-to-back list, the cells stay
s = place(s, {'c', 'a', 'b'})
eq(s, {'a', 'b', 'c'}, 'switch keeps cells')

-- a closed window leaves its cell free
s = place(s, {'c', 'a'})
eq(s, {'a', false, 'c'}, 'close frees the cell')

-- a new window takes the first free cell
s = place(s, {'d', 'c', 'a'})
eq(s, {'a', 'd', 'c'}, 'new window fills the gap')

-- with no gap, new windows go at the end, in front-to-back order
s = place(s, {'f', 'e', 'a', 'd', 'c'})
eq(s, {'a', 'd', 'c', 'f', 'e'}, 'new windows append')

-- free cells at the end are dropped
s = place(s, {'a', 'd', 'c'})
eq(s, {'a', 'd', 'c'}, 'trailing gaps trimmed')

print('place_test: ok')
