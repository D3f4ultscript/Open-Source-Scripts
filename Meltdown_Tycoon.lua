if getgenv().MeltdownTycoonCleanup then
    pcall(getgenv().MeltdownTycoonCleanup)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Plots = workspace:WaitForChild("Plots", 10)
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
if not Plots or not Remotes then
    return
end

local PAD_RETRY_SECONDS = 3
local BREAKER_RETRY_SECONDS = 1.5
local BREAKER_MAX_FAILURES = 3
local BREAKER_FAILURE_PAUSE = 15
local DAILY_RETRY_SECONDS = 10
local ROD_PERCENT_PER_NOTCH = 5
local FLOW_PERCENT_PER_NOTCH = 10
local DEFAULT_CATEGORIES = { "Structure", "Power", "Cooling", "Control", "Cosmetic" }
local DEFAULT_BREAKER_ORDER = { "Power", "Pumps", "Turbine", "Rods" }
local HEAT_TARGETS = { "Safe", "Hot", "Danger" }
local HEAT_MARGIN = 25
local HEAT_RAISE_COOLDOWN = 6
local HEAT_LOWER_COOLDOWN = 2
local STRESS_LIMIT = 60
local STRESS_RESUME = 5
local STRESS_EMERGENCY = 85
local DANGER_MARGIN = 50
local SETTLED_TOLERANCE = 15
local DEFAULT_BREAKDOWN_FREE_RODS = 65
local FAULT_PREFIX = "Fault_"
local REPAIR_RETRY_SECONDS = 8
local STEADY_TEMP_DELTA = 3

local state = {
    running = true,
    autoBuild = false,
    buildDelay = 0.5,
    skipCategories = {},
    autoDaily = false,
    autoBreakers = false,
    breakerTeleport = false,
    autoHeat = false,
    heatTarget = "Hot",
    autoRepair = false,
}

local padCooldowns = setmetatable({}, { __mode = "k" })
local knownCategories = {}
for _, category in ipairs(DEFAULT_CATEGORIES) do
    knownCategories[category:lower()] = true
end

local function requireShared(name)
    local shared = ReplicatedStorage:FindFirstChild("Shared")
    local module = shared and shared:FindFirstChild(name)
    if not module then
        return nil
    end
    local ok, result = pcall(require, module)
    return ok and type(result) == "table" and result or nil
end

local breakerOrder = DEFAULT_BREAKER_ORDER
local reactorApi = requireShared("Reactor")
local accidentsApi = requireShared("Accidents")
if reactorApi and type(reactorApi.BREAKER_NAMES) == "table" then
    breakerOrder = reactorApi.BREAKER_NAMES
end

local function isActive()
    return state.running
end

local function toTitle(text)
    return text:sub(1, 1):upper() .. text:sub(2)
end

local cachedPlot
local function getOwnPlot()
    if cachedPlot and cachedPlot.Parent == Plots and cachedPlot:GetAttribute("Owner") == LocalPlayer.UserId then
        return cachedPlot
    end
    cachedPlot = nil
    for _, plot in ipairs(Plots:GetChildren()) do
        if plot:GetAttribute("Owner") == LocalPlayer.UserId then
            cachedPlot = plot
            return plot
        end
    end
end

local function getCash()
    local attributeCash = LocalPlayer:GetAttribute("Cash")
    if typeof(attributeCash) == "number" then
        return attributeCash
    end
    local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
    local cash = leaderstats and leaderstats:FindFirstChild("Cash")
    return cash and cash.Value or 0
end

local function getRootPart()
    local character = LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function fireRemote(name, ...)
    local remote = Remotes:FindFirstChild(name)
    if remote and remote:IsA("RemoteEvent") then
        remote:FireServer(...)
        return true
    end
    return false
end

local function spawnLoop(getDelay, step)
    task.spawn(function()
        while isActive() do
            pcall(step)
            task.wait(getDelay())
        end
    end)
end

local function touchPad(root, padPart)
    firetouchinterest(root, padPart, 0)
    task.wait()
    firetouchinterest(root, padPart, 1)
end

local function findCheapestAffordablePad(plot, cash, onNewCategory)
    local pads = plot:FindFirstChild("Pads")
    if not pads then
        return
    end

    local now = os.clock()
    local bestPad, bestPart, bestPrice
    for _, pad in ipairs(pads:GetChildren()) do
        local category = tostring(pad:GetAttribute("Category") or ""):lower()
        if category ~= "" and not knownCategories[category] and onNewCategory(toTitle(category)) then
            knownCategories[category] = true
        end

        local price = pad:GetAttribute("Price")
        local padPart = pad:FindFirstChild("Pad")
        local isCandidate = typeof(price) == "number"
            and price <= cash
            and padPart
            and padPart:FindFirstChildOfClass("TouchTransmitter")
            and not state.skipCategories[category]
            and (padCooldowns[pad] or 0) <= now
        if isCandidate and (not bestPrice or price < bestPrice) then
            bestPad, bestPart, bestPrice = pad, padPart, price
        end
    end
    return bestPad, bestPart
end

local function findNextBreaker(plot)
    if plot:GetAttribute("Mode") ~= "offline" then
        return
    end
    local count = plot:GetAttribute("Breakers")
    local name = breakerOrder[(typeof(count) == "number" and count or 0) + 1]
    local items = plot:FindFirstChild("Items")
    local desk = items and items:FindFirstChild("desk")
    local startup = desk and desk:FindFirstChild("Startup", true)
    if not name or not startup then
        return
    end
    local breaker = startup:FindFirstChild("Breaker_" .. name)
    local detector = breaker and breaker:FindFirstChildOfClass("ClickDetector")
    local hitBox = breaker and (breaker:FindFirstChild("HitBox") or breaker:FindFirstChildWhichIsA("BasePart"))
    if detector and hitBox then
        return detector, hitBox
    end
end

local isTeleporting = false
local function runNear(position, action, stayTime)
    local root = getRootPart()
    if not root or isTeleporting or typeof(position) ~= "Vector3" then
        return false
    end
    local returnCFrame = root.CFrame
    local targetCFrame = CFrame.new(position + Vector3.new(0, 3, 0)) * returnCFrame.Rotation
    isTeleporting = true
    root.CFrame = targetCFrame
    task.wait(0.3)
    pcall(action)
    task.wait(stayTime)
    if root.Parent then
        root.CFrame = returnCFrame
    end
    isTeleporting = false
    return true
end

local function clickBreaker(detector, hitBox)
    local root = getRootPart()
    local isFar = root and (root.Position - hitBox.Position).Magnitude > detector.MaxActivationDistance - 2
    if not (isFar and state.breakerTeleport) then
        fireclickdetector(detector)
        return
    end
    runNear(hitBox.Position, function()
        fireclickdetector(detector)
    end, 0.3)
end

local function countOpenFaults(plot)
    local count = 0
    for name, value in pairs(plot:GetAttributes()) do
        if name:sub(1, #FAULT_PREFIX) == FAULT_PREFIX and type(value) == "string" and value ~= "" then
            count = count + 1
        end
    end
    return count
end

local function getPromptPosition(prompt)
    local parent = prompt.Parent
    if parent and parent:IsA("Attachment") then
        return parent.WorldPosition
    end
    if parent and parent:IsA("BasePart") then
        return parent.Position
    end
end

local COST_SUFFIXES = { k = 1e3, m = 1e6, b = 1e9 }
local function getRepairCost(prompt)
    local number, suffix = prompt.ActionText:gsub(",", ""):match("%$([%d%.]+)(%a?)")
    local cost = tonumber(number)
    if not cost then
        return 0
    end
    return cost * (COST_SUFFIXES[suffix:lower()] or 1)
end

local repairCooldowns = setmetatable({}, { __mode = "k" })
local function findRepairPrompt(plot)
    local items = plot:FindFirstChild("Items")
    if not items or countOpenFaults(plot) == 0 then
        return
    end
    local cash = getCash()
    for _, descendant in ipairs(items:GetDescendants()) do
        if
            descendant.Name == "AccidentPrompt"
            and descendant:IsA("ProximityPrompt")
            and descendant.Enabled
            and os.clock() >= (repairCooldowns[descendant] or 0)
            and getRepairCost(descendant) <= cash
            and getPromptPosition(descendant)
        then
            return descendant
        end
    end
end


local HttpService = game:GetService("HttpService")

local ICON_FOLDER = "Cryptic Hub/Icons"
local ICON_SVG_URL = "https://api.iconify.design/lucide/%s.svg?color=%%23ffffff&width=256&height=256"
local ICON_PNG_URL = "https://wsrv.nl/?url=%s&output=png&w=256&h=256"
local ICON_NAMES = {
    "radiation", "hammer", "atom", "settings", "construction", "gift", "gauge",
    "power", "activity", "palette", "log-out", "thermometer", "wrench", "shopping-cart",
}
local THEME_OPTIONS = { "Control Room", "Default", "Cobalt", "Ember", "Amethyst", "Frost", "Rose" }
local MODE_LABELS = { run = "Running", offline = "Offline", meltdown = "Meltdown" }

local icons = {}

local function ensureFolder(path)
    if not isfolder(path) then
        makefolder(path)
    end
end

local function isCompletePng(data)
    return type(data) == "string" and #data > 64 and data:sub(2, 4) == "PNG" and data:sub(-8, -5) == "IEND"
end

local function downloadIcon(name, path, httpRequest)
    local svgUrl = ICON_SVG_URL:format(name)
    local ok, response = pcall(httpRequest, {
        Url = ICON_PNG_URL:format(HttpService:UrlEncode(svgUrl)),
        Method = "GET",
    })
    local body = ok and type(response) == "table" and response.StatusCode == 200 and response.Body
    if not isCompletePng(body) then
        return
    end
    if pcall(writefile, path, body) then
        local okAsset, asset = pcall(getcustomasset, path)
        if okAsset then
            icons[name] = asset
        end
    end
end

local function loadIcons()
    local httpRequest = request or http_request
    local canCache = typeof(getcustomasset) == "function"
        and typeof(writefile) == "function"
        and typeof(isfile) == "function"
        and typeof(isfolder) == "function"
        and typeof(makefolder) == "function"
    if not canCache or not pcall(ensureFolder, "Cryptic Hub") or not pcall(ensureFolder, ICON_FOLDER) then
        return
    end

    local pending = 0
    for _, name in ipairs(ICON_NAMES) do
        local path = ICON_FOLDER .. "/" .. name .. ".png"
        local cached = isfile(path) and typeof(readfile) == "function" and select(2, pcall(readfile, path))
        if isfile(path) and not isCompletePng(cached) and typeof(delfile) == "function" then
            pcall(delfile, path)
        end
        if isfile(path) then
            local ok, asset = pcall(getcustomasset, path)
            if ok then
                icons[name] = asset
            end
        elseif httpRequest then
            pending += 1
            task.spawn(function()
                downloadIcon(name, path, httpRequest)
                pending -= 1
            end)
        end
    end

    local deadline = os.clock() + 6
    while pending > 0 and os.clock() < deadline do
        task.wait(0.05)
    end
end

local function buildControlRoomTheme()
    local cherenkov = ColorSequence.new(Color3.fromRGB(38, 132, 255), Color3.fromRGB(104, 88, 255))
    local theme = {
        WindowColor = ColorSequence.new(Color3.fromRGB(12, 18, 23), Color3.fromRGB(17, 26, 33)),
        ShadowColor = Color3.fromRGB(0, 0, 0),
        SurfaceStroke = Color3.fromRGB(34, 48, 58),
        ContentColor = Color3.fromRGB(196, 211, 220),
        TitlingColor = Color3.fromRGB(236, 243, 248),
        ActionColor = Color3.fromRGB(118, 176, 255),
        TabColor = Color3.fromRGB(255, 255, 255),
        TabBackground = cherenkov,
        ElementGradient = ColorSequence.new(Color3.fromRGB(20, 30, 37), Color3.fromRGB(17, 26, 32)),
        ElementStroke = Color3.fromRGB(32, 46, 56),
        ElementStrokeHover = Color3.fromRGB(58, 118, 204),
        AccentColor = Color3.fromRGB(60, 146, 255),
        SliderBackground = Color3.fromRGB(25, 36, 44),
        SliderProgress = cherenkov,
        ToggleTrack = Color3.fromRGB(27, 39, 47),
        FieldBackground = Color3.fromRGB(14, 21, 27),
        DropdownHighlight = Color3.fromRGB(38, 132, 255),
        StatBackground = Color3.fromRGB(14, 21, 27),
    }
    local okFont, font = pcall(Font.fromName, "TitilliumWeb")
    if okFont then
        theme.Font = font
    end
    return theme
end

local CONTROL_ROOM_THEME = buildControlRoomTheme()

local function formatNumber(value)
    if value ~= value or math.abs(value) == math.huge then
        return "0"
    end
    local sign, digits = string.format("%.0f", math.floor(value)):match("^(-?)(%d+)$")
    if not digits then
        return "0"
    end
    local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return sign .. grouped
end

local catalogById
do
    local catalogModule = ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("Catalog")
    if catalogModule then
        local ok, catalog = pcall(require, catalogModule)
        if ok and type(catalog) == "table" and type(catalog.byId) == "table" then
            catalogById = catalog.byId
        end
    end
end

local function getPadDisplayName(pad)
    local itemId = tostring(pad:GetAttribute("ItemId") or pad.Name)
    local entry = catalogById and catalogById[itemId]
    if type(entry) == "table" and type(entry.name) == "string" then
        return entry.name
    end
    return itemId
end

local function describeNextPurchase(plot)
    local pads = plot and plot:FindFirstChild("Pads")
    if not pads then
        return "Waiting for your plot."
    end

    local cheapest, cheapestPrice
    for _, pad in ipairs(pads:GetChildren()) do
        local price = pad:GetAttribute("Price")
        local category = tostring(pad:GetAttribute("Category") or ""):lower()
        if typeof(price) == "number" and not state.skipCategories[category] and (not cheapestPrice or price < cheapestPrice) then
            cheapest, cheapestPrice = pad, price
        end
    end

    if not cheapest then
        return "Everything available is built."
    end
    local name = getPadDisplayName(cheapest)
    local missing = cheapestPrice - getCash()
    if missing <= 0 then
        return ("%s for $%s, ready to buy."):format(name, formatNumber(cheapestPrice))
    end
    return ("%s for $%s, $%s to go."):format(name, formatNumber(cheapestPrice), formatNumber(math.ceil(missing)))
end

local function describeReactor(plot)
    if not plot then
        return "Waiting for your plot."
    end
    local mode = tostring(plot:GetAttribute("Mode") or "unknown")
    local lines = {
        "Status: " .. (MODE_LABELS[mode] or toTitle(mode)),
        "Temperature: " .. formatNumber(tonumber(plot:GetAttribute("Temp")) or 0),
        ("Output: %s kW of %s kW demand"):format(
            formatNumber(tonumber(plot:GetAttribute("OutputKW")) or 0),
            formatNumber(tonumber(plot:GetAttribute("DemandKW")) or 0)
        ),
        ("Income: $%.2f per second"):format(tonumber(plot:GetAttribute("PayPerSec")) or 0),
        ("Heat Bonus: %.2fx (%s zone, %d%% stress)"):format(
            tonumber(plot:GetAttribute("HeatBonus")) or 1,
            toTitle(tostring(plot:GetAttribute("Zone") or "safe")),
            math.floor(tonumber(plot:GetAttribute("Stress")) or 0)
        ),
    }
    if mode == "offline" then
        table.insert(lines, ("Breakers on: %d of %d"):format(tonumber(plot:GetAttribute("Breakers")) or 0, #breakerOrder))
    end
    return table.concat(lines, "\n")
end

local function bindText(textElement, describe)
    spawnLoop(function()
        return 0.5
    end, function()
        local text = describe(getOwnPlot())
        if textElement.text ~= text then
            textElement:Set(text)
        end
    end)
end

loadIcons()

local loaded, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/gen2"))()
end)
if not loaded or not Rayfield then
    return
end

local Window = Rayfield:CreateWindow({
    name = "Cryptic x Meltdown Tycoon",
    subtitle = "Open Source - Made by Rifty and Claude :D",
    icon = icons.radiation,
    theme = CONTROL_ROOM_THEME,
    sidebarLayout = true,
    profile = "Runtime 00:00:00",
    showName = "Cryptic Hub",
    showIcon = icons.radiation,
    configuration = {
        autoSave = true,
        autoLoad = true,
        fileName = "Meltdown Tycoon",
        customFolder = "Cryptic Hub",
    },
})

isActive = function()
    return state.running and not Window.unloaded
end

getgenv().MeltdownTycoonCleanup = function()
    state.running = false
    state.autoBuild = false
    state.autoDaily = false
    state.autoBreakers = false
    state.autoHeat = false
    state.autoRepair = false
    if not Window.unloaded then
        pcall(Window.Unload, Window)
    end
    getgenv().MeltdownTycoonCleanup = nil
end

local function createGuardedToggle(Tab, options, stateKey)
    local toggle
    toggle = Tab:CreateToggle({
        name = options.name,
        description = options.description,
        icon = options.icon,
        flag = options.flag,
        value = false,
        callback = function(value)
            if value and options.requires and typeof(options.requires.fn) ~= "function" then
                Window:Notify({
                    title = options.name,
                    content = "Your executor does not support " .. options.requires.name .. ".",
                    icon = options.icon,
                })
                task.defer(function()
                    toggle:Set(false, true)
                end)
                state[stateKey] = false
                return
            end
            state[stateKey] = value
        end,
    })
    return toggle
end

local function buildTycoonTab()
    local Tab = Window:CreateTab({ name = "Tycoon", icon = icons.hammer })

    local NextPurchaseText = Tab:CreateText({
        name = "Next purchase",
        text = "Checking your pads.",
        icon = icons["shopping-cart"],
    })
    bindText(NextPurchaseText, describeNextPurchase)

    Tab:CreateSection({ name = "Auto Build", icon = icons.construction })

    createGuardedToggle(Tab, {
        name = "Auto Build",
        description = "Buys every pad you can afford, cheapest first, without moving you",
        flag = "AutoBuild",
        requires = { name = "firetouchinterest", fn = firetouchinterest },
    }, "autoBuild")

    Tab:CreateSlider({
        name = "Build Delay",
        range = { 0.1, 3 },
        increment = 0.1,
        value = 0.5,
        suffix = "s",
        flag = "BuildDelay",
        callback = function(value)
            state.buildDelay = value
        end,
    })

    local CategoryDropdown = Tab:CreateDropdown({
        name = "Skip Categories",
        description = "Pads in these categories are never bought",
        multiSelect = true,
        options = DEFAULT_CATEGORIES,
        value = {},
        placeholder = "None",
        flag = "SkipCategories",
        callback = function(selected)
            local skipped = {}
            if typeof(selected) == "table" then
                for _, category in ipairs(selected) do
                    skipped[tostring(category):lower()] = true
                end
            end
            state.skipCategories = skipped
        end,
    })

    Tab:CreateSection({ name = "Rewards", icon = icons.gift })

    createGuardedToggle(Tab, {
        name = "Auto Claim Daily Rewards",
        flag = "AutoDaily",
    }, "autoDaily")

    return CategoryDropdown
end

local function createReactorSlider(Tab, options)
    local syncPausedUntil = 0
    local slider = Tab:CreateSlider({
        name = options.name,
        description = options.description,
        range = { 0, 100 },
        increment = options.percentPerNotch,
        value = 0,
        suffix = "%",
        flag = options.flag,
        forgetState = true,
        callback = function(value, isDragging)
            syncPausedUntil = os.clock() + 3
            if isDragging == true then
                return
            end
            syncPausedUntil = os.clock() + 1.5
            local plot = getOwnPlot()
            local cap = options.capAttribute and plot and plot:GetAttribute(options.capAttribute)
            if typeof(cap) == "number" then
                value = math.min(value, cap)
            end
            fireRemote(options.remote, math.floor(value / options.percentPerNotch + 0.5))
        end,
    })

    spawnLoop(function()
        return 0.5
    end, function()
        local plot = getOwnPlot()
        local current = plot and plot:GetAttribute(options.attribute)
        if os.clock() < syncPausedUntil or typeof(current) ~= "number" or slider.value == current then
            return
        end
        slider:Set(current, true)
    end)
end

local function buildReactorTab()
    local Tab = Window:CreateTab({ name = "Reactor", icon = icons.atom })

    local ReadoutText = Tab:CreateText({
        name = "Live readout",
        text = "Reading the reactor.",
        icon = icons.activity,
    })
    bindText(ReadoutText, describeReactor)

    Tab:CreateSection({ name = "Controls", icon = icons.gauge })

    createReactorSlider(Tab, {
        name = "Control Rods",
        description = "Higher means more power and more heat",
        flag = "ControlRods",
        remote = "ReactorLever",
        attribute = "Rods",
        percentPerNotch = ROD_PERCENT_PER_NOTCH,
    })

    createReactorSlider(Tab, {
        name = "Pump Flow",
        description = "Capped by your pump upgrades",
        flag = "PumpFlow",
        remote = "PumpFlow",
        attribute = "Flow",
        capAttribute = "FlowCap",
        percentPerNotch = FLOW_PERCENT_PER_NOTCH,
    })

    Tab:CreateSection({ name = "Heat Control", icon = icons.thermometer })

    createGuardedToggle(Tab, {
        name = "Auto Heat Control",
        description = "Keeps the control rods as high as the chosen zone allows and the pumps at max",
        flag = "AutoHeat",
        requires = { name = "the game's reactor module", fn = reactorApi and reactorApi.targetTemp },
    }, "autoHeat")

    Tab:CreateDropdown({
        name = "Target Zone",
        description = "Safe never causes breakdowns. Hot pays up to 2x, Danger up to 3x, but parts can break down",
        options = HEAT_TARGETS,
        value = "Hot",
        flag = "HeatTarget",
        callback = function(selected)
            local choice = typeof(selected) == "table" and selected[1] or selected
            if table.find(HEAT_TARGETS, choice) then
                state.heatTarget = choice
            end
        end,
    })

    Tab:CreateSection({ name = "Repairs", icon = icons.wrench })

    createGuardedToggle(Tab, {
        name = "Auto Repair",
        description = "Teleports to anything that breaks down, fixes it and brings you back. Repairs cost cash",
        flag = "AutoRepair",
        requires = { name = "fireproximityprompt", fn = fireproximityprompt },
    }, "autoRepair")

    Tab:CreateSection({ name = "Breakers", icon = icons.power })

    createGuardedToggle(Tab, {
        name = "Auto Breakers",
        description = "Flips the startup breakers back on in the right order when the reactor goes offline",
        flag = "AutoBreakers",
        requires = { name = "fireclickdetector", fn = fireclickdetector },
    }, "autoBreakers")

    Tab:CreateToggle({
        name = "Teleport If Too Far",
        description = "Briefly moves you to the desk when you are out of click range, then back",
        flag = "BreakerTeleport",
        value = false,
        callback = function(value)
            state.breakerTeleport = value
        end,
    })
end

local currentTheme = "Control Room"
local function applyTheme(choice)
    if choice == currentTheme then
        return
    end
    currentTheme = choice
    if choice == "Control Room" then
        Window:ChangeTheme("default")
        Window:ChangeTheme(CONTROL_ROOM_THEME)
        return
    end
    Window:ChangeTheme(tostring(choice):lower())
end

local function buildSettingsTab()
    local Tab = Window:CreateTab({ name = "Settings", icon = icons.settings })
    Tab:CreateSection({ name = "Interface", icon = icons.palette })

    Tab:CreateDropdown({
        name = "Theme",
        options = THEME_OPTIONS,
        value = "Control Room",
        flag = "Theme",
        callback = function(selected)
            local choice = typeof(selected) == "table" and selected[1] or selected
            if choice then
                pcall(applyTheme, choice)
            end
        end,
    })

    Tab:CreateSection({ name = "Script", icon = icons["log-out"] })

    Tab:CreateButton({
        name = "Unload Script",
        description = "Stops every feature and closes this menu",
        callback = function()
            getgenv().MeltdownTycoonCleanup()
        end,
    })
end

local scriptStartedAt = os.clock()
spawnLoop(function()
    return 1
end, function()
    local elapsed = math.floor(os.clock() - scriptStartedAt)
    Window:SetProfile(string.format("Runtime %02d:%02d:%02d", elapsed // 3600, elapsed // 60 % 60, elapsed % 60))
end)

local CategoryDropdown = buildTycoonTab()
buildReactorTab()
buildSettingsTab()

local function addCategoryOption(category)
    return (pcall(CategoryDropdown.Add, CategoryDropdown, category))
end

spawnLoop(function()
    return state.buildDelay
end, function()
    if not state.autoBuild then
        return
    end
    local plot = getOwnPlot()
    local root = getRootPart()
    if not (plot and root) then
        return
    end
    local pad, padPart = findCheapestAffordablePad(plot, getCash(), addCategoryOption)
    if pad then
        padCooldowns[pad] = os.clock() + PAD_RETRY_SECONDS
        touchPad(root, padPart)
    end
end)

local lastDailyClaim = 0
spawnLoop(function()
    return 2
end, function()
    if not state.autoDaily or LocalPlayer:GetAttribute("DailyReady") ~= true then
        return
    end
    if os.clock() - lastDailyClaim < DAILY_RETRY_SECONDS then
        return
    end
    lastDailyClaim = os.clock()
    if not fireRemote("Daily", "claim") then
        return
    end
    task.wait(1.5)
    if isActive() and LocalPlayer:GetAttribute("DailyReady") ~= true then
        Window:Toast({ title = "Daily reward claimed", icon = icons.gift })
    end
end)

local lastBreakerClick = 0
local lastBreakerTarget
local breakerFailures = 0
local restoringBreakers = false
spawnLoop(function()
    return 0.3
end, function()
    if not state.autoBreakers then
        restoringBreakers = false
        return
    end
    if os.clock() - lastBreakerClick < BREAKER_RETRY_SECONDS then
        return
    end
    local plot = getOwnPlot()
    if not plot then
        return
    end
    local detector, hitBox = findNextBreaker(plot)
    if not detector then
        if restoringBreakers and plot:GetAttribute("Mode") ~= "offline" then
            restoringBreakers = false
            Window:Notify({ title = "Breakers back on", content = "The reactor is starting up again.", icon = icons.power })
        end
        lastBreakerTarget, breakerFailures = nil, 0
        return
    end
    if isTeleporting then
        return
    end
    breakerFailures = detector == lastBreakerTarget and breakerFailures + 1 or 0
    lastBreakerTarget = detector
    if breakerFailures >= BREAKER_MAX_FAILURES then
        breakerFailures = 0
        lastBreakerClick = os.clock() + BREAKER_FAILURE_PAUSE
        return
    end
    restoringBreakers = true
    lastBreakerClick = os.clock()
    clickBreaker(detector, hitBox)
end)

spawnLoop(function()
    return 1
end, function()
    if not state.autoRepair or isTeleporting or not getRootPart() then
        return
    end
    local plot = getOwnPlot()
    local prompt = plot and findRepairPrompt(plot)
    if not prompt then
        return
    end
    local faultName = prompt.ObjectText
    local faultsBefore = countOpenFaults(plot)
    local visited = runNear(getPromptPosition(prompt), function()
        fireproximityprompt(prompt)
    end, prompt.HoldDuration + 0.5)
    if not visited then
        return
    end
    repairCooldowns[prompt] = os.clock() + REPAIR_RETRY_SECONDS
    if isActive() and countOpenFaults(plot) < faultsBefore then
        Window:Toast({ title = "Repaired", subtitle = toTitle(faultName:lower()), icon = icons.wrench })
    end
end)

local controlNotches = 0
local function detectControlNotches(plot, tier, hardcore, temp)
    local bonus = tonumber(plot:GetAttribute("HeatBonus"))
    local zone = plot:GetAttribute("Zone")
    if not bonus then
        return controlNotches
    end
    for notches = 0, 20 do
        local zoneOk, guessedZone = pcall(reactorApi.zone, temp, notches, tier, hardcore)
        local bonusOk, guessedBonus = pcall(reactorApi.heatBonus, temp, notches, tier, nil, hardcore)
        if
            zoneOk
            and bonusOk
            and typeof(guessedBonus) == "number"
            and (zone == nil or guessedZone == zone)
            and math.abs(guessedBonus - bonus) < 0.02
        then
            controlNotches = notches
            return notches
        end
    end
    return controlNotches
end

local function getHeatCeiling(tuning, notches, tier, hardcore, target)
    local shift = notches * tuning.NOTCH_DEG
    if target == "Safe" then
        return tuning.SAFE_EDGE + shift - HEAT_MARGIN
    end
    if target == "Danger" then
        local ok, criticalEdge = pcall(reactorApi.criticalEdge, notches, tier, hardcore)
        if ok and typeof(criticalEdge) == "number" then
            return criticalEdge - DANGER_MARGIN
        end
    end
    return tuning.DANGER_EDGE + shift - HEAT_MARGIN
end

local function getBreakdownFreeRods(tier, hardcore)
    if hardcore and reactorApi.afkSafeRods then
        local ok, rods = pcall(reactorApi.afkSafeRods, tier, true)
        if ok and typeof(rods) == "number" then
            return rods
        end
    end
    local byTier = accidentsApi and accidentsApi.TUNING and accidentsApi.TUNING.AFK_SAFE_RODS_BY_TIER
    if type(byTier) == "table" and #byTier > 0 then
        return tonumber(byTier[math.clamp(math.floor(tier), 1, #byTier)]) or DEFAULT_BREAKDOWN_FREE_RODS
    end
    return DEFAULT_BREAKDOWN_FREE_RODS
end

local lastRodChange = 0
local coolingOffStress = false
local lastHeatTemp = 0
local extraHeat = 0
spawnLoop(function()
    return 1
end, function()
    if not state.autoHeat or not reactorApi then
        coolingOffStress = false
        return
    end
    local plot = getOwnPlot()
    if not plot or plot:GetAttribute("Mode") ~= "run" then
        return
    end
    local tier = tonumber(plot:GetAttribute("Tier")) or 1
    local hardcore = plot:GetAttribute("Hardcore") == true
    local tuningOk, tuning = pcall(reactorApi.tuning, tier, hardcore)
    if not tuningOk or type(tuning) ~= "table" then
        return
    end

    local flow = tonumber(plot:GetAttribute("Flow")) or 0
    local flowCap = tonumber(plot:GetAttribute("FlowCap")) or 0
    local bestFlow = math.floor(flowCap / FLOW_PERCENT_PER_NOTCH) * FLOW_PERCENT_PER_NOTCH
    if flow < bestFlow then
        fireRemote("PumpFlow", bestFlow // FLOW_PERCENT_PER_NOTCH)
        flow = bestFlow
    end

    local rods = tonumber(plot:GetAttribute("Rods")) or 0
    local temp = tonumber(plot:GetAttribute("Temp")) or 0
    local stress = tonumber(plot:GetAttribute("Stress")) or 0
    if stress >= STRESS_LIMIT then
        coolingOffStress = true
    elseif stress <= STRESS_RESUME then
        coolingOffStress = false
    end

    local notches = detectControlNotches(plot, tier, hardcore, temp)
    local ceiling = getHeatCeiling(tuning, notches, tier, hardcore, state.heatTarget)
    if coolingOffStress then
        ceiling = math.min(ceiling, getHeatCeiling(tuning, notches, tier, hardcore, "Hot") - HEAT_MARGIN)
    end

    local sinceChange = os.clock() - lastRodChange
    local currentOk, currentTarget = pcall(reactorApi.targetTemp, rods, flow, tier)
    currentOk = currentOk and typeof(currentTarget) == "number"
    local settled = currentOk and temp >= currentTarget - SETTLED_TOLERANCE
    local steady = math.abs(temp - lastHeatTemp) <= STEADY_TEMP_DELTA
    lastHeatTemp = temp
    if currentOk and steady and sinceChange >= HEAT_RAISE_COOLDOWN then
        extraHeat = math.max(0, temp - currentTarget)
    end

    local rodLimit = state.heatTarget == "Safe" and getBreakdownFreeRods(tier, hardcore) or 100
    local desiredRods = 0
    for candidate = rodLimit - rodLimit % ROD_PERCENT_PER_NOTCH, 0, -ROD_PERCENT_PER_NOTCH do
        local ok, settledTemp = pcall(reactorApi.targetTemp, candidate, flow, tier)
        if ok and typeof(settledTemp) == "number" and settledTemp + extraHeat <= ceiling then
            desiredRods = candidate
            break
        end
    end

    local nextRods = rods
    if stress >= STRESS_EMERGENCY then
        nextRods = 0
    elseif plot:GetAttribute("Zone") == "critical" and sinceChange >= HEAT_LOWER_COOLDOWN then
        nextRods = math.min(desiredRods, rods - ROD_PERCENT_PER_NOTCH * 2)
    elseif desiredRods < rods and sinceChange >= HEAT_LOWER_COOLDOWN then
        nextRods = desiredRods
    elseif temp > ceiling + HEAT_MARGIN and sinceChange >= HEAT_RAISE_COOLDOWN then
        nextRods = math.min(desiredRods, rods - ROD_PERCENT_PER_NOTCH)
    elseif
        desiredRods > rods
        and sinceChange >= HEAT_RAISE_COOLDOWN
        and (temp < ceiling - HEAT_MARGIN or (settled and temp <= ceiling))
    then
        nextRods = rods + ROD_PERCENT_PER_NOTCH
    end

    nextRods = math.clamp(nextRods, 0, 100)
    if nextRods ~= rods and fireRemote("ReactorLever", nextRods // ROD_PERCENT_PER_NOTCH) then
        lastRodChange = os.clock()
    end
end)
