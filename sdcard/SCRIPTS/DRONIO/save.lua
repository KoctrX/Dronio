-- Where the player stopped: written after every level that is passed, read by CONTINUE of the menu.
-- One line of numbers: level, character, 1 = began at 1-1, then FIELDS (the time in tenths of a second).
local FILE = "/SCRIPTS/DRONIO/save.txt"
local FIELDS = { "hp", "drone", "ugv", "score", "allTime", "allLost", "allCoins", "allTotal" }
local M = {}

local function write(s)
  local f = io.open(FILE, "w")
  if not f then return end
  io.write(f, s)
  io.close(f)
end

-- carry = what Game.carry() returns
function M.save(level, sel, whole, carry)
  local s = level .. " " .. sel .. " " .. (whole and 1 or 0)
  for _, name in ipairs(FIELDS) do s = s .. " " .. math.floor(name == "allTime" and carry[name] * 10 or carry[name]) end
  write(s)
end

function M.clear() write("") end

-- returns { level, sel, whole, carry }, or nil when there is nothing to go on with
function M.load(levels, chars)
  local f = io.open(FILE, "r")
  if not f then return end
  local n, carry = {}, {}
  for s in string.gmatch(io.read(f, 100) or "", "%d+") do n[#n + 1] = math.floor(tonumber(s)) end
  io.close(f)
  if #n ~= #FIELDS + 3 or n[1] < 2 or n[1] > levels or n[2] < 1 or n[2] > chars then return end
  for i, name in ipairs(FIELDS) do carry[name] = n[i + 3] end
  if carry.hp < 1 or carry.drone < 1 or carry.ugv < 1 then return end
  carry.allTime = carry.allTime / 10
  return { level = n[1], sel = n[2], whole = n[3] == 1, carry = carry }
end

return M
