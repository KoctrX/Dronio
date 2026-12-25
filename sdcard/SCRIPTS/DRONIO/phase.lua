-- A boss is beaten, but it has one more phase: boat2.lua takes the place of the rules of boss3.lua, twin2.lua of boss4.lua
-- and so on. The rules before are freed first, the radio has little memory.
local Game, F, g, f = ...
f.phase, f.more = (f.phase or 1) + 1, f.more - 1
f.rounds, f.open, f.shots, f.air, f.bombed = 0, 0, 0, nil, nil
f.born = 5 -- seconds: 2 it is only seen, then the text is there for 3 more
if f.child then f.child.hp = 0 end
F.act[f.kind], F.KINDS[f.kind] = nil, {}
Game.loaded = "" -- the next game needs the first phase again
collectgarbage()
loadScript("/SCRIPTS/DRONIO/" .. f.kind .. f.phase .. ".lua")(Game, F, g, f)
f.full = f.hp
local act = F.act[f.kind]
F.act[f.kind] = function(g, f, dt)
  f.born = f.born - dt
  if f.born < 0 then
    f.born, g.text = nil, nil
    F.act[f.kind] = act
  end
  act(g, f, dt)
end
g.safe = math.max(g.safe, 1.5)
