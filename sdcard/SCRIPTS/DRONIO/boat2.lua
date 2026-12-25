-- Phase 2 of the gunboat: it sinks and comes back as a submarine. Under water nothing hurts it, bubbles show where it is;
-- up it shoots, any bomb makes it stay there, then a UGV shoots from the bank. Two rounds.
local Game, F, g, f = ...
local GROUND = Game.GROUND
local max, min, abs = math.max, math.min, math.abs

-- calm = seconds it waits where it will come up, dive = of going down or up
local SUB = { v = 50, under = { 3, 2.4 }, calm = 1, up = { 4.5, 3.8 }, dive = 0.8, sight = 140, blind = 16, pause = { 1.3, 1 },
  shell = { v = 80, g = 20 }, dmg = 40, hit = 25, low = 15 }
-- deep = 0..1, under = goes down or is there, left = seconds until it comes up or goes down
f.hp, f.fly, f.y, f.deep, f.under, f.left = 6, nil, GROUND - 7, 0, true, SUB.under[1]
f.bombed = function(f) if not f.under then f.open = F.OPEN end end
g.text = "A SUBMARINE! BOMB IT"
g.cards[#g.cards + 1] = { kind = "fix", x = f.start - 45, y = GROUND }

function F.act.boat(g, f, dt)
  if (f.born or 0) > 3 then f.deep = (5 - f.born) / 2 return end -- the boat sinks
  f.deep = max(0, min(1, f.deep + (f.under and dt or -dt) / SUB.dive))
  f.fly = f.deep < 0.5 or nil -- nil = nothing can hit it
  local cx, round = g.x + g.w / 2, f.rounds + 1
  local dx = cx - f.x
  if f.open > 0 then f.left = 0 end -- goes down as soon as it can
  if f.fly then F.shove(g, f, 20, 5, SUB.dmg) end
  if f.open > 0 or g.dead > 0 or abs(dx) > SUB.sight then return end
  f.left = f.left - dt
  if f.under then
    if f.left <= 0 then f.under, f.left, f.cool = false, SUB.up[round], SUB.dive + 0.4
    elseif f.left > SUB.calm then -- to the UGV, but away from the drone
      local to = max(f.start, min(f.stop, cx))
      if g.form == "drone" then to = cx < (f.start + f.stop) / 2 and f.stop or f.start end
      local by = SUB.v * dt
      if abs(to - f.x) > 1 then f.dir = to > f.x and 1 or -1 end
      f.x = f.x + max(-by, min(by, to - f.x))
    end
    return
  end
  if f.left <= 0 then f.under, f.left = true, SUB.under[round] return end
  f.cool, f.dir = f.cool - dt, dx > 0 and 1 or -1
  local drone = g.form == "drone"
  if drone then g.alarm = true end
  if f.cool > 0 or g.safe > 0 or drone and abs(dx) < SUB.blind then return end -- it can not shoot straight up
  f.cool = SUB.pause[round]
  local shell = { x = f.x, y = GROUND - 14, g = SUB.shell.g, dmg = SUB.hit, from = f }
  if drone then shell.vx, shell.vy = Game.aim(g, shell.x, shell.y, SUB.shell)
  else shell.x, shell.y, shell.vx, shell.vy, shell.g, shell.dmg, shell.at = f.x + f.dir * 24, F.BARREL, f.dir * 120, 0, 0, SUB.low, "ugv" end
  g.shells[#g.shells + 1] = shell
end
