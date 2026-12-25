-- The victory screens, one scene after each level. Loaded when a level is won, freed by the next one.
-- The scenes of world 1 are in win1.lua, of world 2 in win2.lua and so on; W has what they need to draw.
local Draw, world, chars = ...
local ink = Draw.ink
local W = {}
local LAND = 41 -- y of the ground here
local floor, min, max, sin, cos = math.floor, math.min, math.max, math.sin, math.cos
-- the scenes are made for 128 px, on wider screens they are in the middle
local MID = (LCD_W - 128) // 2
local function box(x, y, w, h) Draw.box(MID + x, y, w, h) end
local function dot(x, y) Draw.dot(MID + x, y) end
local function thing(name, x, y, t) Draw.thing(name, MID + x, y, t) end
local function sprite(s, x, ...) Draw.sprite(s, MID + x, ...) end
local function text(x, y, s) lcd.drawText(MID + x, y, s, SMLSIZE) end
local function machine(c, form, x, y, move, t, dir, squash)
  local s = c[form]
  ink(c.name)
  sprite(s, floor(x - s.w / 2), floor(y) - s.h, move, t, dir, 0, squash)
  ink()
end

-- a firework that opens again and again at x, y
local function firework(x, y, t)
  local p = t % 1.6 / 0.9
  if t < 0 or p > 1 then return end
  ink("FIRE")
  if p < 0.3 then dot(x, LAND - (LAND - y) * p / 0.3) return ink() end
  for i = 0, 15 do
    local a, r = i * 2.4, (p - 0.3) * 20 * (0.6 + i % 3 * 0.2)
    dot(x + cos(a) * r, y + sin(a) * r * 0.8 + p * p * 4)
  end
  ink()
end

local function drone(c, x, y, t, dir, squash) machine(c, "drone", x, y, t * 14, t, dir, squash) end
local function ugv(c, x, y, t, way, squash) machine(c, "ugv", x, y, way / 2, t, 1, squash) end

W.LAND, W.MID, W.chars = LAND, MID, chars
W.box, W.dot, W.thing, W.sprite, W.text, W.machine, W.firework, W.drone, W.ugv = box, dot, thing, sprite, text, machine, firework, drone, ugv
local scenes = assert(loadScript("/SCRIPTS/DRONIO/win" .. world .. ".lua"))(W, Draw)

-- n = number of the level in its world, r = what to write: time, coins, total, lost, score, place in the records or nil
function W.draw(n, title, c, t, r)
  scenes[n](c, t)
  ink("GRASS")
  Draw.box(0, LAND, LCD_W, 1)
  ink()
  lcd.drawFilledRectangle(MID + floor(62 - #title * 3), 0, #title * 6 + 2, 8, ERASE)
  lcd.drawText(MID + floor(64 - #title * 3), 0, title)
  local p = max(0, min(1, (t - 1) / 2)) -- the numbers run up
  text(2, 43, "TIME " .. floor(r.time * p) .. "S")
  text(66, 43, "COINS " .. floor(r.coins * p) .. "/" .. r.total)
  text(2, 50, "LOST " .. r.lost)
  text(66, 50, "SCORE " .. floor(r.score * p))
  if r.place and t > 3 then text(100, 57, "TOP " .. r.place) end
  if t > 3 and t % 1 < 0.7 then text(39, 57, "PRESS ENTER") end
end

return W
