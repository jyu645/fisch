-- This file is the entry point. The build script inlines the modules above.
local controller = Controller.new(Adapter)
local ok, err = pcall(UI.mount, controller)
if not ok then
    if controller.gui then pcall(function() controller.gui:Destroy() end) end
    controller:destroy()
    warn("[WRATH FISCH] Initialization failed: " .. tostring(err))
end
