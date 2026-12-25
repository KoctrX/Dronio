-- Level 4-2: the caves. Icicles, snipers. The format is explained in level1-1.lua.
return {
  w = 1700, finish = 1668, world = 4, with = "foes4",
  solids = {
    { "wall", 160, 200, 34, 60 }, { "ditch", 420, 44 }, { "wall", 520, 170, 34, 60 }, { "bags", 850, 20, 15 }, { "house", 930, 44, 22 },
    { "house", 1235, 40, 22 }, { "ditch", 1360, 90 }, { "wall", 1490, 110, 34, 60 },
  },
  mines = { 1330, 1560 }, guns = { 1195 },
  foes = {
    { "icicle", 215, 34 }, { "icicle", 270, 34 }, { "icicle", 325, 34 }, { "ice", 540, 660 }, { "icicle", 590, 34 }, { "icicle", 640, 34 },
    { "sniper", 938, 38 }, { "sniper", 1243, 38 }, { "gust", 1350, 1460 }, { "icicle", 1530, 34 },
  },
  cards = { { "drone", 390 }, { "fix", 730 }, { "ugv", 1010 }, { "fix", 1050 }, { "drone", 1300 }, { "ugv", 1475 } },
  coins = {
    { 40, 44, 4 }, { 180, 54, 3 }, { 235, 50, 3 }, { 290, 54, 3 }, { 425, 30, 4 }, { 550, 54, 4 }, { 605, 54, 3 }, { 950, 34, 3 }, { 1366, 26, 8 }, { 1500, 42, 3 }, { 1570, 42, 3 },
  },
  safe = { 5, 120, 370, 480, 700, 760, 1000, 1080, 1295, 1465, 1610 },
  hints = {
    { 0, "THE CAVES" }, { 90, "FLY LOW OR DRIVE" }, { 175, "ICICLES FALL! BRAKE" }, { 480, "ICE. GO SLOWLY" }, { 700, "SNIPER! LEAVE HIS BEAM" },
    { 790, "HIDE BEHIND ROCKS. BOMB HIM" }, { 1050, "AIR DEFENCE! USE UGV" }, { 1290, "THE WIND BLOWS DOWN" },
  },
  bushes = { 30, 100, 135, 375, 490, 720, 760, 1030, 1070, 1290, 1320, 1620, 1650 },
}
