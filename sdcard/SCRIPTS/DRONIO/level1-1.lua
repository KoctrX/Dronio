-- Level 1-1: field and tree line. x grows to the right, everything stands on the ground.
return {
  w = 1430, finish = 1398,
  -- kind, x, width, height (nets, trees, arches and ditches have none, wires: y, walls: y of both ends of the hole)
  solids = {
    { "tree", 90, 24 }, { "bags", 160, 24, 15 },
    { "net", 270, 60 },
    { "hill", 440, 50, 22 },
    { "tree", 860, 24 }, { "hill", 945, 20, 22 },
    { "net", 1210, 60 },
  },
  mines = { 400, 550, 1196 },
  guns = { 760, 1040, 1340 },
  -- a card or a foe that stands on a roof has the y of the roof as the third number
  cards = { { "drone", 505 }, { "ugv", 900 }, { "fix", 1115 } },
  -- x and y of the first coin, how many
  coins = { { 40, 30, 4 }, { 156, 24, 4 }, { 278, 54, 6 }, { 448, 24, 5 }, { 640, 35, 4 }, { 690, 54, 3 }, { 975, 50, 3 }, { 1220, 54, 5 } },
  -- where the next machine appears: never near a gun or on a mine
  safe = { 5, 125, 195, 340, 495, 575, 620, 795, 910, 1075, 1140 },
  -- x, text shown when the player gets there
  hints = {
    { 0, "FLY WITH BOTH STICKS" }, { 195, "NET! TURN INTO UGV" }, { 335, "MINE! FLY OR BOMB IT" },
    { 590, "AIR DEFENCE! USE UGV" }, { 890, "HOP, LAND, TURN, FIRE" }, { 1110, "BOMB IT, THEN USE UGV" },
  },
  bushes = { 30, 205, 360, 600, 680, 815, 1090, 1165, 1290 },
}
