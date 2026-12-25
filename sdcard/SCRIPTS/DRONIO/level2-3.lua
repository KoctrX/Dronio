-- Level 2-3: the factory. Bombers above, hunters behind. The format is explained in level1-1.lua.
return {
  w = 1760, finish = 1728, world = 2, with = "foes1 foes2",
  solids = {
    { "arch", 230, 60 }, { "wire", 640, 50, 27 }, { "house", 810, 60, 20 }, { "ditch", 940, 34 }, { "arch", 1030, 50 },
    { "house", 1230, 50, 22 }, { "wire", 1390, 60, 27 }, { "wall", 1500, 12, 20, 42 },
  },
  mines = { 890 }, guns = { 1180 },
  foes = {
    { "bomber", 110, 215 }, { "hunter", 370 }, { "jam", 715 }, { "bomber", 910, 1015 }, { "hunter", 1300 },
    { "nest", 1600 }, { "patrol", 1645, 1690 },
  },
  cards = { { "fix", 315 }, { "drone", 775 }, { "ugv", 1100 }, { "fix", 1340 }, { "drone", 1530 } },
  coins = {
    { 60, 54, 4 }, { 236, 54, 5 }, { 420, 25, 5 }, { 560, 54, 4 }, { 646, 18, 4 }, { 816, 34, 5 }, { 942, 30, 4 }, { 1034, 54, 5 }, { 1396, 50, 5 }, { 1495, 31, 3 },
  },
  safe = { 5, 60, 300, 335, 560, 610, 730, 775, 905, 990, 1070, 1085, 1285, 1340, 1470, 1515 },
  hints = {
    { 0, "THE FACTORY" }, { 45, "BOMBER! DODGE OR BOMB IT" }, { 340, "HUNTER BEHIND! LAND, TURN," }, { 440, "FACE IT AND SHOOT" },
    { 590, "JAMMER! A UGV CAN KILL IT" }, { 1275, "HUNTER BEHIND! LAND, TURN" }, { 1512, "MACHINE GUN! HIDE OR BOMB" },
  },
  bushes = { 30, 90, 330, 450, 520, 600, 760, 990, 1110, 1310, 1350, 1470, 1550 },
}
