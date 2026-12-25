-- The foes of world 2: kamikaze UGV, hunter drone, bomber drone, machine gun nest. Adds them to foes.lua.
-- In the level: { "kam", x of the player when it starts }, { "hunter", the same }, { "bomber", from, to },
-- { "nest", x, y of the roof (nil = on the ground) }. Compare floats only with < and > (see game.lua).
local Game, F = ...
local TOP, GROUND = Game.TOP, Game.GROUND
local KINDS, act = F.KINDS, F.act
local max, min, abs = math.max, math.min, math.abs

local KAM = { v = 70, dmg = 50 }
-- v = of the top speed of the drone it hunts, warn = seconds before it comes, wait = how long it looks for a UGV
local HUNTER = { v = 1.35, climb = 40, warn = 1.3, wait = 3, back = 50, dmg = 40 }
local BOMBER = { v = 20, sight = 22, g = 60, pause = 1.6, dmg = 35 }
local NEST = { sight = 90, pause = 2.2 }
local BURST = { shots = 5, aim = 0.4, gap = 0.12, v = 150, dmg = 12 }
F.SHOTS = BURST.shots

KINDS.kam = { hp = 1, fly = false }
KINDS.hunter = { hp = 1, fly = false }
KINDS.bomber = { hp = 1, fly = true, y = 34, rx = 11, ry = 6, reach = 200 }
KINDS.nest = { hp = 1, w = 16, h = 9, armor = true, reach = 110, shots = 0, ax = -1, ay = 0 }

local function step(from, to, by) return from + max(-by, min(by, to - from)) end

function act.kam(g, f, dt)
  if not F.started(g, f, GROUND - 5) then return end
  f.x = f.x + f.dir * KAM.v * dt
  if F.touch(g, f, KAM.dmg) then return end
  F.crash(g, f, "ugv")
  for _, s in ipairs(g.level.solids) do
    if s[1] == "ditch" and f.x > s[2] and f.x < s[2] + s[3] and f.hp > 0 then
      f.hp = 0
      Game.boom(g, f.x, GROUND, 10)
    end
  end
  if (g.x - f.x) * f.dir < -60 then f.hp = 0 end
end

-- comes from behind, faster than any drone; does not see a UGV: hangs behind it at the height of its gun
function act.hunter(g, f, dt)
  if not f.fly then
    if g.form ~= "drone" or g.dead > 0 or g.x < f.start then return end
    f.fly, f.warn, f.wait, f.dir = true, HUNTER.warn, HUNTER.wait, 1
    f.y = g.y + g.h / 2
  end
  if f.warn > 0 then
    f.warn, f.x = f.warn - dt, g.x - 60
    return
  end
  local cx, cy, by = g.x + g.w / 2, g.y + g.h / 2, g.stat.fx * HUNTER.v * dt
  if g.form == "drone" and g.dead <= 0 then
    g.alarm = true
    f.dir = cx > f.x and 1 or -1
    f.x, f.y = step(f.x, cx, by), step(f.y, cy, HUNTER.climb * dt)
    if F.touch(g, f, HUNTER.dmg) then return end
  elseif f.wait > 0 then
    f.wait = f.wait - dt
    f.x, f.y = step(f.x, cx - f.dir * HUNTER.back, by), step(f.y, g.y + g.h - 7, HUNTER.climb * dt)
  else
    f.y = f.y - HUNTER.climb * dt
    if f.y < TOP then f.hp = 0 end
    return
  end
  F.crash(g, f)
end

function act.bomber(g, f, dt)
  f.x = f.x + f.dir * BOMBER.v * dt
  if f.x < f.start then f.dir = 1 elseif f.x > f.stop then f.dir = -1 end
  f.cool = f.cool - dt
  if g.dead > 0 then return end
  if g.form == "drone" then
    F.touch(g, f, HUNTER.dmg)
  elseif f.cool <= 0 and g.safe <= 0 and abs(g.x + g.w / 2 - f.x) < BOMBER.sight then
    f.cool = BOMBER.pause
    g.shells[#g.shells + 1] = { x = f.x, y = f.y + 6, vx = 0, vy = 0, g = BOMBER.g, dmg = BOMBER.dmg, from = f, at = "any" }
  end
end

-- aims from x, y at the place where the machine is now, then shoots there and does not follow it
function F.burst(g, f, dt, x, y, pause, sees)
  f.cool = f.cool - dt
  if f.cool > 0 then return end
  if f.shots > 0 then
    f.shots, f.cool = f.shots - 1, BURST.gap
    if f.shots < 1 then f.cool = pause end
    g.shells[#g.shells + 1] = { x = x, y = y, vx = f.ax * BURST.v, vy = f.ay * BURST.v, g = 0, dmg = BURST.dmg, from = f, at = "any", fast = true }
  elseif sees and g.safe <= 0 then
    local dx, dy = g.x + g.w / 2 - x, g.y + g.h / 2 - y
    local d = max(1, math.sqrt(dx * dx + dy * dy))
    f.ax, f.ay, f.shots, f.cool = dx / d, dy / d, BURST.shots, BURST.aim
    f.dir = dx > 0 and 1 or -1
  end
end

function act.nest(g, f, dt)
  f.base = f.stop
  local dx, y = g.x + g.w / 2 - f.x, (f.base or GROUND) - 7
  local dy = g.y + g.h / 2 - y
  local sees = g.dead <= 0 and dx * dx + dy * dy < NEST.sight * NEST.sight
  if sees then g.alarm = true end
  F.burst(g, f, dt, f.x + f.dir * 6, y, NEST.pause, sees)
end
