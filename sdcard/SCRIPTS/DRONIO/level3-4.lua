-- Level 3-4: the fairway, then the gunboat. The format is explained in level1-1.lua.
return {
  w = 1935, finish = 1900, arena = 1838, world = 3, with = "foes3 boss3",
  solids = {
    { "ditch", 150, 150 }, { "bridge", 120, 200, 28 }, { "house", 440, 50, 20 }, { "ditch", 670, 180 }, { "house", 1130, 40, 20 },
    { "ditch", 1290, 160 }, { "wire", 1310, 110, 27 }, { "bags", 1586, 16, 15 }, { "ditch", 1650, 126 }, { "bags", 1822, 16, 15 },
  },
  mines = { 620 }, guns = { 550, 905 },
  foes = {
    { "barge", 150, 300 }, { "flak", 1 }, { "barge", 670, 850 }, { "seamine", 790 }, { "seadrone", 700, 846 }, { "load", 385 },
    { "fiber", 965, 36 }, { "load", 1225 }, { "seadrone", 1300, 1446 }, { "seamine", 1365 }, { "boat", 1676, 1750 },
  },
  cards = {
    { "fix", 335 }, { "ugv", 600 }, { "fix", 950 }, { "drone", 980 }, { "drone", 1480 }, { "ugv", 1510 }, { "fix", 1540 }, { "fix", 1860 },
  },
  coins = {
    { 160, 26, 6 }, { 367, 54, 5 }, { 446, 34, 5 }, { 690, 46, 5 }, { 800, 46, 4 }, { 1040, 54, 5 }, { 1134, 34, 4 }, { 1320, 40, 4 }, { 1380, 18, 4 },
  },
  safe = { 5, 50, 325, 412, 585, 640, 940, 990, 1085, 1175, 1265, 1465, 1500, 1545, 1612 },
  hints = {
    { 0, "THE FAIRWAY. ALL TOGETHER" }, { 100, "FLAK! DRIVE ABOVE IT" }, { 455, "AIR DEFENCE! USE UGV" }, { 640, "CROSS IT ON THE BARGE" }, { 940, "FIBER DRONE! SHOOT OR DODGE" },
    { 1450, "GUNBOAT! BOMB ITS STERN" }, { 1530, "THEN SHOOT FROM THE BANK" },
  },
  bushes = { 30, 80, 350, 415, 510, 600, 640, 960, 1010, 1090, 1190, 1270, 1460, 1500, 1560, 1790, 1850 },
}
