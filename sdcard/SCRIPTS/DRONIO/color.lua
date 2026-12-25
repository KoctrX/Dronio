-- For radios with a color screen. Replaces lcd, LCD_W and LCD_H, so that the rest of the game still
-- draws a picture 64 px high; here every pixel becomes S times bigger and gets a color.
-- The firmware starts every script with fresh globals, so nothing is left for other scripts.
local real, W, H = lcd, LCD_W, LCD_H
local S = math.min(W // 128, H // 64)
local X, Y = W % S // 2, (H - 64 * S) // 2 -- the picture is in the middle, sky above it, earth below

local function rgb(c) return real.RGB(c >> 16, c >> 8 & 255, c & 255) end
local SKY, INK_COLOR = rgb(0xBFE3F5), rgb(0x16242C)
local colors = {
  BEE = 0xB86E00, DART = 0xC22318, YAGA = 0x6A2FA0, STORK = 0x1A4CA8,
  EARTH = 0x8A6A45, GRASS = 0x2F7A2A, TREE = 0x2F6B2A, BUSH = 0x3C8A34, HILL = 0x8A6A45, WATER = 0x1F6FC0,
  NET = 0x4E5B63, BAG = 0x7A5A2C, WRECK = 0x3A3A3A, COIN = 0xC98200, FIX = 0xD0201A, FLAG = 0xD0201A,
  GUN = 0x7A2430, FPV = 0x7A2430, JAM = 0x7A2430, PATROL = 0x7A2430, BOSS = 0x7A2430, SHELL = 0xD0201A,
  HP = 0x1E8A3C, FIRE = 0xD84A00,
}
for name, c in pairs(colors) do colors[name] = rgb(c) end
local ink = INK_COLOR

-- the biggest fonts that are not bigger than the letters of the small screens: 6x8 px, SMLSIZE = 5x7 px
local function font(w, h)
  for _, f in ipairs({ XXLSIZE, DBLSIZE, MIDSIZE, 0, SMLSIZE }) do
    local tw, th = real.sizeText("SETTINGS", f)
    if tw <= 8 * w * S and th <= (h + 2) * S then return { f, (h * S - th) // 2 } end
  end
  return { TINSIZE or SMLSIZE, 0 }
end
local normal, small = font(6, 8), font(5, 7)

local function fill(x, y, w, h, flags)
  real.drawFilledRectangle(X + x * S, Y + y * S, w * S, h * S, flags == ERASE and SKY or ink)
end

FORCE, ERASE = 0, 1 -- color radios do not have them
LCD_W, LCD_H = W // S, 64
lcd = {
  clear = function() real.clear(SKY) end,
  drawFilledRectangle = fill,
  drawPoint = function(x, y) fill(x, y, 1, 1) end,
  drawLine = function(x1, y1, x2, y2, pattern) -- x1 <= x2, y1 <= y2, never diagonal
    if pattern == SOLID then return fill(x1, y1, x2 - x1 + 1, y2 - y1 + 1) end
    for y = y1, y2, 2 do fill(x1, y, 1, 1) end
  end,
  drawRectangle = function(x, y, w, h)
    fill(x, y, w, 1)
    fill(x, y + h - 1, w, 1)
    fill(x, y, 1, h)
    fill(x + w - 1, y, 1, h)
  end,
  drawText = function(x, y, text, flags)
    local f = flags == SMLSIZE and small or normal
    real.drawText(X + x * S, Y + y * S + f[2], text, f[1] | ink)
  end,
}

-- the color of everything that is drawn next, by name; without a name = the usual dark one
function INK(name) ink = colors[name] or INK_COLOR end

-- a place on the glass -> the same place in the picture
return function(x, y) return (x - X) // S, (y - Y) // S end
