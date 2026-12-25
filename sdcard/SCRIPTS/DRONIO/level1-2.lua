-- Level 1-2: ditches and the first FPV drones. The format is explained in level1-1.lua.
return {
  w = 1500, finish = 1468,
  solids = {
    { "bags", 110, 24, 15 }, { "ditch", 400, 30 }, { "net", 540, 60 },
    { "tree", 885, 24 }, { "ditch", 930, 36 }, { "hill", 1040, 20, 22 },
    { "ditch", 1195, 30 }, { "net", 1275, 54 },
  },
  mines = { 480, 790 }, guns = { 850, 1135, 1410 },
  foes = { { "fpv", 190, 26 }, { "fpv", 604, 24 }, { "fpv", 880, 30 }, { "fpv", 1160, 22 } },
  cards = { { "fix", 700 }, { "drone", 1000 }, { "ugv", 1170 } },
  coins = {
    { 60, 22, 4 }, { 260, 40, 5 }, { 400, 30, 4 }, { 548, 54, 6 }, { 730, 54, 3 }, { 935, 24, 4 }, { 1197, 34, 4 }, { 1280, 54, 5 },
  },
  safe = { 5, 60, 150, 340, 440, 500, 620, 720, 965, 1005, 1165, 1230, 1335 },
  hints = {
    { 130, "FPV! DODGE UP OR DOWN" }, { 320, "DITCH! ONLY DRONES PASS" }, { 455, "MINE, THEN NET" },
    { 610, "SHOOT IT WITH A UGV" }, { 995, "AIR DEFENCE! USE UGV" }, { 1235, "NETS STOP FPV TOO" },
  },
  bushes = { 30, 230, 330, 470, 660, 760, 1010, 1170, 1360 },
}
