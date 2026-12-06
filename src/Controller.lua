local Controller = {}
Controller.__index = Controller

function Controller.new(adapter)
    return setmetatable({adapter = adapter, connections = {}, alive = true, settings = {}, waypoints = {}}, Controller)
end
function Controller:connect(signal, callback)
    local connection = signal:Connect(function(...)
        local ok, err = pcall(callback, ...)
        if not ok then warn("[WRATH FISCH] UI callback failed: " .. tostring(err)) end
    end)
    table.insert(self.connections, connection)
    return connection
end
function Controller:destroy()
    if not self.alive then return end
    self.alive = false
    for _, connection in ipairs(self.connections) do connection:Disconnect() end
    table.clear(self.connections)
end
function Controller:call(name, ...)
    if not self.alive then return false, "Interface closed" end
    return self.adapter:call(name, ...)
end
return Controller
