-- In place of the gunboat of draw3.lua: phase 2, it sinks and is a submarine from then on.
local Game, M, foe, objects = ...
local GROUND = Game.GROUND
local dot, floor = M.dot, math.floor
objects.SUB = loadScript("/SCRIPTS/DRONIO/objects3b.lua")().SUB
local shown = {} -- the part of it above the water

function foe.boat(f, x, t)
  local name = (f.born or 0) > 3 and "BOAT" or "SUB"
  if name == "SUB" then objects.BOAT = nil end
  local s = objects[name]
  local rows, n = floor(s.h * (1 - f.deep) + 0.5), 0
  if rows > 0 then
    while string.byte(s.base, n + 2) and string.byte(s.base, n + 2) < rows do n = n + 3 end
    shown.w, shown.h, shown.base = s.w, s.h, n < #s.base and string.sub(s.base, 1, n) or s.base
    M.ink(name)
    M.sprite(shown, floor(x - s.w / 2), GROUND + 1 - rows, 0, t, f.dir)
    M.ink()
  end
  if f.deep > 0 then -- bubbles, more of them where it is about to come up
    local many = (name == "BOAT" or f.left < 1 or not f.under) and 15 or 6
    for i = 0, many do
      local p = (t * 1.4 + i * 0.37) % 1
      dot(x + (i * 7 % 31 - 15) * (0.6 + p * 0.5), GROUND + 1 - p * (many > 6 and 10 or 5))
    end
  elseif f.open > 0 then -- it can not go down
    for i = 0, 5 do
      local p = (t * 0.9 + i / 6) % 1
      dot(x - f.dir * 8 + math.sin(p * 6 + i) * 4, GROUND - 14 - p * 18)
    end
  end
  M.bar(f)
end
