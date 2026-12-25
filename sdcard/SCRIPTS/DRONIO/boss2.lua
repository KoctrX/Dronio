-- The boss of level 2-4: a helicopter. A bomb from above makes it sink, then a UGV can shoot it;
-- three hits a round, four rounds. In the level: { "heli", from, to }.
local Game, F = ...
local GROUND = Game.GROUND
local max, min, abs = math.max, math.min, math.abs

local HELI = { high = 36, low = 50, climb = 40, v = { 35, 40, 45, 52 }, sight = 125, blind = 20, pause = { 2.2, 2, 1.7, 1.4 }, dmg = 40, launch = 7 }
Game.POINTS.heli = 2000
F.KINDS.heli = {
  hp = 12, rounds = 0, armor = true, fly = true, y = HELI.high, rx = 17, ry = 8, reach = 200, open = 0, launch = 4,
  shots = 0, ax = -1, ay = 0, bombed = function(f) f.open, f.shots = F.OPEN, 0 end,
}

function F.act.heli(g, f, dt)
  local by = HELI.climb * dt
  f.y = f.y + max(-by, min(by, (f.armor and HELI.high or HELI.low) - f.y))
  local dx, dy = g.x + g.w / 2 - f.x, g.y + g.h / 2 - f.y
  if not f.armor or g.dead > 0 or abs(dx) > HELI.sight then return end
  local round = f.rounds + 1
  f.x = f.x + f.dir * HELI.v[round] * dt
  if f.x < f.start then f.dir = 1 elseif f.x > f.stop then f.dir = -1 end
  local dir = f.dir
  if g.form == "drone" then
    g.alarm = true
    if g.calm <= 0 and abs(dx) < g.w / 2 + 14 and abs(dy) < g.h / 2 + 6 then
      Game.hurt(g, HELI.dmg)
      g.calm, g.vx = 1, dx > 0 and 60 or -60
    end
  end
  -- it can not shoot straight up
  F.burst(g, f, dt, f.x, f.y + 6, HELI.pause[round], g.form == "ugv" or abs(dx) > HELI.blind)
  f.dir = dir
  f.launch = f.launch - dt
  if round > 1 and f.launch <= 0 and abs(dx) > 45 then
    f.launch = HELI.launch
    local c = f.child
    if not c then
      c = { kind = "kam", hit = 0 }
      f.child = c
      g.foes[#g.foes + 1] = c
    end
    c.hp, c.fly, c.dir, c.x, c.y = 1, true, dx > 0 and 1 or -1, f.x, GROUND - 5
  end
end
