-- More of draw4.lua, only for level 4-3: snowmobile, net drone, avalanche.
local Game, M, foe, objects = ...
local GROUND, TOP = Game.GROUND, Game.TOP
local box, dot, thing, ink = M.box, M.dot, M.thing, M.ink
local floor = math.floor

for name, s in pairs(loadScript("/SCRIPTS/DRONIO/objects4b.lua")()) do objects[name] = s end

function foe.sled(f, x, t)
  thing("SLED", x, GROUND, 0, f.dir)
  if f.cool <= 0 then
    for i = 0, 3 do dot(x - f.dir * (13 + i * 3), GROUND - 1 - (floor(t * 12) + i * 2) % 5) end
  end
end

function foe.netter(f, x, t)
  thing("NETTER", x, floor(f.y + math.sin(t * 4)) + 4)
  if f.nx then
    local nx, ny = floor(f.nx - f.x + x), floor(f.ny)
    for i = -4, 4, 4 do
      box(nx - 4, ny + i, 9, 1)
      box(nx + i, ny - 4, 1, 9)
    end
  end
end

function foe.snow(f, x, t)
  if not f.on then return end
  x = floor(x)
  ink("FLAKE")
  for i = 0, 11 do -- dust in front of it, also when it is still behind the edge
    local p = (t * 1.6 + i / 12) % 1
    dot(math.max(x, 0) + p * 14, GROUND - 2 - i * 11 % 34 * (1 - p * 0.4))
  end
  if x < 0 then
    ink()
    if t * 6 % 2 < 1 then lcd.drawText(1, 30, "!") end
    return
  end
  if INK then ink("SNOW") end
  for y = TOP + 8, GROUND - 1, 3 do -- a wall with a wavy front
    local w = x + floor(math.sin(t * 9 + y) * 2) - (GROUND - y) // 4
    if INK then box(0, y, w, 3) else
      for i = y % 2 * 2, w - 3, 5 do box(i, y, 2, 1) end
      box(w - 2, y, 2, 3)
    end
  end
end
