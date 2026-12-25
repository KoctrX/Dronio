-- TNS|Dronio|TNE
-- Goes from the menu to the levels and back. Menus: DRONIO/menu.lua, rules: DRONIO/game.lua, drawing: DRONIO/draw.lua,
-- levels: DRONIO/level1-1.lua and so on, victory screens: DRONIO/win.lua, color screens: DRONIO/color.lua
local DIR = "/SCRIPTS/DRONIO/"
local DEADZONE = 60 -- of 1024
local LEVELS = { "1-1", "1-2", "1-3", "1-4", "2-1", "2-2", "2-3", "2-4" }

if LCD_W <= 212 then
  -- The first loadScript() of a file keeps the names of all variables and the line numbers, and writes a .luac
  -- without them. The second one reads that .luac, which takes 30% less memory: these radios have little.
  local real = loadScript
  function loadScript(path)
    real(path)
    collectgarbage()
    return real(path)
  end
end

local function load(name, ...) return assert(loadScript(DIR .. name))(...) end

local onPicture = LCD_W > 212 and load("color.lua") -- goes first: it replaces lcd
local MID = (LCD_W - 128) // 2 -- the menus are made for 128 px, wider screens have them in the middle
local Game = load("game.lua")
local Draw = load("draw.lua", Game)
local chars = load("sprites.lua")

-- what the menus know too: sel = number of the character, first = the level NEW GAME starts with (DEBUG only),
-- place = of the last game in the records, config = settings, start = starts a level
local S = { Game = Game, Draw = Draw, chars = chars, LEVELS = LEVELS, load = load, sel = 1, first = 1 }
local menu -- nil while a level is on
local screen, g, last, lastMorph
local input = {}
local at = 1 -- the level now
-- win = the victory screen, passed = what goes on into the next level, since = when this screen was opened
local win, results, passed, since
local whole -- this game began at 1-1

local MOVE = getFieldInfo("ail") and "ail" or "ste" -- radios for cars have a wheel
S.MOVE = MOVE

local function stick(name)
  local v = getValue(name)
  if math.abs(v) < DEADZONE then return 0 end
  return v / 1024
end

-- carry = what the level before leaves, nil = a new game
local function start(level, carry)
  at, g, win, results, menu = level, nil, nil, nil, nil
  if not carry then whole = level == 1 end
  collectgarbage() -- the old level must be gone before the new one is loaded
  g = Game.new(chars[S.sel], load("level" .. LEVELS[at] .. ".lua"), carry)
  since = getTime()
  screen = "intro"
end
S.start = start

local function open(name)
  g, win, results = nil, nil, nil
  Game.forget()
  Draw.forget()
  collectgarbage()
  menu = load("menu.lua", S)
  menu.open(name)
end

local function startWin()
  local all = Game.carry(g)
  passed = all
  if at % 4 == 0 then -- the end of a world: all that was played so far
    results = { time = all.allTime, coins = all.allCoins, total = all.allTotal, lost = all.allLost, score = g.score }
    S.place = whole and at == #LEVELS and load("records.lua", chars).add(math.floor(all.allTime * 10), g.score, S.sel) or nil
    results.place = S.place
  else
    results = { time = g.t, coins = g.coins, total = #g.coinx, lost = g.lost, score = g.score }
  end
  g = nil
  Game.forget()
  Draw.forget()
  collectgarbage()
  win = load("win.lua", Draw, (at - 1) // 4 + 1, chars)
  since = getTime()
  screen = "win"
end

-- for the screens that do not fill a wide display
local function text(x, y, s) lcd.drawText(MID + x, y, s) end

local screens = {}

function screens.intro(event)
  text(40, 16, "WORLD " .. LEVELS[at])
  Draw.thing("DRONES", MID + 46, 40)
  text(53, 34, "x" .. g.drone)
  Draw.thing("UGVS", MID + 74, 40)
  text(81, 34, "x" .. g.ugv)
  if getTime() - since > 150 then
    last, lastMorph = getTime(), getValue(S.config.morph)
    screen = "play"
  end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

function screens.win(event)
  local t = (getTime() - since) / 100
  win.draw((at - 1) % 4 + 1, at % 4 == 0 and "WORLD " .. at // 4 .. " CLEAR!" or LEVELS[at] .. " CLEAR!", chars[S.sel], t, results)
  if event == EVT_VIRTUAL_ENTER and t > 1 then
    if at < #LEVELS then start(at + 1, passed) else open("records") end
  end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

function screens.play(event)
  local now, morph = getTime(), getValue(S.config.morph)
  local dt = math.min(now - last, 10) / 100 -- seconds since the last frame
  last = now
  input.ail, input.thr = stick(MOVE), stick("thr")
  input.morph = morph ~= lastMorph or event == EVT_VIRTUAL_ENTER
  input.fire = getValue(S.config.fire) > 0
  lastMorph = morph
  Game.update(g, input, dt)
  Draw.play(g, dt, S.config.debug)
  if g.state == "win" then startWin() elseif g.state == "fail" then screen = "over" end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

function screens.over(event)
  text(28, 8, g.drone == 0 and "NO DRONES LEFT" or "NO UGVS LEFT")
  text(28, 24, "SCORE " .. g.score)
  text(28, 42, "ENTER = AGAIN")
  if event == EVT_VIRTUAL_ENTER then start(S.first) end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

open("menu")

local function run(event, touch)
  local x, y -- where the finger has just touched the screen
  if touch and event == EVT_TOUCH_TAP and onPicture then
    x, y = onPicture(touch.x, touch.y)
    event = EVT_VIRTUAL_ENTER
  end
  lcd.clear()
  if menu then return menu.run(event, x, y) or 0 end
  return screens[screen](event) or 0
end

return { run = run }
