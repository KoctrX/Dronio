-- The tank of level 1-4 comes, see intro.lua: the ground shakes, it rolls over a bush and shoots into the sky.
local Draw, g, f, hit, tone = ...
local GROUND = 60
local floor, min, sin = math.floor, math.min, math.sin
local STOPS, UP, FIRES = 0.68, 0.72, 0.9 -- of the way of p
local spot, bush = f.start, f.start + 34
local from = g.edge + 25

local function pose(p, t, dt)
  f.fly = nil
  local q = min(1, p / STOPS)
  f.x = from + (spot - from) * q
  local a = p > UP and min(1, (p - UP) / 0.14) or 0 -- the barrel goes up
  f.ax, f.ay = -math.cos(a), -sin(a)
  if p > 0 and q < 1 then
    if floor(t * 5) ~= floor((t - dt) * 5) then tone(190, 110, 0) end
    return floor(t * 10) % 2
  end
  if p >= FIRES then
    local s = (p - FIRES) * 3.8 -- seconds since the shot
    if s <= dt then tone(700, 450, -1) end
    if s < 0.4 then return floor(t * 25) % 2 * 4 - 2 end
  end
end

local function paint(p, t, cam)
  local x = f.x - cam
  if p < 1 then lcd.drawFilledRectangle((LCD_W - 36) // 2, 18, 37, 5, ERASE) end -- its HP is there later
  if f.x - 20 > bush then Draw.thing("BUSH", bush - cam, GROUND)
  elseif f.x > bush - 22 then
    Draw.ink("BUSH")
    for i = 0, 9 do Draw.dot(bush - cam - 8 + i * 13 % 19, GROUND - 4 - (i * 7 + t * 30) % 16) end
    Draw.ink()
  end
  if p < STOPS then -- dust from the tracks
    for i = 0, 11 do
      local a = (t * 1.8 + i / 12) % 1
      Draw.dot(x + 18 + a * 26, GROUND - 1 - a * (4 + i % 4 * 4))
    end
  elseif p >= FIRES then
    local s = (p - FIRES) * 3.8
    local bx, by = x + f.ax * 18, GROUND - 19 + f.ay * 18
    Draw.ink("FIRE")
    if s < 0.45 then
      for i = 0, 23 do
        local a, far = i * 2.4, (4 + s * 40) * (0.4 + i % 3 * 0.3)
        Draw.dot(bx + math.cos(a) * far, by + sin(a) * far)
      end
    end
    Draw.box(floor(bx + f.ax * s * 150), floor(by + f.ay * s * 150), 3, 2)
  end
end

return pose, paint, "IRON BOAR", 47, 294, 220
