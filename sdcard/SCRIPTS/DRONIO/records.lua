-- The table of records. loadScript(...)(how many characters) -> load(), add(). records.txt, records2.txt and records3.txt were for shorter games.
local chars = ...
local RECORDS, TOP = "/SCRIPTS/DRONIO/records4.txt", 5 -- records kept

-- the fastest times through the whole game: { tenths of a second, score, number of the character }
local function loadRecords()
  local list, f = {}, io.open(RECORDS, "r")
  if not f then return list end
  local text = io.read(f, 200) or ""
  io.close(f)
  for t, score, c in string.gmatch(text, "(%d+) (%d+) (%d+)\n") do
    c = tonumber(c)
    if c <= chars and #list < TOP then list[#list + 1] = { tonumber(t), tonumber(score), c } end
  end
  return list
end

-- puts the game into the records; returns its place, nil = not among the best
local function addRecord(t, score, c)
  local list, n = loadRecords(), 1
  while list[n] and (list[n][1] < t or list[n][1] == t and list[n][2] >= score) do n = n + 1 end
  if n > TOP then return end
  for i = math.min(#list, TOP - 1), n, -1 do list[i + 1] = list[i] end
  list[n] = { t, score, c }
  local f = io.open(RECORDS, "w")
  if not f then return end
  for _, r in ipairs(list) do io.write(f, r[1] .. " " .. r[2] .. " " .. r[3] .. "\n") end
  io.close(f)
  return n
end

return { load = loadRecords, add = addRecord, TOP = TOP }
