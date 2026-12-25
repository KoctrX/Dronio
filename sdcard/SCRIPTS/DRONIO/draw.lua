-- Drawing for screens 64 px high (color.lua makes them out of the bigger ones). Reads the state of game.lua and changes nothing in it.
local Game = ...
local objects = assert(loadScript("/SCRIPTS/DRONIO/objects.lua"))()
local TOP, GROUND = Game.TOP, Game.GROUND
local M = {}
local ink = INK or function() end -- the color of what is drawn next, only color.lua has it

-- animation; tune on the radio, its LCD is slower than a monitor
local ROTOR, IDLE = 14, 3 -- frames per second
local WHEEL = 2 -- px driven per wheel frame
local TILT = 5 -- px between nose and tail at full speed

-- on color screens the HUD goes to the top of the glass, not of the picture
local UP, up = INK and lcd.UP or 0, INK and lcd.up or ink

local floor, max, min, abs, sin, byte = math.floor, math.max, math.min, math.abs, math.sin, string.byte
local drawLine = lcd.drawLine

local function box(x, y, w, h)
  local x1, x2 = max(x, 0), min(x + w, LCD_W)
  if x2 > x1 then lcd.drawFilledRectangle(x1, y, x2 - x1, h, FORCE) end
end

local function dot(x, y)
  x, y = floor(x), floor(y)
  if x >= 0 and x < LCD_W and y >= TOP and y < LCD_H then lcd.drawPoint(x, y, FORCE) end
end

-- dir: 1 = as drawn, -1 = mirrored; tilt: px the nose goes down; squash: 0..1 of the height
local function layer(s, runs, sx, sy, dir, tilt, squash)
  if abs(tilt) < 1 and squash > 0.99 then -- almost everything is drawn like this: fast, makes no garbage
    for i = 1, #runs, 3 do
      local rx, ry, len = byte(runs, i, i + 2)
      if dir < 0 then rx = s.w - rx - len end
      local x1, x2, y = sx + rx, sx + rx + len - 1, sy + ry
      if x1 < 0 then x1 = 0 end
      if x2 >= LCD_W then x2 = LCD_W - 1 end
      if x2 >= x1 and y >= 0 and y < LCD_H then drawLine(x1, y, x2, y, SOLID, FORCE) end
    end
    return
  end
  -- the picture is cut into columns of equal vertical shift: {first column, shift}
  local cuts, prev = {}, nil
  if abs(tilt) < 1 then cuts[1] = { 0, 0 } else
    for col = 0, s.w - 1 do
      local shift = floor((col / (s.w - 1) - 0.5) * tilt * dir + 0.5)
      if shift ~= prev then cuts[#cuts + 1] = { col, shift } end
      prev = shift
    end
  end
  for i = 1, #runs, 3 do
    local rx, ry, len = byte(runs, i, i + 2)
    if dir < 0 then rx = s.w - rx - len end
    ry = sy + s.h - 1 - floor((s.h - 1 - ry) * squash)
    for n, c in ipairs(cuts) do
      local stop = cuts[n + 1] and cuts[n + 1][1] or s.w
      local x1 = max(sx + max(rx, c[1]), 0)
      local x2 = min(sx + min(rx + len, stop), LCD_W) - 1
      local ly = ry + c[2]
      if x2 >= x1 and ly >= 0 and ly < LCD_H then lcd.drawLine(x1, ly, x2, ly, SOLID, FORCE) end
    end
  end
end

local function frame(list, n) return list[floor(n) % #list + 1] end

local function sprite(s, sx, sy, moveFrame, t, dir, tilt, squash)
  if sx >= LCD_W or sx + s.w <= 0 then return end
  dir, tilt, squash = dir or 1, tilt or 0, squash or 1
  layer(s, s.base, sx, sy, dir, tilt, squash)
  if s.move then layer(s, frame(s.move, moveFrame), sx, sy, dir, tilt, squash) end
  if s.idle then layer(s, frame(s.idle, t * IDLE), sx, sy, dir, tilt, squash) end
end

-- place = draw1.lua and so on, what only this world has; shown = its number; more = its sprites
local place, shown, more

-- a thing of the level: middle at x, bottom at y
local function thing(name, x, y, t, dir)
  local s = objects[name] or more[name]
  ink(name)
  sprite(s, floor(x - s.w / 2), floor(y) - s.h, 0, t or 0, dir)
  ink()
end

-- dust flying along the ground from x to the side dir
local function dust(x, dir, t)
  for i = 0, 3 do
    local p = (t * 2.5 + i / 4) % 1
    dot(x + dir * p * 12, GROUND - 1 - floor(p * (2 + i % 2 * 3)))
  end
end

local solid = {}

function solid.bags(x, w, h)
  for row = 0, h // 5 - 1 do
    local shift = row % 2 * 4
    for i = shift, w - 8 - shift, 8 do thing("BAG", x + i + 4, GROUND - row * 5) end
  end
end

function solid.wire(x, w, y)
  ink("NET")
  box(x, y, w, 1)
  for i = 6, w - 4, 12 do box(x + i, y + 1, 5, 1) end -- hangs a little
  for i = 0, w, w do
    box(x + i - 1, y - 4, 2, GROUND - y + 4)
    box(x + i - 4, y - 2, 8, 1)
  end
end

local function player(g, cam)
  if g.safe > 0 and floor(g.t * 10) % 2 == 0 then return end
  local s, t = g.char[g.form], g.t
  local sx, sy = floor(g.x) - cam + (g.w - s.w) // 2, floor(g.y + 0.5) + g.h - s.h
  local gap = GROUND - sy - s.h -- px of air below
  local tilt = 0
  if g.form == "drone" then
    if g.char.name == "STORK" then tilt = g.vy / g.stat.fy * TILT * 1.5 -- a plane pitches when it climbs or dives
    else tilt = g.vx * g.face / g.stat.fx * TILT end
    -- near the ground there is no room to tilt or sway
    tilt = max(-gap * 2, min(tilt, gap * 2))
    if gap > 1 then sy = sy + floor(sin(t * 5) + 0.5) end
    if gap < 12 then
      dust(sx + s.w // 2 + 6, 1, t)
      dust(sx + s.w // 2 - 6, -1, t)
    end
  elseif gap == 0 and abs(g.vx) > 15 then
    dust(g.face > 0 and sx or sx + s.w, -g.face, t)
  end
  local squash = 1
  if g.morph > 0 then
    local p = 1 - g.morph / Game.MORPH
    squash = 0.25 + 0.75 * abs(p * 2 - 1)
    for i = 0, 11 do -- sparks
      local a, far = i * math.pi / 6, 6 + p * 14
      dot(sx + s.w / 2 + math.cos(a) * far, sy + s.h / 2 + sin(a) * far * 0.7)
    end
  end
  ink(g.char.name)
  sprite(s, sx, sy, g.form == "drone" and g.rotor * ROTOR or g.roll / WHEEL, t, g.face, tilt, squash)
  ink()
end

local function wreck(x, y, t)
  thing("WRECK", x, y)
  for i = 0, 2 do -- smoke
    local p = (t * 0.6 + i / 3) % 1
    dot(x + sin(p * 5 + i) * 3, y - 7 - p * 14)
  end
end

local function gun(u, x, t)
  if u.hp <= 0 then return wreck(x, GROUND, t) end
  if u.hit > 0 and floor(t * 20) % 2 == 0 then return end
  thing("GUN", x, GROUND, t)
  for i = 3, 11 do
    dot(x + u.ax * i, GROUND - 10 + u.ay * i)
    dot(x + u.ax * i, GROUND - 9 + u.ay * i)
  end
end

local foe = {}

function foe.jam(f, x, t)
  thing("JAM", x, GROUND, t * 2)
  for y = TOP, GROUND - 1 do -- the edge of its zone, dashes that run down
    if (y - floor(t * 8)) % 6 < 3 then
      local r = math.sqrt(Game.foes.JAM ^ 2 - (GROUND - 10 - y) ^ 2)
      dot(x - r, y)
      dot(x + r, y)
    end
  end
end

function foe.patrol(f, x, t)
  ink("PATROL")
  sprite(objects.PATROL, floor(x) - 11, GROUND - 11, 0, t, f.dir)
end

local function foes(g, cam, t)
  for _, f in ipairs(g.foes) do
    local x = (f.x or 0) - cam
    if x > -70 and x < LCD_W + 70 then
      if f.hp > 0 then
        if f.fly ~= false and (f.hit <= 0 or t * 20 % 2 < 1) then (place.foe[f.kind] or foe[f.kind])(f, x, t) end
      elseif f.open then wreck(x - 10, GROUND, t); wreck(x + 9, GROUND, t + 1)
      elseif f.kind == "jam" or f.kind == "patrol" or f.kind == "nest" then wreck(x, f.base or GROUND, t) end
      ink()
    end
  end
end

-- HP of a boss, under the road: above it flies the drone; small boxes = its next phases
function M.bar(f)
  local x, more = (LCD_W - 36) // 2, f.more or 0
  lcd.drawFilledRectangle(x - 1, GROUND + 1, 38 + more * 5, 3, ERASE)
  ink()
  box(x, GROUND + 1, 36 * f.hp // f.full, 2)
  for i = 1, more do box(x + 33 + i * 5, GROUND + 1, 3, 2) end
end

local function mine(m, x, t)
  if m.gone then return end
  thing("MINE", x, LCD_H)
  if t % 1.5 < 0.3 then dot(x, GROUND - 4) end
end

local CARD = { drone = "DRONES", ugv = "UGVS", fix = "FIX" }

local function hud(g)
  up(UP)
  lcd.drawRectangle(0, 0, 30, 7, FORCE)
  ink("HP")
  box(2, 2, math.ceil(26 * max(0, g.hp) / g.stat.hp), 3)
  ink()
  for i = 0, Game.STOCK - 1 do
    if i < g.drone then thing("DRONES", 36 + i * 8, 6) else box(35 + i * 8, 3, 2, 1) end
    if i < g.ugv then thing("UGVS", 63 + i * 8, 6) else box(62 + i * 8, 3, 2, 1) end
  end
  local score = tostring(g.score)
  lcd.drawText(LCD_W - (INK and lcd.width(score, SMLSIZE) + 1 or #score * 5), 1, score, SMLSIZE)
  if g.alarm and floor(g.t * 6) % 2 == 0 then lcd.drawText(87, 0, "!") end
  up(0)
end

-- text: what to write in the sky, drawn under the machines and shells, so it never hides them
local function scene(g, cam, text)
  local t = g.t
  local world = g.level.world or 1
  if shown ~= world then
    shown, place = world, nil
    place = assert(loadScript("/SCRIPTS/DRONIO/draw" .. world .. ".lua"))(Game, M)
    if INK then INK(place.sky, true) end
  end
  if INK then
    if place.back then place.back(cam) end
    ink(place.earth)
    box(0, GROUND, LCD_W, 200) -- down to the end of the screen, however high it is
  end
  ink(place.line)
  box(0, GROUND, LCD_W, 1)
  place.ground(cam)
  ink()
  for i, x in ipairs(g.level.bushes) do
    if x - cam > -20 and x - cam < LCD_W + 20 then place.decor(i, x - cam) end
  end
  for _, s in ipairs(g.level.solids) do
    local x = s[2] - cam
    if x < LCD_W and x + s[3] > 0 then (place.solid[s[1]] or solid[s[1]])(x, s[3], s[4], s, t) end
    ink()
  end
  if text then
    up(UP)
    lcd.drawFilledRectangle(0, TOP, #text * 5, 7, ERASE)
    lcd.drawText(1, TOP, text, SMLSIZE)
    up(0)
  end

  for _, m in ipairs(g.mines) do mine(m, m.x - cam, t) end
  for _, u in ipairs(g.guns) do
    if abs(u.x - cam - LCD_W / 2) < LCD_W / 2 + 16 then gun(u, u.x - cam, t) end
  end
  if #g.foes > 0 then foes(g, cam, t) end
  for i, x in ipairs(g.coinx) do
    if x and x - cam > -3 and x - cam < LCD_W + 3 then thing("COIN", x - cam, g.coiny[i] + 3, t + i * 0.2) end
  end
  for _, c in ipairs(g.cards) do
    local x, y = c.x - cam, c.y - 4 + floor(sin(t * 4) + 0.5)
    if not c.gone and x > 6 and x < LCD_W - 6 then
      thing(CARD[c.kind], x, y)
      lcd.drawRectangle(x - 6, y - 8, 11, 11, FORCE)
    end
  end
  -- landing pad
  local pad = g.level.finish - cam
  box(pad - 12, GROUND - 1, 40, 3)
  box(pad + 24, 34, 1, GROUND - 34)
  ink("FLAG")
  for i = 0, 2 do box(pad + 25, 34 + i * 2, 8 - i * 2, 2) end
  ink()

  for _, b in ipairs(g.bombs) do thing("BOMB", b.x - cam, b.y + 2) end
  for _, b in ipairs(g.bullets) do box(floor(b.x) - cam, floor(b.y), 4, 1) end
  for _, b in ipairs(g.shells) do
    if b.fast then
      dot(b.x - cam, b.y)
      dot(b.x - cam - b.vx * 0.01, b.y - b.vy * 0.01)
    else
      thing("SHELL", b.x - cam, b.y + 2)
    end
  end
  if g.dead <= 0 then player(g, cam) end
  if g.jam then -- noise around the drone
    for i = 0, 7 do dot(g.x - cam + (t * 97 + i * 31) % g.w, g.y - 3 + (t * 71 + i * 17) % (g.h + 6)) end
  end
  ink("FIRE")
  for _, b in ipairs(g.booms) do
    for i = 0, b.size do
      local a, far = i * 2.4, b.size * (0.3 + b.t * 2) * (0.5 + i % 3 * 0.25)
      dot(b.x - cam + math.cos(a) * far, min(GROUND - 1, b.y + sin(a) * far))
    end
  end
  ink()
end

function M.play(g, dt, debug)
  local t = g.t
  local cam = floor(max(0, min(g.x - 30, g.edge - LCD_W)))
  local text
  for _, h in ipairs(g.level.hints) do
    -- shown for the first 80 px after its place, blinking
    if g.x >= h[1] and g.x < h[1] + 80 and t % 1 < 0.75 then text = h[2] end
  end
  if g.text then text = g.text end
  if g.locked > 0 then text = "DESTROY THE BOSS FIRST" end
  if g.denied > 0 then text = "NO ROOM TO TURN" end
  if debug and not text then text = floor(dt * 1000) .. "ms " .. floor(getAvailableMemory() / 1024) .. "k" end
  scene(g, cam, text)
  hud(g)
  if g.alarm and floor(t * 6) % 2 == 0 then
    local x = floor(g.x) - cam + g.w // 2
    if g.y > TOP + (text and not INK and 17 or 8) then lcd.drawText(x, floor(g.y) - 9, "!") end
  end
end

-- the sprites of a world, for its victory screens; draw1.lua and draw2.lua do it too
function M.use(list) more = list end

-- frees what only one world has; it comes back with the next picture
function M.forget()
  place, shown, more = nil, nil, nil
  if INK then INK(nil, true) end -- the blue sky again
end

-- for win.lua and the menus
M.sprite, M.thing, M.box, M.dot, M.wreck, M.ink, M.scene, M.up, M.UP = sprite, thing, box, dot, wreck, ink, scene, up, UP

return M
