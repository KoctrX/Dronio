-- The foes of world 1, some live in the city too: FPV drone, jammer, patrol, hedgehog. Adds them to foes.lua.
-- Compare floats only with < and > (see game.lua).
local Game, F = ...
local GROUND = Game.GROUND
local KINDS, act, POINTS = F.KINDS, F.act, Game.POINTS
local max, min, abs = math.max, math.min, math.abs

-- v = speed, climb and dive = how fast it follows a drone and a UGV, lock = px where it stops following:
-- who brakes and jumps aside late escapes, who flies on at full speed often does not (web/test.lua)
local FPV = { v = 60, climb = 10, dive = 45, lock = 60, dmg = 40 }
local JAM = 60 -- px, radius
local PATROL = { v = 15, sight = 70, pause = 1.2, dmg = 20 }
F.JAM = JAM

POINTS.fpv, POINTS.hog, POINTS.jam, POINTS.patrol = 75, 20, 100, 100
KINDS.fpv = { hp = 1, fly = false }
KINDS.jam = { hp = 3, w = 13, h = 14 }
KINDS.patrol = { hp = 1, w = 22, h = 11, armor = true }
KINDS.hog = { hp = 1, w = 11, h = 11, armor = true }

function act.fpv(g, f, dt)
  local cx, cy = g.x + g.w / 2, g.y + g.h / 2
  if not F.started(g, f, f.stop) then return end
  local ugv = g.form == "ugv"
  local ahead = (cx - f.x) * f.dir
  if ugv or ahead > FPV.lock then
    local step = (ugv and FPV.dive or FPV.climb) * dt
    f.y = f.y + max(-step, min(step, (ugv and F.BARREL or cy) - f.y))
  end
  f.x = f.x + f.dir * FPV.v * dt
  if ahead > 0 then g.alarm = true end
  if F.touch(g, f, FPV.dmg) then return end
  F.crash(g, f)
  if ahead < -60 then f.hp = 0 end
end

function act.jam(g, f)
  local dx, dy = g.x + g.w / 2 - f.x, g.y + g.h / 2 - (GROUND - 10)
  if g.form == "drone" and dx * dx + dy * dy < JAM * JAM then g.jam = true end
end

function act.patrol(g, f, dt)
  local dx = g.x + g.w / 2 - f.x
  f.cool = f.cool - dt
  if g.form == "ugv" and g.dead <= 0 and dx * f.dir > 0 and abs(dx) < PATROL.sight then
    if f.cool <= 0 and g.safe <= 0 then
      f.cool = PATROL.pause
      F.low(g, f, PATROL.dmg)
    end
    return -- stands while it shoots
  end
  local x = f.x + f.dir * PATROL.v * dt
  local blocked = abs(x - (g.x + g.w / 2)) < (g.w + f.w) / 2 + 2 and g.y + g.h > GROUND - f.h - 2
  if x < f.start or x > f.stop or blocked then f.dir = -f.dir else f.x = x end
end
