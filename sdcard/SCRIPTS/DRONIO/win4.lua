-- The victory scenes of world 4, see win.lua. c = the character, t = seconds since the screen opened.
local W, Draw = ...
local objects = assert(loadScript("/SCRIPTS/DRONIO/objects4.lua"))()
objects.TWIN = assert(loadScript("/SCRIPTS/DRONIO/objects4c.lua"))().TWIN
local ink, LAND = Draw.ink, W.LAND
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local box, dot, sprite, firework, drone, ugv = W.box, W.dot, W.sprite, W.firework, W.drone, W.ugv
local scenes = {}

local function snowfall(t)
  ink("FLAKE")
  for i = 0, 11 do dot((i * 29 - t * 6) % 128, 10 + (i * 17 + t * (7 + i % 4 * 2)) % 30) end
  ink()
end

local function fir(x)
  ink("FIR")
  sprite(objects.FIR, x, LAND - 14, 0, 0)
  ink()
end

local function flag(x, y, h)
  box(x, y - h, 1, h)
  ink("FLAG")
  for i = 0, 2 do box(x + 1, y - h + i * 2, 8 - i * 2, 2) end
  ink()
end

-- the UGV slides over the ice, spins and stops right at the flag
scenes[1] = function(c, t)
  snowfall(t)
  fir(4)
  ink("ICE")
  for i = 20, 100, 14 do
    box(i + 3, LAND - 3, 3, 1)
    box(i, LAND - 2, 3, 1)
  end
  ink()
  flag(104, LAND, 24)
  local p = min(1, t / 3)
  local x = -20 + 106 * (1 - (1 - p) * (1 - p))
  W.machine(c, "ugv", x, LAND, 0, t, p < 1 and p > 0.2 and floor(t * 7) % 2 == 0 and -1 or 1)
  if p < 1 then for i = 0, 3 do dot(x - 14 - i * 3, LAND - 1 - (floor(t * 12) + i * 2) % 5) end end
  firework(34, 18, t - 3.2)
  firework(70, 15, t - 3.9)
end

-- the drone flies out of the cave, the icicles come down behind it
scenes[2] = function(c, t)
  snowfall(t)
  local out = 62
  if INK then
    ink("ROCK")
    box(0, 10, out, 8)
    ink()
  end
  box(0, 17, out, 2)
  box(out, 10, 1, 9)
  for i = 3, out - 6, 11 do box(i, 13, 5, 1) end
  local x = min(94, -20 + t * 44)
  for i = 0, 4 do
    local ix = 6 + i * 12
    local s = max(0, t - (ix + 34) / 44) -- since the drone has passed
    local y = 19 + 70 * s * s
    ink("ICICLE")
    if y < LAND - 9 then sprite(objects.ICICLE, ix - 2, floor(y), 0, 0) else
      for k = 0, 3 do box(ix - 5 + k * 3, LAND - 1 - k % 2, 2, 1) end
    end
    ink()
  end
  drone(c, x, 34 + sin(t * 5) * 1.5, t)
  firework(82, 17, t - 3.2)
  firework(112, 20, t - 3.8)
end

-- the UGV rides the avalanche like a snowboard
scenes[3] = function(c, t)
  local x = min(88, -10 + t * 34)
  local calm = max(0, 1 - max(0, t - 2.6) / 1.2)
  local function top(px) return LAND - max(0, 12 - max(0, px - x) * 0.7) * (0.4 + calm * 0.6) + sin(px * 0.3 - t * 9) * calm end
  for px = 0, 127, 2 do
    local y = floor(top(px))
    if INK then
      ink("SNOW")
      box(px, y, 2, LAND - y)
      ink()
    end
    if y < LAND then
      box(px, y, 2, 1)
      if px % 6 == 0 and y < LAND - 7 then box(px, y + 3 + px % 4, 2, 1) end
    end
  end
  for i = 0, 9 * calm do
    local p = (t * 1.8 + i / 9) % 1
    dot(x + 14 + p * 16, LAND - 4 - sin(p * 3) * (6 + i))
  end
  ugv(c, x, top(x) + sin(t * 7) * calm, t, 0)
  fir(112)
  firework(30, 17, t - 3.6)
  firework(60, 14, t - 4.2)
end

-- the twin falls off the summit, the UGV puts a flag there
scenes[4] = function(c, t)
  snowfall(t)
  local peak = 20
  for y = peak, LAND - 1 do
    local w = 26 + (y - peak) * 2
    if INK then
      ink(y < peak + 5 and "SNOW" or "ROCK")
      box(50 - w // 2, y, w, 1)
      ink()
    end
    box(50 - w // 2, y, 2, 1)
    box(50 + w // 2 - 2, y, 2, 1)
  end
  box(37, peak, 26, 1)
  local s = max(0, t - 0.6)
  local x, y = 50 + min(s, 0.5) * 50 + s * 18, peak + 70 * max(0, s - 0.5) ^ 2
  ink("TWIN")
  if y < LAND + 8 then
    sprite(objects.TWIN, floor(x - 17), floor(min(y, 60) - 14), 0, t, 1, sin(t * 9) * 5)
    ink()
    if y > LAND then lcd.drawFilledRectangle(0, LAND, LCD_W, 23, ERASE) end
    for i = 0, 5 do dot(x - s * 5 + sin(i * 2 + t * 6) * 5, y - 12 - (t * 20 + i * 5) % 14) end
  end
  ink()
  local way = max(0, min(1, (t - 2) / 1.6))
  if t > 2 then
    drone(c, -20 + 64 * way, 14 + (peak - 14) * way, t, 1)
    if way > 0.99 then flag(59, peak, floor(min(13, (t - 3.6) * 12))) end
  end
  firework(98, 17, t - 4)
  firework(116, 22, t - 4.7)
  firework(16, 18, t - 5.2)
end

return scenes
