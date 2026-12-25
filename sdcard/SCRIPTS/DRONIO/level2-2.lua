-- Level 2-2: city blocks. Holes in walls, machine gun nests. The format is explained in level1-1.lua.
return {
  w = 1660, finish = 1628, city = true, with = "foes2",
  solids = {
    { "house", 90, 50, 20 }, { "wall", 210, 12, 18, 42 }, { "bags", 320, 16, 15 }, { "arch", 480, 60 },
    { "house", 800, 70, 22 }, { "wall", 970, 12, 20, 42 }, { "house", 1140, 40, 18 }, { "ditch", 1200, 34 },
    { "house", 1250, 50, 24 }, { "wall", 1560, 12, 20, 42 },
  },
  mines = { 745, 1192 }, guns = { 1090 },
  foes = { { "nest", 415 }, { "kam", 548 }, { "nest", 835, 38 }, { "kam", 1310 }, { "nest", 1510 } },
  cards = { { "fix", 265 }, { "ugv", 455 }, { "drone", 690 }, { "fix", 900 }, { "ugv", 1330 }, { "drone", 1595 } },
  coins = {
    { 96, 34, 5 }, { 203, 30, 3 }, { 490, 54, 5 }, { 600, 54, 4 }, { 806, 32, 3 }, { 850, 32, 2 }, { 965, 31, 3 }, { 1196, 34, 5 }, { 1254, 30, 5 }, { 1400, 54, 4 },
  },
  safe = { 5, 55, 150, 235, 285, 440, 545, 690, 880, 930, 985, 1108, 1305, 1420, 1525, 1580 },
  hints = {
    { 0, "WORLD 2, CITY BLOCKS" }, { 105, "FLY IN THE HOLE" }, { 236, "MACHINE GUN! HIDE OR BOMB" },
    { 540, "KAMIKAZE! SHOOT OR FLY UP" }, { 720, "A NEST ON THE ROOF" }, { 985, "AIR DEFENCE! USE UGV" }, { 1390, "MACHINE GUN! HIDE OR BOMB" },
  },
  bushes = { 30, 180, 250, 300, 560, 640, 720, 910, 1010, 1330, 1370, 1460, 1610 },
}
