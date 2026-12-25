-- In place of the twin of draw4c.lua: phase 3, a burning machine that rams.
local Game, M, foe, objects = ...
local GROUND = Game.GROUND
local dot, floor, sin = M.dot, math.floor, math.sin
objects.FURY = loadScript("/SCRIPTS/DRONIO/objects4d.lua")().FURY
objects.TWIN, objects.TWINUGV, foe.half = nil, nil, nil -- both are gone

function foe.twin(f, x, t)
  local p = (5 - (f.born or 0)) / 2 -- 0..1 = the pieces come together
  if p < 1 then
    for i = 0, 23 do
      local far = (1 - p) * (30 + i * 13 % 30)
      dot(x + math.cos(i * 2.4 + t) * far, GROUND - 8 + sin(i * 2.4 + t) * far * 0.6)
    end
    if p < 0.6 or t * 12 % 2 < 1 then return M.bar(f) end
  end
  local aims = f.aim < 1 and not f.to
  M.thing("FURY", x + (aims and floor(t * 20) % 2 * 2 - 1 or 0), GROUND, 0, f.dir)
  M.ink("FIRE")
  local blows = f.to and f.dir * 26 or 0 -- the flames stay behind
  for i = 0, f.open > 0 and 5 or 17 do
    local q = (t * (f.open > 0 and 0.8 or 2.2) + i * 0.29) % 1
    dot(x + (i * 11 % 29 - 14) * (1 - q * 0.5) - blows * q, GROUND - 13 - q * (aims and 20 or 12))
  end
  M.bar(f)
end
