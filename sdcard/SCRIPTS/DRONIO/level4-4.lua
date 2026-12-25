-- Level 4-4: the summit, then the twin. The format is explained in level1-1.lua.
return {
  w = 1960, finish = 1925, arena = 1862, world = 4, with = "foes4 boss4",
  solids = {
    { "arch", 300, 60 }, { "ditch", 410, 40 }, { "wall", 540, 150, 34, 60 }, { "ditch", 910, 130 }, { "house", 1130, 40, 22 },
    { "hill", 1400, 40, 22 }, { "bags", 1600, 16, 15 }, { "bags", 1846, 16, 15 },
  },
  mines = { 180, 1340 }, guns = { 780 },
  foes = {
    { "wind", 90, 250 }, { "ice", 285, 385 }, { "icicle", 585, 34 }, { "icicle", 640, 34 }, { "mortar", 845 }, { "gust", 900, 1050 },
    { "sniper", 1138, 38 }, { "ice", 1220, 1320 }, { "twin", 1645, 1815 },
  },
  cards = { { "fix", 490 }, { "drone", 880 }, { "ugv", 1195 }, { "drone", 1480 }, { "ugv", 1515 }, { "fix", 1550 }, { "fix", 1890 } },
  coins = {
    { 110, 24, 6 }, { 310, 54, 5 }, { 415, 30, 4 }, { 600, 54, 3 }, { 920, 26, 6 }, { 980, 40, 5 }, { 1150, 34, 3 }, { 1240, 54, 5 }, { 1404, 26, 4 },
  },
  safe = { 5, 60, 265, 470, 700, 875, 1055, 1190, 1370, 1460, 1500, 1560 },
  hints = {
    { 0, "THE SUMMIT. ALL TOGETHER" }, { 260, "TUNNEL: UGV. BRAKE EARLY" }, { 700, "GUN AND MORTAR! USE UGV" }, { 1050, "SNIPER! BOMB HIM" },
    { 1450, "THE TWIN! IT TURNS TOO" }, { 1530, "BE WHAT IT IS NOT" },
  },
  bushes = { 30, 70, 270, 480, 520, 720, 890, 1060, 1090, 1210, 1385, 1470, 1570, 1880 },
}
