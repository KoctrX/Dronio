-- Level 3-1: the crossing. Barges, sea mines. The format is explained in level1-1.lua.
return {
  w = 1640, finish = 1608, world = 3, with = "foes3",
  solids = {
    { "ditch", 160, 130 }, { "ditch", 420, 180 }, { "ditch", 810, 220 }, { "wire", 850, 110, 27 },
    { "ditch", 1130, 200 }, { "bags", 1490, 24, 15 },
  },
  mines = { 730, 1470 }, guns = { 655, 1385 },
  foes = {
    { "barge", 160, 290 }, { "barge", 420, 600 }, { "barge", 1130, 1330 },
    { "seamine", 880 }, { "seamine", 935 }, { "seamine", 990 }, { "seamine", 1245 },
  },
  cards = { { "drone", 60 }, { "ugv", 85 }, { "fix", 110 }, { "ugv", 345 }, { "fix", 1075 }, { "drone", 1435 } },
  coins = {
    { 170, 48, 6 }, { 232, 24, 5 }, { 330, 54, 3 }, { 450, 46, 5 }, { 560, 46, 3 }, { 690, 54, 3 }, { 860, 40, 5 }, { 960, 20, 5 }, { 1150, 46, 5 }, { 1290, 46, 3 }, { 1494, 32, 3 },
  },
  safe = { 5, 120, 305, 370, 690, 750, 1040, 1085, 1430, 1530 },
  hints = {
    { 0, "THE RIVER! UGVS SINK" }, { 100, "LAND ON THE BARGE" }, { 335, "AIR DEFENCE! CROSS THE" }, { 420, "RIVER AS A UGV ON DECK" },
    { 750, "SEA MINES! DO NOT TOUCH" }, { 1040, "SHOOT THE MINE AHEAD" }, { 1430, "MINE! FLY OR BOMB IT" },
  },
  bushes = { 30, 134, 305, 372, 398, 715, 770, 1048, 1108, 1345, 1540, 1575 },
}
