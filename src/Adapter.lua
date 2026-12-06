-- Replace this module only with an owner-controlled, server-validated integration.
local Adapter = {}
Adapter.capabilities = {} -- all gameplay actions are deliberately unavailable
function Adapter:available(name)
    return self.capabilities[name] == true and type(self[name]) == "function"
end
function Adapter:call(name, ...)
    if not self:available(name) then return false, "Unsupported: " .. name end
    local invoked, success, result = pcall(self[name], self, ...)
    if not invoked then return false, "Adapter error in " .. name .. ": " .. tostring(success) end
    if type(success) ~= "boolean" then return false, "Invalid adapter result for " .. name end
    return success, result
end
return Adapter
