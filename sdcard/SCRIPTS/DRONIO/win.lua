-- The victory screens, one scene after each level. Loaded when a level is won, freed by the next one.
local Draw = ...
local objects, ink = Draw.objects, Draw.ink
local W = {}
local LAND = 41 -- y of the ground here
local floor, min, max, sin, cos = math.floor, math.min, math.max, math.sin, math.cos
-- the scenes are made for 128 px, on wider screens they are in the middle
local MID = (LCD_W - 128) // 2
local function box(x, y, w, h) Draw.box(MID + x, y, w, h) end
local function dot(x, y) Draw.dot(MID + x, y) end
local function thing(name, x, y, t) Draw.thing(name, MID + x, y, t) end
local function sprite(s, x, ...) Draw.sprite(s, MID + x, ...) end
local function text(x, y, s) lcd.drawText(MID + x, y, s, SMLSIZE) end
local function machine(c, form, x, y, move, t, dir, squash)
  local s = c[form]
  ink(c.name)
  sprite(s, floor(x - s.w / 2), floor(y) - s.h, move, t, dir, 0, squash)
  ink()
end

-- a firework that opens again and again at x, y
local function firework(x, y, t)
  local p = t % 1.6 / 0.9
  if t < 0 or p > 1 then return end
  ink("FIRE")
  if p < 0.3 then dot(x, LAND - (LAND - y) * p / 0.3) return ink() end
  for i = 0, 15 do
    local a, r = i * 2.4, (p - 0.3) * 20 * (0.6 + i % 3 * 0.2)
    dot(x + cos(a) * r, y + sin(a) * r * 0.8 + p * p * 4)
  end
  ink()
end

local function drone(c, x, y, t, dir, squash) machine(c, "drone", x, y, t * 14, t, dir, squash) end
local function ugv(c, x, y, t, way, squash) machine(c, "ugv", x, y, way / 2, t, 1, squash) end

local scenes = {}

-- the drone pulls the flag up
scenes[1] = function(c, t)
  local p = min(1, t / 2.5)
  local top = floor(30 - 18 * p)
  box(70, 11, 1, LAND - 11)
  ink("FLAG")
  for i = 0, 21 do
    local y = top + floor(sin(t * 6 - i * 0.4) * i / 14 + 0.5)
    -- two bands: the upper one filled, the lower one only an outline
    box(71 + i, y, 1, 5)
    box(71 + i, y + 9, 1, 1)
    if i == 21 then box(71 + i, y, 1, 10) end
  end
  ink()
  drone(c, 50 + sin(t * 2) * p * 2, top + 9 + sin(t * 5), t)
  box(60, top + 3, 10, 1) -- the rope
  thing("BUSH", 20, LAND)
  thing("BUSH", 108, LAND)
end

-- the UGV brings a captured FPV drone home
scenes[2] = function(c, t)
  local x = min(78, -10 + t * 32)
  local back = floor(x - c.ugv.w / 2)
  ugv(c, x, LAND, t, x)
  box(back - 12, LAND - 4, 12, 1)
  sprite(objects.FPV, back - 23, LAND - 6, 0, 0.5, 1)
  for i = 0, 2 do dot(back - 18 + sin(t * 3 + i) * 2, LAND - 8 - (t * 8 + i * 4) % 12) end -- it still smokes
  firework(24, 17, t - 2.6)
  firework(104, 19, t - 3.1)
  firework(64, 15, t - 3.7)
end

-- the drone lands on the podium and turns, the mast of the jammer falls
scenes[3] = function(c, t)
  box(44, LAND - 6, 40, 6)
  lcd.drawFilledRectangle(MID + 46, LAND - 5, 36, 5, ERASE)
  text(62, LAND - 6, "1")
  local y = min(LAND - 6, 22 + t * 9)
  local p = max(0, min(1, (t - 2) / 0.6))
  local squash = 0.25 + 0.75 * math.abs(p * 2 - 1)
  if p < 0.5 then drone(c, 64, y, t, 1, squash) else ugv(c, 64, y, t, 0, squash) end
  if p > 0 and p < 1 then
    for i = 0, 11 do dot(64 + cos(i * 0.52) * (8 + p * 12), y - 6 + sin(i * 0.52) * (6 + p * 8)) end
  end
  box(104, LAND - 5, 13, 5)
  local a = min(1, max(0, t - 2.8) ^ 2 * 1.5) * 1.5 -- 0 = up, 1.5 = on the ground
  for i = 0, 18 do
    local mx, my = 110 - sin(a) * i, LAND - 6 - cos(a) * i
    dot(mx, my)
    if i == 12 or i == 17 then for j = -3, 3 do dot(mx + cos(a) * j, my - sin(a) * j) end end
  end
  if t > 3.6 then firework(24, 17, t - 3.6); firework(100, 15, t - 4.3) end
end

-- on top of the burning boss, coins fall
scenes[4] = function(c, t)
  Draw.wreck(MID + 44, LAND, t)
  Draw.wreck(MID + 84, LAND, t + 0.7)
  box(52, LAND - 9, 24, 9)
  box(48, LAND - 5, 32, 5)
  local p = max(0, min(1, (t - 1.5) / 0.6))
  local squash, y = 0.25 + 0.75 * math.abs(p * 2 - 1), min(LAND - 9, 20 + t * 9)
  if p < 0.5 then drone(c, 64, y, t, 1, squash) else ugv(c, 64, y, t, 0, squash) end
  for i = 0, 9 do
    local fall = (t * 14 + i * 13) % 44
    if t * 14 > fall then thing("COIN", 6 + i * 47 % 118, min(LAND, 8 + fall), t + i * 0.3) end
  end
  firework(20, 18, t - 2)
  firework(108, 17, t - 2.7)
end

-- n = number of the level, r = what to write: time, coins, total, lost, score, place in the records or nil
function W.draw(n, title, c, t, r)
  scenes[n](c, t)
  ink("GRASS")
  Draw.box(0, LAND, LCD_W, 1)
  ink()
  lcd.drawFilledRectangle(MID + floor(62 - #title * 3), 0, #title * 6 + 2, 8, ERASE)
  lcd.drawText(MID + floor(64 - #title * 3), 0, title)
  local p = max(0, min(1, (t - 1) / 2)) -- the numbers run up
  text(2, 43, "TIME " .. floor(r.time * p) .. "S")
  text(66, 43, "COINS " .. floor(r.coins * p) .. "/" .. r.total)
  text(2, 50, "LOST " .. r.lost)
  text(66, 50, "SCORE " .. floor(r.score * p))
  if r.place and t > 3 then text(100, 57, "TOP " .. r.place) end
  if t > 3 and t % 1 < 0.7 then text(39, 57, "PRESS ENTER") end
end

return W
