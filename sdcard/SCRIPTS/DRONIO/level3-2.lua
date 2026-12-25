-- Level 3-2: the bridge. Bridges, sea drones. The format is explained in level1-1.lua.
return {
  w = 1700, finish = 1668, world = 3, with = "foes3",
  -- a bridge has the height of its deck as the last number
  solids = {
    { "ditch", 130, 200 }, { "bridge", 110, 240, 28 }, { "ditch", 440, 200 }, { "ditch", 820, 190 }, { "wire", 850, 120, 27 },
    { "ditch", 1130, 140 }, { "ditch", 1330, 140 }, { "bridge", 1110, 380, 28 }, { "bags", 1560, 24, 15 },
  },
  mines = { 790, 1540 }, guns = { 695, 1300 },
  foes = {
    { "barge", 440, 640 }, { "seadrone", 480, 636 }, { "seadrone", 545, 636 }, { "seadrone", 830, 1006 }, { "seadrone", 905, 1006 },
  },
  cards = { { "fix", 230, 32 }, { "drone", 750 }, { "ugv", 1040 }, { "fix", 1075 }, { "drone", 1510 } },
  coins = {
    { 40, 40, 4 }, { 150, 26, 6 }, { 270, 48, 5 }, { 465, 46, 5 }, { 590, 46, 4 }, { 860, 40, 5 }, { 940, 18, 4 }, { 1170, 26, 5 }, { 1330, 26, 6 }, { 1564, 32, 3 },
  },
  safe = { 5, 70, 365, 405, 730, 1020, 1080, 1500, 1590 },
  hints = {
    { 0, "THE BRIDGE" }, { 70, "FLY UNDER IT OR LAND ON IT" }, { 370, "SEA DRONES! SHOOT THEM" }, { 455, "FROM THE BARGE" },
    { 730, "MINE! FLY OR BOMB IT" }, { 1030, "AIR DEFENCE DOWN THERE!" }, { 1110, "DRIVE OVER THE BRIDGE" },
  },
  bushes = { 30, 90, 360, 400, 665, 730, 770, 1055, 1095, 1500, 1610, 1640 },
}
