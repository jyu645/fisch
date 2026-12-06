-- This file is the entry point. The build script inlines the modules above.
local controller = Controller.new(Adapter)
UI.mount(controller)
