-- Rules and physics of Dronio. No drawing here: draw.lua reads the state that new() returns.
-- B&W radios have no "table" library, so no table.insert / table.remove.
-- The Lua of EdgeTX 2.11 and 2.12 rounds a float down when == or ~= compares it with an integer:
-- 0.45 == 0 is true there. Compare floats only with < and >.
local M = { TOP = 9, GROUND = 60 } -- playfield; the HUD is above TOP
local TOP, GROUND = M.TOP, M.GROUND

-- fx, fy = flying speed, drive = ground speed (px/s), k = how fast the speed follows the stick
M.stats = {
  BEE = { fx = 70, fy = 50, drive = 45, hp = 100, k = 4 },
  DART = { fx = 90, fy = 55, drive = 60, hp = 80, k = 4 },
  YAGA = { fx = 52, fy = 40, drive = 35, hp = 140, k = 4 },
  STORK = { fx = 82, fy = 45, drive = 45, hp = 100, k = 2.5 },
}
M.STOCK = 3 -- drones and UGVs at the start, and the most one can have
M.POINTS = { coin = 10, mine = 50, gun = 100 } -- the files of the foes add theirs
M.MORPH = 0.5 -- seconds to turn into the other form
local GRAVITY = 200
-- parts of the top speed: slower than TOUCH is harmless, faster than BREAK kills. TOUCH must stay above
-- the speed gained in one frame, otherwise leaning on a wall costs HP
local TOUCH, BREAK = 0.3, 0.6
local LANDING = 35 -- px/s
local FACE = 0.2 -- of the stick: a released stick swings past the middle, that must not turn the machine back
local DRONE_BUMP, UGV_BUMP, UGV_BUMP_SPEED = 15, 5, 20
local BUMP_PAUSE, SAFE_TIME, DEAD_TIME = 0.5, 1.5, 0.9 -- seconds

local BOMB = { pause = 1.5, g = 120, blast = 9 }
local BULLET = { pause = 0.6, speed = 160, range = 70 }

-- air defence: a slow shell far away can be dodged, the burst near the gun can not
M.FAR, M.NEAR = 80, 45 -- px to the middle of the drone
M.GUN_HP = 3
local FAR_SHOT = { v = 60, g = 20, pause = 1.4, dmg = 25 }
local NEAR_SHOT = { v = 220, g = 0, pause = 0.1, dmg = 34 }
local GUN_W, GUN_H, MUZZLE = 20, 10, GROUND - 10

local floor, max, min, abs = math.floor, math.max, math.min, math.abs

-- keeps the items for which f(item) is true
local function filter(list, f)
  local n = 0
  for i = 1, #list do
    local v = list[i]
    list[i] = nil
    if f(v) then n = n + 1; list[n] = v end
  end
end

-- level.solids: { kind, x, w, h }, what each kind stops:
-- net: drones, the full height; tree: drones, only the crown; wire: drones, only at the height s[4];
-- hill, bags, house: everything, on the roof of a house one can land and drive; barge: like a house, but moves;
-- bridge: a deck at the height s[4], one can drive on it and fly under it;
-- wall: everything but the hole between the heights s[4] and s[5]; arch: a house over a passage for UGVs;
-- ditch: nothing, but a UGV falls into it (see ground())
local CROWN = { 27, 41 } -- y of the crown
M.CROWN = CROWN
M.PASSAGE = 17 -- height of the passage under an arch

-- height of a hill at px, steep on both sides
function M.hill(s, px)
  return s[4] * max(0, min(1, min(px - s[2], s[2] + s[3] - px) / (s[4] * 0.5)))
end

-- for a box that is somewhere between the left and the right end of s
local function touches(s, x, y, w, h, form)
  local kind = s[1]
  if kind == "ditch" then return false end
  if kind == "net" then return form == "drone" end
  if kind == "arch" then return form == "drone" or y < GROUND - M.PASSAGE end
  if kind == "bridge" then return y + h > GROUND - s[4] and y < GROUND - s[4] + 4 end
  if kind == "wall" then return y < s[4] or y + h > s[5] end
  if kind == "wire" then return form == "drone" and y < s[4] + 2 and y + h > s[4] end
  if kind == "tree" then return form == "drone" and y < CROWN[2] and y + h > CROWN[1] end
  if kind == "hill" then
    local mid = s[2] + s[3] / 2
    return y + h > GROUND - M.hill(s, max(x, min(mid, x + w)))
  end
  return y + h > GROUND - s[4]
end

-- guns and foes that stand in the way; a flying foe has no w, base = the roof it stands on
local function body(list, x, y, w, h)
  for _, u in ipairs(list) do
    local base = u.base or GROUND
    if u.hp > 0 and u.w and abs(x + w / 2 - u.x) < (w + u.w) / 2 and y + h > base - u.h and y < base then return u end
  end
end

-- what a box at x, y runs into: "edge", "ground", a solid, a gun, a foe or nil
local function hits(g, x, y, form, w, h)
  if x < 0 or x + w > g.edge or y < TOP then return "edge" end
  if y + h > GROUND then return "ground" end
  for _, s in ipairs(g.level.solids) do
    if x < s[2] + s[3] and x + w > s[2] and touches(s, x, y, w, h, form) then return s end
  end
  return body(g.guns, x, y, w, h) or body(g.foes, x, y, w, h)
end
M.hits = hits

-- what goes on into the next level
function M.carry(g)
  return { hp = g.hp, drone = g.drone, ugv = g.ugv, score = g.score, allTime = g.allTime + g.t,
    allLost = g.allLost + g.lost, allCoins = g.allCoins + g.coins, allTotal = g.allTotal + #g.coinx }
end

-- loads the foes of this level and forgets those of the level before, the radio has little memory
local loaded
local function loadFoes(level)
  local files = level.foes and "foes " .. (level.with or "foes1")
  if files == loaded then return end
  loaded, M.foes = files, nil
  for name in string.gmatch(files or "", "%S+") do
    M.foes = assert(loadScript("/SCRIPTS/DRONIO/" .. name .. ".lua"))(M, M.foes) or M.foes
  end
end

-- frees the foes, nothing of them is needed in the menus
function M.forget() loadFoes({}) end

function M.new(char, level, carry)
  loadFoes(level)
  local g = {
    char = char, stat = M.stats[char.name], level = level, state = "play", t = 0, lost = 0,
    form = "drone", x = 5, vx = 0, vy = 0,
    -- one hitbox for both forms, so turning into the other form does not move it
    w = max(char.drone.w, char.ugv.w), h = max(char.drone.h, char.ugv.h),
    drone = M.STOCK, ugv = level.ugv or M.STOCK, -- stock
    face = 1, roll = 0, rotor = 0, morph = 0, denied = 0,
    calm = 0, safe = 0, dead = 0, cool = 0, -- seconds left: no bump damage, no damage at all, wreck, next shot
    bombs = {}, bullets = {}, shells = {}, booms = {}, mines = {}, guns = {}, cards = {},
    score = 0, coins = 0, coinx = {}, coiny = {}, locked = 0, -- coinx is false when the coin is taken
    allTime = 0, allLost = 0, allCoins = 0, allTotal = 0, -- of the levels before this one
    foes = level.foes and M.foes.new(level.foes) or {},
  }
  g.y, g.hp = GROUND - g.h, g.stat.hp
  for k, v in pairs(carry or {}) do g[k] = v end
  for _, f in ipairs(g.foes) do if f.open then g.boss = f end end
  g.edge = g.boss and level.arena or level.w -- the world ends here, for the camera too; it opens when the boss is gone
  for _, c in ipairs(level.coins or {}) do -- x and y of the first one, how many
    for i = 0, c[3] - 1 do g.coinx[#g.coinx + 1], g.coiny[#g.coiny + 1] = c[1] + i * 9, c[2] end
  end
  for i, x in ipairs(level.mines) do g.mines[i] = { x = x } end
  for i, x in ipairs(level.guns) do g.guns[i] = { kind = "gun", x = x, w = GUN_W, h = GUN_H, hp = M.GUN_HP, cool = 0, ax = -1, ay = 0, hit = 0 } end
  for i, c in ipairs(level.cards) do g.cards[i] = { kind = c[1], x = c[2], y = c[3] or GROUND } end
  return g
end

local function boom(g, x, y, size) g.booms[#g.booms + 1] = { x = x, y = y, t = 0, size = size } end

local function kill(g, u)
  u.hp = 0
  g.score = g.score + M.POINTS[u.kind]
  boom(g, u.x, u.w and (u.base or GROUND) - u.h // 2 or u.y, max(16, u.w or 0))
end

local function die(g)
  boom(g, g.x + g.w / 2, g.y + g.h / 2, 14)
  g.hp, g.dead, g.morph, g.lost = 0, DEAD_TIME, 0, g.lost + 1
  g[g.form] = g[g.form] - 1
end

local function hurt(g, n)
  if g.safe > 0 or g.dead > 0 then return end
  g.hp = g.hp - n
  if g.hp <= 0 then die(g) end
end

M.boom, M.kill, M.hurt = boom, kill, hurt

local function respawn(g)
  if g.drone == 0 or g.ugv == 0 then g.state = "fail" return end
  local x = 5
  for _, s in ipairs(g.level.safe) do if s <= g.x then x = s end end
  g.x, g.y, g.vx, g.vy = x, GROUND - g.h, 0, 0
  g.hp, g.safe, g.calm, g.face = g.stat.hp, SAFE_TIME, 0, 1
  g.bombs, g.bullets, g.shells = {}, {}, {}
end

-- v = speed into the obstacle, top = the most it could be; returns the speed after the bump
local function bump(g, what, v, top)
  local speed = abs(v)
  if what == "edge" then return 0 end
  if g.form == "drone" then
    if speed < top * TOUCH then return 0 end
    if speed >= top * BREAK then hurt(g, 1000)
    elseif g.calm <= 0 then hurt(g, DRONE_BUMP); g.calm = BUMP_PAUSE end
    return -v * 0.6
  end
  if speed < UGV_BUMP_SPEED then return 0 end
  if g.calm <= 0 then hurt(g, UGV_BUMP); g.calm = BUMP_PAUSE end
  return -v * 0.4
end

-- moves in steps of at most 1 px, returns what was hit
local function move(g, dx, dy)
  local n = math.ceil(max(abs(dx), abs(dy)))
  for _ = 1, n do
    local what = hits(g, g.x + dx / n, g.y + dy / n, g.form, g.w, g.h)
    if what then return what end
    g.x, g.y = g.x + dx / n, g.y + dy / n
  end
end

local function drive(g, inp, dt)
  local s = g.stat
  local k, fromX = min(1, s.k * dt), g.x
  local ail, thr = inp.ail, inp.thr
  if g.jam then -- near a jammer a drone hears the sticks badly and sways
    k, ail, thr = k * 0.4, ail * 0.7, thr * 0.7 + math.sin(g.t * 3) * 0.8
  end
  if abs(inp.ail) > FACE then g.face = inp.ail > 0 and 1 or -1 end
  if g.form == "drone" then
    g.vx = g.vx + (ail * s.fx - g.vx) * k
    g.vy = g.vy + (-thr * s.fy - g.vy) * k
  else
    g.vx = g.vx + (inp.ail * s.drive - g.vx) * k
    g.vy = g.vy + GRAVITY * dt
  end
  local what = move(g, g.vx * dt, 0)
  if what then g.vx = bump(g, what, g.vx, s.fx) end
  if g.dead > 0 then return end

  what = move(g, 0, g.vy * dt)
  if what and g.vy > 0 then -- landed on something
    if g.form == "drone" and g.vy > LANDING and g.calm <= 0 then hurt(g, DRONE_BUMP); g.calm = BUMP_PAUSE end
    -- the last part of a pixel, so that nothing hangs above the ground
    if what == "ground" then g.y = GROUND - g.h
    elseif what[1] == "house" or what[1] == "barge" or what[1] == "bridge" then g.y = GROUND - what[4] - g.h end
    g.vy = 0
  elseif what then
    g.vy = bump(g, what, g.vy, s.fy)
  end
  g.roll = g.roll + (g.x - fromX) * g.face
  g.rotor = g.rotor + dt
end

local function turn(g, inp, dt)
  local other = g.form == "drone" and "ugv" or "drone"
  local before = g.morph
  local idle = before <= 0
  if idle and not inp.morph then return end
  -- no room for the other form, for example a drone inside a net
  if (idle or before > M.MORPH / 2) and hits(g, g.x, g.y, other, g.w, g.h) then
    g.morph, g.denied = 0, 1
    return
  end
  if idle then g.morph = M.MORPH return end
  g.morph = max(0, before - dt)
  if before > M.MORPH / 2 and g.morph <= M.MORPH / 2 then g.form = other end
end

local function shoot(g, inp)
  if not inp.fire or g.cool > 0 or g.morph > 0 then return end
  if g.form == "drone" then
    g.cool = BOMB.pause
    g.bombs[#g.bombs + 1] = { x = g.x + g.w / 2, y = g.y + g.h, vx = g.vx / 2, vy = max(0, g.vy / 2) }
  else
    g.cool = BULLET.pause
    g.bullets[#g.bullets + 1] = { x = g.x + g.w / 2 + g.face * g.w / 2, y = g.y + g.h - 7, dir = g.face, way = 0 }
  end
end

-- moves p by vx, vy in short steps until stop(p) says so; returns true when stopped
local function fly(p, dt, stop)
  local n = math.ceil(max(abs(p.vx), abs(p.vy)) * dt / 2)
  for _ = 1, n do
    p.x, p.y = p.x + p.vx * dt / n, p.y + p.vy * dt / n
    if stop(p) then return true end
  end
end

-- the functions are made only when there is something to move: every new one is garbage, the radio has little memory
local function weapons(g, dt)
  if #g.bombs > 0 then filter(g.bombs, function(b)
    b.vy = b.vy + BOMB.g * dt
    -- a bomb is stopped by all that stops a drone
    if not fly(b, dt, function(p) return hits(g, p.x - 1, p.y - 1, "drone", 2, 2) or #g.foes > 0 and M.foes.at(g, p.x, p.y) end) then return true end
    boom(g, b.x, b.y, BOMB.blast)
    if b.y > GROUND - BOMB.blast then
      for _, m in ipairs(g.mines) do
        if not m.gone and abs(m.x - b.x) <= BOMB.blast then
          m.gone = true
          g.score = g.score + M.POINTS.mine
          boom(g, m.x, GROUND - 2, 12)
        end
      end
    end
    if #g.foes > 0 then M.foes.bomb(g, b.x, b.y, BOMB.blast) end
  end) end

  if #g.bullets > 0 then filter(g.bullets, function(b)
    b.vx, b.vy = b.dir * BULLET.speed, 0
    b.way = b.way + BULLET.speed * dt
    local what
    fly(b, dt, function(p) 
      what = hits(g, p.x, p.y, "ugv", 1, 1) or #g.foes > 0 and M.foes.at(g, p.x, p.y)
      return what
    end)
    if not what then return b.way < BULLET.range end
    if type(what) == "table" and what.hp and not what.armor then
      what.hp, what.hit = what.hp - 1, 0.2
      if what.hp <= 0 then kill(g, what) end
    end
    boom(g, b.x, b.y, 4)
  end) end
end

-- vx, vy of a shell from x, y at the place where the drone will be when the shell gets there
local function aim(g, x, y, s)
  local dx, cy = g.x + g.w / 2 - x, g.y + g.h / 2
  local t, tx, ty = math.sqrt(dx * dx + (cy - y) ^ 2) / s.v, nil, nil
  for _ = 1, 3 do
    tx = dx + g.vx * t
    ty = max(TOP + g.h / 2, min(GROUND - g.h / 2, cy + g.vy * t)) - y
    t = max(0.02, math.sqrt(tx * tx + ty * ty) / s.v)
  end
  return tx / t, ty / t - s.g * t / 2
end
M.aim = aim

local function guns(g, dt)
  local cx, cy = g.x + g.w / 2, g.y + g.h / 2
  g.alarm = false
  for _, u in ipairs(g.guns) do
    u.hit = max(0, u.hit - dt)
    local dx, dy = cx - u.x, cy - MUZZLE
    local d = math.sqrt(dx * dx + dy * dy)
    if u.hp > 0 and d < M.FAR and g.form == "drone" and g.dead <= 0 then
      g.alarm = true
      local near = d < M.NEAR
      local s = near and NEAR_SHOT or FAR_SHOT
      local vx, vy = aim(g, u.x, MUZZLE, s)
      local v = max(1, math.sqrt(vx * vx + vy * vy))
      u.ax, u.ay = vx / v, vy / v -- the barrel
      -- coming near ends the long pause of the far shot, otherwise a fast drone slips through
      u.cool = min(u.cool - dt, s.pause)
      if u.cool <= 0 and g.safe <= 0 then
        u.cool = s.pause
        g.shells[#g.shells + 1] = { x = u.x, y = MUZZLE, vx = vx, vy = vy, g = s.g, dmg = s.dmg, from = u, fast = near }
      end
    end
  end

  if #g.shells > 0 then filter(g.shells, function(b)
    b.vy = b.vy + b.g * dt
    local hit
    local stopped = fly(b, dt, function(p)
      if (b.at == "any" or g.form == (b.at or "drone")) and g.dead <= 0 and p.x > g.x - 1 and p.x < g.x + g.w + 1
        and p.y > g.y - 1 and p.y < g.y + g.h + 1 then
        hit = true
        return true
      end
      -- hills and bags give cover; "ugv" because nets and tree crowns do not
      local what = hits(g, p.x, p.y, "ugv", 1, 1)
      return what and what ~= b.from and not (what == "edge" and p.y < TOP)
    end)
    if hit then hurt(g, b.dmg) end
    if stopped then boom(g, b.x, b.y, 5) end
    return not stopped and abs(b.x - b.from.x) < (b.from.reach or M.FAR + 30)
  end) end
end

-- a card adds a machine, or heals when there is no place for one; returns true when it was of use
local function take(g, kind)
  if kind ~= "fix" and g[kind] < M.STOCK then g[kind] = g[kind] + 1 return true end
  if g.hp >= g.stat.hp then return false end
  g.hp = min(g.stat.hp, g.hp + (kind == "fix" and g.stat.hp // 2 or g.stat.hp))
  return true
end

local OPENS = 120 -- px/s the way on opens after a boss

local function ground(g, dt)
  local cx = g.x + g.w / 2
  local low = g.y + g.h >= GROUND - 1
  for _, m in ipairs(g.mines) do
    if low and not m.gone and g.safe <= 0 and abs(m.x - cx) < g.w / 2 then
      m.gone = true
      boom(g, m.x, GROUND - 2, 12)
      hurt(g, 1000)
      return
    end
  end
  for _, c in ipairs(g.cards) do
    if not c.gone and abs(c.x - cx) < g.w / 2 + 4 and g.y + g.h > c.y - 14 and g.y < c.y then c.gone = take(g, c.kind) end
  end
  for i, x in ipairs(g.coinx) do
    if x and abs(x - cx) < g.w / 2 + 3 and g.coiny[i] > g.y - 3 and g.coiny[i] < g.y + g.h + 3 then
      g.coinx[i], g.coins, g.score = false, g.coins + 1, g.score + M.POINTS.coin
    end
  end
  if low and g.form == "ugv" then
    for _, s in ipairs(g.level.solids) do
      if s[1] == "ditch" and cx > s[2] and cx < s[2] + s[3] then return die(g) end
    end
  end
  if g.boss and g.boss.hp > 0 then
    if cx >= min(g.level.finish, g.edge - g.w / 2 - 1) then g.locked = 1 end
  else
    g.edge = min(g.level.w, g.edge + OPENS * dt)
    if cx >= g.level.finish then g.state = "win" end -- at any height
  end
end

local TIMERS = { "calm", "safe", "cool", "denied", "locked" }

-- inp: ail, thr = -1..1, morph = pressed now, fire = held; dt in seconds
function M.update(g, inp, dt)
  g.t = g.t + dt
  for _, n in ipairs(TIMERS) do g[n] = max(0, g[n] - dt) end
  if #g.booms > 0 then filter(g.booms, function(b) b.t = b.t + dt return b.t < 0.4 end) end
  if g.dead > 0 then
    g.dead = g.dead - dt
    if g.dead <= 0 then respawn(g) end
  else
    turn(g, inp, dt)
    drive(g, inp, dt)
    if g.dead <= 0 then shoot(g, inp); ground(g, dt) end
  end
  weapons(g, dt)
  guns(g, dt)
  if #g.foes > 0 then M.foes.update(g, dt) end
end

return M
