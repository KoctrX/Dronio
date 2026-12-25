-- Level 4-1: the pass. Wind, ice, mortars. The format is explained in level1-1.lua.
return {
  w = 1600, finish = 1568, world = 4, with = "foes4",
  solids = {
    { "hill", 610, 40, 22 }, { "arch", 710, 60 }, { "ditch", 820, 44 }, { "ditch", 1190, 170 }, { "house", 1500, 24, 20 },
  },
  mines = { 930, 1470 }, guns = { 1030 },
  foes = {
    { "wind", 190, 350 }, { "ice", 430, 540 }, { "ice", 690, 790 }, { "mortar", 1100 }, { "wind", 1180, 1350 }, { "ice", 1395, 1450 },
  },
  cards = { { "drone", 395 }, { "ugv", 570 }, { "fix", 885 }, { "drone", 1140 }, { "ugv", 1380 } },
  coins = {
    { 60, 44, 4 }, { 210, 24, 6 }, { 290, 40, 5 }, { 450, 54, 6 }, { 614, 26, 4 }, { 720, 54, 5 }, { 826, 30, 4 }, { 1210, 20, 6 }, { 1290, 40, 5 }, { 1410, 54, 4 },
  },
  safe = { 5, 140, 370, 550, 665, 870, 950, 1130, 1365, 1540 },
  hints = {
    { 0, "THE PASS" }, { 120, "WIND! IT BLOWS DRONES BACK" }, { 370, "ICE! A UGV SLIDES" }, { 640, "TUNNEL: UGV. BRAKE EARLY" },
    { 890, "MORTAR! KEEP MOVING" }, { 1130, "WIND OVER THE GAP" },
  },
  bushes = { 30, 90, 130, 380, 560, 590, 880, 910, 1160, 1370, 1545, 1580 },
}
