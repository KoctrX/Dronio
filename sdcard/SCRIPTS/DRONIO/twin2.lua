-- Phase 2 of the twin: there are two of them. The UGV: only bombs hurt it; the drone: it throws bombs, then it comes down to where
-- bullets reach it. Only one of them attacks at a time. The boss itself is nowhere, its HP is that of both.
local Game, F, g, f = ...
local GROUND = Game.GROUND
local max, min, abs = math.max, math.min, math.abs

local V, HIGH, LOW = 30, 5, 4 -- px/s, seconds the drone is up, down
local HALF = { ram = 30, low = 15, pause = 2.2, blind = 18, drop = 1.7, g = 60, bomb = 30, climb = 45, near = 48, far = 70 }

Game.POINTS.half = 1000
local function half(y, armor)
  local h = { kind = "half", hp = 3, hit = 0, x = f.x, y = y, dir = -1, armor = armor, fly = true, rx = 16, ry = 8, reach = 200,
    shots = 0, ax = -1, ay = 0, cool = 1.5, up = 0, bombed = function(h) h.hp, h.hit = h.hp - 1, 0.4 end }
  g.foes[#g.foes + 1] = h
  return h
end
local car, wing = half(GROUND - 7, true), half(GROUND - 9)
wing.air, wing.up = true, HIGH
f.hp, f.fly = 6, nil
g.text = "BOMB THE UGV, SHOOT DRONE"
g.cards[#g.cards + 1] = { kind = "fix", x = f.start - 15, y = GROUND }

local function go(h, v, dt)
  h.x = h.x + h.dir * v * dt
  if h.x < f.start then h.x, h.dir = f.start, 1 elseif h.x > f.stop then h.x, h.dir = f.stop, -1 end
end

local function shoot(g, h, dx, dt)
  if g.form == "drone" then
    local dir = h.dir
    g.alarm = true
    F.burst(g, h, dt, h.x, h.y - 6, HALF.pause, abs(dx) > HALF.blind) -- it can not shoot straight up
    h.dir = dir
    return
  end
  h.cool, h.shots = h.cool - dt, 0
  if h.cool > 0 or g.safe > 0 then return end
  h.cool = HALF.pause
  local to = dx > 0 and 1 or -1
  g.shells[#g.shells + 1] = { x = h.x + to * 18, y = F.BARREL, vx = to * 120, vy = 0, g = 0, dmg = HALF.low, from = h, at = "ugv" }
end

function F.act.twin(g, f, dt)
  local cx = g.x + g.w / 2
  f.x, f.hp = cx, car.hp + wing.hp -- near the machine, so its HP is always drawn
  if f.hp <= 0 then return F.next(g, f) end
  if (f.born or 0) > 3 then -- they part
    car.dir, wing.dir = -1, 1
    go(car, 14, dt)
    go(wing, 14, dt)
    return
  end
  local low = wing.hp > 0 and wing.up <= 0
  if car.hp > 0 then
    F.shove(g, car, 13, 5, HALF.ram)
    local dx = cx - car.x
    if low then car.dir = dx > 0 and -1 or 1 end -- does not cover the drone
    if g.dead <= 0 then
      go(car, V, dt)
      if low or wing.hp <= 0 then shoot(g, car, dx, dt) end
    end
  end
  if wing.hp <= 0 or g.dead > 0 then return end
  local dx, drone = cx - wing.x, g.form == "drone"
  F.shove(g, wing, 13, 4, HALF.ram)
  wing.up, wing.aims = wing.up - dt, drone
  if wing.up < -LOW then wing.up, wing.cool = HIGH, 1 end
  local by = HALF.climb * dt
  wing.y = wing.y + max(-by, min(by, (low and GROUND - 9 or drone and 34 or 20) - wing.y))
  wing.dir = dx > 0 and 1 or -1
  if low then
    if abs(dx) < HALF.near then
      wing.dir = -wing.dir
      go(wing, V + 10, dt)
    elseif abs(dx) > HALF.far then go(wing, V + 10, dt) end
    if car.hp <= 0 then shoot(g, wing, dx, dt) end
    return
  end
  if abs(dx) > 4 then go(wing, V, dt) end
  if drone then return shoot(g, wing, dx, dt) end
  wing.cool = wing.cool - dt
  if wing.cool <= 0 and g.safe <= 0 and abs(dx) < 24 and wing.y < 26 then
    wing.cool = HALF.drop
    g.shells[#g.shells + 1] = { x = wing.x, y = wing.y + 8, vx = 0, vy = 0, g = HALF.g, dmg = HALF.bomb, from = wing, at = "any" }
  end
end
