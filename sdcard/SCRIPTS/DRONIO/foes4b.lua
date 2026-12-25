-- More of world 4, only for level 4-3: snowmobile, net drone, avalanche. Adds them to foes.lua, needs foes4.lua.
-- In the level: { "sled", from, to }, { "netter", from, to }, { "snow", x of the player when it starts, x where it ends }:
-- no "safe" places in between, otherwise a new machine appears in the snow. Compare floats only with < and > (see game.lua).
local Game, F = ...
local GROUND, TOP = Game.GROUND, Game.TOP
local KINDS, act, POINTS = F.KINDS, F.act, Game.POINTS
local max, min, abs = math.max, math.min, math.abs

local SLED = { v = 55, wait = 1.6, dmg = 40 } -- wait = seconds at each end, before it turns
-- far = px it stays away, hold = seconds a caught machine can not turn
local NETTER = { v = 45, climb = 30, high = 22, far = 60, sight = 90, pause = 2.8, net = 45, hold = 3 }
local SNOW = { v = 8, more = 0.3, far = 90 } -- more = of the speed of the UGV

POINTS.sled, POINTS.netter = 100, 100
KINDS.sled = { hp = 1, fly = true, y = GROUND - 6, rx = 11, ry = 7 }
KINDS.netter = { hp = 1, fly = true, y = NETTER.high, rx = 9, ry = 6, hold = 0, cool = 1.5 }
KINDS.snow = { hp = 1 }

local function step(from, to, by) return from + max(-by, min(by, to - from)) end

-- there and back; bullets hurt it only from behind
function act.sled(g, f, dt)
  f.armor = (g.x + g.w / 2 - f.x) * f.dir > 0
  F.shove(g, f, 10, 5, SLED.dmg)
  f.cool = f.cool - dt
  if f.cool > 0 then return end
  if f.turn then f.dir, f.turn = -f.dir, nil end
  f.x = f.x + f.dir * SLED.v * dt
  if f.x < f.start and f.dir < 0 or f.x > f.stop and f.dir > 0 then f.cool, f.turn = SLED.wait, true end
end

-- throws a net at a drone: that falls down as a UGV; to a UGV it comes down, low enough for a bullet
function act.netter(g, f, dt)
  local cx, cy, drone = g.x + g.w / 2, g.y + g.h / 2, g.form == "drone"
  if f.hold > 0 then
    f.hold = f.hold - dt
    g.morph, g.text = 0, "CAUGHT IN A NET!"
    if f.hold <= 0 or g.dead > 0 then f.hold, g.text = 0, nil end
  end
  if f.nx then -- the net flies
    f.nx, f.ny = f.nx + f.nvx * dt, f.ny + f.nvy * dt
    if g.dead <= 0 and drone and g.safe <= 0 and abs(f.nx - cx) < g.w / 2 + 2 and abs(f.ny - cy) < g.h / 2 + 1 then
      g.form, g.morph, f.hold, f.nx = "ugv", 0, NETTER.hold, nil
      Game.boom(g, cx, cy, 8)
    elseif f.ny > GROUND or f.ny < TOP or abs(f.nx - f.x) > 110 then f.nx = nil end
  end
  if abs(cx - f.x) > 200 then return end
  f.dir = cx > f.x and 1 or -1
  f.x = step(f.x, max(f.start, min(f.stop, cx + NETTER.far - (drone and 0 or 12))), NETTER.v * dt)
  f.y = step(f.y, drone and NETTER.high or g.y + g.h - 7, NETTER.climb * dt)
  f.cool = f.cool - dt
  local dx, dy = cx - f.x, cy - f.y
  local d = max(1, math.sqrt(dx * dx + dy * dy))
  if not drone or g.dead > 0 or g.safe > 0 or d > NETTER.sight then return end
  g.alarm = true
  if f.cool <= 0 and not f.nx then
    f.cool, f.nx, f.ny, f.nvx, f.nvy = NETTER.pause, f.x, f.y + 4, dx / d * NETTER.net, dy / d * NETTER.net
  end
end

-- x = its front; comes from behind and never stays far behind
function act.snow(g, f, dt)
  if g.dead > 0 then f.on = nil return end
  if not f.on then
    if g.x < f.start or g.x > f.stop then return end
    f.on, f.x = true, g.x - SNOW.far
  end
  g.alarm = true
  f.x = max(f.x + (SNOW.v + g.stat.drive * SNOW.more) * dt, g.x - SNOW.far)
  if f.x > f.stop then f.hp = 0
  elseif f.x > g.x + 6 then Game.hurt(g, 1000) end
end
