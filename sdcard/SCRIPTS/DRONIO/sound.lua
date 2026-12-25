-- What one hears in a level. loadScript(...)(g) -> f(g), called after every Game.update(): it compares the game with the
-- frame before, so the rules know nothing about sounds. At most one sound a frame, the most important first.
local g = ...
local hp, lost, coins, stock, form, cool, denied, boom = g.hp, g.lost, g.coins, g.drone + g.ugv, g.form, g.cool, g.denied, nil
local seen = -9 -- when something aimed at the machine for the last time

return function(g)
  local machines, last = g.drone + g.ugv, g.booms[#g.booms]
  local hz, ms, step -- step = change of Hz in a ms
  local flags = PLAY_NOW -- dropped while another one of them sounds; 0 = waits for its turn; + 1 = twice
  if g.lost > lost then hz, ms, step, flags = 900, 500, -1, 0
  elseif g.denied > denied then hz, ms = 300, 150
  elseif g.hp < hp then hz, ms, step = 500, 100, -2
  elseif machines > stock or g.hp > hp and hp > 0 then hz, ms, step, flags = 900, 150, 5, 0 -- a card
  elseif g.form ~= form then
    hz, ms, step = 650, 110, 6
    if form == "drone" then hz, step = 1300, -6 end
  elseif g.coins > coins then hz, ms, step = 1800, 60, 10
  elseif last and last ~= boom and last.size > 5 then hz, ms, step = 750, 200, -2
  elseif g.cool > cool then
    hz, ms, step = 1700, 40, -15
    if form == "drone" then hz, ms, step = 1400, 130, -5 end
  elseif g.alarm and g.t - seen > 1 then hz, ms, flags = 2600, 50, flags + 1 end
  if hz then playTone(hz, ms, 40, flags, step or 0) end
  if g.alarm then seen = g.t end
  hp, lost, coins, stock, form, cool, denied, boom = g.hp, g.lost, g.coins, machines, g.form, g.cool, g.denied, last
end
