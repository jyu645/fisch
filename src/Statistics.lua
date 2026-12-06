-- Independent aggregation of explicitly supplied catch records; no event source is included.
local Statistics = {}
Statistics.__index = Statistics
function Statistics.new(limit)
    assert(type(limit) == "number" and limit == math.floor(limit) and limit >= 1 and limit <= 500, "invalid history limit")
    return setmetatable({limit = limit, total = 0, byRarity = {}, history = {}}, Statistics)
end
function Statistics:record(catch)
    if type(catch) ~= "table" or type(catch.name) ~= "string" or catch.name == "" or type(catch.rarity) ~= "string" or catch.rarity == "" then return false, "Invalid catch" end
    self.total += 1
    self.byRarity[catch.rarity] = (self.byRarity[catch.rarity] or 0) + 1
    table.insert(self.history, 1, {name = catch.name, rarity = catch.rarity})
    if #self.history > self.limit then table.remove(self.history) end
    return true
end
function Statistics:snapshot()
    local rarities, history = {}, {}
    for key, count in pairs(self.byRarity) do rarities[key] = count end
    for index, item in ipairs(self.history) do history[index] = {name = item.name, rarity = item.rarity} end
    return {total = self.total, byRarity = rarities, history = history}
end
return Statistics
