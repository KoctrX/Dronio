-- Drawing of world 3, the river and the port. Loaded by draw.lua for its levels only.
local Game, M = ...
local objects = assert(loadScript("/SCRIPTS/DRONIO/objects3.lua"))()
local GROUND = Game.GROUND
local box, dot, thing, ink = M.box, M.dot, M.thing, M.ink
local floor, max, min = math.floor, math.max, math.min
local C = { solid = {}, foe = {}, earth = "QUAY", line = "NET" }
local solid, foe = C.solid, C.foe

M.use(objects)

function solid.ditch(x, w, _, _, t) -- the river
  local x1, x2 = max(x, 0), min(x + w, LCD_W)
  lcd.drawFilledRectangle(x1, GROUND, x2 - x1, LCD_H - GROUND, ERASE)
  box(x - 3, GROUND - 1, 3, 5)
  box(x + w, GROUND - 1, 3, 5)
  ink("WATER")
  box(x, GROUND + 2, w, INK and 200 or 2)
  for i = x1 - (x1 - x) % 8 + floor(t * 4) % 8, x2 - 4, 8 do box(i, GROUND + 1, 4, 1) end
end

function solid.barge(x, w)
  x = floor(x)
  ink("BARGE")
  for i = 0, 5 do
    if i ~= 2 then box(x + i // 2, GROUND - 6 + i, w - i // 2 * 2, 1) end
  end
end

local function container(x, y, w, h)
  if INK then
    ink("CONTAINER")
    box(x, y, w, h)
    ink()
  end
  box(x, y, w, 1)
  box(x, y + h - 1, w, 1)
  for i = 0, w - 1, 4 do box(x + i, y, 1, h) end
end

function solid.house(x, w, h) -- a stack of containers
  for y = GROUND - h, GROUND - 1, 10 do container(x, y, w, 10) end
end

function solid.bridge(x, w, h)
  local y = GROUND - h
  ink("NET")
  box(x, y, w, 2)
  box(x, y + 3, w, 1)
  for i = 0, w, 60 do -- posts that stop nobody
    if x + i > -3 and x + i < LCD_W then
      for py = y + 5, GROUND - 1, 3 do box(x + min(i, w - 2), py, 2, 1) end
    end
  end
end

-- things that stand on the bank and stop nobody
function C.decor(i, x)
  if i % 3 == 1 then -- reeds
    ink("BUSH")
    for k = 0, 4 do box(x + k * 3, GROUND - 6 - k * 7 % 5, 1, 11) end
  elseif i % 3 == 2 then -- a lamp
    ink("NET")
    box(x, GROUND - 26, 1, 26)
    box(x - 4, GROUND - 27, 9, 2)
  else -- a bollard
    box(x - 2, GROUND - 5, 5, 2)
    box(x - 1, GROUND - 3, 3, 3)
  end
  ink()
end

-- the other bank, only where there are colors to tell it from the near one
function C.back(cam)
  ink("FAR")
  box(0, GROUND - 7, LCD_W, 7)
  for i = -(cam // 4 % 60), LCD_W, 60 do -- cranes
    box(i, GROUND - 30, 2, 30)
    box(i - 8, GROUND - 30, 30, 2)
    box(i + 19, GROUND - 28, 1, 9)
  end
end

function C.ground(cam) -- slabs
  for i = -(cam % 16), LCD_W, 16 do box(i, GROUND + 1, 1, 3) end
end

function foe.barge() end -- drawn with the solids

function foe.seamine(_, x, t) thing("SEAMINE", x, GROUND + floor(math.sin(t * 2.5 + x) * 0.9 + 0.5)) end

-- "!" at the edge of the screen when f is still behind it
local function warns(x, y, t)
  if x > LCD_W and t * 8 % 2 < 1 then lcd.drawText(LCD_W - 5, y, "!") end
end

function foe.seadrone(f, x, t)
  warns(x, GROUND - 9, t)
  thing("SEADRONE", x, GROUND + 1, 0, f.dir)
  for i = 0, 2 do dot(x - f.dir * (10 + i * 3), GROUND - 1 - (floor(t * 10) + i) % 3) end
end

function foe.load(f, x)
  local beam = floor(f.start - f.x + x + 0.5) - 20
  x = floor(x)
  ink("NET")
  box(beam, Game.TOP - 1, 40, 1) -- above the text
  box(x, Game.TOP, 1, floor(f.y) - 6 - Game.TOP)
  ink()
  container(x - 9, floor(f.y) - 5, 19, 11)
end

function foe.fiber(f, x, t)
  local y = floor(f.y)
  warns(x, y - 3, t)
  for i = x + 9, LCD_W, 5 do dot(i, y + 1) end
  thing("FIBER", x, y + 4, 0, f.dir)
end

-- where a burst will go
local function aim(f, x, y)
  if f.shots ~= Game.foes.SHOTS then return end
  for i = 8, 80, 6 do dot(x + f.ax * i, y + f.ay * i) end
end

function foe.flak(f, x)
  thing("FLAK", x, GROUND - 6, 0, f.dir)
  aim(f, x + f.dir * 6, f.y - 3)
end

function foe.boat(f, x, t)
  if f.phase then -- draws it from now on
    loadScript("/SCRIPTS/DRONIO/draw3b.lua")(Game, M, foe, objects)
    return foe.boat(f, x, t)
  end
  thing("BOAT", x, GROUND + 1, 0, f.dir)
  aim(f, x, f.y - 5)
  if f.open > 0 then -- the motor smokes
    for i = 0, 5 do
      local p = (t * 0.9 + i / 6) % 1
      dot(x - f.dir * 18 + math.sin(p * 6 + i) * 4, GROUND - 9 - p * 18)
    end
  else dot(x - f.dir * (24 + floor(t * 10) % 4), GROUND - 1) end
  M.bar(f)
end

return C
