-- Level 4-3: the avalanche. Snowmobiles, net drones. The format is explained in level1-1.lua.
return {
  w = 1850, finish = 1818, world = 4, with = "foes4 foes4b",
  solids = {
    { "house", 420, 40, 20 }, { "ditch", 830, 110 }, { "arch", 1210, 60 }, { "ditch", 1340, 60 }, { "house", 1450, 36, 20 },
    { "arch", 1545, 50 }, { "hill", 1650, 40, 22 },
  },
  mines = { 1020 }, guns = {},
  foes = {
    { "sled", 190, 340 }, { "netter", 560, 700 }, { "netter", 830, 960 }, { "snow", 1130, 1700 },
  },
  cards = { { "ugv", 385 }, { "fix", 490 }, { "drone", 760 }, { "drone", 1000 }, { "ugv", 1080 }, { "fix", 1740 } },
  coins = {
    { 50, 44, 4 }, { 220, 54, 6 }, { 424, 34, 4 }, { 580, 40, 6 }, { 840, 30, 5 }, { 890, 44, 4 }, { 1220, 54, 5 }, { 1350, 30, 5 }, { 1452, 32, 4 }, { 1552, 54, 4 },
  },
  safe = { 5, 120, 375, 475, 740, 960, 1050, 1725 },
  hints = {
    { 0, "THE SLOPE" }, { 90, "SNOWMOBILE! FLY OVER IT" }, { 175, "THEN SHOOT ITS BACK" }, { 475, "NET DRONE! DODGE THE NET" }, { 560, "A UGV CAN SHOOT IT" },
    { 780, "DO NOT GET CAUGHT HERE" }, { 1050, "AVALANCHE! GET READY" }, { 1130, "RUN! TUNNEL: UGV" }, { 1275, "GAP: DRONE" }, { 1485, "TUNNEL: UGV" }, { 1600, "FLY!" },
  },
  bushes = { 30, 90, 120, 365, 520, 750, 790, 980, 1060, 1110, 1300, 1430, 1610, 1730, 1770 },
}
