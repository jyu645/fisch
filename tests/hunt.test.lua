local Rules = require("../src/Rules")
local Hunt = require("../src/Hunt")
local now = 10
local hunt = Hunt.new(Rules, function() return now end)
assert(not hunt:start({name = "", mutations = {}}))
local target = {name = "Test Fish", mutations = {"A"}, shiny = true, minWeight = 5}
assert(hunt:start(target))
assert(not hunt:start(target))
target.mutations[1] = "Other" -- started target must not be mutable by caller
assert(not hunt:observe({}))
assert(hunt:snapshot().count == 0)
assert(not hunt:observe({name = "Other"}))
now = 15
assert(hunt:observe({name = "Test Fish", mutation = "A", shiny = true, weight = 5}))
local result = hunt:snapshot()
assert(result.count == 2 and result.matched and not result.running and result.elapsed == 5)
now = 100
assert(hunt:snapshot().elapsed == 5)
assert(not hunt:observe({name = "Test Fish"}))
assert(hunt:start({name = "New", mutations = {}}))
assert(hunt:snapshot().count == 0 and not hunt:snapshot().matched)
assert(hunt:stop())
assert(not hunt:stop())
print("PASS: hunt lifecycle, target isolation, counters and automatic stop")
