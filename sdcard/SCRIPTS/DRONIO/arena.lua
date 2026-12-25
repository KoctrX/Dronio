-- Waits for the player at the arena of a boss, nobody sees the boss until then. In place of the function of sound.lua:
-- loadScript(...)(g, Draw, world, that function or nil) -> f(g), returns the scene (intro.lua) when it is time for it.
local g, Draw, world, sound = ...
local f, on = g.boss, sound and true
f.fly = false

return function()
  if sound then sound(g) end
  if g.dead <= 0 and g.x + g.w / 2 > f.start - 130 and g.state == "play" then
    sound = nil
    collectgarbage()
    return loadScript("/SCRIPTS/DRONIO/intro.lua")(g, Draw, world, on)
  end
end
