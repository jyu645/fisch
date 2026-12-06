-- WRATH FISCH V1.0 | generated from src | client development build
local Adapter = (function()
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

end)()

local Rules = (function()
-- Pure decision rules. Inputs must come from a verified, authoritative adapter.
-- No game operations are performed by this module.
local Rules = {}

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end
local function member(list, value)
    for _, candidate in ipairs(list) do if candidate == value then return true end end
    return false
end
local function normalized(value)
    return string.lower(value):gsub("%s+", " "):match("^%s*(.-)%s*$")
end
local function memberNormalized(list, value)
    local wanted = normalized(value)
    for _, candidate in ipairs(list) do
        if type(candidate) == "string" and normalized(candidate) == wanted then return true end
    end
    return false
end

function Rules.matches(fish, target)
    if type(fish) ~= "table" or type(target) ~= "table" then return false end
    if type(target.name) ~= "string" or target.name == "" then return false end
    if fish.name ~= target.name then return false end
    if type(target.mutations) ~= "table" then return false end
    if #target.mutations > 0 and (type(fish.mutation) ~= "string" or not member(target.mutations, fish.mutation)) then return false end
    if target.shiny ~= nil and (type(target.shiny) ~= "boolean" or fish.shiny ~= target.shiny) then return false end
    if target.sparkling ~= nil and (type(target.sparkling) ~= "boolean" or fish.sparkling ~= target.sparkling) then return false end
    if target.minWeight ~= nil and (not finite(target.minWeight) or target.minWeight < 0 or not finite(fish.weight) or fish.weight < target.minWeight) then return false end
    return true
end

function Rules.canSell(fish, policy)
    if type(fish) ~= "table" or type(policy) ~= "table" then return false, "Invalid data" end
    -- Unknown fields deny selling, including an unknown favorite state or mutation.
    if type(fish.favorite) ~= "boolean" or type(fish.rarity) ~= "string" or normalized(fish.rarity) == "" or type(fish.mutation) ~= "string" or normalized(fish.mutation) == "" then return false, "Missing protection data" end
    if fish.favorite then return false, "Favorite" end
    local rarity = normalized(fish.rarity)
    if rarity == "secret" or rarity == "divine secret" then return false, "Protected rarity" end
    if type(policy.allowedRarities) ~= "table" or type(policy.protectedMutations) ~= "table" then return false, "Missing policy" end
    if memberNormalized(policy.protectedMutations, fish.mutation) then return false, "Protected mutation" end
    if not memberNormalized(policy.allowedRarities, fish.rarity) then return false, "Rarity not selected" end
    return true, "Eligible for server validation"
end

function Rules.canAppraise(spent, nextCost, limit, targetReached)
    if type(targetReached) ~= "boolean" then return false, "Unknown target state" end
    if targetReached then return false, "Target reached" end
    if not finite(spent) or not finite(nextCost) or not finite(limit) or spent < 0 or nextCost < 0 or limit < 0 then return false, "Invalid budget" end
    if spent > limit or nextCost > limit - spent then return false, "Budget exceeded" end
    return true, "Eligible for server validation"
end
return Rules

end)()

local Hunt = (function()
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

end)()

local Statistics = (function()
-- Independent aggregation of explicitly supplied catch records; no event source is included.
local Statistics = {}
Statistics.__index = Statistics
function Statistics.new(limit)
    assert(type(limit) == "number" and limit == math.floor(limit) and limit >= 1 and limit <= 500, "invalid history limit")
    return setmetatable({limit = limit, total = 0, byRarity = {}, history = {}}, Statistics)
end
function Statistics:record(catch)
    if type(catch) ~= "table" or type(catch.name) ~= "string" or catch.name == "" or type(catch.rarity) ~= "string" or catch.rarity == "" then return false, "Invalid catch" end
    self.total += 1
    self.byRarity[catch.rarity] = (self.byRarity[catch.rarity] or 0) + 1
    table.insert(self.history, 1, {name = catch.name, rarity = catch.rarity})
    if #self.history > self.limit then table.remove(self.history) end
    return true
end
function Statistics:snapshot()
    local rarities, history = {}, {}
    for key, count in pairs(self.byRarity) do rarities[key] = count end
    for index, item in ipairs(self.history) do history[index] = {name = item.name, rarity = item.rarity} end
    return {total = self.total, byRarity = rarities, history = history}
end
return Statistics

end)()

local Profile = (function()
-- Validate persisted UI data without relying on executor or Roblox APIs.
local Profile = {}
local function finite(n)
    return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge
end
function Profile.normalize(value)
    if type(value) ~= "table" or value.version ~= 1 then return nil, "Unsupported profile version" end
    if not finite(value.width) or not finite(value.height) or type(value.search) ~= "string" then return nil, "Invalid profile fields" end
    return {version = 1, width = math.clamp(value.width, 500, 1100), height = math.clamp(value.height, 330, 800), search = string.sub(value.search, 1, 100)}
end
function Profile.save(storage, encode, data)
    if type(storage) ~= "function" or type(encode) ~= "function" then return false, "Profile saving unavailable" end
    local clean, err = Profile.normalize(data)
    if not clean then return false, err end
    local ok, result = pcall(function() storage("WRATH_FISCH_profile.json", encode(clean)) end)
    if not ok then return false, tostring(result) end
    return true
end
function Profile.load(storage, decode)
    if type(storage) ~= "function" or type(decode) ~= "function" then return nil, "Profile loading unavailable" end
    local ok, result = pcall(function() return decode(storage("WRATH_FISCH_profile.json")) end)
    if not ok then return nil, "Profile could not be read or decoded" end
    return Profile.normalize(result)
end
return Profile

end)()

local Controller = (function()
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

end)()

local UI = (function()
local UI = {}
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local sections = {
    Dashboard = {},
    Fishing = {
        {"Instant catch testing", "instantCatch"}, {"Automatic fishing", "autoFish"},
        {"Automatic casting", "cast"}, {"Automatic shaking", "shake"}, {"Automatic reeling", "reel"},
        {"Fishing delays", "fishingDelays"}, {"Fish targeting", "fishTarget"},
        {"Fishing statistics", "fishingStats"}, {"Catch history", "catchHistory"},
        {"Rarity filters", "fishRarity"}, {"Automatic rod selection", "selectRod"},
    },
    Appraisal = {
        {"Automatic appraisal", "appraise"}, {"Mutation targets", "appraisalMutation"},
        {"Shiny and Sparkling targets", "appraisalTraits"}, {"Weight target", "appraisalWeight"},
        {"Multiple target selections", "appraisalTargets"}, {"Maximum spending", "appraisalBudget"},
        {"Stop on desired attributes", "appraisalStop"}, {"Appraisal statistics", "appraisalStats"},
    },
    Inventory = {
        {"Automatic selling", "sell"}, {"Rarity-based selling", "sellRarity"},
        {"Protect Secret and Divine Secret", "protectRarity"}, {"Protect favorites", "protectFavorites"},
        {"Protect selected mutations", "protectMutation"}, {"Inventory statistics", "inventoryStats"},
        {"Searchable fish inventory", "inventorySearch"},
    },
    World = {
        {"Island selection", "islands"}, {"NPC locations", "npcs"}, {"Saved waypoints", "waypoints"},
        {"Fishing location presets", "presets"}, {"Event tracking", "events"},
        {"Location coordinates", "coordinates"}, {"Authorized teleportation", "teleport"},
    },
    ["Smart Hunt"] = {
        {"Target fish", "huntFish"}, {"Target mutations", "huntMutation"},
        {"Shiny and Sparkling filters", "huntTraits"}, {"Minimum weight", "huntWeight"},
        {"Catch counters", "huntCount"}, {"Elapsed time", "huntTime"},
        {"Catch notifications", "huntNotify"}, {"Stop on target", "huntStop"},
    },
    Profiles = {},
    Diagnostics = {},
}

local function create(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = parent
    return object
end
local function round(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end
local function label(parent, text, size, position, color, fontSize)
    return create("TextLabel", {BackgroundTransparency = 1, Text = text, Size = size, Position = position,
        TextColor3 = color or Color3.fromRGB(240, 240, 240), TextSize = fontSize or 14,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left}, parent)
end
local function button(parent, text, size, position)
    local b = create("TextButton", {Text = text, Size = size, Position = position,
        BackgroundColor3 = Color3.fromRGB(27, 9, 12), TextColor3 = Color3.fromRGB(245, 225, 228),
        TextSize = 14, Font = Enum.Font.GothamMedium, AutoButtonColor = true}, parent)
    round(b, 5)
    return b
end

function UI.mount(controller)
    local player = Players.LocalPlayer
    assert(player, "WRATH FISCH must run on a Roblox client")
    local playerGui = player:WaitForChild("PlayerGui")
    local old = playerGui:FindFirstChild("WRATH_FISCH_V1")
    if old then old:Destroy() end
    local gui = create("ScreenGui", {Name = "WRATH_FISCH_V1", ResetOnSpawn = false}, playerGui)
    controller.gui = gui
    local frame = create("Frame", {Name = "Window", BackgroundColor3 = Color3.new(0, 0, 0),
        Size = UDim2.fromOffset(740, 510), Position = UDim2.new(0.5, -370, 0.5, -255),
        ClipsDescendants = true, Active = true}, gui)
    round(frame, 8)
    local sizeConstraint = create("UISizeConstraint", {MinSize = Vector2.new(500, 330), MaxSize = Vector2.new(1100, 800)}, frame)
    local outline = create("UIStroke", {Color = Color3.fromRGB(170, 0, 28), Thickness = 2}, frame)
    local pulse = TweenService:Create(outline, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Color = Color3.fromRGB(255, 35, 55)})
    pulse:Play()
    local header = create("Frame", {BackgroundColor3 = Color3.fromRGB(10, 0, 2), Size = UDim2.new(1, 0, 0, 62), Active = true}, frame)
    local logo = label(header, "◈  WRATH  /  FISCH", UDim2.new(1, -180, 0, 26), UDim2.fromOffset(20, 8), Color3.fromRGB(255, 55, 73), 18)
    logo.Font = Enum.Font.GothamBlack
    local logoPulse = TweenService:Create(logo, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextColor3 = Color3.fromRGB(255, 175, 185)})
    logoPulse:Play()
    label(header, "V1.0   •   DEVELOPMENT BUILD", UDim2.new(1, -120, 0, 18), UDim2.fromOffset(21, 34), Color3.fromRGB(155, 123, 128), 10)
    local close = button(header, "×", UDim2.fromOffset(32, 30), UDim2.new(1, -42, 0, 10))
    local minimize = button(header, "–", UDim2.fromOffset(32, 30), UDim2.new(1, -80, 0, 10))
    local sidebar = create("ScrollingFrame", {BackgroundColor3 = Color3.fromRGB(9, 3, 4), Position = UDim2.fromOffset(0, 62), Size = UDim2.new(0, 165, 1, -62), CanvasSize = UDim2.fromOffset(0, 405), ScrollBarThickness = 3, BorderSizePixel = 0}, frame)
    local particles = {}
    for i = 1, 14 do
        local dot = create("Frame", {BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(220, 35, 54), BackgroundTransparency = 0.62,
            Size = UDim2.fromOffset(i % 3 + 2, i % 3 + 2), Position = UDim2.new((i * 0.137) % 1, 0, (i * 0.271) % 1, 0), ZIndex = 1}, frame)
        round(dot, 4)
        particles[i] = {object = dot, phase = (i * 0.271) % 1, speed = 0.008 + i * 0.001}
    end
    local search = create("TextBox", {PlaceholderText = "Search features...", Text = "", ClearTextOnFocus = false,
        TextColor3 = Color3.new(1, 1, 1), PlaceholderColor3 = Color3.fromRGB(130, 110, 113),
        Font = Enum.Font.Gotham, TextSize = 14, BackgroundColor3 = Color3.fromRGB(20, 8, 10),
        Size = UDim2.new(1, -195, 0, 36), Position = UDim2.fromOffset(180, 78)}, frame)
    round(search, 5)
    local list = create("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(180, 125), Size = UDim2.new(1, -195, 1, -165),
        ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.fromRGB(200, 20, 45),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, frame)
    create("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, list)
    local executor = "Executor unknown"
    if type(identifyexecutor) == "function" then
        local ok, name, version = pcall(identifyexecutor)
        if ok and type(name) == "string" then executor = name .. " " .. tostring(version or "") end
    end
    local status = label(frame, executor .. "  •  GAME ADAPTER UNAVAILABLE", UDim2.new(1, -195, 0, 25), UDim2.new(0, 180, 1, -32), Color3.fromRGB(195, 115, 125), 10)
    local notice = label(frame, "", UDim2.new(1, -195, 0, 24), UDim2.new(0, 180, 1, -54), Color3.fromRGB(255, 100, 110), 12)
    local current = "Dashboard"
    local coordinateText
    local function notify(message)
        notice.Text = tostring(message)
        print("[WRATH FISCH] " .. notice.Text)
        local captured = notice.Text
        task.delay(3, function() if controller.alive and notice.Text == captured then notice.Text = "" end end)
    end
    local function render()
        coordinateText = nil
        for _, child in ipairs(list:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
        if current == "Dashboard" then
            local cards = {
                {"SYSTEM ONLINE", "Interface loaded • development build"},
                {"GAME ADAPTER  /  OFFLINE", "No supported integration is configured"},
                {"PLAYER COORDINATES", "Available in the World tab"},
                {"PROFILE STORAGE", (type(readfile) == "function" and type(writefile) == "function") and "APIs detected • runtime unverified" or "Executor file APIs unavailable"},
                {"FEATURE STATUS", "Fishing, appraisal and selling are disabled"},
            }
            for _, data in ipairs(cards) do
                local card = create("Frame", {Size = UDim2.new(1, -5, 0, 64), BackgroundColor3 = Color3.fromRGB(18, 8, 11), BorderSizePixel = 0}, list)
                round(card, 6)
                create("UIStroke", {Color = Color3.fromRGB(92, 19, 33), Thickness = 1}, card)
                label(card, data[1], UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 7), Color3.fromRGB(255, 85, 103), 12).Font = Enum.Font.GothamBold
                label(card, data[2], UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 32), Color3.fromRGB(180, 160, 165), 11)
            end
            return
        end
        if current == "Diagnostics" then
            local checks = {
                "BUILD: 1.0 development / runtime unverified",
                "EXECUTOR: " .. executor,
                "PROFILE SAVE API: " .. (type(writefile) == "function" and "present" or "missing"),
                "PROFILE LOAD API: " .. (type(readfile) == "function" and "present" or "missing"),
                "GAME ADAPTER: unavailable / all gameplay actions disabled",
                "FUNCTION PRESENCE DOES NOT CONFIRM COMPATIBILITY",
                "Errors and profile messages appear in the executor console.",
            }
            for _, line in ipairs(checks) do
                local row = label(list, line, UDim2.new(1, -5, 0, 34), UDim2.new(), Color3.fromRGB(215, 155, 164), 12)
                row.TextWrapped = true
            end
            return
        end
        if current == "Profiles" then
            local info = label(list, "LOCAL PROFILE  /  default", UDim2.new(1, -5, 0, 35), UDim2.new(), Color3.fromRGB(255, 80, 95), 14)
            local save = button(list, "Save window size and feature search", UDim2.new(1, -5, 0, 42), UDim2.new())
            local load = button(list, "Load profile", UDim2.new(1, -5, 0, 42), UDim2.new())
            save.MouseButton1Click:Connect(function()
                local ok, err = Profile.save(writefile, function(data) return HttpService:JSONEncode(data) end,
                    {version = 1, width = frame.AbsoluteSize.X, height = frame.AbsoluteSize.Y, search = search.Text})
                notify(ok and "Profile saved" or ("Save failed: " .. tostring(err)))
            end)
            load.MouseButton1Click:Connect(function()
                local data, err = Profile.load(readfile, function(raw) return HttpService:JSONDecode(raw) end)
                if not data then notify(err); return end
                frame.Size = UDim2.fromOffset(data.width, data.height)
                search.Text = data.search
                notify("Profile loaded")
            end)
            return
        end
        local query = string.lower(search.Text)
        for _, item in ipairs(sections[current]) do
            if query == "" or string.find(string.lower(item[1]), query, 1, true) then
                local row = create("Frame", {Size = UDim2.new(1, -5, 0, 48), BackgroundColor3 = Color3.fromRGB(16, 9, 10)}, list)
                round(row, 5)
                row.BackgroundColor3 = Color3.fromRGB(16, 9, 10)
                label(row, item[1], UDim2.new(1, -160, 1, 0), UDim2.fromOffset(14, 0), nil, 13)
                -- Capability declarations alone do not implement or validate the UI flow.
                local supported = false
                local rowStatus = item[2] == "coordinates" and "LOCAL READOUT" or (supported and "AVAILABLE" or "UNSUPPORTED")
                label(row, rowStatus, UDim2.fromOffset(130, 48), UDim2.new(1, -135, 0, 0), Color3.fromRGB(125, 99, 104), 10).TextXAlignment = Enum.TextXAlignment.Right
                if item[2] == "coordinates" then
                    coordinateText = label(row, "Character unavailable", UDim2.new(1, -170, 0, 16), UDim2.fromOffset(14, 28), Color3.fromRGB(195, 115, 125), 10)
                    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                    if root then local p = root.Position; coordinateText.Text = string.format("X %.1f  Y %.1f  Z %.1f", p.X, p.Y, p.Z) end
                end
            end
        end
    end
    local tabs = {"Dashboard", "Fishing", "Appraisal", "Inventory", "World", "Smart Hunt", "Profiles", "Diagnostics"}
    local icons = {"◈", "⌁", "◇", "▣", "◎", "✦", "▤", "⚙"}
    for i, name in ipairs(tabs) do
        local tab = button(sidebar, icons[i] .. "   " .. name, UDim2.new(1, -20, 0, 36), UDim2.fromOffset(10, 10 + (i - 1) * 39))
        controller:connect(tab.MouseButton1Click, function()
            current = name
            render()
            list.Position = UDim2.fromOffset(188, 125)
            TweenService:Create(list, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(180, 125)}):Play()
        end)
    end
    local themes = {
        {name = "CRIMSON", color = Color3.fromRGB(255, 35, 55)},
        {name = "VIOLET", color = Color3.fromRGB(186, 55, 255)},
        {name = "ICE", color = Color3.fromRGB(70, 200, 255)},
        {name = "RGB", color = Color3.fromRGB(255, 40, 80)},
    }
    local themeIndex = 1
    local themeButton = button(sidebar, "THEME  /  CRIMSON  ▾", UDim2.new(1, -20, 0, 32), UDim2.fromOffset(10, 327))
    controller:connect(themeButton.MouseButton1Click, function()
        themeIndex = themeIndex % #themes + 1
        local selected = themes[themeIndex]
        pulse:Cancel()
        logoPulse:Cancel()
        outline.Color = selected.color
        logo.TextColor3 = selected.color
        for _, particle in ipairs(particles) do particle.object.BackgroundColor3 = selected.color end
        themeButton.Text = "THEME  /  " .. selected.name .. "  ▾"
        notify("Theme: " .. selected.name)
    end)
    local particlesEnabled = true
    local particleButton = button(sidebar, "PARTICLES  /  ON", UDim2.new(1, -20, 0, 32), UDim2.fromOffset(10, 365))
    controller:connect(particleButton.MouseButton1Click, function()
        particlesEnabled = not particlesEnabled
        for _, particle in ipairs(particles) do particle.object.Visible = particlesEnabled end
        particleButton.Text = particlesEnabled and "PARTICLES  /  ON" or "PARTICLES  /  OFF"
    end)
    controller:connect(search:GetPropertyChangedSignal("Text"), render)
    local elapsed = 0
    controller:connect(RunService.Heartbeat, function(dt)
        if themes[themeIndex].name == "RGB" then
            local color = Color3.fromHSV((os.clock() * 0.08) % 1, 0.8, 1)
            outline.Color = color
            logo.TextColor3 = color
        end
        if particlesEnabled then
            for _, particle in ipairs(particles) do
                particle.phase = (particle.phase - dt * particle.speed) % 1
                particle.object.Position = UDim2.new(particle.object.Position.X.Scale, 0, particle.phase, 0)
            end
        end
        elapsed += dt
        if elapsed < 1 then return end
        elapsed = 0
        if coordinateText then
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root then local p = root.Position; coordinateText.Text = string.format("X %.1f  Y %.1f  Z %.1f", p.X, p.Y, p.Z)
            else coordinateText.Text = "Character unavailable" end
        end
    end)
    local minimized = false
    local savedSize = frame.Size
    controller:connect(minimize.MouseButton1Click, function()
        minimized = not minimized
        if minimized then savedSize = frame.Size; sizeConstraint.MinSize = Vector2.new(500, 62); frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, 62)
        else sizeConstraint.MinSize = Vector2.new(500, 330); frame.Size = savedSize end
    end)
    local drag, resize, origin, startPos, startSize
    controller:connect(header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then drag = input; origin = input.Position; startPos = frame.Position end
    end)
    local grip = button(frame, "◢", UDim2.fromOffset(25, 25), UDim2.new(1, -27, 1, -27))
    controller:connect(grip.InputBegan, function(input)
        if not minimized and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then resize = input; origin = input.Position; startSize = frame.AbsoluteSize end
    end)
    controller:connect(UserInputService.InputChanged, function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        if input.UserInputType == Enum.UserInputType.Touch and input ~= drag and input ~= resize then return end
        if drag then local d = input.Position - origin; frame.Position = startPos + UDim2.fromOffset(d.X, d.Y)
        elseif resize then local d = input.Position - origin; frame.Size = UDim2.fromOffset(math.clamp(startSize.X + d.X, 500, 1100), math.clamp(startSize.Y + d.Y, 330, 800)) end
    end)
    controller:connect(UserInputService.InputEnded, function(input) if input == drag then drag = nil end; if input == resize then resize = nil end end)
    controller:connect(close.MouseButton1Click, function() gui:Destroy() end)
    controller:connect(gui.Destroying, function() pulse:Cancel(); logoPulse:Cancel(); controller:destroy() end)
    render()
    return gui
end
return UI

end)()

-- This file is the entry point. The build script inlines the modules above.
local controller = Controller.new(Adapter)
local ok, err = pcall(UI.mount, controller)
if not ok then
    if controller.gui then pcall(function() controller.gui:Destroy() end) end
    controller:destroy()
    warn("[WRATH FISCH] Initialization failed: " .. tostring(err))
end
