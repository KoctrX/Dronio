-- Drawing of world 4, the winter mountains. Loaded by draw.lua for its levels only.
local Game, M = ...
local objects = assert(loadScript("/SCRIPTS/DRONIO/objects4.lua"))()
local GROUND, TOP = Game.GROUND, Game.TOP
local box, dot, thing, ink = M.box, M.dot, M.thing, M.ink
local floor, max, min = math.floor, math.max, math.min
local C = { solid = {}, foe = {}, sky = "WINTER", earth = "SNOW", line = "PEAK" }
local solid, foe = C.solid, C.foe

M.use(objects)

function solid.ditch(x, w) -- a crevasse
  local x1, x2 = max(x, 0), min(x + w, LCD_W)
  lcd.drawFilledRectangle(x1, GROUND, x2 - x1, LCD_H - GROUND, ERASE)
  ink("ROCK")
  if INK then box(x, GROUND + 1, w, 200) end
  box(x - 2, GROUND, 2, 4)
  box(x + w, GROUND, 2, 4)
end

-- a rock with y1 and y2 = its top and bottom
local function rock(x, w, y1, y2)
  ink("ROCK")
  if INK then
    box(x, y1, w, y2 - y1)
    ink()
  end
  box(x, y1, 1, y2 - y1)
  box(x + w - 1, y1, 1, y2 - y1)
  for y = y1 + 4, y2 - 3, 6 do -- cracks
    for i = 4 + y % 5, w - 6, 13 do box(x + i, y, 4, 1) end
  end
end

local function cap(x, y, w) -- snow on top
  ink("SNOW")
  box(x - 1, y, w + 2, 2)
  ink()
end

function solid.house(x, w, h)
  rock(x, w, GROUND - h, GROUND)
  cap(x, GROUND - h, w)
end
solid.bags = solid.house

-- a rock from the sky down to y: over a cave and over a tunnel
local function roof(x, w, y)
  rock(x, w, TOP, y)
  box(x, y - 1, w, 1)
  for i = 3, w - 4, 9 do box(x + i, y, 3, 1) end
end
function solid.wall(x, w, y) roof(x, w, y) end
function solid.arch(x, w) roof(x, w, GROUND - Game.PASSAGE) end

function solid.hill(x, w, h, s) -- a snowdrift
  local before = GROUND
  for i = max(0, -x), min(w - 1, LCD_W - 1 - x) do
    local y = floor(GROUND - Game.hill(s, s[2] + i + 0.5))
    ink("SNOW")
    if INK then box(x + i, y, 1, GROUND - y) end
    ink("PEAK")
    box(x + i, min(y, before), 1, max(1, math.abs(before - y)))
    before = y
  end
end

function C.decor(i, x)
  if i % 3 > 0 then thing("FIR", x, GROUND) else
    ink("ROCK")
    box(x - 4, GROUND - 3, 9, 3)
    box(x - 2, GROUND - 5, 5, 2)
  end
end

function C.back(cam) -- far peaks
  ink("PEAK")
  for i = -(cam // 5 % 70), LCD_W, 70 do
    for y = 0, 27, 3 do box(i + 35 - y, GROUND - 30 + y, 2 * y + 2, 3) end
  end
  ink("SNOW")
  for i = -(cam // 5 % 70), LCD_W, 70 do
    for y = 0, 6, 3 do box(i + 35 - y, GROUND - 30 + y, 2 * y + 2, 3) end
  end
end

function C.ground(cam)
  local t = getTime() / 100
  for i = -(cam % 23), LCD_W, 23 do box(i + 6, GROUND + 2, 5, 1) end
  ink("FLAKE")
  for i = 0, LCD_W // 13 do -- it snows
    dot((i * 29 - cam * 0.7 - t * 5) % LCD_W, TOP + (i * 17 + t * (7 + i % 4 * 2)) % 50)
  end
end

local function streaks(f, x, t, w, h)
  local x1, x2 = max(0, floor(f.start - f.x + x)), min(LCD_W, floor(f.stop - f.x + x))
  if x2 - x1 < 6 then return end
  ink("FLAKE")
  for i = 0, (x2 - x1) // 9 do
    local along, y = i * 41, TOP + 3 + i * 17 % 44
    if w > 1 then along = along - t * 110 else y = TOP + (i * 17 + t * 70) % 46 end
    box(x1 + floor(along % (x2 - x1 - w)), floor(y), w, h)
  end
end
function foe.wind(f, x, t) streaks(f, x, t, 6, 1) end
function foe.gust(f, x, t) streaks(f, x, t, 1, 5) end

function foe.ice(f, x)
  x = floor(f.start - f.x + x)
  local w = floor(f.stop - f.start)
  ink("ICE")
  box(x, GROUND, w, INK and 3 or 1)
  if not INK then box(x, GROUND + 2, w, 1) end
  for i = 4, w - 8, 14 do -- it shines
    box(x + i + 3, GROUND - 3, 3, 1)
    box(x + i, GROUND - 2, 3, 1)
  end
end

function foe.icicle(f, x, t)
  local shakes = f.left and f.left > 0 and floor(t * 20) % 2 or 0
  thing("ICICLE", x + shakes, f.y or f.stop + 9)
end

-- dots from x, y along ax, ay
local function beam(f, x, y, to, gap)
  for i = 8, to, gap do dot(x + f.ax * i, y + f.ay * i) end
end

function foe.sniper(f, x)
  local y = f.base or GROUND
  thing("SNIPER", x, y, 0, f.dir)
  if f.aim > 0 then
    ink("FIRE")
    beam(f, x, y - 5, 100, f.aim > 0.6 and 7 or 3)
  end
end

function foe.mortar(f, x, t)
  thing("MORTAR", x, GROUND, 0, f.dir)
  if f.land > 0 then -- where it will land
    local m = f.mark - f.x + x
    ink("FIRE")
    local r = 3 + floor(f.land * 5)
    box(m - r, GROUND - 1, 3, 1)
    box(m + r - 2, GROUND - 1, 3, 1)
    if t * 8 % 2 < 1 then box(m, GROUND - 4, 1, 4) end
  end
end

-- what only one level has
if Game.foes.KINDS.sled then loadScript("/SCRIPTS/DRONIO/draw4b.lua")(Game, M, foe, objects) end
if Game.foes.KINDS.twin then loadScript("/SCRIPTS/DRONIO/draw4c.lua")(Game, M, foe, objects, beam) end

return C
