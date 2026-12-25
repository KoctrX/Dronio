-- Phase 3 of the twin: one burning machine that rams. Nothing hurts it until it runs into the bags or the rocks at the end of
-- the arena: a UGV that waits there and flies away in time makes it do that. Then for 4 s everything hurts it. Two rounds.
local Game, F, g, f = ...
local GROUND = Game.GROUND
local max, min, abs = math.max, math.min, math.abs

-- aim = seconds before it goes, far = px it wants to have before that, past = px it goes behind the place it aimed at,
-- wall = px from the end of its way to where it hits the bags
local RAGE = { v = { 85, 100 }, aim = 1, back = 50, far = 110, past = 40, wall = 11, stall = 4, dmg = 45, slow = 30, pause = 1.9, blind = 18 }
f.hp, f.fly, f.y, f.x, f.dir, f.aim, f.cool, f.to = 6, true, GROUND - 8, (f.start + f.stop) / 2, -1, RAGE.aim, 1, nil
f.rx, f.ry = 17, 8
f.bombed = function(f) if f.open > 0 then f.hp, f.hit = f.hp - 1, 0.2 end end
g.text = "LURE IT INTO THE ROCKS!"
g.cards[#g.cards + 1] = { kind = "fix", x = f.start - 15, y = GROUND }

function F.act.twin(g, f, dt)
  if (f.born or 0) > 3 or f.open > 0 then return end
  F.shove(g, f, 14, 3, RAGE.dmg)
  local dx = g.x + g.w / 2 - f.x
  local left, right = f.start - RAGE.wall, f.stop + RAGE.wall
  if f.to then -- on its way
    f.x = f.x + f.dir * RAGE.v[f.rounds + 1] * dt
    if f.x < left or f.x > right then
      f.x, f.to, f.open = max(left, min(right, f.x)), nil, RAGE.stall
      Game.boom(g, f.x + f.dir * 18, GROUND - 8, 14)
    elseif (f.x - f.to) * f.dir > 0 then f.to = nil end
    return
  end
  if g.dead > 0 then f.aim = RAGE.aim return end
  local dir = dx > 0 and 1 or -1
  if g.form == "ugv" and f.x + dx > left - 18 and f.x + dx < right + 18 then -- not when it hides behind the rocks
    f.dir = dir
    if f.aim >= RAGE.aim and abs(dx) < RAGE.far and (dir > 0 and f.x > f.start or dir < 0 and f.x < f.stop) then
      f.x = f.x - dir * RAGE.back * dt -- takes a run
    else
      f.aim = f.aim - dt
      if f.aim <= 0 then f.aim, f.to = RAGE.aim, f.x + dx + dir * RAGE.past end
    end
    return
  end
  f.aim, g.alarm = RAGE.aim, true -- drives about and shoots
  f.x = f.x + f.dir * RAGE.slow * dt
  if f.x < f.start then f.x, f.dir = f.start, 1 elseif f.x > f.stop then f.x, f.dir = f.stop, -1 end
  dir = f.dir
  F.burst(g, f, dt, f.x, f.y - 6, RAGE.pause, abs(dx) > RAGE.blind)
  f.dir = dir
end
