-- The GUIDE of the menu: a small scene that plays itself with the real rules of game.lua.
-- web/test.lua drives level 1 with the same pilot. The endless scene behind the menu is here too.
local M = {}

M.level = {
  w = 540, finish = 500, ugv = 2, -- one UGV less, so that the card has something to refill
  solids = { { "net", 90, 42 } }, mines = { 195 }, guns = { 330 }, cards = { { "ugv", 385 }, { "fix", 435 } },
  coins = { { 40, 30, 4 }, { 96, 54, 4 } },
  safe = { 5 }, hints = {}, bushes = { 40, 160, 270, 420 },
}

-- form, x and y to reach (left top corner), then: what = "bomb" / "gun" with its number n (list = "foes" for those),
-- text = caption, wait = seconds to stay at least
-- left = the left stick alone flies the drone
function M.steps(turn, fire, move, left)
  local up, drive = "THROTTLE = UP / DOWN", move .. " = MOVE"
  local fly = left and "LEFT STICK = MOVE" or drive
  local net, mine, gun = "A NET STOPS DRONES", "A MINE KILLS UGVS", "GUNS SHOOT AT DRONES"
  local bomb, shoot = turn .. " = DRONE  " .. fire .. " = BOMB", turn .. " = UGV  " .. fire .. " = SHOOT"
  return {
    { "drone", 5, 20, text = up, wait = 1.5 }, { "drone", 5, 40, text = up }, { "drone", 5, 22, text = up },
    { "drone", 58, 22, text = fly, wait = 1.8 }, { "drone", 60, 24, text = "COINS GIVE SCORE", wait = 1.5 },
    { "drone", 58, 30, text = net, wait = 2 }, { "drone", 58, 50, text = net },
    { "ugv", 90, text = turn .. " = TURN INTO UGV" }, { "ugv", 150, text = drive }, { "ugv", 156, text = mine, wait = 2 },
    { "drone", 158, 14, text = bomb }, { "drone", 0, 14, what = "bomb", n = 1, text = bomb },
    { "drone", 246, 20, text = gun, wait = 4 }, { "drone", 232, 50, text = gun },
    { "ugv", 268, what = "gun", n = 1, text = shoot, wait = 1.5 },
    { "ugv", 392, text = "CARDS REFILL STOCK", wait = 1 }, { "ugv", 440, text = "THIS ONE REPAIRS HP", wait = 1.5 }, { "ugv", 520, text = "REACH THE PAD" },
  }
end

-- Behind the menu: the last part looks exactly like the first one, PERIOD px earlier, so the jump
-- back is not visible. PERIOD is a multiple of 57, the period of the grass in draw.lua.
local PERIOD, FIRST = 456, 100
M.loopLevel = {
  w = 2000, finish = 1900,
  solids = { { "net", 255, 42 }, { "hill", 425, 40, 20 } }, mines = { 190, 190 + PERIOD }, guns = { 380 }, cards = {},
  safe = { FIRST }, hints = {}, bushes = { 40, 130, 40 + PERIOD, 130 + PERIOD },
}
M.loopSteps = {
  { "drone", 0, 14, what = "bomb", n = 1 }, { "drone", 215, 50 }, { "ugv", 338, what = "gun", n = 1 },
  { "drone", 350, 14 }, { "drone", 900, 14 },
}

function M.loopStart(g) g.x, g.y = FIRST, 14 end

function M.loopBack(g)
  if g.x < FIRST + PERIOD then return end
  g.x, g.step, g.wait = g.x - PERIOD, 1, 0
  g.mines[1].gone, g.guns[1].hp, g.guns[1].ax, g.guns[1].ay = nil, 3, -1, 0
end

-- fills inp for one frame of update(g, inp, dt)
function M.pilot(g, inp, steps, dt)
  g.step, g.wait = g.step or 1, (g.wait or 0) + dt
  local p = steps[g.step]
  inp.ail, inp.thr, inp.morph, inp.fire = 0, 0, false, false
  if not p or g.dead > 0 then return end
  g.text = p.text
  if g.form ~= p[1] then
    -- brake, then turn
    inp.morph = g.morph <= 0 and math.abs(g.vx) < 8
    return
  end
  local x = p[2]
  local target = p.what and g[p.list or p.what == "bomb" and "mines" or "guns"][p.n]
  if p.what == "bomb" then x = math.min(target.x - g.w / 2 - 1, p.max and p.max - g.w or g.level.w) end
  local dx = x - g.x
  -- slow down early, the speed follows the stick with a delay
  inp.ail = math.max(-1, math.min(1, (dx * 1.6 - g.vx * 0.35) / (g.form == "drone" and g.stat.fx or g.stat.drive)))
  if math.abs(inp.ail) < 0.03 then inp.ail = 0 end
  local there = math.abs(dx) < 2 and math.abs(g.vx) < 6
  if g.form == "drone" then
    local dy = p[3] - g.y
    inp.thr = math.max(-0.6, math.min(1, -(dy * 3 - g.vy * 0.3) / g.stat.fy))
    there = there and (math.abs(dy) < 2.5 or p[3] > 46 and g.y > 45)
  end
  if there and p.what == "bomb" then
    inp.fire = true
    there = target.gone or target.hp and target.hp <= 0
  elseif there and p.what == "gun" then
    inp.ail = g.face < 0 and 0.3 or 0
    inp.fire = g.wait >= (p.wait or 0)
    there = target.hp <= 0
  end
  if there and g.wait >= (p.wait or 0) then g.step, g.wait = g.step + 1, 0 end
end

return M
