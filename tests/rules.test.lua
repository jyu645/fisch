local Rules = require("../src/Rules")
local function expect(value, expected, name)
    assert(value == expected, name)
end
local target = {name = "Test Fish", mutations = {"A", "B"}, shiny = true, sparkling = false, minWeight = 10}
local fish = {name = "Test Fish", mutation = "B", shiny = true, sparkling = false, weight = 10}
expect(Rules.matches(fish, target), true, "target match at weight threshold")
fish.weight = 9.9
expect(Rules.matches(fish, target), false, "underweight rejected")
fish.weight = 12; fish.mutation = "C"
expect(Rules.matches(fish, target), false, "wrong mutation rejected")
fish.mutation = "B"; fish.shiny = nil
expect(Rules.matches(fish, target), false, "unknown shiny rejected")
expect(Rules.matches(fish, {name = "", mutations = {}}), false, "empty target rejected")

local policy = {allowedRarities = {"Common", "Secret", "Divine Secret"}, protectedMutations = {"Protected"}}
local item = {favorite = false, rarity = "Common", mutation = "None"}
expect(Rules.canSell(item, policy), true, "explicitly selected common")
item.favorite = true; expect(Rules.canSell(item, policy), false, "favorite protected")
item.favorite = nil; expect(Rules.canSell(item, policy), false, "unknown favorite denied")
item.favorite = false; item.rarity = " Secret "; expect(Rules.canSell(item, policy), false, "secret protected")
item.rarity = "DIVINE   SECRET"; expect(Rules.canSell(item, policy), false, "divine secret protected")
item.rarity = "Common"; item.mutation = "Protected"; expect(Rules.canSell(item, policy), false, "mutation protected")
item.mutation = nil; expect(Rules.canSell(item, policy), false, "unknown mutation denied")
item.mutation = "  pRoTeCtEd  "; expect(Rules.canSell(item, policy), false, "normalized mutation protected")
item.mutation = "   "; expect(Rules.canSell(item, policy), false, "blank mutation denied")
item.mutation = "None"; item.rarity = " COMMON "; expect(Rules.canSell(item, policy), true, "normalized selected rarity")

expect(Rules.canAppraise(90, 10, 100, false), true, "budget boundary")
expect(Rules.canAppraise(90, 11, 100, false), false, "budget exceeded")
expect(Rules.canAppraise(0, 1, 100, true), false, "stop on target")
expect(Rules.canAppraise(0, 1, 100, nil), false, "unknown target state")
expect(Rules.canAppraise(0/0, 1, 100, false), false, "invalid number denied")
print("PASS: target matching, sale protections and appraisal budget")
