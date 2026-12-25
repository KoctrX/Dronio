-- The twin of level 4-4 comes, see intro.lua: a copy of the player's machine, it turns like the player does, then it grows.
local Draw, g, f, hit, tone = ...
local GROUND = 60
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local spot, from = f.start, g.edge + 20
local FLASH, LAST = 4.1, 4.5 -- seconds: the copy goes dark, the big one is there

local function pose(p, t, dt)
  if hit(2.9) then tone(325, 160, 2) end -- the sound of turning, but lower
  if hit(3.5) then tone(650, 160, -2) end
  if hit(FLASH) then tone(1200, 300, -3) end
  if hit(LAST) then tone(500, 500, -1) end
  if t < FLASH then return end
  f.fly, f.x, f.dir = true, spot, -1
  if t < LAST then f.air, f.y = true, 40 -- the drone of the twin, then it comes down as the big UGV
  else f.air, f.y = nil, 53 end
  if t < LAST + 0.5 then return floor(t * 25) % 2 * 4 - 2 end
end

local function paint(p, t, cam)
  if t > 1.2 and t < FLASH then
    local c = g.char
    local x = floor(from + (spot - from) * min(1, (t - 1.2) / 1.5) - cam)
    local drone = t > 2.9 and t < 3.5
    local s = drone and c.drone or c.ugv
    local up = drone and floor(sin((t - 2.9) / 0.6 * 3.14) * 16) or 0
    Draw.ink(t < 3.8 and c.name or t * 12 % 2 < 1 and "TWIN" or c.name)
    Draw.sprite(s, x - s.w // 2, GROUND - s.h - up, drone and t * 14 or x / 2, t, -1)
    if t > 3.6 then -- something gathers around it
      for i = 0, 15 do
        local a, far = i * 2.4 + t * 3, (1 - (t * 2 + i / 16) % 1) * 28
        Draw.dot(x + math.cos(a) * far, GROUND - 8 + sin(a) * far)
      end
    end
  end
  Draw.ink()
  if t >= FLASH and t < FLASH + 0.1 or t >= LAST and t < LAST + 0.1 then Draw.box(0, -Draw.UP, LCD_W, 300) -- up to the top of the glass
  elseif t > LAST and t < LAST + 0.7 then -- snow flies away from it
    local s = (t - LAST) / 0.7
    Draw.ink("FLAKE")
    for i = 0, 23 do Draw.dot(spot - cam + (i % 2 * 2 - 1) * (10 + s * (15 + i * 2)), GROUND - 1 - sin(s * 3.1) * (i % 6 * 4)) end
  end
end

return pose, paint, "YOUR TWIN", 47, 1568, 784
