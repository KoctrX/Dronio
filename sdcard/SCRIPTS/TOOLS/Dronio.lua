-- TNS|Dronio|TNE
-- Menus and settings. Rules: DRONIO/game.lua, drawing: DRONIO/draw.lua, levels: DRONIO/level1-1.lua
-- and so on, the scene of GUIDE: DRONIO/guide.lua, victory screens: DRONIO/win.lua, color screens: DRONIO/color.lua
local DIR = "/SCRIPTS/DRONIO/"
local CONFIG, RECORDS = DIR .. "config.txt", DIR .. "records.txt"
local TOP = 5 -- records kept
local DEADZONE = 60 -- of 1024
local LEVELS = { "1-1", "1-2", "1-3", "1-4" }

local function load(name, ...) return assert(loadScript(DIR .. name))(...) end

local onPicture = LCD_W > 212 and load("color.lua") -- goes first: it replaces lcd
local MID = (LCD_W - 128) // 2 -- the menus are made for 128 px, wider screens have them in the middle
local Game = load("game.lua")
local Draw = load("draw.lua", Game)
local chars = load("sprites.lua")

local config = { morph = "sa", fire = "sh", debug = false }
local screen, row, sel = nil, 1, 1
local g, last, lastMorph
local guide, steps -- the machine that plays itself: in GUIDE and behind the menu
local input = {}
local tapX, tapY -- where the finger has just touched the screen, nil = nowhere
local at, first = 1, 1 -- the level now, the level NEW GAME starts with (DEBUG only)
-- win = the victory screen, passed = what goes on into the next level, since = when this screen was opened
local win, results, passed, since
local whole, place -- whole = this game began at 1-1, place = of the last game in the records

-- getValue() answers 0 for a switch that does not exist, getFieldInfo() answers nil
local function exists(name) return getFieldInfo(name) ~= nil end

local MOVE = exists("ail") and "ail" or "ste" -- radios for cars have a wheel

-- the switches are not the same on every radio: SA or the first one turns, SH or the last one before it fires
local function defaultSwitches()
  for i = 0, 7 do
    local up, down = "s" .. string.char(97 + i), "s" .. string.char(104 - i)
    if not exists(config.morph) and exists(up) then config.morph = up end
    if not exists(config.fire) and exists(down) then config.fire = down end
  end
end

local function loadConfig()
  local f = io.open(CONFIG, "r")
  if not f then return end
  local morph, fire, debug = string.match(io.read(f, 32) or "", "^(s%a) (s%a) (%d)")
  io.close(f)
  -- a file from another radio may name switches that this one does not have
  if morph and morph ~= fire and exists(morph) and exists(fire) then
    config.morph, config.fire, config.debug = morph, fire, debug == "1"
  end
end

local function saveConfig()
  local f = io.open(CONFIG, "w")
  if not f then return end
  io.write(f, config.morph .. " " .. config.fire .. " " .. (config.debug and "1" or "0"))
  io.close(f)
end

-- the fastest times through the whole world: { tenths of a second, score, number of the character }
local function loadRecords()
  local list, f = {}, io.open(RECORDS, "r")
  if not f then return list end
  local text = io.read(f, 200) or ""
  io.close(f)
  for t, score, c in string.gmatch(text, "(%d+) (%d+) (%d+)\n") do
    c = tonumber(c)
    if chars[c] and #list < TOP then list[#list + 1] = { tonumber(t), tonumber(score), c } end
  end
  return list
end

-- puts the game into the records; returns its place, nil = not among the best
local function addRecord(t, score, c)
  local list, n = loadRecords(), 1
  while list[n] and (list[n][1] < t or list[n][1] == t and list[n][2] >= score) do n = n + 1 end
  if n > TOP then return end
  for i = math.min(#list, TOP - 1), n, -1 do list[i + 1] = list[i] end
  list[n] = { t, score, c }
  local f = io.open(RECORDS, "w")
  if not f then return end
  for _, r in ipairs(list) do io.write(f, r[1] .. " " .. r[2] .. " " .. r[3] .. "\n") end
  io.close(f)
  return n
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

local function stick(name)
  local v = getValue(name)
  if math.abs(v) < DEADZONE then return 0 end
  return v / 1024
end

-- carry = what the level before leaves, nil = a new game
local function start(level, carry)
  at, g, win, results = level, nil, nil, nil
  if not carry then whole = level == 1 end
  collectgarbage() -- the old level must be gone before the new one is loaded
  g = Game.new(chars[sel], load("level" .. LEVELS[at] .. ".lua"), carry)
  since = getTime()
  screen = "intro"
end

local function startWin()
  local all = Game.carry(g)
  passed = all
  if at == #LEVELS then
    results = { time = all.allTime, coins = all.allCoins, total = all.allTotal, lost = all.allLost, score = g.score }
    place = whole and addRecord(math.floor(all.allTime * 10), g.score, sel) or nil
    results.place = place
  else
    results = { time = g.t, coins = g.coins, total = #g.coinx, lost = g.lost, score = g.score }
  end
  g = nil
  collectgarbage()
  win = load("win.lua", Draw)
  since = getTime()
  screen = "win"
end

local function startGuide()
  guide = load("guide.lua")
  steps = guide.steps(string.upper(config.morph), string.upper(config.fire), MOVE == "ail" and "RIGHT STICK" or "WHEEL")
  g = Game.new(chars[1], guide.level)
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

-- draws the rows, moves the cursor, returns true when ENTER is pressed or a row is touched
local function list(event, rows, x, y)
  if event == EVT_VIRTUAL_NEXT then row = row % #rows + 1 end
  if event == EVT_VIRTUAL_PREV then row = (row - 2) % #rows + 1 end
  local touched = tapY and rows[(tapY - y) // 10] and (tapY - y) // 10
  row = touched or row
  for i, s in ipairs(rows) do
    if i == row then lcd.drawText(x, y + i * 10, ">") end
    lcd.drawText(x + 9, y + i * 10, s)
  end
  return touched or event == EVT_VIRTUAL_ENTER
end

local function open(name)
  screen, row, guide, steps, win = name, 1, nil, nil, nil -- the rest of the memory is for the level
  if name == "records" then results = loadRecords() end
  if name == "menu" then
    guide = load("guide.lua")
    steps = guide.loopSteps
    g = Game.new(chars[sel], guide.loopLevel)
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
  Draw.background(g)
  lcd.drawFilledRectangle(0, 0, 61, Game.GROUND, ERASE) -- the scene goes behind the menu
  lcd.drawText(11, 1, "DRONIO")
  local enter = list(event, { "NEW GAME", "GUIDE", "RECORDS", "SETTINGS", "EXIT" }, 2, 1)
  if event == EVT_VIRTUAL_EXIT or enter and row == 5 then return 1 end
  if enter and row == 2 then startGuide()
  elseif enter then
    place = nil
    open(row == 1 and "select" or row == 3 and "records" or "settings")
  end
end

function screens.records(event)
  text(43, 0, "RECORDS")
  for i = 1, TOP do
    local r, y = results[i], 2 + i * 10
    text(2, y, i .. ".")
    if not r then text(16, y, "---")
    elseif i ~= place or getTime() // 30 % 2 == 0 then -- the last game blinks
      text(16, y, string.format("%d:%02d.%d", r[1] // 600, r[1] // 10 % 60, r[1] % 10))
      text(60, y, tostring(r[2]))
      text(95, y, chars[r[3]].name)
    end
  end
  if event == EVT_VIRTUAL_EXIT or event == EVT_VIRTUAL_ENTER then open("menu") end
end

function screens.guide(event)
  if event == EVT_VIRTUAL_EXIT or event == EVT_VIRTUAL_ENTER then return open("menu") end
  if g.state ~= "play" then
    text(36, 16, "YOUR TURN!")
    text(30, 40, "ENTER = MENU")
    return
  end
  local dt = frameTime()
  guide.pilot(g, input, steps, dt)
  Game.update(g, input, dt)
  Draw.play(g, dt, config.debug)
  Draw.sticks(input.thr, input.ail)
end

function screens.settings(event)
  text(42, 0, "SETTINGS")
  local rows = { "TURN: " .. string.upper(config.morph), "FIRE: " .. string.upper(config.fire), "DEBUG: " .. (config.debug and "ON" or "OFF") }
  if config.debug then rows[4] = "START: " .. LEVELS[first] end
  rows[#rows + 1] = "BACK"
  local enter = list(event, rows, MID + 20, 1)
  if enter and row == 1 then config.morph = nextSwitch(config.morph, config.fire) end
  if enter and row == 2 then config.fire = nextSwitch(config.fire, config.morph) end
  if enter and row == 3 then config.debug, first = not config.debug, 1 end
  if enter and row == 4 and config.debug then first = first % #LEVELS + 1 end
  if event == EVT_VIRTUAL_EXIT or enter and row == #rows then
    saveConfig()
    open("menu")
  end
end

function screens.select(event)
  if tapX then -- the sides change the character, the middle takes it
    event = tapX < LCD_W // 3 and EVT_VIRTUAL_PREV or tapX > LCD_W * 2 // 3 and EVT_VIRTUAL_NEXT or EVT_VIRTUAL_ENTER
  end
  if event == EVT_VIRTUAL_NEXT then sel = sel % #chars + 1 end
  if event == EVT_VIRTUAL_PREV then sel = (sel - 2) % #chars + 1 end
  local c = chars[sel]
  local s = Game.stats[c.name]
  text(0, 0, "SELECT: " .. c.name .. " " .. sel .. "/" .. #chars)
  Draw.character(c, getTime() / 100)
  text(0, 34, "SPEED " .. s.fx .. "  HP " .. s.hp)
  text(0, 44, string.upper(config.morph) .. " = TURN  " .. string.upper(config.fire) .. " = FIRE")
  -- the sticks still drive a real model while the game runs
  text(0, 55, "TURN RF OFF FIRST!")
  if event == EVT_VIRTUAL_ENTER then start(first) end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

function screens.intro(event)
  text(40, 16, "WORLD " .. LEVELS[at])
  Draw.thing("DRONES", MID + 46, 40)
  text(53, 34, "x" .. g.drone)
  Draw.thing("UGVS", MID + 74, 40)
  text(81, 34, "x" .. g.ugv)
  if getTime() - since > 150 then
    last, lastMorph = getTime(), getValue(config.morph)
    screen = "play"
  end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

function screens.win(event)
  local t = (getTime() - since) / 100
  win.draw(at, at == #LEVELS and "WORLD 1 CLEAR!" or LEVELS[at] .. " CLEAR!", chars[sel], t, results)
  if event == EVT_VIRTUAL_ENTER and t > 1 then
    if at < #LEVELS then start(at + 1, passed) else open("records") end
  end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

function screens.play(event)
  local dt, morph = frameTime(), getValue(config.morph)
  input.ail, input.thr = stick(MOVE), stick("thr")
  input.morph = morph ~= lastMorph or event == EVT_VIRTUAL_ENTER
  input.fire = getValue(config.fire) > 0
  lastMorph = morph
  Game.update(g, input, dt)
  Draw.play(g, dt, config.debug)
  if g.state == "win" then startWin() elseif g.state == "fail" then screen = "over" end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

function screens.over(event)
  text(28, 8, g.drone == 0 and "NO DRONES LEFT" or "NO UGVS LEFT")
  text(28, 24, "SCORE " .. g.score)
  text(28, 42, "ENTER = AGAIN")
  if event == EVT_VIRTUAL_ENTER then start(first) end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

defaultSwitches()
loadConfig()
open("menu")

local function run(event, touch)
  tapX, tapY = nil, nil
  if touch and event == EVT_TOUCH_TAP and onPicture then
    tapX, tapY = onPicture(touch.x, touch.y)
    event = (screen == "menu" or screen == "settings") and 0 or EVT_VIRTUAL_ENTER
  end
  lcd.clear()
  return screens[screen](event) or 0
end

return { run = run }
