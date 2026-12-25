-- How a boss comes: the game stands still, the camera goes to the arena, the boss arrives (intro1.lua ... intro4.lua),
-- its name, the camera goes back. loadScript(...)(g, Draw, world, sounds on) -> f(event), called every frame, draws it;
-- when it is over everything is as it was and f returns what plays the sounds of the fight.
local g, Draw, world, sounds = ...
local DIR, GROUND, MID = "/SCRIPTS/DRONIO/", 60, LCD_W // 2
local floor, max, min = math.floor, math.max, math.min
local COMES, NAME, BACK, OVER = 1.2, 5, 6.7, 7.5 -- seconds
local f, t0, since = g.boss, g.t, getTime()
local x, y, dir, ax, ay, shots = f.x, f.y, f.dir, f.ax, f.ay, f.shots

g.bombs, g.bullets, g.shells, g.booms = {}, {}, {}, {}
f.hp = 1

local home = max(0, min(g.x - 30, g.edge - LCD_W))
local arena = min(f.start - LCD_W * 0.45, g.edge - LCD_W)
local before, now = -1, -1
local function hit(when) return before < when and now >= when end -- true once
local function tone(hz, ms, step) if sounds then playTone(hz, ms, 0, PLAY_NOW, step or 0) end end
local function play(what) if sounds then loadScript(DIR .. "tune.lua")(what) end end

-- pose(p, t, dt) moves the boss, p = 0..1 while it comes; returns how far the picture shakes. paint(p, t, cam) = over the picture
-- half = of the width of the name in px; a, b = the first notes of its tune, Hz
local pose, paint, name, half, a, b = loadScript(DIR .. "intro" .. world .. ".lua")(Draw, g, f, hit, tone)

local function part(t, from, to) return max(0, min(1, (t - from) / (to - from))) end
local function smooth(p) return p * p * (3 - 2 * p) end

local function plate(s, half, y, all)
  if INK then half = lcd.width(all or s) // 2 end
  lcd.drawFilledRectangle(MID - half - 4, y, half * 2 + 8, 17, ERASE)
  Draw.box(MID - half - 4, y, half * 2 + 8, 1)
  Draw.box(MID - half - 4, y + 16, half * 2 + 8, 1)
  lcd.drawText(MID - half, y + 2, s, DBLSIZE)
end

return function(event)
  local t = (getTime() - since) / 100
  if event == EVT_VIRTUAL_ENTER or event == EVT_VIRTUAL_EXIT or t > OVER then
    f.x, f.y, f.dir, f.ax, f.ay, f.shots, f.air, f.hp = x, y, dir, ax, ay, shots, nil, f.full
    f.fly = world > 1 and true or nil -- arena.lua has hidden it
    g.t, g.safe = t0, max(g.safe, 1.5)
    pose, paint = nil, nil
    collectgarbage()
    return sounds and loadScript(DIR .. "sound2.lua")(g, loadScript(DIR .. "sound.lua")(g), a, b) or function() end
  end
  before, now = now, t
  local dt = before < 0 and 0 or t - before
  g.t, g.rotor = t0 + t, g.rotor + dt
  if hit(0) then play("warning") end
  if hit(NAME) then play("boss" .. world) end
  if hit(BACK) then play("fight") end

  local p = part(t, COMES, NAME)
  local shake = pose(p, t, dt) or 0
  if t > NAME then f.hp = min(f.full, 1 + floor((t - NAME) * 8)) end
  local cam = floor(home + (arena - home) * (smooth(part(t, 0.5, 2)) - smooth(part(t, BACK, OVER)))) + shake
  Draw.scene(g, cam)
  if paint then paint(p, t, cam) end
  Draw.ink()

  local bar = floor(9 * min(1, t * 4) * (1 - part(t, BACK, OVER)))
  if bar > 0 and t < NAME then Draw.box(0, GROUND + 4 - bar // 3, LCD_W, 200) end -- the HP of the boss is there later
  Draw.up(Draw.UP)
  local edge = INK and 1 or 0 -- see up in color.lua
  if bar > 0 then lcd.drawFilledRectangle(-edge, -edge, LCD_W + edge, bar + edge, FORCE) end
  Draw.up(0)
  if t < COMES then
    if t * 5 % 2 < 1.4 then plate("WARNING", 36, 24) end
  elseif t > BACK then plate("FIGHT", 25, 24)
  elseif t > NAME then plate(string.sub(name, 1, 1 + floor((t - NAME) * 12)), half, 0, name) end
end
