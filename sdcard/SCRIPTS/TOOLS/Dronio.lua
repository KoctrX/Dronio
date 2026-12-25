-- TNS|Dronio|TNE
-- Goes from the menu to the levels and back. Menus: DRONIO/menu.lua, rules: DRONIO/game.lua, drawing: DRONIO/draw.lua,
-- levels: DRONIO/level1-1.lua and so on, victory screens: DRONIO/win.lua and final.lua, color screens: DRONIO/color.lua
local DIR = "/SCRIPTS/DRONIO/"
local DEADZONE = 60 -- of 1024
local LAST = 16 -- levels

if LCD_W <= 212 then
  -- These radios have little memory. The first loadScript() of a new file writes a .luac without the names of variables
  -- and the line numbers, the next one reads it: 30% smaller. Compiling needs the most memory, so it is all done here,
  -- while there is nothing else; that is why the first start takes a few seconds.
  for name in dir("/SCRIPTS/DRONIO") do
    if string.find(name, "%.lua$") and name ~= "color.lua" then loadScript(DIR .. name) collectgarbage() end
  end
end

local function name(n) return (n - 1) // 4 + 1 .. "-" .. (n - 1) % 4 + 1 end -- of the level n: "1-1"
local function load(name, ...) return assert(loadScript(DIR .. name))(...) end

local onPicture = LCD_W > 212 and load("color.lua") -- goes first: it replaces lcd
local MID = (LCD_W - 128) // 2 -- the menus are made for 128 px, wider screens have them in the middle
local Game = load("game.lua")
local Draw = load("draw.lua", Game)

-- what the menus know too: chars = the characters (nil while a level is on), sel = number of the character, first = the level NEW GAME starts with (DEBUG only),
-- place = of the last game in the records, config = settings, start = starts a level, LEFT = there is a second stick
local S = { Game = Game, Draw = Draw, LAST = LAST, name = name, load = load, sel = 1, first = 1 }
local menu -- nil while a level is on
local screen, g, last, lastMorph
local input = {}
local at = 1 -- the level now
-- win = the victory screen or the end of the game, passed = what goes on into the next level, since = when this screen was opened
local win, results, passed, since
local whole -- this game began at 1-1
local sound -- of this level, nil = SOUND: OFF

local MOVE = getFieldInfo("ail") and "ail" or "ste" -- radios for cars have a wheel
S.MOVE, S.LEFT = MOVE, MOVE == "ail" and getFieldInfo("rud") ~= nil

local function stick(name)
  local v = getValue(name)
  if math.abs(v) < DEADZONE then return 0 end
  return v / 1024
end

-- carry = what the level before leaves, nil = a new game; all = this game began at 1-1 (only for CONTINUE)
local function start(level, carry, all)
  at, g, win, results, menu, passed, S.chars, sound = level, nil, nil, nil, nil, carry, nil, nil
  if not carry then whole = level == 1 elseif all ~= nil then whole = all end
  Draw.forget() -- 4-3 and 4-4 have more to draw than 4-1
  collectgarbage() -- the old level must be gone before the new one is loaded
  g = Game.new(load("sprites.lua")[S.sel], load("level" .. name(at) .. ".lua"), carry)
  sound = S.config.sound and load("sound.lua", g)
  since = getTime()
  screen = "intro"
end
S.start = start

local function open(name)
  g, win, results, sound = nil, nil, nil, nil
  Game.forget()
  Draw.forget()
  collectgarbage()
  S.chars = S.chars or load("sprites.lua")
  menu = load("menu.lua", S)
  menu.open(name)
end

-- the next frame goes on from here
local function resume()
  last, lastMorph = getTime(), getValue(S.config.morph)
  screen = "play"
end

local function tune(what) if S.config.sound then load("tune.lua", what) end end

local function startWin()
  local all = Game.carry(g)
  passed = all
  if at % 4 == 0 then -- the end of a world: all that was played so far
    results = { time = all.allTime, coins = all.allCoins, total = all.allTotal, lost = all.allLost, score = g.score }
  else
    results = { time = g.t, coins = g.coins, total = #g.coinx, lost = g.lost, score = g.score }
  end
  g, sound = nil, nil
  Game.forget()
  Draw.forget()
  collectgarbage()
  S.chars = load("sprites.lua")
  local save = load("save.lua")
  if at < LAST then save.save(at + 1, S.sel, whole, all)
  else
    save.clear()
    S.place = whole and load("records.lua", #S.chars).add(math.floor(all.allTime * 10), all.score, S.sel) or nil
    results.place = S.place
  end
  win = load("win.lua", Draw, (at - 1) // 4 + 1, S.chars)
  tune(at % 4 == 0 and "world" or "win")
  since = getTime()
  screen = "win"
end

-- for the screens that do not fill a wide display
local function text(x, y, s) lcd.drawText(MID + x, y, s) end

local screens = {}

function screens.intro(event)
  text(40, 16, "WORLD " .. name(at))
  Draw.thing("DRONES", MID + 46, 40)
  text(53, 34, "x" .. g.drone)
  Draw.thing("UGVS", MID + 74, 40)
  text(81, 34, "x" .. g.ugv)
  if getTime() - since > 150 then resume() end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

function screens.win(event)
  local t = (getTime() - since) / 100
  win.draw((at - 1) % 4 + 1, (at % 4 == 0 and "WORLD " .. at // 4 or name(at)) .. " CLEAR!", S.chars[S.sel], t, results)
  if event == EVT_VIRTUAL_ENTER and t > 1 then
    if at < LAST then return start(at + 1, passed) end
    if win.last then return open("records") end
    win, since = load("final.lua", Draw, S.chars), getTime()
    tune("final")
  end
  if event == EVT_VIRTUAL_EXIT then open("menu") end
end

function screens.play(event)
  local now, morph = getTime(), getValue(S.config.morph)
  local dt = math.min(now - last, 10) / 100 -- seconds since the last frame
  last = now
  -- config.left: the left stick alone flies the drone, the right one drives the UGV
  input.ail, input.thr = stick(S.config.left and g.form == "drone" and "rud" or MOVE), stick("thr")
  input.morph = morph ~= lastMorph or event == EVT_VIRTUAL_ENTER
  input.fire = getValue(S.config.fire) > 0
  lastMorph = morph
  Game.update(g, input, dt)
  if sound then sound(g) end
  Draw.play(g, dt, S.config.debug)
  if g.state == "win" then startWin()
  elseif g.state == "fail" then
    if passed then load("save.lua").clear() end -- all machines are lost: again from the first level
    screen = "over"
    tune("over")
  elseif event == EVT_VIRTUAL_EXIT then screen = "pause" end
end

function screens.pause(event)
  Draw.play(g, 0, false)
  lcd.drawFilledRectangle(MID + 15, 18, 98, 34, ERASE)
  lcd.drawRectangle(MID + 15, 18, 98, 34, FORCE)
  text(49, 21, "PAUSE")
  text(20, 32, "ENTER = GO ON")
  text(20, 42, "EXIT = MENU")
  if event == EVT_VIRTUAL_ENTER then resume() end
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
