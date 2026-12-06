-- Replace this module only with an owner-controlled, server-validated integration.
local Adapter = {}
Adapter.capabilities = {} -- all gameplay actions are deliberately unavailable
function Adapter:available(name)
    return self.capabilities[name] == true and type(self[name]) == "function"
end
function Adapter:call(name, ...)
    if not self:available(name) then return false, "Unsupported: " .. name end
    local ok, result = pcall(self[name], self, ...)
    if not ok then return false, tostring(result) end
    return true, result
end
return Adapter
