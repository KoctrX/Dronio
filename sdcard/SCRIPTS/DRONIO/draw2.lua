-- Drawing of world 2, the city: houses, foes, things in the street. Loaded by draw.lua for its levels only.
local Game, M = ...
local objects = assert(loadScript("/SCRIPTS/DRONIO/objects2.lua"))()
local TOP, GROUND = Game.TOP, Game.GROUND
local box, dot, sprite, ink = M.box, M.dot, M.sprite, M.ink
local floor = math.floor
local C = { solid = {}, foe = {}, objects = objects }
local solid, foe = C.solid, C.foe

local function thing(name, x, y, t, dir)
  local s = objects[name]
  ink(name)
  sprite(s, floor(x - s.w / 2), floor(y) - s.h, 0, t or 0, dir)
  ink()
end
C.thing = thing

-- the front of a house between the heights y1 and y2, with rows of windows
local function front(x, w, y1, y2)
  if INK then
    ink("BRICK")
    box(x, y1, w, y2 - y1)
    ink()
  end
  box(x, y1, 1, y2 - y1)
  box(x + w - 1, y1, 1, y2 - y1)
  for y = y1 + 5, y2 - 6, 9 do
    for i = 5, w - 8, 9 do
      if (i + y) % 7 ~= 0 then box(x + i, y, 4, 5) else box(x + i, y + 3, 4, 2) end -- some are broken
    end
  end
end

function solid.house(x, w, h)
  front(x, w, GROUND - h, GROUND)
  box(x - 1, GROUND - h, w + 2, 2)
end

function solid.arch(x, w)
  local y = GROUND - Game.PASSAGE
  front(x, w, TOP, y)
  box(x - 1, y - 1, w + 2, 2)
  for i = 0, 1 do -- posts that stop nobody who is low enough
    for py = y + 2, GROUND - 2, 3 do box(x + i * (w - 1), py, 1, 1) end
  end
end

function solid.wall(x, w, y1, s)
  for _, part in ipairs({ { TOP, y1 }, { s[5], GROUND } }) do
    if INK then
      ink("BRICK")
      box(x, part[1], w, part[2] - part[1])
      ink()
    end
    box(x, part[1], 1, part[2] - part[1])
    box(x + w - 1, part[1], 1, part[2] - part[1])
    for y = part[1], part[2] - 1, 4 do -- bricks
      box(x, y, w, 1)
      box(x + (y // 4 % 2 * 4 + 3) % w, y, 1, 4)
    end
  end
  box(x - 1, y1 - 1, w + 2, 1)
  box(x - 1, s[5], w + 2, 1)
end

function solid.ditch(x, w) -- a crater
  local x1, x2 = math.max(x, 0), math.min(x + w, LCD_W)
  lcd.drawFilledRectangle(x1, GROUND, x2 - x1, LCD_H - GROUND, ERASE)
  for i = 0, w - 1, 4 do box(x + i, LCD_H - 1 - (i // 4) % 2, 4, 2) end
  box(x - 4, GROUND - 1, 4, 5)
  box(x + w, GROUND - 1, 4, 5)
end

-- things that stand in the street and stop nobody
function C.decor(i, x)
  if i % 3 == 1 then thing("CAR", x, GROUND)
  elseif i % 3 == 2 then
    ink("NET")
    box(x, GROUND - 28, 1, 28) -- a street lamp
    box(x, GROUND - 29, 7, 1)
    box(x + 5, GROUND - 28, 3, 1)
    ink()
  else thing("RUBBLE", x, GROUND) end
end

-- far houses, only where there are colors to tell them from the near ones; the marks on the road
function C.back(cam)
  if INK then
    ink("FAR")
    for i = 0, LCD_W // 24 + 1 do
      local n = i + cam // 96
      box(i * 24 - cam // 4 % 24, GROUND - 14 - n * 37 % 23, 19, 40)
    end
  end
end

function C.road(cam)
  for i = -(cam % 16), LCD_W, 16 do box(i, GROUND + 2, 7, 1) end
end

-- where a burst will go
local function aim(f, x, y)
  if f.shots ~= Game.foes.SHOTS then return end
  for i = 8, 80, 6 do dot(x + f.ax * i, y + f.ay * i) end
end

function foe.kam(f, x, t)
  if x > LCD_W then
    if t * 8 % 2 < 1 then lcd.drawText(LCD_W - 5, GROUND - 9, "!") end
  else
    thing("KAM", x, GROUND, t, f.dir)
    if t * 8 % 2 < 1 then dot(x - f.dir * 5, GROUND - 9) end
  end
end

function foe.hunter(f, x, t)
  if f.warn > 0 then
    if t * 8 % 2 < 1 then lcd.drawText(1, floor(f.y) - 3, "!") end
  else thing("HUNTER", x, f.y + 4, t, f.dir) end
end

function foe.bomber(f, x, t) thing("BOMBER", x, f.y + 5 + floor(math.sin(t * 4) + 0.5), t * 4) end

function foe.nest(f, x)
  local base = f.base or GROUND
  thing("NEST", x, base, 0, f.dir)
  aim(f, x + f.dir * 6, base - 7)
end

function foe.heli(f, x, t)
  thing("HELI", x, f.y + 6, t * 4, f.dir)
  aim(f, x, f.y + 6)
  if f.open > 0 then -- smokes
    for i = 0, 5 do
      local p = (t * 0.9 + i / 6) % 1
      dot(x - 4 + math.sin(p * 6 + i) * 4, f.y - 8 - p * 16)
    end
  end
  -- its HP is under the road: above it flies the drone
  local bar = (LCD_W - 36) // 2
  lcd.drawFilledRectangle(bar - 1, GROUND + 1, 38, 3, ERASE)
  box(bar, GROUND + 1, f.hp * 4, 2)
end

return C
