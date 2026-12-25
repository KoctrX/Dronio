-- The end of the game, after the victory screen of the last level: everybody passes by the mountains, the credits go above.
local Draw, chars = ...
local logo = assert(loadScript("/SCRIPTS/DRONIO/logo.lua"))().LOGO
local ink, box, dot = Draw.ink, Draw.box, Draw.dot
local MID, LAND = (LCD_W - 128) // 2, 56
local floor, sin = math.floor, math.sin
local PAGE = 2.6 -- seconds

-- like win.draw; r = what the victory screen has shown: time, coins, total, lost, score
return { last = true, draw = function(_, _, _, t, r)
  ink("PEAK")
  for i = 0, LCD_W - 1, 2 do -- the mountains
    local a = i * 0.045
    local y = floor(33 - 6 * math.abs(sin(a)) - 5 * math.abs(sin(a * 2.3 + 1)))
    if INK then box(i, y, 2, LAND - y) elseif i % 4 == 0 then dot(i, y) end
  end
  ink("SNOW")
  box(0, LAND, LCD_W, INK and 200 or 1)
  ink()
  box(0, LAND, LCD_W, 1)
  local way = LCD_W + 200
  for i, c in ipairs(chars) do
    local gone = t * 24 + 80 - i * 46
    if gone > 0 then
      local x = floor(gone % way - 40)
      ink(c.name)
      Draw.sprite(c.drone, x + 8, 32 - c.drone.h // 2 + floor(sin(t * 4 + i * 2) * 2), t * 14, t)
      Draw.sprite(c.ugv, x, LAND - c.ugv.h, x / 2, t)
    end
  end
  ink("FLAKE")
  for i = 0, LCD_W // 12 do dot((i * 29 - t * 6) % LCD_W, 22 + (i * 17 + t * (7 + i % 4 * 2)) % 33) end
  ink()
  local n = floor(t / PAGE) % 5
  if n == 0 then
    ink("FLAG")
    Draw.sprite(logo, MID + (128 - logo.w) // 2, 4)
    return ink()
  end
  local s
  if n == 1 then s = "BY KOCTRX"
  elseif n == 2 then s = "4 WORLDS  16 LEVELS"
  elseif n == 3 then s = string.format("%d:%02d  SCORE %d", floor(r.time) // 60, floor(r.time) % 60, r.score)
  else s = "THANKS FOR PLAYING!" end
  lcd.drawText(MID + 64 - #s * 3, 6, s)
end }
