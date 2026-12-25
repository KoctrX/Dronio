-- Drawing of world 1, the field: nets, trees, hills, its own foes. Loaded by draw.lua for its levels and the menu.
local Game, M = ...
local objects = assert(loadScript("/SCRIPTS/DRONIO/objects1.lua"))()
local TOP, GROUND = Game.TOP, Game.GROUND
local box, dot, sprite, thing, ink = M.box, M.dot, M.sprite, M.thing, M.ink
local floor, max, min, abs = math.floor, math.max, math.min, math.abs
local C = { solid = {}, foe = {}, earth = "EARTH", line = "GRASS" } -- and the names of its colors
local solid, foe = C.solid, C.foe
M.use(objects)

function solid.net(x, w)
  ink("NET")
  for i = 0, w, 6 do
    local px = x + min(i, w - 1)
    if px >= 0 and px < LCD_W then
      -- the lower part is a loose flap, a UGV drives through it
      lcd.drawLine(px, TOP, px, GROUND - 17, SOLID, FORCE)
      lcd.drawLine(px, GROUND - 16, px, GROUND - 1, DOTTED, FORCE)
    end
  end
  for y = TOP, GROUND - 17, 6 do box(x, y, w, 1) end
  box(x, TOP, 2, GROUND - TOP)
  box(x + w - 2, TOP, 2, GROUND - TOP)
end

function solid.tree(x, w)
  thing("TREE", x + w / 2, Game.CROWN[2])
  ink("BAG")
  box(x + w // 2 - 1, Game.CROWN[2], 2, GROUND - Game.CROWN[2])
end

function solid.hill(x, w, h, s)
  ink("HILL")
  local before = GROUND
  for i = max(0, -x), min(w - 1, LCD_W - 1 - x) do
    local y = floor(GROUND - Game.hill(s, s[2] + i + 0.5))
    box(x + i, min(y, before), 1, INK and GROUND - min(y, before) or max(1, abs(before - y)))
    if i % 5 == 2 then
      dot(x + i, y - 1)
      dot(x + i + 1, y - 2)
      for hy = y + 4 + i % 2 * 2, GROUND - 2, 5 do box(x + i, hy, 2, 1) end
    end
    before = y
  end
end

function solid.ditch(x, w, _, _, t)
  local x1, x2 = max(x, 0), min(x + w, LCD_W)
  lcd.drawFilledRectangle(x1, GROUND, x2 - x1, LCD_H - GROUND, ERASE)
  box(x - 3, GROUND - 1, 3, 5)
  box(x + w, GROUND - 1, 3, 5)
  ink("WATER")
  for i = 0, w - 1, 3 do -- water
    local y = GROUND + 1 + (i // 3 + floor(t * 3)) % 2
    box(x + i, y, min(3, w - i), LCD_H - y)
  end
end

function C.decor(_, x) thing("BUSH", x, GROUND) end

function C.ground(cam) -- grass
  for i = -(cam % 19), LCD_W, 19 do
    local n = (i + cam) // 19
    if n % 3 ~= 0 then dot(i + 4, GROUND - 1); dot(i + 5, GROUND - 2); dot(i + 7, GROUND - 1) end
  end
end

function foe.fpv(f, x, t)
  if x > LCD_W then
    if t * 8 % 2 < 1 then lcd.drawText(LCD_W - 5, floor(f.y) - 3, "!") end -- comes from there
  else ink("FPV") sprite(objects.FPV, floor(x) - 5, floor(f.y) - 3, 0, t * 4, -f.dir) end
end

function foe.hog(f, x) thing("HOG", x, GROUND) end

local function bossBar(f)
  local bar = (LCD_W - 36) // 2
  lcd.drawRectangle(bar, TOP + 9, 37, 5, FORCE)
  box(bar + 1, TOP + 10, f.hp * 4 - 1, 3)
end

function foe.boss(f, x, t)
  local left, top = floor(x) - 20, GROUND - 22
  thing("BOSS", x, GROUND)
  for i = 6, 17 do
    for j = 0, 2 do dot(x + f.ax * i, top + 2 + j + f.ay * i) end
  end
  if f.open > 0 then -- the hatch is open: blinks faster at the end
    if t * (f.open < 2 and 10 or 4) % 2 < 1 then box(left + 4, top + 12, 8, 2) end
    box(left + 14, top - 5, 12, 2)
    box(left + 14, top - 5, 2, 6)
  else box(left + 3, top + 11, 10, 4) end
  bossBar(f)
end

return C
