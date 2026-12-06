local Controller = {}
Controller.__index = Controller

function Controller.new(adapter)
    return setmetatable({adapter = adapter, connections = {}, alive = true, settings = {}, waypoints = {}}, Controller)
end
function Controller:connect(signal, callback)
    local connection = signal:Connect(callback)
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
