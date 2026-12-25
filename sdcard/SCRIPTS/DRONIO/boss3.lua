-- The boss of level 3-4: a gunboat. A bomb in its stern stops the motor, then a UGV shoots from the bank;
-- three hits a round, three rounds, then boat2.lua. In the level: { "boat", from, to } = the middle of it, 26 px from the banks.
local Game, F = ...
local GROUND = Game.GROUND
local abs = math.abs

local BOAT = { v = { 25, 32, 42 }, sight = 125, blind = 16, pause = { 2.2, 2, 1.5 }, dmg = 40, low = 15, launch = 7 }
Game.POINTS.boat = 2000 -- for each phase
F.KINDS.boat = {
  hp = 9, rounds = 0, more = 1, armor = true, fly = true, y = GROUND - 8, rx = 22, ry = 8, reach = 200, open = 0, launch = 3,
  shots = 0, ax = -1, ay = 0,
  -- the last two: when the motor works again it waits a moment, so that the UGV can get away
  bombed = function(f, x) if (x - f.x) * f.dir < -4 then f.open, f.shots, f.cool, f.launch = F.OPEN, 0, 1.5, 3 end end,
}

function F.act.boat(g, f, dt)
  F.shove(g, f, 20, 5, BOAT.dmg)
  local dx = g.x + g.w / 2 - f.x
  if not f.armor or g.dead > 0 or abs(dx) > BOAT.sight then return end
  local round = f.rounds + 1
  f.x = f.x + f.dir * BOAT.v[round] * dt
  if f.x < f.start then f.dir = 1 elseif f.x > f.stop then f.dir = -1 end
  local dir, to = f.dir, dx > 0 and 1 or -1
  if g.form == "drone" then
    g.alarm = true
    F.burst(g, f, dt, f.x, f.y - 5, BOAT.pause[round], abs(dx) > BOAT.blind) -- it can not shoot straight up
    f.dir = dir
  else
    f.cool, f.shots = f.cool - dt, 0
    if f.cool <= 0 and g.safe <= 0 then
      f.cool = BOAT.pause[round]
      g.shells[#g.shells + 1] = { x = f.x + to * 24, y = F.BARREL, vx = to * 120, vy = 0, g = 0, dmg = BOAT.low, from = f, at = "ugv" }
    end
  end
  f.launch = f.launch - dt
  if round > 1 and f.launch <= 0 then
    f.launch = BOAT.launch
    local c = f.child
    if not c then
      c = { kind = "seadrone", hit = 0 }
      for k, v in pairs(F.KINDS.seadrone) do c[k] = v end
      f.child = c
      g.foes[#g.foes + 1] = c
    end
    c.hp, c.fly, c.dir, c.x = 1, true, to, f.x + to * 24
  end
end
