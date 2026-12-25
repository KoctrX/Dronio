-- More of draw4.lua, only for level 4-4: the twin.
local Game, M, foe, objects, beam = ...
local GROUND = Game.GROUND
local box, dot, thing, ink = M.box, M.dot, M.thing, M.ink
local floor = math.floor

for name, s in pairs(loadScript("/SCRIPTS/DRONIO/objects4c.lua")()) do objects[name] = s end

function foe.twin(f, x, t)
  if f.air then thing("TWIN", x, floor(f.y + math.sin(t * 5) * (f.up > 0 and 1 or 0)) + 7, t)
  else
    thing("TWINUGV", x, GROUND, 0, f.dir)
    if f.shots == Game.foes.SHOTS then beam(f, x, f.y - 6, 80, 6) end
  end
  if f.open > 0 then -- limps and smokes
    for i = 0, 5 do
      local p = (t * 0.9 + i / 6) % 1
      dot(x + math.sin(p * 6 + i) * 5, f.y - 6 - p * 18)
    end
  elseif f.up > 2 and f.cool < 0.5 then
    for y = floor(f.y) + 10, GROUND - 1, 4 do dot(x, y) end -- a bomb comes
  end
  local bar = (LCD_W - 36) // 2
  lcd.drawFilledRectangle(bar - 1, GROUND + 1, 38, 3, ERASE)
  ink()
  box(bar, GROUND + 1, f.hp * 4, 2)
end
