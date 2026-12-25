-- The helicopter of level 2-4 comes, see intro.lua: only its sound, then it dives out of the sky and its light finds the player.
local Draw, g, f, hit, tone = ...
local GROUND = 60
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local spot, high = f.start, f.y

local function pose(p, t, dt)
  local beat = 6 + p * 8 -- a second: the rotor, faster and higher
  if p < 1 and floor(t * beat) ~= floor((t - dt) * beat) then tone(240 + floor(p * 240), 45, -2) end
  if p < 0.25 then return end
  f.fly = true
  local q = min(1, (p - 0.25) / 0.4)
  f.x = spot + 60 * (1 - q)
  f.y = high - 50 * (1 - q) * (1 - q) + (q > 0.7 and sin((q - 0.7) / 0.3 * 3.14) * 5 or 0)
  f.dir = -1
  if q < 1 and q > 0.6 then return floor(t * 14) % 2 end
end

local function paint(p, t, cam)
  local x = f.x - cam
  local wind = min(1, p * 3)
  if p > 0 then
    for i = 0, floor(17 * wind) do -- dust along the road, away from the rotor
      local a = (t * 1.6 + i / 18) % 1
      Draw.dot(spot - cam + (i % 2 * 2 - 1) * (6 + a * 60), GROUND - 1 - a * (2 + i % 5 * 2))
    end
  end
  if p < 0.65 then return end
  -- the light: over the road, then to the player
  local to = spot + 24 - 110 * min(1, (p - 0.65) / 0.35)
  if t > 5 then to = max(g.x + g.w / 2, to - (t - 5) * 60) end
  local tx, y = to - cam, f.y + 6
  local bottom = GROUND
  if t > 5 and to <= g.x + g.w / 2 + 1 then bottom = g.y + g.h / 2 end
  Draw.ink("FIRE")
  for i = 0, 1, 0.07 do
    Draw.dot(x - 14 + (tx - 8 - x + 14) * i, y + (bottom - y) * i)
    Draw.dot(x - 12 + (tx + 8 - x + 12) * i, y + (bottom - y) * i)
  end
  if bottom == GROUND then Draw.box(floor(tx) - 8, GROUND - 1, 17, 1) end
end

return pose, paint, "BLACK CROW", 55, 880, 1319
