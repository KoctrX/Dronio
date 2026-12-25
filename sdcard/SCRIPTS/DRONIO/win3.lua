-- The victory scenes of world 3, see win.lua. c = the character, t = seconds since the screen opened.
local W, Draw = ...
local objects = assert(loadScript("/SCRIPTS/DRONIO/objects3.lua"))()
local ink, LAND = Draw.ink, W.LAND
local floor, min, max = math.floor, math.min, math.max
local box, dot, sprite, firework, drone, ugv = W.box, W.dot, W.sprite, W.firework, W.drone, W.ugv
local scenes = {}

local function water(x1, x2, t)
  ink("WATER")
  for i = x1 + floor(t * 5) % 8, x2 - 4, 8 do box(i, LAND - 2, 4, 1) end
  box(x1, LAND - 1, x2 - x1, 1)
  ink()
end

-- the barge brings the UGV to the bank, the lamps there go on
scenes[1] = function(c, t)
  local x = min(36, -50 + t * 36)
  water(0, 80, t)
  ink("BARGE")
  for i = 0, 5 do
    if i ~= 2 then box(floor(x) + i // 2, LAND - 6 + i, 44 - i // 2 * 2, 1) end
  end
  ink()
  box(80, LAND - 6, 48, 6)
  local way = max(0, min(46, (t - 2.6) * 26))
  ugv(c, x + 20 + way, LAND - 6, t, way)
  for i = 0, 1 do
    local lamp = 88 + i * 32
    box(lamp, 14, 1, LAND - 20)
    box(lamp - 2, 13, 5, 2)
    if t > 3 + i * 0.6 then
      ink("COIN")
      for k = 0, 8 do dot(lamp + (k - 4) * (1.5 + k % 2), 17 + k % 3 * 3) end
      ink()
    end
  end
  firework(22, 17, t - 3.4)
  firework(56, 14, t - 4)
end

-- the UGV drives over the bridge, the drone flies under it
scenes[2] = function(c, t)
  water(0, 128, t)
  ink("NET")
  box(0, 24, 128, 2)
  box(0, 27, 128, 1)
  for x = 12, 120, 34 do box(x, 28, 2, LAND - 28) end
  ink()
  local x = min(74, -16 + t * 30)
  ugv(c, x, 24, t, x)
  local under = t * 34 - 40
  if under < 150 then drone(c, under, LAND - 2, t) end
  for i = 0, 2 do
    local fx, ft = 22 + i * 40, t - 2.6 - i * 0.6
    firework(fx, 14, ft)
    if ft > 0 and ft % 1.6 > 0.27 and ft % 1.6 < 0.9 then -- in the water too
      ink("FIRE")
      for k = 0, 4 do dot(fx - 8 + k * 4, LAND - 1 - k % 2) end
      ink()
    end
  end
end

local function containers(x, y, w, h)
  ink("CONTAINER")
  if INK then box(x, y, w, h) ink() end
  for i = 0, w, 4 do box(x + i, y, 1, h) end
  for i = 0, h, 6 do box(x, y + i, w + 1, 1) end
  ink()
end

-- the crane lifts the UGV and puts it on the containers
scenes[3] = function(c, t)
  containers(76, LAND - 12, 44, 12)
  ink("NET")
  box(0, 10, 128, 2)
  ink()
  local up, over = max(0, min(1, t - 0.8)), max(0, min(1, (t - 1.8) / 1.4))
  local down = max(0, min(1, (t - 3.2) / 0.6))
  local x, y = 28 + 70 * over, LAND - 13 * up + down
  local hook = t < 0.8 and 12 + t / 0.8 * (LAND - 26) or y - c.ugv.h - 1
  if t > 4.2 then hook = max(12, hook - (t - 4.2) * 12) end
  box(floor(x), 12, 1, floor(hook) - 11)
  box(floor(x) - 3, floor(hook), 7, 2)
  ugv(c, x + (1 - down) * up * math.sin(t * 4) * 1.5, y, t, 0)
  firework(20, 20, t - 3.8)
  firework(48, 17, t - 4.4)
end

-- the gunboat sinks, all the characters pass by
scenes[4] = function(c, t)
  local sink = min(15, max(0, t - 0.6) * 4)
  ink("BOAT")
  sprite(objects.BOAT, 41, floor(LAND - 15 + sink), 0, 0, 1, min(9, sink * 0.8))
  ink()
  lcd.drawFilledRectangle(0, LAND, LCD_W, 23, ERASE)
  water(0, 128, t)
  for i = 0, 5 do -- smoke, then bubbles
    local p = (t * 0.7 + i / 6) % 1
    dot(50 + i * 5 + math.sin(p * 6 + i) * 3, LAND - 3 - p * (24 - sink))
  end
  for i, other in ipairs(W.chars) do
    local x = (t * 26 - i * 42) % 190 - 30
    if t * 26 - i * 42 > -30 then drone(other, x, 23 + math.sin(t * 4 + i) * 1.5, t) end
  end
  drone(c, 100 + math.sin(t) * 6, 34 + math.sin(t * 3) * 1.5, t, -1)
  firework(18, 20, t - 2)
  firework(76, 16, t - 2.7)
end

return scenes
