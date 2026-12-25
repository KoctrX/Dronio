-- The victory scenes of world 2, see win.lua. c = the character, t = seconds since the screen opened.
local W, Draw = ...
local ink, LAND, MID = Draw.ink, W.LAND, W.MID
local objects = assert(loadScript("/SCRIPTS/DRONIO/objects2.lua"))()
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local box, dot, thing, sprite, firework, drone, ugv = W.box, W.dot, W.thing, W.sprite, W.firework, W.drone, W.ugv
local scenes = {}
if INK then INK("SMOKE", true) end -- the sky of the city

local function city(name, x, y, t, dir, squash)
  local s = objects[name]
  ink(name)
  sprite(s, floor(x - s.w / 2), floor(y) - s.h, 0, t or 0, dir or 1, 0, squash)
  ink()
end

-- a house from x1 to x2 with the roof at y; lit = how many windows have light, of 3 rows
local function house(x1, x2, y, lit)
  if INK then
    ink("BRICK")
    box(x1, y, x2 - x1, LAND - y)
    ink()
  end
  box(x1 - 1, y, x2 - x1 + 2, 2)
  box(x1, y, 1, LAND - y)
  box(x2 - 1, y, 1, LAND - y)
  local n = 0
  for wy = y + 5, LAND - 5, 8 do
    for wx = x1 + 5, x2 - 7, 9 do
      n = n + 1
      if n * 7 % 11 < lit then
        lcd.drawFilledRectangle(MID + wx, wy, 5, 4, ERASE)
        lcd.drawRectangle(MID + wx, wy, 5, 4, FORCE)
      else box(wx, wy, 5, 4) end
    end
  end
end

-- the drone lands on the roof, one window after the other gets light
scenes[1] = function(c, t)
  house(38, 90, 25, t < 1.6 and 0 or (t - 1.6) * 4)
  drone(c, 64, min(25, 9 + t * 11), t)
  city("RUBBLE", 18, LAND)
  city("CAR", 111, LAND)
end

-- the UGV comes out of the basement, behind it the wall falls down
scenes[2] = function(c, t)
  local fall = max(0, min(1, (t - 2) / 0.7))
  local top = floor(11 + fall * fall * 22)
  if INK then
    ink("BRICK")
    box(12, top, 42, LAND - top - (fall < 1 and 16 or 0))
    ink()
  end
  box(11, top, 44, 2)
  for y = top + 4, LAND - 17, 4 do -- bricks
    box(12, y, 42, 1)
    for x = 15 + y % 8, 52, 10 do box(x, y, 1, 4) end
  end
  if fall > 0 then
    for i = 0, 15 do -- dust
      local p = (t * 0.8 + i / 16) % 1
      dot(12 + i * 47 % 48 + sin(i + p * 4) * 3, LAND - 1 - p * 16)
    end
    city("RUBBLE", 22, LAND)
    city("RUBBLE", 42, LAND)
  else
    box(12, LAND - 16, 1, 16)
    box(53, LAND - 16, 1, 16)
  end
  local x = min(88, 20 + t * 27)
  ugv(c, x, LAND, t, x)
  firework(72, 18, t - 3)
  firework(110, 16, t - 3.6)
end

-- the drone carries the bomber away over the factory, the chimneys shoot fireworks
scenes[3] = function(c, t)
  house(4, 40, 28, 0)
  house(92, 124, 26, 0)
  box(12, 18, 5, 10)
  box(26, 20, 5, 8)
  box(104, 16, 5, 10)
  local x, y = min(64, -20 + t * 32), 21 + sin(t * 3) * 1.5
  drone(c, x, y, t)
  for i = 1, 3 do dot(x + sin(t * 3) * i / 2, y + i * 2) end -- the rope
  city("BOMBER", x + sin(t * 3) * 2, y + 17, 0.4, 1)
  firework(14, 10, t - 2.6)
  firework(106, 10, t - 3.2)
  firework(28, 12, t - 3.8)
end

-- on what is left of the helicopter, all the characters pass by
scenes[4] = function(c, t)
  Draw.wreck(MID + 48, LAND, t)
  Draw.wreck(MID + 82, LAND, t + 0.7)
  city("HELI", 64, LAND + 1, 0, 1, 0.7)
  local p = max(0, min(1, (t - 1.5) / 0.6))
  local squash, y = 0.25 + 0.75 * math.abs(p * 2 - 1), min(LAND - 8, 18 + t * 10)
  if p < 0.5 then drone(c, 66, y, t, 1, squash) else ugv(c, 66, y, t, 0, squash) end
  for i, other in ipairs(W.chars) do
    local x = (t * 26 - i * 42) % 190 - 30
    if t * 26 - i * 42 > -30 then drone(other, x, 23 + sin(t * 4 + i) * 1.5, t) end
  end
  firework(18, 20, t - 2)
  firework(110, 18, t - 2.7)
end

return scenes
