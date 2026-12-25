-- What all foes share. Loaded only for levels that have foes; the foes themselves are in foes1.lua and so on:
-- a level names the files it needs (with = "foes2 boss2", nothing = "foes1"), those add to KINDS and act.
-- Rules only, draw.lua draws them. Compare floats only with < and > (see game.lua).
local Game = ...
local F = {}
local GROUND = Game.GROUND
local max, abs = math.max, math.abs

local BARREL = GROUND - 7 -- the height at which a UGV shoots
local AHEAD = LCD_W + 37 -- px from the player to the place where a flying foe starts
local BURST = { shots = 5, aim = 0.4, gap = 0.12, v = 150, dmg = 12 }
F.BARREL, F.SHOTS = BARREL, BURST.shots
F.OPEN = 7 -- seconds a boss can be hurt after a bomb

-- armor = bullets do nothing; fpv has no w: nothing bumps into it; bombed = what a bomb does, else it kills;
-- fly = in the air, false = not started yet; base = y it stands on, rx and ry = half the size of a flying one
local KINDS = {}
F.KINDS = KINDS

-- in the level: { "fpv", x of the player when it starts, height }, { "patrol", from, to }, { kind, x }
function F.new(list)
  local foes = {}
  for i, c in ipairs(list) do
    local f = { kind = c[1], x = c[2], start = c[2], stop = c[3], hit = 0, cool = 0, dir = -1 }
    for k, v in pairs(KINDS[f.kind]) do f[k] = v end
    if f.kind == "patrol" then f.x = f.stop end
    if f.open then f.full = f.hp end -- a boss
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
  if not f.fly and g.dead <= 0 and g.x >= f.start then f.fly, f.x, f.y = true, g.x + AHEAD, y end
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

-- a shell along the ground at the UGV
function F.low(g, f, dmg)
  g.shells[#g.shells + 1] = { x = f.x + f.dir * f.w / 2, y = BARREL, vx = f.dir * 120, vy = 0, g = 0, dmg = dmg, from = f, at = "ugv" }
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

-- a boss is beaten, but it has more phases
function F.next(g, f) loadScript("/SCRIPTS/DRONIO/phase.lua")(Game, F, g, f) end

function F.update(g, dt)
  g.jam = false
  for _, f in ipairs(g.foes) do
    f.hit = max(0, f.hit - dt)
    if f.open and f.hp <= 0 and (f.more or 0) > 0 then F.next(g, f) end
    if f.open and f.hp > 0 then -- a boss
      f.open = max(0, f.open - dt)
      if f.open > 0 and f.hp <= f.full - 3 * f.rounds - 3 then
        f.rounds, f.open = f.rounds + 1, 0 -- three hits close it again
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
      if f.bombed then f.bombed(f, x, y) end
      if f.hp <= 0 or not f.bombed then Game.kill(g, f) end
    end
  end
end

return F
