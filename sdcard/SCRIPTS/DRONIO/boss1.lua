-- The boss of level 1-4: a bomb opens its hatch, then a UGV shoots, three hits a round, three rounds.
local Game, F = ...
local GROUND = Game.GROUND
local max, abs = math.max, math.abs

local BOSS = { sight = 110, blind = 24, launch = 7, pause = { 1.8, 1.5, 1.2 }, v = 60, g = 20, dmg = 25, low = 15 }
Game.POINTS.boss = 1000
F.KINDS.boss = {
  hp = 9, rounds = 0, w = 40, h = 22, armor = true, reach = 140, open = 0, launch = 3, ax = -1, ay = 0,
  bombed = function(f, x, y)
    if abs(f.x - x) < f.w / 2 + 2 and y < GROUND - 12 then f.open = F.OPEN end
  end,
}

function F.act.boss(g, f, dt)
  local dx = g.x + g.w / 2 - f.x
  if not f.armor or g.dead > 0 or abs(dx) > BOSS.sight then return end
  local round = f.rounds + 1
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
    F.low(g, f, BOSS.low)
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
