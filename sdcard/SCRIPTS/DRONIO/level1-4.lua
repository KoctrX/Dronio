-- Level 1-4: all together, then the boss. The format is explained in level1-1.lua.
return {
  w = 1760, finish = 1725, arena = 1690, -- the right end while the boss is there
  solids = {
    { "wire", 120, 60, 27 }, { "ditch", 390, 34 }, { "net", 495, 54 }, { "hill", 735, 24, 22 },
    { "hill", 930, 20, 22 }, { "ditch", 1085, 34 }, { "net", 1165, 60 }, { "bags", 1370, 24, 15 },
  },
  mines = { 455, 775 }, guns = { 310, 1025, 1305 },
  with = "foes1 boss1",
  foes = {
    { "fpv", 60, 40 }, { "fpv", 340, 24 }, { "hog", 478 }, { "patrol", 590, 670 }, { "jam", 820 },
    { "fpv", 1050, 26 }, { "boss", 1590 },
  },
  cards = { { "drone", 700 }, { "ugv", 1060 }, { "fix", 890 }, { "drone", 1335 }, { "ugv", 1405 }, { "fix", 1430 } },
  coins = {
    { 128, 18, 5 }, { 215, 54, 3 }, { 392, 32, 4 }, { 500, 54, 5 }, { 735, 24, 4 }, { 860, 54, 3 }, { 1088, 30, 4 }, { 1172, 54, 6 },
  },
  safe = { 5, 60, 200, 330, 425, 550, 685, 850, 895, 950, 1050, 1120, 1230, 1335, 1400, 1440 },
  hints = {
    { 0, "ALL TOGETHER NOW" }, { 190, "AIR DEFENCE! USE UGV" }, { 550, "PATROL! ONLY BOMBS HELP" },
    { 700, "JAMMER! A UGV CAN KILL IT" }, { 1440, "BOSS! BOMB IT FROM ABOVE" }, { 1525, "HATCH OPEN = UGV, SHOOT" },
  },
  bushes = { 30, 240, 360, 440, 690, 880, 1060, 1240, 1450, 1700 },
}
