-- Level 1-3: wires, hedgehogs, jammer, patrols. The format is explained in level1-1.lua.
return {
  w = 1620, finish = 1590,
  solids = {
    { "wire", 100, 70, 27 }, { "net", 285, 54 }, { "wire", 655, 40, 27 },
    { "hill", 960, 24, 22 }, { "wire", 1010, 60, 27 }, { "ditch", 1345, 30 }, { "net", 1430, 50 },
  },
  mines = { 628 }, guns = { 890, 1265 },
  foes = {
    { "hog", 268 }, { "patrol", 440, 540 }, { "jam", 715 }, { "fpv", 985, 40 }, { "patrol", 1085, 1165 },
    { "hog", 1415 }, { "patrol", 1530, 1565 },
  },
  cards = { { "drone", 575 }, { "fix", 800 }, { "ugv", 1300 } },
  coins = {
    { 50, 45, 3 }, { 112, 18, 6 }, { 290, 54, 5 }, { 460, 20, 5 }, { 745, 54, 4 }, { 1018, 50, 5 }, { 1346, 34, 4 }, { 1434, 54, 5 },
  },
  safe = { 5, 60, 180, 215, 350, 385, 590, 740, 800, 910, 1072, 1185, 1300, 1380, 1485 },
  hints = {
    { 30, "WIRES! OVER OR UNDER" }, { 190, "BOMB IT, THEN USE UGV" }, { 345, "PATROL! ONLY BOMBS HELP" },
    { 580, "JAMMER! A UGV CAN KILL IT" }, { 1380, "BOMB IT, THEN USE UGV" }, { 1484, "PATROL! ONLY BOMBS HELP" },
  },
  bushes = { 40, 200, 360, 420, 600, 780, 830, 1200, 1320, 1500 },
}
