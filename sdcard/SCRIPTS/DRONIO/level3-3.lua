-- Level 3-3: the port. Loads on cranes, flak on barges, fiber drones. The format is explained in level1-1.lua.
return {
  w = 1800, finish = 1768, world = 3, with = "foes3",
  solids = {
    { "house", 250, 60, 20 }, { "house", 360, 40, 30 }, { "ditch", 560, 200 }, { "house", 1010, 50, 20 },
    { "ditch", 1300, 180 }, { "house", 1610, 50, 20 },
  },
  mines = { 335, 1690 }, guns = { 1130 },
  foes = {
    { "barge", 560, 760 }, { "flak", 1 }, { "barge", 1300, 1480 }, { "flak", 3 }, { "load", 150 }, { "load", 470 }, { "load", 1728 },
    { "fiber", 820, 40 }, { "fiber", 1500, 34 },
  },
  cards = { { "drone", 510 }, { "fix", 790 }, { "ugv", 975 }, { "fix", 1190 }, { "drone", 1240 }, { "ugv", 1530 } },
  coins = {
    { 60, 54, 4 }, { 132, 54, 5 }, { 256, 34, 6 }, { 364, 24, 4 }, { 600, 24, 6 }, { 700, 46, 5 }, { 880, 54, 5 }, { 1016, 34, 5 }, { 1330, 20, 5 }, { 1614, 34, 5 },
  },
  safe = { 5, 60, 195, 315, 415, 510, 775, 830, 940, 1165, 1215, 1260, 1490, 1545, 1665 },
  hints = {
    { 0, "THE PORT" }, { 60, "THE LOAD HURTS! WAIT, GO" }, { 480, "FLAK ON A BARGE! BOMB IT" }, { 790, "FIBER DRONE! IT COMES" }, { 870, "BACK. SHOOT IT AS A UGV" },
    { 1040, "AIR DEFENCE! USE UGV" }, { 1240, "FLAK! BOMB IT" }, { 1485, "FIBER DRONE! SHOOT OR DODGE" },
  },
  bushes = { 30, 90, 230, 420, 440, 535, 780, 930, 960, 1200, 1270, 1290, 1500, 1580, 1740 },
}
