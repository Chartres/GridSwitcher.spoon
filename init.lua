--- === GridSwitcher ===
---
--- AltTab-style window switcher with a grid of live window previews.
---
--- * Cmd+Tab — switch between all windows, plus running apps with no window (Finder)
--- * Cmd+` — switch between windows of the current app (the stock macOS key for it)
--- * Shift+Tab / tap Shift — step backwards; hold Shift to keep stepping
--- * Click or hover+release to pick with the mouse; Esc cancels
---
--- Download: https://github.com/letokruh/GridSwitcher.spoon

local obj = {}
obj.__index = obj

obj.name     = 'GridSwitcher'
obj.version  = '1.0'
obj.author   = 'Pavol Dravecky'
obj.license  = 'MIT - https://opensource.org/licenses/MIT'
obj.homepage = 'https://github.com/letokruh/GridSwitcher.spoon'

-- appearance / behaviour (override before :start())
obj.thumbW       = 320
obj.thumbH      = 200
obj.cellPad      = 10
obj.titleH       = 30
obj.iconSize     = 40
obj.margin       = 28
obj.maxWFrac     = 0.92
obj.corner       = 16
obj.bgColor      = {red=0.08, green=0.08, blue=0.09, alpha=0.96}
obj.hiliteColor  = {red=0.25, green=0.50, blue=1.00, alpha=0.92}
obj.cellColor    = {red=1, green=1, blue=1, alpha=0.06}
obj.shiftRepeat  = 0.28
obj.shiftDelay   = 0.35
obj.snapTTL      = 8       -- seconds a cached snapshot stays fresh
obj.keepCells    = false   -- Cmd+Tab grid: a window keeps its cell until it closes (default: front to back)
obj.noticeH      = 40      -- height of the "previews need Screen Recording" line

-- internal state
local canvas, wins, sel, session = nil, {}, 1, nil
local gridCols   = 1
local shiftTimer = nil
local snapCache  = {}      -- [win id] = {img=hs.image, t=timestamp}
local imgElem    = {}      -- [win index] = canvas element index of its image
local refreshTmr = nil
local cellSlots  = {}      -- keepCells: [cell] = window id, or false for a free cell

-- Pure: given the previous cells and the window ids front to back, return the new cells.
-- A live window keeps its cell, a closed one frees it, a new one takes the first free cell.
-- Free cells are not drawn: later windows move up until a new window fills the gap.
function obj._place(slots, ids)
  local live, placed, out = {}, {}, {}
  for _, id in ipairs(ids) do live[id] = true end
  for i, id in ipairs(slots) do
    if id and live[id] then out[i] = id; placed[id] = true else out[i] = false end
  end
  local free = 1
  for _, id in ipairs(ids) do
    if not placed[id] then
      while out[free] do free = free + 1 end
      out[free] = id
    end
  end
  while #out > 0 and not out[#out] do out[#out] = nil end
  return out
end

-- Pure: which grid a key opens, or nil to let the key through. Like stock macOS: Cmd+Tab for
-- all windows, Cmd+` for the current app. Option+Tab stays with the app that has focus.
function obj._kind(key, f)
  if not f.cmd or f.alt or f.ctrl then return nil end
  if key == 'tab' then return 'cmd' end
  if key == '`' then return 'app' end
  return nil
end

-- Pure: apps = {{name=, pid=, bundleID=}}, shown = set of pids that already have a window cell.
-- Returns the apps still missing a cell, Finder first, then by name (stock Cmd+Tab lists every
-- running app; we have no recency for windowless apps).
function obj._windowless(apps, shown)
  local out = {}
  for _, a in ipairs(apps) do if not shown[a.pid] then out[#out+1] = a end end
  table.sort(out, function(x, y)
    local fx, fy = x.bundleID == 'com.apple.finder', y.bundleID == 'com.apple.finder'
    if fx ~= fy then return fx end
    return (x.name or '') < (y.name or '')
  end)
  return out
end

-- Pure: screens = {{frame=, full=}} in hs.screen.allScreens() order (primary first). Stock
-- Cmd+Tab opens on the display that holds the Dock: the one whose usable frame is cut at the
-- bottom, left or right. No such display (Dock hidden) → the primary display.
-- ponytail: an auto-hidden Dock is invisible to frame(); read the Dock's AX frame if that matters.
function obj._dockScreen(screens)
  for i, s in ipairs(screens) do
    local f, F = s.frame, s.full
    if f.x > F.x + 1 or f.x + f.w < F.x + F.w - 1 or f.y + f.h < F.y + F.h - 1 then return i end
  end
  return 1
end

local function keepCells(ws)
  local ids, byId, out = {}, {}, {}
  for i, w in ipairs(ws) do ids[i] = w:id(); byId[ids[i]] = w end
  cellSlots = obj._place(cellSlots, ids)
  for _, id in ipairs(cellSlots) do if id then out[#out+1] = byId[id] end end
  return out
end

local function cellW(self) return self.thumbW + self.cellPad*2 end
local function cellH(self) return self.thumbH + self.titleH + self.cellPad*2 end

local function cellFrame(self, i)
  local r, c = math.floor((i-1)/gridCols), (i-1) % gridCols
  return {
    x = self.margin + c*cellW(self),
    y = self.margin + r*cellH(self),
    w = cellW(self), h = cellH(self),
  }
end

local function drawHighlight(self)
  if not canvas then return end
  local f = cellFrame(self, sel)
  canvas[2].frame = {x=f.x+3, y=f.y+3, w=f.w-6, h=f.h-6}
end

local function cachedSnap(w)
  local e = snapCache[w:id()]
  if e and (hs.timer.secondsSinceEpoch() - e.t) < obj.snapTTL then return e.img end
  return nil
end

-- refresh snapshots one per tick so the UI never blocks
local function asyncRefresh(self)
  local i = 0
  refreshTmr = hs.timer.doEvery(0.04, function()
    i = i + 1
    if not canvas or i > #wins then
      if refreshTmr then refreshTmr:stop(); refreshTmr = nil end
      return
    end
    local w = wins[i]
    local snap = w:snapshot(true)  -- keepTransparency: don't fill rounded-corner gaps white ("ears")
    if snap then
      snapCache[w:id()] = {img=snap, t=hs.timer.secondsSinceEpoch()}
      local ei = imgElem[i]
      if ei and canvas then canvas[ei].image = snap end
    end
  end)
end

local function closeSwitcher(focusSelected)
  if shiftTimer  then shiftTimer:stop();  shiftTimer  = nil end
  if refreshTmr  then refreshTmr:stop();  refreshTmr  = nil end
  if canvas then canvas:delete(); canvas = nil end
  if focusSelected and wins[sel] then
    local w = wins[sel]
    if w:isMinimized() then w:unminimize() end
    w:focus()
  end
  wins, sel, session, imgElem = {}, 1, nil, {}
end

local function step(self, dir)
  if not canvas then return end
  sel = ((sel - 1 + dir) % #wins) + 1
  drawHighlight(self)
end

local function showSwitcher(self, windows, prev)
  wins = windows
  sel  = 1
  for i, w in ipairs(wins) do if w == prev then sel = i end end  -- start on the previous window

  local all, recs = hs.screen.allScreens(), {}
  for i, s in ipairs(all) do recs[i] = {frame=s:frame(), full=s:fullFrame()} end
  local screen = all[obj._dockScreen(recs)]:frame()
  -- without Screen Recording, snapshots come back empty: say why under the grid
  local notice = hs.screenRecordingState and not hs.screenRecordingState(false)
  local maxCols = math.max(1, math.floor((screen.w * self.maxWFrac - self.margin*2) / cellW(self)))
  local cols = math.min(#wins, maxCols)
  if #wins > cols then
    cols = math.min(cols, math.max(2, math.ceil(math.sqrt(#wins * 1.6))))
  end
  gridCols = cols
  local rows = math.ceil(#wins / cols)

  local W = self.margin*2 + cols*cellW(self)
  local H = self.margin*2 + rows*cellH(self) + (notice and self.noticeH or 0)

  canvas = hs.canvas.new{
    x = screen.x + (screen.w - W)/2,
    y = screen.y + (screen.h - H)/2,
    w = W, h = H,
  }

  canvas[1] = {
    type = 'rectangle', fillColor = self.bgColor,
    roundedRectRadii = {xRadius=self.corner, yRadius=self.corner},
  }
  canvas[2] = {
    type = 'rectangle', fillColor = self.hiliteColor,
    roundedRectRadii = {xRadius=12, yRadius=12},
    frame = {x=0, y=0, w=0, h=0},
  }

  local n = 2
  for i, w in ipairs(wins) do
    local f = cellFrame(self, i)
    local thumbFrame = {x=f.x+self.cellPad, y=f.y+self.titleH+self.cellPad, w=self.thumbW, h=self.thumbH}
    local app  = w:application()
    local icon = app and hs.image.imageFromAppBundle(app:bundleID() or '')

    -- cell background; tracks mouse for hover + click
    n = n + 1
    canvas[n] = {
      type = 'rectangle', fillColor = self.cellColor,
      roundedRectRadii = {xRadius=10, yRadius=10},
      frame = {x=f.x+6, y=f.y+6, w=f.w-12, h=f.h-12},
      trackMouseDown = true, trackMouseEnterExit = true,
      id = 'cell:' .. i,
    }
    -- rounded clip for the thumbnail
    n = n + 1
    canvas[n] = {
      type = 'rectangle', action = 'clip',
      roundedRectRadii = {xRadius=8, yRadius=8},
      frame = thumbFrame,
    }
    -- thumbnail: cached snapshot if fresh, else app icon placeholder
    n = n + 1
    canvas[n] = {
      type = 'image',
      image = cachedSnap(w) or icon or hs.image.imageFromName('NSApplicationIcon'),
      imageScaling = 'scaleProportionally',
      frame = thumbFrame,
    }
    imgElem[i] = n
    n = n + 1
    canvas[n] = { type = 'resetClip' }
    -- header: app icon + title above the thumbnail
    local iconS = self.titleH - 6
    if icon then
      n = n + 1
      canvas[n] = {
        type = 'image', image = icon,
        frame = {x = f.x + self.cellPad, y = f.y + 9, w = iconS, h = iconS},
      }
    end
    n = n + 1
    canvas[n] = {
      type = 'text', text = w:title() or '',
      textColor = {white=1, alpha=0.95}, textSize = 12.5,
      textAlignment = 'left', textLineBreak = 'truncateTail',
      frame = {x = f.x + self.cellPad + iconS + 6, y = f.y + 11,
               w = cellW(self) - self.cellPad*2 - iconS - 6, h = self.titleH - 6},
    }
  end

  if notice then
    n = n + 1
    canvas[n] = {
      type = 'text', textSize = 12, textColor = {white=1, alpha=0.7}, textAlignment = 'center',
      text = 'No previews: turn on Hammerspoon in System Settings › Privacy & Security › Screen Recording, then relaunch Hammerspoon.',
      frame = {x = self.margin, y = H - self.margin - self.noticeH + 6, w = W - self.margin*2, h = self.noticeH},
    }
  end

  canvas:mouseCallback(function(_, msg, id, _, _)
    local i = tonumber(tostring(id):match('^cell:(%d+)$'))
    if not i then return end
    if msg == 'mouseEnter' then
      sel = i; drawHighlight(self)
    elseif msg == 'mouseDown' then
      sel = i; closeSwitcher(true)
    end
  end)

  drawHighlight(self)
  canvas:level(hs.canvas.windowLevels.popUpMenu)
  canvas:show()
  asyncRefresh(self)
end

-- a running app with no window, dressed as a window for the grid; choosing it activates the app
local function appCell(app)
  local c = {}
  function c:id() return 'app:' .. app:pid() end
  function c:title() return app:name() end
  function c:application() return app end
  function c:snapshot() return nil end
  function c:isMinimized() return false end
  function c:focus() app:activate(true) end
  return c
end

local function allWindows()
  local out, shown, apps = {}, {}, {}
  for _, w in ipairs(hs.window.orderedWindows()) do
    if w:isStandard() then
      out[#out+1] = w
      local a = w:application()
      if a then shown[a:pid()] = true end
    end
  end
  for _, a in ipairs(hs.application.runningApplications()) do
    if a:kind() == 1 then apps[#apps+1] = {name=a:name(), pid=a:pid(), bundleID=a:bundleID(), app=a} end
  end
  for _, r in ipairs(obj._windowless(apps, shown)) do out[#out+1] = appCell(r.app) end
  return out
end

local function appWindows()
  local app = hs.application.frontmostApplication()
  local out = {}
  for _, w in ipairs(hs.window.orderedWindows()) do
    if w:isStandard() and w:application() == app then out[#out+1] = w end
  end
  for _, w in ipairs(app:allWindows()) do
    if w:isStandard() and w:isMinimized() then out[#out+1] = w end
  end
  return out
end

--- GridSwitcher:start()
--- Method
--- Starts the event taps that intercept Cmd+Tab and Cmd+`.
function obj:start()
  local KC_TAB, KC_ESC, KC_GRAVE = hs.keycodes.map['tab'], hs.keycodes.map['escape'], hs.keycodes.map['`']

  self._keyTap = hs.eventtap.new({hs.eventtap.event.types.keyDown}, function(ev)
    local kc = ev:getKeyCode()
    if kc == KC_ESC and session then closeSwitcher(false); return true end
    local f = ev:getFlags()
    local kind = obj._kind((kc == KC_TAB and 'tab') or (kc == KC_GRAVE and '`') or nil, f)
    if not kind then return false end

    if session ~= kind then
      closeSwitcher(false)
      local ws = (kind == 'cmd') and allWindows() or appWindows()
      if #ws == 0 then return true end
      local prev = ws[2]
      if kind == 'cmd' and self.keepCells then ws = keepCells(ws) end
      session = kind
      showSwitcher(self, ws, prev)
      if f.shift then sel = 1; step(self, -1) end
    else
      step(self, f.shift and -1 or 1)
    end
    return true
  end)
  self._keyTap:start()

  local prevShift = false
  self._flagsTap = hs.eventtap.new({hs.eventtap.event.types.flagsChanged}, function(ev)
    local f = ev:getFlags()
    if session and not f.cmd then
      closeSwitcher(true)
      prevShift = f.shift or false
      return false
    end
    if session then
      if f.shift and not prevShift then
        step(self, -1)
        shiftTimer = hs.timer.doAfter(self.shiftDelay, function()
          shiftTimer = hs.timer.doEvery(self.shiftRepeat, function() step(self, -1) end)
        end)
      elseif not f.shift and prevShift then
        if shiftTimer then shiftTimer:stop(); shiftTimer = nil end
      end
    end
    prevShift = f.shift or false
    return false
  end)
  self._flagsTap:start()
  return self
end

--- GridSwitcher:stop()
--- Method
--- Stops the event taps and closes any open switcher.
function obj:stop()
  closeSwitcher(false)
  if self._keyTap   then self._keyTap:stop();   self._keyTap   = nil end
  if self._flagsTap then self._flagsTap:stop(); self._flagsTap = nil end
  return self
end

return obj
