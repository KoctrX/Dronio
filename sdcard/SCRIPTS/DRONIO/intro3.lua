-- The gunboat of level 3-4 comes, see intro.lua: fog over the river, a horn, the boat comes out of it.
local Draw, g, f, hit, tone = ...
local GROUND = 60
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local spot, left, right = f.start, f.start - 26, f.stop + 26 -- the river

local function pose(p, t)
  f.fly = true
  local q = min(1, p / 0.85)
  f.x, f.dir = f.stop + (spot - f.stop) * q * (2 - q), -1
  if hit(1.6) or hit(3.4) then tone(233, 900) end
  if p >= 1 then f.shots, f.ax, f.ay = 5, -0.97, -0.24 end -- 5 = it aims
end

local function paint(p, t, cam)
  -- the fog: strips 3 px high, they go one after another
  local thick = min(1, t / 1.2) * (1 - max(0, p - 0.35) / 0.55)
  if INK then Draw.ink("FLAKE") end
  for j = 0, 9 do
    local here = min(1, thick * 1.6 - (j * 7 % 10) * 0.06)
    if here > 0 then
      local w = (right - left + 24) * here
      local x1 = max(0, floor(left - 12 + sin(t * 0.8 + j) * 8 + (right - left + 24 - w) / 2 - cam))
      local x2 = min(LCD_W, x1 + floor(w))
      if x2 > x1 then
        if INK then Draw.box(x1, GROUND - 30 + j * 3, x2 - x1, 3) else
          lcd.drawFilledRectangle(x1, GROUND - 30 + j * 3, x2 - x1, 3, ERASE)
          for x = x1 + j * 5 % 9, x2 - 4, 13 do Draw.box(x, GROUND - 29 + j * 3, 4, 1) end
        end
      end
    end
  end
  Draw.ink()
  if p > 0.3 then -- waves against the bank
    Draw.ink("WATER")
    for i = 0, 7 do
      local a = (t * 1.3 + i / 8) % 1
      Draw.dot(left - cam + 2 - a * 7, GROUND - sin(a * 3.1) * (3 + i % 4 * 2))
      Draw.dot(f.x - cam - 25 - a * 10, GROUND - 1 - sin(a * 3.1) * (1 + i % 3))
    end
  end
end

return pose, paint, "RIVER WOLF", 53, 466, 294
