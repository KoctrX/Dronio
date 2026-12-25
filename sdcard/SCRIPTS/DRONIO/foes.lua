-- The foes of level 1-2 and later: FPV drone, jammer, patrol, hedgehog. Loaded only for levels that have
-- foes; a level names the files with more of them (with = "foes2 boss2"), those add to KINDS and act.
-- Rules only, draw.lua draws them. Compare floats only with < and > (see game.lua).
local Game = ...
local F = {}
local GROUND = Game.GROUND
local max, min, abs = math.max, math.min, math.abs

local BARREL = GROUND - 7 -- the height at which a UGV shoots
-- fpv: v = speed, climb and dive = how fast it follows a drone and a UGV, lock = px where it stops following:
-- who brakes and jumps aside late escapes, who flies on at full speed often does not (web/test.lua)
local FPV = { v = 60, climb = 10, dive = 45, lock = 60, dmg = 40, ahead = LCD_W + 37 }
local JAM = 60 -- px, radius
local PATROL = { v = 15, sight = 70, pause = 1.2, dmg = 20 }
F.JAM = JAM
F.OPEN = 7 -- seconds a boss can be hurt after a bomb

-- armor = bullets do nothing; fpv has no w: nothing bumps into it; bombed = what a bomb does, else it kills;
-- fly = in the air, false = not started yet; base = y it stands on, rx and ry = half the size of a flying one
local KINDS = {
  fpv = { hp = 1, fly = false }, jam = { hp = 3, w = 13, h = 14 }, patrol = { hp = 1, w = 22, h = 11, armor = true },
  hog = { hp = 1, w = 11, h = 11, armor = true },
}
F.KINDS = KINDS

-- in the level: { "fpv", x of the player when it starts, height }, { "patrol", from, to }, { kind, x }
function F.new(list)
  local foes = {}
  for i, c in ipairs(list) do
    local f = { kind = c[1], x = c[2], start = c[2], stop = c[3], hit = 0, cool = 0, dir = -1 }
    for k, v in pairs(KINDS[f.kind]) do f[k] = v end
    if f.kind == "patrol" then f.x = f.stop end
    foes[i] = f
  end
  return foes
end

local act = {}
F.act = act

-- nets, trees and hills stop flying foes too
function F.crash(g, f, form)
  local what = Game.hits(g, f.x - 4, f.y - 2, form or "drone", 8, 4)
  if type(what) == "table" and not what.hp then
    f.hp = 0
    Game.boom(g, f.x, f.y, 10)
  end
end

-- true when f is on its way; it starts behind the right edge when the player gets to f.start
function F.started(g, f, y)
  if not f.fly and g.dead <= 0 and g.x >= f.start then f.fly, f.x, f.y = true, g.x + FPV.ahead, y end
  return f.fly
end

-- f blows up when it touches the machine
function F.touch(g, f, dmg)
  if g.dead > 0 or abs(f.x - g.x - g.w / 2) > g.w / 2 + 4 or abs(f.y - g.y - g.h / 2) > g.h / 2 + 2 then return end
  f.hp = 0
  Game.boom(g, f.x, f.y, 12)
  Game.hurt(g, dmg)
  return true
end

function act.fpv(g, f, dt)
  local cx, cy = g.x + g.w / 2, g.y + g.h / 2
  if not F.started(g, f, f.stop) then return end
  local ugv = g.form == "ugv"
  local ahead = (cx - f.x) * f.dir
  if ugv or ahead > FPV.lock then
    local step = (ugv and FPV.dive or FPV.climb) * dt
    f.y = f.y + max(-step, min(step, (ugv and BARREL or cy) - f.y))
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

-- a shell along the ground at the UGV
function F.low(g, f, dmg)
  g.shells[#g.shells + 1] = { x = f.x + f.dir * f.w / 2, y = BARREL, vx = f.dir * 120, vy = 0, g = 0, dmg = dmg, from = f, at = "ugv" }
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

function F.update(g, dt)
  g.jam = false
  for _, f in ipairs(g.foes) do
    f.hit = max(0, f.hit - dt)
    if f.open and f.hp > 0 then -- a boss
      f.open = max(0, f.open - dt)
      if f.open > 0 and f.hp <= 9 - 3 * (f.rounds or 0) - 3 then
        f.rounds, f.open = (f.rounds or 0) + 1, 0 -- three hits close it again
      end
      f.armor = f.open <= 0
    end
    if f.hp > 0 and act[f.kind] then act[f.kind](g, f, dt) end
  end
  if g.boss and g.boss.hp <= 0 and g.boss.child then g.boss.child.hp = 0 end
end

-- the flying foe at x, y
function F.at(g, x, y)
  for _, f in ipairs(g.foes) do
    if f.fly and f.hp > 0 and abs(f.x - x) < (f.rx or 7) and abs(f.y - y) < (f.ry or 5) then return f end
  end
end

-- a bomb went off at x, y
function F.bomb(g, x, y, blast)
  local air = F.at(g, x, y)
  for _, f in ipairs(g.foes) do
    local base = f.base or GROUND
    if f == air or f.hp > 0 and f.armor and f.w and abs(f.x - x) < f.w / 2 + blast and y > base - f.h - blast and y < base + 3 then
      if f.bombed then f.bombed(f, x, y) else Game.kill(g, f) end
    end
  end
end

return F
