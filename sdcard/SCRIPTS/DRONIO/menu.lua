-- The menus: CONTINUE, NEW GAME, GUIDE, RECORDS, SETTINGS, the choice of a character. TOOLS/Dronio.lua loads this file
-- when a menu is opened and forgets it when a level starts. S = what both of them know.
local S = ...
local Game, Draw = S.Game, S.Draw
local CONFIG = "/SCRIPTS/DRONIO/config.txt"
local MID = (LCD_W - 128) // 2 -- the menus are made for 128 px, wider screens have them in the middle
local LOGO = S.load("logo.lua").LOGO
local config = S.config
local screen, row, top = nil, 1, 1 -- row = where the cursor is, top = the first one that is seen
local g, last, results, saved -- saved = where the last game stopped
local guide, steps -- the machine that plays itself: in GUIDE and behind the menu
local input = {}
local STEP = 10 -- px from row to row, the same in all lists
local tapX, tapY -- where the finger has just touched the screen, nil = nowhere

-- getValue() answers 0 for a switch that does not exist, getFieldInfo() answers nil
local function exists(name) return getFieldInfo(name) ~= nil end

-- the switches are not the same on every radio: SA or the first one turns, SH or the last one before it fires
local function defaultSwitches()
  for i = 0, 7 do
    local up, down = "s" .. string.char(97 + i), "s" .. string.char(104 - i)
    if not exists(config.morph) and exists(up) then config.morph = up end
    if not exists(config.fire) and exists(down) then config.fire = down end
  end
end

local function loadConfig()
  config = { morph = "sa", fire = "sh", debug = false, left = false, sound = true } -- left = the left stick flies
  S.config = config
  defaultSwitches()
  local f = io.open(CONFIG, "r")
  if not f then return end
  local morph, fire, debug, left, sound = string.match(io.read(f, 32) or "", "^(s%a) (s%a) (%d) ?(%d?) ?(%d?)")
  io.close(f)
  config.left = left == "1" and S.LEFT
  config.sound = sound ~= "0" -- a file from before the sounds has nothing here
  -- a file from another radio may name switches that this one does not have
  if morph and morph ~= fire and exists(morph) and exists(fire) then
    config.morph, config.fire, config.debug = morph, fire, debug == "1"
  end
end

local function saveConfig()
  local f = io.open(CONFIG, "w")
  if not f then return end
  io.write(f, config.morph .. " " .. config.fire .. " " .. (config.debug and "1" or "0") .. (config.left and " 1" or " 0") .. (config.sound and " 1" or " 0"))
  io.close(f)
end

-- the next switch this radio has, except the one that is already taken
local function nextSwitch(now, taken)
  local n = string.byte(now, 2) - 97
  for i = 1, 26 do
    local name = "s" .. string.char(97 + (n + i) % 26)
    if name ~= taken and exists(name) then return name end
  end
  return now
end

local function startGuide()
  guide = S.load("guide.lua")
  steps = guide.steps(string.upper(config.morph), string.upper(config.fire), S.MOVE == "ail" and "RIGHT STICK" or "WHEEL", config.left)
  g = Game.new(S.chars[1], guide.level)
  last = getTime()
  screen = "guide"
end

-- seconds since the last frame
local function frameTime()
  local now = getTime()
  local dt = math.min(now - last, 10) / 100
  last = now
  return dt
end

-- for the screens that do not fill a wide display
local function text(x, y, s) lcd.drawText(MID + x, y, s) end

-- behind the menu: the machine is more to the right, the menu is on the left
local function background(g) Draw.scene(g, math.floor(g.x) - 70) end

-- where the sticks are, left and right, in the corner of the HUD; alone = the left one does everything
local function sticks(thr, ail, alone)
  local x = LCD_W - 22
  Draw.up(Draw.UP)
  lcd.drawFilledRectangle(x, 0, 22, 9, ERASE)
  lcd.drawRectangle(x + 1, 0, 9, 9, FORCE)
  lcd.drawRectangle(x + 12, 0, 9, 9, FORCE)
  local side = math.floor(ail * 2 + 0.5)
  Draw.box(x + 4 + (alone and side or 0), 3 - math.floor(thr * 2 + 0.5), 3, 3)
  Draw.box(x + 15 + (alone and 0 or side), 3, 3, 3)
  Draw.up(0)
end

-- the title: right of the menu, above the drone, in the middle of the sky that is there
local function title()
  Draw.up(Draw.UP // 2)
  lcd.drawFilledRectangle(61, 0, LCD_W - 61, 13, ERASE)
  Draw.ink(S.chars[S.sel].name)
  Draw.sprite(LOGO, 61 + (LCD_W - 61 - LOGO.w) // 2, 1)
  Draw.ink()
  Draw.up(0)
end

-- both forms of a character, for the screen where one is chosen
local function character(c, t)
  local x = MID
  Draw.ink(c.name)
  Draw.sprite(c.drone, x + 20, 28 - c.drone.h + math.floor(math.sin(t * 5) + 0.5), t * 14, t)
  Draw.sprite(c.ugv, x + 80, 30 - c.ugv.h, t * 10, t)
  Draw.ink()
end

-- draws the rows, moves the cursor, returns true when ENTER is pressed or a row is touched
-- y = of the first row, shown = how many have place, the others come when the cursor gets to them; bar = x of the scroll bar
local function list(event, rows, x, y, shown, bar)
  if event == EVT_VIRTUAL_NEXT then row = row % #rows + 1 end
  if event == EVT_VIRTUAL_PREV then row = (row - 2) % #rows + 1 end
  local touched = tapY and tapY >= y and (tapY - y) // STEP + top
  if touched and rows[touched] and touched < top + shown then row = touched else touched = nil end
  top = math.max(row - shown + 2, math.min(top, row - 1)) -- the next row is seen too
  top = math.max(1, math.min(top, #rows - shown + 1))
  for i = top, math.min(#rows, top + shown - 1) do
    local at = y + (i - top) * STEP
    if i == row then lcd.drawText(x, at, ">") end
    lcd.drawText(x + 9, at, rows[i])
  end
  if #rows > shown then -- where we are in the list
    local all = shown * STEP - 3
    Draw.box(bar + 1, y, 1, all)
    Draw.box(bar, y + all * (top - 1) // #rows, 3, all * shown // #rows)
  end
  return touched or event == EVT_VIRTUAL_ENTER
end

local function open(name)
  screen, row, top, guide, steps, results = name, 1, 1, nil, nil, nil
  if name == "records" then results = S.load("records.lua", #S.chars).load() end
  if name == "menu" then
    saved = S.load("save.lua").load(S.LAST, #S.chars)
    guide = S.load("guide.lua")
    steps = guide.loopSteps
    g = Game.new(S.chars[S.sel], guide.loopLevel)
    guide.loopStart(g)
    last = getTime()
  end
end

local screens = {}

function screens.menu(event)
  local dt = frameTime()
  guide.pilot(g, input, steps, dt)
  Game.update(g, input, dt)
  guide.loopBack(g)
  background(g)
  lcd.drawFilledRectangle(0, 0, 62, Game.GROUND, ERASE) -- the scene goes behind the menu
  local rows = { "NEW GAME", "GUIDE", "RECORDS", "SETTINGS", "EXIT" }
  if saved then rows = { "CONTINUE", "NEW GAME", "GUIDE", "RECORDS", "SETTINGS", "EXIT" } end
  title()
  local what = list(event, rows, 1, INK and saved and -5 or 5, INK and 6 or 5, 59) and rows[row]
  if event == EVT_VIRTUAL_EXIT or what == "EXIT" then return 1 end
  if what == "CONTINUE" then
    S.sel = saved.sel
    return S.start(saved.level, saved.carry, saved.whole)
  end
  if what == "GUIDE" then startGuide()
  elseif what then
    S.place = nil
    open(what == "NEW GAME" and "select" or what == "RECORDS" and "records" or "settings")
  end
end

function screens.records(event)
  text(43, 0, "RECORDS")
  for i = 1, 5 do
    local r, y = results[i], 1 + i * STEP
    text(2, y, i .. ".")
    if not r then text(16, y, "---")
    elseif i ~= S.place or getTime() // 30 % 2 == 0 then -- the last game blinks
      text(16, y, string.format("%d:%02d.%d", r[1] // 600, r[1] // 10 % 60, r[1] % 10))
      text(60, y, tostring(r[2]))
      text(95, y, S.chars[r[3]].name)
    end
  end
  if event == EVT_VIRTUAL_EXIT or event == EVT_VIRTUAL_ENTER then open("menu") end
end

function screens.guide(event)
  if event == EVT_VIRTUAL_EXIT or event == EVT_VIRTUAL_ENTER then return open("menu") end
  if g.state ~= "play" then
    text(34, 16, "YOUR TURN!")
    text(28, 40, "ENTER = MENU")
    return
  end
  local dt = frameTime()
  guide.pilot(g, input, steps, dt)
  Game.update(g, input, dt)
  Draw.play(g, dt, config.debug)
  sticks(input.thr, input.ail, config.left and g.form == "drone")
end

function screens.settings(event)
  local up = INK and 7 or 0 -- color screens have place for all rows, and some of them no wheel to scroll with
  Draw.up(up)
  text(40, 0, "SETTINGS")
  local rows, act = {}, {}
  local function add(s, f) rows[#rows + 1], act[#act + 1] = s, f end
  add("TURN: " .. string.upper(config.morph), function() config.morph = nextSwitch(config.morph, config.fire) end)
  add("FIRE: " .. string.upper(config.fire), function() config.fire = nextSwitch(config.fire, config.morph) end)
  if S.LEFT then add("DRONE: " .. (config.left and "LEFT STICK" or "2 STICKS"), function() config.left = not config.left end) end
  add("SOUND: " .. (config.sound and "ON" or "OFF"), function()
    config.sound = not config.sound
    if config.sound then playTone(1800, 60, 0, PLAY_NOW, 10) end
  end)
  add("DEBUG: " .. (config.debug and "ON" or "OFF"), function() config.debug, S.first = not config.debug, 1 end)
  if config.debug then add("START: " .. S.name(S.first), function() S.first = S.first % S.LAST + 1 end) end
  add("BACK")
  tapY = tapY and tapY + up
  local enter = list(event, rows, MID + 8, 11, INK and 7 or 5, MID + 125)
  Draw.up(0)
  if enter and act[row] then act[row]() end
  if event == EVT_VIRTUAL_EXIT or enter and row == #rows then
    saveConfig()
    open("menu")
  end
end

function screens.select(event)
  if tapX then -- the sides change the character, the middle takes it
    event = tapX < LCD_W // 3 and EVT_VIRTUAL_PREV or tapX > LCD_W * 2 // 3 and EVT_VIRTUAL_NEXT or EVT_VIRTUAL_ENTER
  end
  if event == EVT_VIRTUAL_NEXT then S.sel = S.sel % #S.chars + 1 end
  if event == EVT_VIRTUAL_PREV then S.sel = (S.sel - 2) % #S.chars + 1 end
  local c = S.chars[S.sel]
  local s = Game.stats[c.name]
  text(0, 0, "SELECT: " .. c.name .. " " .. S.sel .. "/" .. #S.chars)
  character(c, getTime() / 100)
  text(0, 34, "SPEED " .. s.fx .. "  HP " .. s.hp)
  text(0, 44, string.upper(config.morph) .. " = TURN  " .. string.upper(config.fire) .. " = FIRE")
  -- the sticks still drive a real model while the game runs
  text(0, 54, "TURN RF OFF FIRST!")
  if event == EVT_VIRTUAL_ENTER then return S.start(S.first) end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

if not config then loadConfig() end

local M = { open = open }

function M.run(event, x, y)
  tapX, tapY = x, y
  if x then event = (screen == "menu" or screen == "settings") and 0 or EVT_VIRTUAL_ENTER end
  return screens[screen](event)
end

return M
