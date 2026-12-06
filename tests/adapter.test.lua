local Adapter = require("../src/Adapter")
local ok, err = Adapter:call("missing")
assert(not ok and string.find(err, "Unsupported", 1, true))
Adapter.capabilities.test = true
function Adapter:test(value) return false, value end
local success, reason = Adapter:call("test", "rejected")
assert(not success and reason == "rejected", "adapter rejection must propagate")
function Adapter:test() error("test failure") end
local failed, message = Adapter:call("test")
assert(not failed and string.find(message, "Adapter error in test", 1, true))
function Adapter:test() return "invalid" end
assert(not Adapter:call("test"), "non-boolean results must fail closed")
function Adapter:test() return true, 42 end
local passed, result = Adapter:call("test")
assert(passed and result == 42)
print("PASS: adapter rejection, errors and results")
