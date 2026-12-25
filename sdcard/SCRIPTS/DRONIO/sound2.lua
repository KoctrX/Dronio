-- The sounds of a fight with a boss. loadScript(...)(g, f of sound.lua, two notes of the boss) -> f(g), calls that one too.
local g, usual, a, b = ...
local f = g.boss
local hp, open, rounds = f.hp, f.open, f.rounds

return function(g)
  local over = f.hp <= 0 and hp > 0
  if over then a, b = 1047, 1568 end
  if over or f.hp > hp then playTone(1000, 800, 60, 0, -1) end -- destroyed, or its next phase begins
  if over or f.hp > hp or f.rounds ~= rounds then -- it is closed again
    playTone(a, 160, 20, 0)
    playTone(b, 300, 20, 0)
  elseif f.hp < hp then playTone(2300, 70, 0, PLAY_NOW, -12)
  elseif f.open > open then playTone(500, 250, 0, 0, 4) end -- shoot now
  hp, open, rounds = f.hp, f.open, f.rounds
  usual(g)
end
