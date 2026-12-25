-- The winter mountains, world 4: wind, ice, icicles, snipers, mortars. Adds them to foes.lua.
-- In the level: { "wind", from, to } blows drones back, { "gust", from, to } blows them down, { "ice", from, to },
-- { "icicle", x, y of the ceiling }, { "sniper", x, y of the top of its rock (nil = on the ground) }, { "mortar", x }.
-- Compare floats only with < and > (see game.lua).
local Game, F = ...
local GROUND = Game.GROUND
local KINDS, act, POINTS = F.KINDS, F.act, Game.POINTS
local max, min, abs, sqrt = math.max, math.min, math.abs, math.sqrt

local WIND, GUST = 22, 14 -- px/s that a drone loses
local ICE = 0.2 -- of the usual grip
local ICICLE = { near = 8, ahead = 0.4, wait = 0.35, g = 200, h = 9, dmg = 35 }
local SNIPER = { sight = 95, aim = 1.4, lock = 0.6, pause = 1.6, v = 240, dmg = 45 } -- lock = seconds it does not follow any more
local MORTAR = { sight = 120, pause = 2.6, fly = 1.4, g = 110, dmg = 35 }

POINTS.sniper, POINTS.mortar = 100, 100
KINDS.wind, KINDS.gust, KINDS.ice = { hp = 1 }, { hp = 1 }, { hp = 1 }
KINDS.icicle = { hp = 1, v = 0 }
KINDS.sniper = { hp = 1, w = 12, h = 6, armor = true, reach = 130, aim = 0, ax = -1, ay = 0 }
KINDS.mortar = { hp = 1, w = 14, h = 8, armor = true, reach = 150, land = 0 }

-- true when the machine is between start and stop; draw.lua does not draw what is far away, so f.x stays near it
local function inside(g, f)
  local cx = g.x + g.w / 2
  f.x = max(f.start, min(f.stop, cx))
  return g.dead <= 0 and cx > f.start and cx < f.stop
end

-- how much of the wind blows on the machine now
local function blows(g, f, dt)
  if not inside(g, f) or g.form ~= "drone" or g.y + g.h > GROUND - 1 then return 0 end
  return (0.75 + 0.25 * math.sin(g.t * 1.7 + f.start)) * g.stat.k * dt
end

function act.wind(g, f, dt) g.vx = g.vx - WIND * blows(g, f, dt) end
function act.gust(g, f, dt) g.vy = g.vy + GUST * blows(g, f, dt) end

-- takes back most of what the stick has just done to the speed
function act.ice(g, f)
  if not inside(g, f) or g.form ~= "ugv" or g.y + g.h < GROUND - 1 then f.v = nil return end
  if f.v and f.v * g.vx > 0 then g.vx = f.v + (g.vx - f.v) * ICE end
  f.v = g.vx
end

-- falls when somebody comes near, the faster the earlier; y = its tip
function act.icicle(g, f, dt)
  if not f.y then f.y = f.stop + ICICLE.h end
  local far = abs(g.x + g.w / 2 - f.x) - g.w / 2
  if not f.left then
    if g.dead <= 0 and far < ICICLE.near + abs(g.vx) * ICICLE.ahead then f.left = ICICLE.wait end
    return
  end
  f.left = f.left - dt
  if f.left > 0 then return end
  f.v = f.v + ICICLE.g * dt
  f.y = f.y + f.v * dt
  if g.dead <= 0 and far < 2 and f.y > g.y and f.y - ICICLE.h < g.y + g.h then
    f.hp = 0
    Game.hurt(g, ICICLE.dmg)
  elseif f.y > GROUND then f.hp = 0 end
  if f.hp <= 0 then Game.boom(g, f.x, min(f.y, GROUND - 2), 8) end
end

-- its beam follows the machine, stops, then it shoots along the beam; rocks give cover
function act.sniper(g, f, dt)
  f.base = f.stop
  local x, y = f.x, (f.base or GROUND) - 5
  local dx, dy = g.x + g.w / 2 - x, g.y + g.h / 2 - y
  local d = max(1, sqrt(dx * dx + dy * dy))
  f.cool = f.cool - dt
  if f.aim > 0 then
    g.alarm = true
    f.aim = f.aim - dt
    if f.aim > SNIPER.lock then f.ax, f.ay, f.dir = dx / d, dy / d, dx > 0 and 1 or -1 end
    if f.aim > 0 then return end
    f.cool = SNIPER.pause
    g.shells[#g.shells + 1] = { x = x, y = y, vx = f.ax * SNIPER.v, vy = f.ay * SNIPER.v, g = 0, dmg = SNIPER.dmg, from = f, at = "any", fast = true }
  elseif f.cool <= 0 and g.dead <= 0 and g.safe <= 0 and d < SNIPER.sight then f.aim = SNIPER.aim end
end

-- throws a shell to the place where the UGV is now; mark = that place, land = seconds until then
function act.mortar(g, f, dt)
  f.land, f.cool = f.land - dt, f.cool - dt
  local cx = g.x + g.w / 2
  local dx, T = cx - f.x, MORTAR.fly
  if f.cool > 0 or g.form ~= "ugv" or g.dead > 0 or g.safe > 0 or abs(dx) > MORTAR.sight then return end
  f.cool, f.land, f.mark, f.dir = MORTAR.pause, T, cx, dx > 0 and 1 or -1
  local y = GROUND - 9
  g.shells[#g.shells + 1] = { x = f.x, y = y, vx = dx / T, vy = (g.y + g.h - 5 - y) / T - MORTAR.g * T / 2, g = MORTAR.g, dmg = MORTAR.dmg, from = f, at = "ugv" }
end

-- something heavy, w and h = half of its size: hurts and pushes away
function F.shove(g, f, w, h, dmg)
  local dx = g.x + g.w / 2 - f.x
  if g.dead > 0 or g.calm > 0 or abs(dx) > g.w / 2 + w or abs(g.y + g.h / 2 - f.y) > g.h / 2 + h then return end
  Game.hurt(g, dmg)
  g.calm, g.vx = 1, dx > 0 and 60 or -60
end
