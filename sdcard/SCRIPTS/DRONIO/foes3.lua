-- The river and the port, world 3: barges, sea mines, sea drones, loads on cranes, flak, fiber drones. Adds them to foes.lua.
-- In the level: { "barge", left bank, right bank } first of all, the others stand on it or hit against it; { "seamine", x },
-- { "seadrone", x of the player when it starts, x where it starts }, { "load", x }, { "flak", number of its barge },
-- { "fiber", x of the player when it starts, height }.
-- Compare floats only with < and > (see game.lua).
local Game, F = ...
local GROUND = Game.GROUND
local KINDS, act, POINTS = F.KINDS, F.act, Game.POINTS
local max, min, abs = math.max, math.min, math.abs

local BARGE = { w = 44, h = 6, v = 30, wait = 2 } -- wait = seconds at a bank, the slowest UGV must get off
local SEAMINE, LOAD = 50, 30 -- HP
local SEADRONE = { v = 65, dmg = 45 }
local FLAK = { sight = 90, blind = 12, pause = 2.2, dmg = 20 }
-- lock = px where it stops following, back = px behind the machine where it turns
local FIBER = { v = 65, climb = 10, dive = 45, lock = 60, back = 50, dmg = 40 }

POINTS.seamine, POINTS.seadrone, POINTS.flak, POINTS.fiber = 50, 75, 100, 100
KINDS.barge = { hp = 1 }
KINDS.seamine = { hp = 1, fly = true, y = GROUND - 6, rx = 7, ry = 8 }
KINDS.seadrone = { hp = 1, fly = false, y = GROUND - 7, rx = 9, ry = 8 }
KINDS.load = { hp = 1, y = 34 }
KINDS.flak = { hp = 1, fly = true, y = GROUND - 11, rx = 9, ry = 6, armor = true, reach = 110, shots = 0, ax = -1, ay = 0 }
KINDS.fiber = { hp = 1, fly = false, turns = 0, left = 10 }

-- goes from bank to bank and carries the machine that stands on it; its body is one of the solids of the level
function act.barge(g, f, dt)
  local s = f.body
  if not s then
    s = { "barge", f.start, BARGE.w, BARGE.h }
    f.body, f.dir, f.cool = s, 1, BARGE.wait
    g.level.solids[#g.level.solids + 1] = s
  end
  local old = s[2]
  local above = GROUND - s[4] - g.y - g.h -- px between the deck and the machine
  -- it does not leave while a machine is just getting off
  local off = g.vx > 5 and g.x + g.w > f.stop and old >= f.stop - s[3] or g.vx < -5 and g.x < f.start and old <= f.start
  f.cool = f.cool - dt
  if f.cool <= 0 and not (off and above < 1 and g.x + g.w > old and g.x < old + s[3]) then
    local x = old + f.dir * BARGE.v * dt
    if x < f.start then x = f.start elseif x > f.stop - s[3] then x = f.stop - s[3] end
    s[2] = x
    if g.dead <= 0 and g.x + g.w > x and g.x < x + s[3] and above < 1 then
      if above < -0.5 then -- it is in the way, not on the deck
        s[2], f.dir = old, -f.dir
      elseif not Game.hits(g, g.x + x - old, g.y, g.form, g.w, g.h) then g.x = g.x + x - old end
    end
    if x <= f.start and f.dir < 0 or x >= f.stop - s[3] and f.dir > 0 then f.dir, f.cool = -f.dir, BARGE.wait end
  end
  f.x = s[2] + s[3] / 2
end

-- f blows up and hurts a machine near the water that is closer than r
local function blast(g, f, dmg, r)
  f.hp = 0
  Game.boom(g, f.x, f.y, 14)
  if abs(g.x + g.w / 2 - f.x) < r and g.y + g.h > GROUND - 10 then Game.hurt(g, dmg) end
end

-- blows up against a barge, then it hurts who stands there
local function ram(g, f, dmg)
  local what = Game.hits(g, f.x - 5, GROUND - 4, "ugv", 10, 2)
  if what and what[1] == "barge" then blast(g, f, dmg, BARGE.w) end
end

function act.seamine(g, f)
  if abs(g.x - f.x) < LCD_W and not F.touch(g, f, SEAMINE) then ram(g, f, SEAMINE) end
end

function act.seadrone(g, f, dt)
  if not f.fly then
    if g.dead > 0 or g.x < f.start then return end
    f.fly, f.x = true, f.stop
  end
  f.x = f.x + f.dir * SEADRONE.v * dt
  if F.touch(g, f, SEADRONE.dmg) then return end
  ram(g, f, SEADRONE.dmg)
  if f.hp <= 0 then return end
  for _, s in ipairs(g.level.solids) do
    if s[1] == "ditch" and f.x > s[2] and f.x < s[2] + s[3] then return end
  end
  blast(g, f, SEADRONE.dmg, 24) -- the bank
end

-- something heavy, w and h = half of its size: hurts and pushes away
function F.shove(g, f, w, h, dmg)
  local dx = g.x + g.w / 2 - f.x
  if g.dead > 0 or g.calm > 0 or abs(dx) > g.w / 2 + w or abs(g.y + g.h / 2 - f.y) > g.h / 2 + h then return end
  Game.hurt(g, dmg)
  g.calm, g.vx = 1, dx > 0 and 60 or -60
end

-- hangs on a crane, goes up and down
function act.load(g, f)
  f.x, f.y = f.start + math.sin(g.t * 0.9) * 4, 34 - 14 * math.cos(g.t * 1.3 + f.start)
  F.shove(g, f, 9, 5, LOAD)
end

function act.flak(g, f, dt)
  f.x = g.foes[f.start].x
  F.shove(g, f, 7, 4, FLAK.dmg)
  local dx, dy = g.x + g.w / 2 - f.x, g.y + g.h / 2 - f.y
  local sees = g.form == "drone" and g.dead <= 0 and dx * dx + dy * dy < FLAK.sight * FLAK.sight
  if sees then g.alarm = true end
  F.burst(g, f, dt, f.x + f.dir * 6, f.y - 3, FLAK.pause, sees and abs(dx) > FLAK.blind) -- it can not shoot straight up
end

-- follows the machine, but not when it is near (see fpv in foes1.lua); a miss = it turns and comes back
function act.fiber(g, f, dt)
  if not F.started(g, f, f.stop) then return end
  local ugv = g.form == "ugv"
  local ahead = (g.x + g.w / 2 - f.x) * f.dir
  if ugv or ahead > FIBER.lock then
    local by = (ugv and FIBER.dive or FIBER.climb) * dt
    f.y = f.y + max(-by, min(by, (ugv and g.y + g.h - 7 or g.y + g.h / 2) - f.y))
  end
  f.x, f.left = f.x + f.dir * FIBER.v * dt, f.left - dt
  if ahead > 0 then g.alarm = true end
  if F.touch(g, f, FIBER.dmg) then return end
  F.crash(g, f)
  if ahead < -FIBER.back then f.dir, f.turns = -f.dir, f.turns + 1 end
  if f.turns > 2 or f.left < 0 then f.hp = 0 end -- the end of the fiber
end
