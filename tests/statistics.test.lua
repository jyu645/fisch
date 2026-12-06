local Statistics = require("../src/Statistics")
assert(not pcall(Statistics.new, 0))
local stats = Statistics.new(2)
assert(not stats:record({name = "Missing rarity"}))
local item = {name = "One", rarity = "Common"}
assert(stats:record(item)); item.name = "Changed"
assert(stats:record({name = "Two", rarity = "Rare"}))
assert(stats:record({name = "Three", rarity = "Common"}))
local snapshot = stats:snapshot()
assert(snapshot.total == 3 and snapshot.byRarity.Common == 2 and #snapshot.history == 2)
assert(snapshot.history[1].name == "Three" and snapshot.history[2].name == "Two")
snapshot.byRarity.Common = 99; snapshot.history[1].name = "Changed"
assert(stats:snapshot().byRarity.Common == 2 and stats:snapshot().history[1].name == "Three")
print("PASS: catch statistics, bounded history and snapshot isolation")
