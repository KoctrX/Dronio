-- The foes of level 1-2 and later: FPV drone, jammer, patrol, hedgehog, boss. Loaded only for levels
-- that have them. Rules only, draw.lua draws them. Compare floats only with < and > (see game.lua).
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
local BOSS = { sight = 110, blind = 24, open = 7, launch = 7, pause = { 1.8, 1.5, 1.2 }, v = 60, g = 20, dmg = 25, low = 15 }
F.JAM = JAM

-- armor = bullets do nothing; fpv has no w: nothing bumps into it
local KINDS = {
  fpv = { hp = 1 }, jam = { hp = 3, w = 13, h = 14 }, patrol = { hp = 1, w = 22, h = 11, armor = true },
  hog = { hp = 1, w = 11, h = 11, armor = true }, boss = { hp = 9, w = 40, h = 22, armor = true },
}

-- in the level: { "fpv", x of the player when it starts, height }, { "patrol", from, to }, { kind, x }
function F.new(list)
  local foes = {}
  for i, c in ipairs(list) do
    local f = { kind = c[1], x = c[2], start = c[2], stop = c[3], hit = 0, cool = 0, dir = -1 }
    for k, v in pairs(KINDS[f.kind]) do f[k] = v end
    if f.kind == "patrol" then f.x = f.stop end
    if f.kind == "boss" then f.open, f.launch, f.ax, f.ay = 0, 3, -1, 0 end
    foes[i] = f
  end
  return foes
end

local act = {}

function act.fpv(g, f, dt)
  local cx, cy = g.x + g.w / 2, g.y + g.h / 2
  if not f.fly then
    if g.dead <= 0 and g.x >= f.start then f.fly, f.x, f.y = true, g.x + FPV.ahead, f.stop end
    return
  end
  local ugv = g.form == "ugv"
  local ahead = (cx - f.x) * f.dir
  if ugv or ahead > FPV.lock then
    local step = (ugv and FPV.dive or FPV.climb) * dt
    f.y = f.y + max(-step, min(step, (ugv and BARREL or cy) - f.y))
  end
  f.x = f.x + f.dir * FPV.v * dt
  if ahead > 0 then g.alarm = true end
  if g.dead <= 0 and abs(f.x - cx) < g.w / 2 + 4 and abs(f.y - cy) < g.h / 2 + 2 then
    f.hp = 0
    Game.boom(g, f.x, f.y, 12)
    return Game.hurt(g, FPV.dmg)
  end
  -- nets, trees and hills stop it too
  local what = Game.hits(g, f.x - 4, f.y - 2, "drone", 8, 4)
  if type(what) == "table" and not what.hp then
    f.hp = 0
    Game.boom(g, f.x, f.y, 10)
  end
  if ahead < -60 then f.hp = 0 end
end

function act.jam(g, f)
  local dx, dy = g.x + g.w / 2 - f.x, g.y + g.h / 2 - (GROUND - 10)
  if g.form == "drone" and dx * dx + dy * dy < JAM * JAM then g.jam = true end
end

-- a shell along the ground at the UGV
local function low(g, f, dmg)
  g.shells[#g.shells + 1] = { x = f.x + f.dir * f.w / 2, y = BARREL, vx = f.dir * 120, vy = 0, g = 0, dmg = dmg, from = f, at = "ugv" }
end

function act.patrol(g, f, dt)
  local dx = g.x + g.w / 2 - f.x
  f.cool = f.cool - dt
  if g.form == "ugv" and g.dead <= 0 and dx * f.dir > 0 and abs(dx) < PATROL.sight then
    if f.cool <= 0 and g.safe <= 0 then
      f.cool = PATROL.pause
      low(g, f, PATROL.dmg)
    end
    return -- stands while it shoots
  end
  local x = f.x + f.dir * PATROL.v * dt
  local blocked = abs(x - (g.x + g.w / 2)) < (g.w + f.w) / 2 + 2 and g.y + g.h > GROUND - f.h - 2
  if x < f.start or x > f.stop or blocked then f.dir = -f.dir else f.x = x end
end

function act.boss(g, f, dt)
  local dx = g.x + g.w / 2 - f.x
  f.open = max(0, f.open - dt)
  f.armor = f.open <= 0
  if not f.armor or g.dead > 0 or abs(dx) > BOSS.sight then return end
  local round = (9 - f.hp) // 3 + 1
  f.cool, f.dir = f.cool - dt, dx > 0 and 1 or -1
  if g.form == "drone" then
    g.alarm = true
    if abs(dx) > BOSS.blind then -- it can not shoot straight up
      local top = GROUND - f.h
      local vx, vy = Game.aim(g, f.x, top, BOSS)
      local v = max(1, math.sqrt(vx * vx + vy * vy))
      f.ax, f.ay = vx / v, vy / v
      if f.cool <= 0 and g.safe <= 0 then
        f.cool = BOSS.pause[round]
        g.shells[#g.shells + 1] = { x = f.x + f.ax * 12, y = top + f.ay * 12, vx = vx, vy = vy, g = BOSS.g, dmg = BOSS.dmg, from = f }
      end
    end
  elseif f.cool <= 0 and g.safe <= 0 then
    f.cool = BOSS.pause[round]
    low(g, f, BOSS.low)
  end
  f.launch = f.launch - dt
  if round > 1 and f.launch <= 0 then
    f.launch = BOSS.launch
    local c = f.child
    if not c then
      c = { kind = "fpv", hit = 0 }
      f.child = c
      g.foes[#g.foes + 1] = c
    end
    c.hp, c.fly, c.dir, c.x, c.y = 1, true, f.dir, f.x + f.dir * 24, GROUND - f.h - 8
  end
end

function F.update(g, dt)
  g.jam = false
  for _, f in ipairs(g.foes) do
    f.hit = max(0, f.hit - dt)
    if f.kind == "boss" and f.hp > 0 and f.open > 0 and f.hp <= 9 - 3 * (f.rounds or 0) - 3 then
      f.rounds, f.open = (f.rounds or 0) + 1, 0 -- three hits close it again
    end
    if f.hp > 0 and act[f.kind] then act[f.kind](g, f, dt) end
  end
  if g.boss and g.boss.hp <= 0 and g.boss.child then g.boss.child.hp = 0 end
end

-- the flying foe at x, y
function F.at(g, x, y)
  for _, f in ipairs(g.foes) do
    if f.fly and f.hp > 0 and abs(f.x - x) < 7 and abs(f.y - y) < 5 then return f end
  end
end

-- a bomb went off at x, y
function F.bomb(g, x, y, blast)
  for _, f in ipairs(g.foes) do
    if f.hp > 0 and f.armor and abs(f.x - x) < f.w / 2 + blast and y > GROUND - f.h - blast then
      if f.kind ~= "boss" then Game.kill(g, f)
      elseif abs(f.x - x) < f.w / 2 + 2 and y < GROUND - 12 then f.open = BOSS.open end
    end
  end
end

return F
