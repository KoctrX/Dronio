-- The last boss, level 4-4: the twin, a big machine that turns too. On the ground only a bomb helps, then it limps in the
-- air and a UGV can shoot it; three hits a round, three rounds, after each it flies high and drops bombs.
-- Then twin2.lua and twin3.lua.
-- In the level: { "twin", from, to }. Needs foes4.lua.
local Game, F = ...
local GROUND = Game.GROUND
local max, min, abs = math.max, math.min, math.abs

local TWIN = { v = { 25, 32, 40 }, ram = 55, sight = 125, blind = 18, pause = { 2.4, 2.1, 1.7 }, dmg = 40, low = 15,
  climb = 40, high = 20, limp = GROUND - 9, land = GROUND - 7, up = 6.5, away = 2, drop = 1.5, g = 60, bomb = 30 }
Game.POINTS.twin = 2000 -- for each phase
F.KINDS.twin = {
  hp = 9, rounds = 0, more = 2, armor = true, fly = true, y = TWIN.land, rx = 16, ry = 8, reach = 200, open = 0, shots = 0, ax = -1, ay = 0, up = 0, cool = 1.5,
  bombed = function(f) if not f.air then f.open, f.shots, f.air = F.OPEN, 0, true end end,
}

function F.act.twin(g, f, dt)
  local round = f.rounds + 1
  local dx = g.x + g.w / 2 - f.x
  -- a round is over: up; it was too slow: down again
  if f.air and f.armor and f.up <= 0 and f.y > TWIN.limp - 1 and f.rounds > (f.done or 0) then f.done, f.up, f.cool = f.rounds, TWIN.up, TWIN.drop end
  f.up = f.up - dt
  local to = f.open > 0 and TWIN.limp or f.up > 0 and TWIN.high or TWIN.land
  local by = TWIN.climb * dt
  f.y = f.y + max(-by, min(by, to - f.y))
  if f.air and f.armor and f.up <= 0 and f.y > TWIN.land - 1 then f.air, f.cool = nil, 1 end
  F.shove(g, f, 13, 5, TWIN.dmg)
  if g.dead > 0 or abs(dx) > TWIN.sight then return end

  local v = TWIN.v[round]
  if f.open > 0 then v, f.dir = 10, dx > 0 and -1 or 1 -- limps away
  elseif f.up > 0 then
    f.dir = dx > 0 and 1 or -1 -- climbs, hunts, drops bombs; at the end goes away, not to land on anybody
    if f.up < TWIN.away then f.dir = -f.dir elseif abs(dx) < 4 or f.y > TWIN.high + 8 then v = 0 end
  elseif round > 2 and g.form == "ugv" and dx * f.dir > 0 then v = TWIN.ram end
  f.x = f.x + f.dir * v * dt
  if f.x < f.start then f.x, f.dir = f.start, 1 elseif f.x > f.stop then f.x, f.dir = f.stop, -1 end
  if f.open > 0 then return end

  local dir = f.dir
  if f.air then
    f.cool = f.cool - dt
    if f.up > TWIN.away and f.cool <= 0 and g.safe <= 0 and abs(dx) < 24 then
      f.cool = TWIN.drop
      g.shells[#g.shells + 1] = { x = f.x, y = f.y + 8, vx = 0, vy = 0, g = TWIN.g, dmg = TWIN.bomb, from = f, at = "any" }
    end
  elseif g.form == "drone" then
    g.alarm = true
    F.burst(g, f, dt, f.x, f.y - 6, TWIN.pause[round], abs(dx) > TWIN.blind) -- it can not shoot straight up
  else
    f.cool, f.shots = f.cool - dt, 0
    if f.cool <= 0 and g.safe <= 0 then
      f.cool = TWIN.pause[round]
      g.shells[#g.shells + 1] = { x = f.x + (dx > 0 and 18 or -18), y = F.BARREL, vx = dx > 0 and 120 or -120, vy = 0, g = 0, dmg = TWIN.low, from = f, at = "ugv" }
    end
  end
  f.dir = dir
end
