-- State machine only. A verified adapter must deliver actual catch events.
local Hunt = {}
Hunt.__index = Hunt
function Hunt.new(rules, clock)
    assert(type(rules) == "table" and type(rules.matches) == "function", "rules required")
    assert(type(clock) == "function", "clock required")
    return setmetatable({rules = rules, clock = clock, running = false, count = 0, target = nil, startTime = nil, stoppedTime = nil, matched = false}, Hunt)
end
function Hunt:start(target)
    if self.running then return false, "Already running" end
    if type(target) ~= "table" or type(target.name) ~= "string" or target.name == "" or type(target.mutations) ~= "table" then return false, "Invalid target" end
    if target.shiny ~= nil and type(target.shiny) ~= "boolean" then return false, "Invalid shiny filter" end
    if target.sparkling ~= nil and type(target.sparkling) ~= "boolean" then return false, "Invalid sparkling filter" end
    if target.minWeight ~= nil and (type(target.minWeight) ~= "number" or target.minWeight ~= target.minWeight or target.minWeight < 0 or target.minWeight == math.huge) then return false, "Invalid weight" end
    local mutations = {}
    for i, mutation in ipairs(target.mutations) do
        if type(mutation) ~= "string" or mutation == "" then return false, "Invalid mutation" end
        mutations[i] = mutation
    end
    local now = self.clock()
    if type(now) ~= "number" or now ~= now or now == math.huge or now == -math.huge then return false, "Invalid clock" end
    self.target = {name = target.name, mutations = mutations, shiny = target.shiny, sparkling = target.sparkling, minWeight = target.minWeight}
    self.count = 0; self.matched = false; self.startTime = now; self.stoppedTime = nil; self.running = true
    return true
end
function Hunt:stop()
    if not self.running then return false end
    self.stoppedTime = self.clock(); self.running = false
    return true
end
function Hunt:observe(fish)
    if not self.running then return false, "Hunt stopped" end
    if type(fish) ~= "table" or type(fish.name) ~= "string" or fish.name == "" then return false, "Invalid catch" end
    self.count += 1
    if self.rules.matches(fish, self.target) then
        self.matched = true
        self:stop()
        return true, "Target matched"
    end
    return false, "Target not matched"
end
function Hunt:snapshot()
    local duration = 0
    if self.startTime then duration = math.max(0, (self.stoppedTime or self.clock()) - self.startTime) end
    return {running = self.running, count = self.count, elapsed = duration, matched = self.matched}
end
return Hunt
