-- Level 2-4: the centre of the city, then the helicopter. The format is explained in level1-1.lua.
return {
  w = 1960, finish = 1925, arena = 1888, world = 2, with = "foes1 foes2 boss2",
  solids = {
    { "house", 100, 60, 22 }, { "wall", 390, 12, 20, 42 }, { "arch", 560, 60 }, { "ditch", 780, 34 }, { "house", 830, 50, 18 },
    { "arch", 1250, 50 }, { "house", 1490, 40, 24 }, { "bags", 1712, 16, 15 }, { "bags", 1872, 16, 15 },
  },
  mines = { 760 }, guns = { 510 },
  foes = {
    { "nest", 130, 38 }, { "kam", 195 }, { "bomber", 670, 755 }, { "hunter", 890 }, { "patrol", 1070, 1130 },
    { "jam", 1190 }, { "kam", 1305 }, { "nest", 1575 }, { "heli", 1750, 1850 },
  },
  cards = {
    { "fix", 350 }, { "drone", 650 }, { "ugv", 1025 }, { "fix", 1330 }, { "drone", 1620 }, { "ugv", 1645 }, { "fix", 1670 }, { "fix", 1900 },
  },
  coins = {
    { 106, 32, 2 }, { 144, 32, 2 }, { 250, 54, 4 }, { 385, 31, 3 }, { 566, 54, 5 }, { 782, 30, 4 }, { 836, 36, 5 }, { 950, 40, 5 }, { 1256, 54, 5 }, { 1400, 54, 4 }, { 1494, 30, 4 },
  },
  safe = { 5, 170, 360, 408, 530, 625, 885, 1020, 1145, 1210, 1305, 1440, 1535, 1600, 1665, 1682 },
  hints = {
    { 0, "THE CENTRE. ALL TOGETHER" }, { 408, "AIR DEFENCE! USE UGV" }, { 860, "HUNTER BEHIND! LAND, TURN" },
    { 1145, "JAMMER! A UGV CAN KILL IT" }, { 1600, "HELICOPTER! FLY ABOVE IT," }, { 1690, "BOMB IT, THEN SHOOT" },
  },
  bushes = { 30, 70, 230, 320, 440, 640, 720, 910, 980, 1040, 1160, 1350, 1420, 1590, 1690, 1800, 1940 },
}
