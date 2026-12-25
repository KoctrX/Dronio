-- Level 2-1: the edge of the city. Roofs, basements, kamikaze UGVs. The format is explained in level1-1.lua.
return {
  w = 1560, finish = 1528, world = 2, with = "foes1 foes2",
  solids = {
    { "house", 110, 70, 18 }, { "house", 290, 60, 22 }, { "arch", 430, 70 },
    { "house", 760, 40, 24 }, { "house", 860, 50, 16 }, { "house", 1210, 60, 20 }, { "arch", 1410, 50 },
  },
  mines = { 372, 830 }, guns = { 1150 },
  foes = { { "kam", 540 }, { "kam", 930 }, { "patrol", 1300, 1365 } },
  cards = { { "drone", 215 }, { "ugv", 250 }, { "fix", 330, 38 }, { "ugv", 725 }, { "drone", 1490 } },
  coins = {
    { 40, 30, 4 }, { 116, 36, 6 }, { 296, 32, 5 }, { 440, 54, 6 }, { 610, 54, 4 }, { 804, 24, 6 }, { 1216, 34, 6 }, { 1416, 54, 5 },
  },
  safe = { 5, 200, 255, 390, 510, 690, 920, 1030, 1172, 1275, 1382, 1465 },
  hints = {
    { 0, "THE CITY! WATCH OUT" }, { 82, "LAND ON ROOFS AND DRIVE" }, { 325, "BASEMENT: UGV" },
    { 505, "KAMIKAZE! SHOOT OR FLY UP" }, { 1010, "AIR DEFENCE! USE UGV" }, { 1275, "PATROL! ONLY BOMBS HELP" },
  },
  bushes = { 20, 60, 230, 410, 540, 620, 690, 960, 1040, 1390, 1480 },
}
