if getgenv().DigForEggsLibrary then
    pcall(function()
        getgenv().DigForEggsLibrary:Unload()
    end)
    getgenv().DigForEggsLibrary = nil
end

local libraryUrl = "https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/Obsidian_UI.lua"

local loaded, Library = pcall(function()
    return loadstring(game:HttpGet(libraryUrl))()
end)

if not loaded or not Library then
    warn("[Dig For Eggs] Failed to load the UI library")
    return
end

getgenv().DigForEggsLibrary = Library

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DiggingRemotes = ReplicatedStorage:WaitForChild("DiggingRemotes")
local EggRemotes = ReplicatedStorage:WaitForChild("EggRemotes")
local MarketRemotes = ReplicatedStorage:WaitForChild("MarketRemotes")

local DigConfig = require(Shared:WaitForChild("DigConfig"))
local EggConfig = require(Shared:WaitForChild("EggConfig"))
local Equipment = require(Shared:WaitForChild("Equipment"))
local DigStats = require(Shared:WaitForChild("DigStats"))
local EggCatalog = require(Shared:WaitForChild("EggCatalog"))
local ShovelCatalog = require(Shared:WaitForChild("ShovelCatalog"))
local TrainingUpgradeConfig = require(Shared:WaitForChild("TrainingUpgradeConfig"))
local PlotUpgradeConfig = require(Shared:WaitForChild("PlotUpgradeConfig"))
local BoothUpgradeConfig = require(Shared:WaitForChild("BoothUpgradeConfig"))
local ArtifactCatalog = require(Shared:WaitForChild("ArtifactCatalog"))

local Surface = DiggingRemotes:WaitForChild("Surface")
local Plant = EggRemotes:WaitForChild("Plant")
local EggCollection = EggRemotes:WaitForChild("EggCollection")
local DailyRewardsRemotes = ReplicatedStorage:WaitForChild("DailyRewardsRemotes")
local DailyGetState = DailyRewardsRemotes:WaitForChild("GetState")
local DailyClaim = DailyRewardsRemotes:WaitForChild("Claim")
local PetIndex = ReplicatedStorage:WaitForChild("PetIndex")
local Dig = DiggingRemotes:WaitForChild("Dig")
local PetCollection = ReplicatedStorage:WaitForChild("PetCollection")
local UpgradeTraining = ReplicatedStorage:WaitForChild("UpgradeTraining")
local UpgradePlot = ReplicatedStorage:WaitForChild("UpgradePlot")
local BoothUpgrades = MarketRemotes:WaitForChild("BoothUpgrades")
local ShovelMarket = MarketRemotes:WaitForChild(ShovelCatalog.RemoteName)
local LootMarket = MarketRemotes:WaitForChild("LootMarket")

local DIG_CANDIDATES = 10
local DIG_WALK_DISTANCE = 60
local DIG_WALK_HEIGHT = 20
local TRAVEL_COOLDOWN = 3
local PLOT_MARGIN = 5
local REJECTED_LIMIT = 30
local REJECTED_SECONDS = 45
local SPREAD_CAP = 60
local BLOCKED_SECONDS = 10
local EQUIP_BEST_INTERVAL = 15
local SELL_TRAVEL_DISTANCE = 20
local PLAYER_INTERVAL = 0.25
local DEFAULT_WALK_SPEED = 16
local TRAINING_TRAVEL_DISTANCE = 80
local ESP_INTERVAL = 0.25
local FIND_TAG = "MineFind"
local CLAIM_INTERVAL = 5
local DIG_REACH = DigConfig.Reach - 4
local PATH_REPLAN = 4
local PLAN_NODES = 8000
local PLAN_MARGIN = 8
local CELL_OFFSET = 3.5
local EXPLORE_STEP = 60
local EXPLORE_REFRESH = 0.5
local PATH_CLEARANCE = 5
local SEEK_REFRESH = 2
local SKIP_SECONDS = 30
local CHAMS_LIMIT = 31
local TARGET_LIMIT = 90
local WAIT_CHECK_INTERVAL = 1
local WAIT_PEEK_INTERVAL = 45
local WAIT_PEEK_SECONDS = 8
local WAIT_PEEK_TIMEOUT = 25
local WAIT_TRAVEL_COOLDOWN = 5

local RARITY_ORDER = {
    "Common",
    "Uncommon",
    "Rare",
    "Epic",
    "Legendary",
    "Mythic",
    "Cosmic",
    "Secret",
    "Eternal",
    "Divine",
    "Godly",
    "Transcendent",
    "Zero",
}

local RarityRank = {}

for index, name in RARITY_ORDER do
    RarityRank[name] = index
end

local NUMBER_SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

local State = {
    Placing = false,
    Busy = false,
    LastDigSiteTravel = 0,
    LastEquipBest = 0,
    LastSurfaceReset = os.clock(),
    NextShovel = nil,
    SeekTarget = nil,
    SeekStrict = false,
    SeekPicked = 0,
    SeekLimit = TARGET_LIMIT,
    WaitActive = false,
    WaitHasTarget = false,
    WaitCheckAt = 0,
    WaitInMine = false,
    WaitPeeking = false,
    WaitPeekStart = 0,
    WaitPeekArrived = nil,
    WaitNextPeek = 0,
    WaitTravelAt = 0,
    SeekUntil = 0,
    SeekTick = os.clock(),
    LastDig = 0,
    Hold = nil,
    SpeedApplied = false,
    PlantOrder = {},
    PlantOrderLabel = nil,
    CyclePhase = "Farm",
    CycleUntil = 0,
    CycleTraining = false,
    CycleArmed = false,
    Skipped = setmetatable({}, { __mode = "k" }),
}

local EggPlacement = { ItemId = "Egg", Remote = Plant, BlockedUntil = 0, LastSpot = nil, Rejected = {} }

local Grid = {
    Mine = nil,
    CenterX = 0,
    CenterZ = 0,
    Solid = {},
    Connections = {},
    MinIx = math.huge,
    MaxIx = -math.huge,
    MinIz = math.huge,
    MaxIz = -math.huge,
    MinIy = math.huge,
}
local Nav = { Path = nil, Target = nil, PlannedAt = 0, Off = 0, Seconds = 0 }
local NEIGHBORS = { { 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 }, { 0, 0, 1 }, { 0, 0, -1 } }
local Cursor = { Touches = {} }
local Train = { Clone = nil, Real = nil, Connection = nil }
local Esp = { Folder = nil, Entries = {}, Target = nil, Line = nil }
local connections = {}
local Toggles = Library.Toggles
local Options = Library.Options

local function formatNumber(value)
    local index = 1

    while value >= 1000 and index < #NUMBER_SUFFIXES do
        value /= 1000
        index += 1
    end

    if index == 1 then
        return tostring(math.floor(value))
    end

    return string.format("%.1f%s", value, NUMBER_SUFFIXES[index])
end

local function getCharacter()
    local character = LocalPlayer.Character
    if not character then
        return nil
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    local head = character:FindFirstChild("Head")

    if not (humanoid and root and head) or humanoid.Health <= 0 then
        return nil
    end

    return character, humanoid, root, head
end

local function getMine()
    local map = workspace:FindFirstChild("RuntimeMap")
    return map and map:FindFirstChild(DigConfig.MineName)
end

local function getDepth(root)
    local mine = getMine()
    local frame = mine and mine:GetAttribute("DigFrame")

    if typeof(frame) ~= "CFrame" then
        return nil
    end

    local offset = frame:PointToObjectSpace(root.Position)

    if math.abs(offset.X) <= DigConfig.Radius + 2 and math.abs(offset.Z) <= DigConfig.Radius + 2 then
        return math.max(0, -offset.Y)
    end

    return nil
end

local function getOwnPlot()
    local map = workspace:FindFirstChild("RuntimeMap")
    local plots = map and map:FindFirstChild("Plots")

    if not plots then
        return nil
    end

    for _, plot in plots:GetChildren() do
        if plot:GetAttribute("ClaimedUserId") == LocalPlayer.UserId then
            return plot
        end
    end

    return nil
end

local function getOwnSign(tag)
    for _, sign in CollectionService:GetTagged(tag) do
        local plot = sign.Parent

        while plot and plot ~= workspace and plot:GetAttribute("PlotIndex") == nil do
            plot = plot.Parent
        end

        if plot and plot:GetAttribute("ClaimedUserId") == LocalPlayer.UserId then
            return sign
        end
    end

    return nil
end

local function pickEggTool()
    local character = LocalPlayer.Character
    local held = character and character:FindFirstChildOfClass("Tool")
    local candidates = { held }
    local eggs = {}

    for _, tool in LocalPlayer.Backpack:GetChildren() do
        table.insert(candidates, tool)
    end

    for _, tool in candidates do
        if tool:IsA("Tool") and tool:GetAttribute("ItemId") == "Egg" then
            table.insert(eggs, tool)
        end
    end

    if #eggs == 0 then
        return nil
    end

    if #State.PlantOrder == 0 then
        return eggs[math.random(#eggs)]
    end

    for _, rarity in State.PlantOrder do
        for _, tool in eggs do
            local eggType = EggCatalog.Types[tool:GetAttribute("EggType")]

            if eggType and eggType.Rarity == rarity then
                return tool
            end
        end
    end

    return nil
end

local function updatePlantOrder(selected)
    local order = {}
    local kept = {}

    for _, rarity in State.PlantOrder do
        if selected[rarity] then
            table.insert(order, rarity)
            kept[rarity] = true
        end
    end

    for _, rarity in RARITY_ORDER do
        if selected[rarity] and not kept[rarity] then
            table.insert(order, rarity)
        end
    end

    State.PlantOrder = order

    if State.PlantOrderLabel then
        State.PlantOrderLabel:SetText(#order == 0 and "Plant order: random" or "Plant order: " .. table.concat(order, " > "))
    end
end

local function equipTool(humanoid, tool)
    local character = humanoid.Parent

    if tool.Parent == character then
        return true
    end

    humanoid:EquipTool(tool)

    local deadline = os.clock() + 1

    while tool.Parent ~= character and os.clock() < deadline do
        task.wait(0.05)
    end

    return tool.Parent == character
end

local function makeRayParams(character)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { character }
    return params
end

local function distanceScore(_, offset)
    return offset.Magnitude
end

local DigModeOrder = {
    "Around Me",
    "One Block",
    "Down Only",
    "Up Only",
    "Forward Only",
    "Horizontal Only",
    "Camera Direction",
    "Finds First",
    "Deepest First",
    "Lowest Health",
}

local DigModeRules = {
    ["Around Me"] = {
        score = function(_, offset)
            return offset.Magnitude + math.max(0, offset.Y) * 0.5
        end,
    },
    ["One Block"] = {
        score = distanceScore,
    },
    ["Down Only"] = {
        accept = function(direction)
            return direction.Y <= -0.8
        end,
        score = distanceScore,
    },
    ["Up Only"] = {
        accept = function(direction)
            return direction.Y >= 0.8
        end,
        score = distanceScore,
    },
    ["Forward Only"] = {
        accept = function(direction, view)
            return direction:Dot(view.Look) >= 0.85
        end,
        score = distanceScore,
    },
    ["Horizontal Only"] = {
        accept = function(direction)
            return math.abs(direction.Y) <= 0.3
        end,
        score = distanceScore,
    },
    ["Camera Direction"] = {
        accept = function(direction, view)
            return direction:Dot(view.Camera) >= 0.85
        end,
        score = distanceScore,
    },
    ["Finds First"] = {
        score = function(part, offset)
            return offset.Magnitude - (part:GetAttribute("FindKind") and 1000 or 0)
        end,
    },
    ["Deepest First"] = {
        score = function(part, offset)
            return part.Position.Y + offset.Magnitude * 0.01
        end,
    },
    ["Lowest Health"] = {
        score = function(part, offset)
            local health = part:GetAttribute("Health")
            local weight = type(health) == "number" and math.log10(health + 1) * 100 or 10000
            return weight + offset.Magnitude
        end,
    },
}

local function getCursorRay()
    local camera = workspace.CurrentCamera

    if not camera then
        return nil
    end

    for _, position in Cursor.Touches do
        return camera:ScreenPointToRay(position.X, position.Y)
    end

    if UserInputService.MouseEnabled then
        local location = UserInputService:GetMouseLocation()
        return camera:ViewportPointToRay(location.X, location.Y)
    end

    return nil
end

local function findCursorTarget(character, head)
    local ray = getCursorRay()

    if not ray then
        return nil
    end

    local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, makeRayParams(character))

    if not hit or hit.Instance:GetAttribute("Diggable") ~= true then
        return nil
    end

    local origin = head.Position
    local offset = hit.Position - origin

    if offset.Magnitude > DIG_REACH or offset.Magnitude < 0.01 then
        return nil
    end

    return hit
end

local ModeOverlap = { Mine = nil, Params = nil }

local function getModeOverlap(mine)
    if ModeOverlap.Mine ~= mine then
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances = { mine }
        params.MaxParts = 250
        ModeOverlap.Mine = mine
        ModeOverlap.Params = params
    end

    return ModeOverlap.Params
end

local function findModeTarget(character, root, head)
    local mine = getMine()

    if not mine then
        return nil
    end

    local overlapParams = getModeOverlap(mine)

    local camera = workspace.CurrentCamera
    local view = {
        Look = root.CFrame.LookVector,
        Camera = camera and camera.CFrame.LookVector or root.CFrame.LookVector,
    }
    local rule = DigModeRules[Options.DigMode.Value] or DigModeRules["Around Me"]
    local origin = head.Position
    local candidates = {}
    local worst = math.huge

    for _, part in workspace:GetPartBoundsInRadius(origin, Options.DigRadius.Value, overlapParams) do
        local offset = part.Position - origin
        local magnitude = offset.Magnitude

        if magnitude >= 0.01 and part:GetAttribute("Diggable") == true and (not rule.accept or rule.accept(offset / magnitude, view)) then
            local score = rule.score(part, offset)

            if #candidates < DIG_CANDIDATES or score < worst then
                local position = #candidates + 1

                while position > 1 and candidates[position - 1].Score > score do
                    position -= 1
                end

                table.insert(candidates, position, { Part = part, Score = score })

                if #candidates > DIG_CANDIDATES then
                    table.remove(candidates)
                end

                worst = #candidates >= DIG_CANDIDATES and candidates[#candidates].Score or math.huge
            end
        end
    end

    local rayParams = makeRayParams(character)

    for index = 1, #candidates do
        local direction = (candidates[index].Part.Position - origin).Unit
        local hit = workspace:Raycast(origin, direction * DIG_REACH, rayParams)

        if hit and hit.Instance:GetAttribute("Diggable") == true then
            return hit
        end
    end

    return nil
end

local function getHitDamage()
    local success, damage = pcall(DigStats.hitDamage, LocalPlayer)

    if success and type(damage) == "number" and damage > 0 then
        return damage
    end

    return 1
end

local Filter = { Raw = nil, Terms = {}, Names = setmetatable({}, { __mode = "k" }) }

function Filter.terms()
    local raw = tostring(Options.TargetNames.Value)

    if raw == Filter.Raw then
        return Filter.Terms
    end

    local terms = {}

    for piece in string.gmatch(string.lower(raw), "[^,]+") do
        local term = string.match(piece, "^%s*(.-)%s*$")

        if term ~= "" then
            table.insert(terms, term)
        end
    end

    Filter.Raw = raw
    Filter.Terms = terms

    return terms
end

function Filter.name(part)
    local cached = Filter.Names[part]

    if cached then
        return cached
    end

    local pieces = {}

    for _, key in { "MaterialName", "FindName", "FindId", "EggType" } do
        local value = part:GetAttribute(key)

        if value ~= nil then
            table.insert(pieces, tostring(value))
        end
    end

    local name = string.lower(table.concat(pieces, " "))

    if name ~= "" then
        Filter.Names[part] = name
    end

    return name
end

function Filter.matches(part, terms)
    if #terms == 0 then
        return false
    end

    local name = Filter.name(part)

    for _, term in terms do
        if string.find(name, term, 1, true) then
            return true
        end
    end

    return false
end

function Filter.isPriority(part, priority, terms)
    return priority[part:GetAttribute("Rarity")] == true or Filter.matches(part, terms)
end

local Memory = {
    Records = {},
    Notified = {},
    Folder = nil,
    Mine = nil,
    WasActive = false,
    ForgetSeconds = 5,
    MaxAgeSeconds = 1800,
}

function Memory.key(position)
    return string.format("%d:%d:%d", math.floor(position.X + 0.5), math.floor(position.Y + 0.5), math.floor(position.Z + 0.5))
end

function Memory.folder()
    if Memory.Folder and Memory.Folder.Parent then
        return Memory.Folder
    end

    local folder = Instance.new("Folder")
    folder.Name = "DigForEggsMemory"
    folder.Parent = workspace
    Memory.Folder = folder

    return folder
end

function Memory.forgetRadius()
    local success, radius = pcall(function()
        return workspace.StreamingMinRadius
    end)

    if success and type(radius) == "number" then
        return math.max(radius, 64)
    end

    return 64
end

function Memory.makeProxy(record)
    local proxy = Instance.new("Part")
    proxy.Name = "Remembered"
    proxy.Anchored = true
    proxy.CanCollide = false
    proxy.CanQuery = false
    proxy.CanTouch = false
    proxy.Transparency = 1
    proxy.Size = Vector3.one
    proxy.Position = record.Position
    proxy:SetAttribute("Proxy", true)
    proxy.Parent = Memory.folder()
    record.Proxy = proxy
end

function Memory.active()
    return Toggles.RememberFinds.Value and workspace.StreamingEnabled
end

function Memory.skip(part, untilTime)
    if part:GetAttribute("Proxy") then
        Memory.forget(Memory.key(part.Position))
    else
        State.Skipped[part] = untilTime
    end
end

function Memory.show(record)
    if not record.Proxy or not record.Proxy.Parent then
        Memory.makeProxy(record)
    end

    local proxy = record.Proxy

    if record.SkipUntil then
        State.Skipped[proxy] = record.SkipUntil
    end

    for name in proxy:GetAttributes() do
        if name ~= "Proxy" and record.Attributes[name] == nil then
            proxy:SetAttribute(name, nil)
        end
    end

    for name, value in record.Attributes do
        proxy:SetAttribute(name, value)
    end

    proxy:SetAttribute("Proxy", true)
    proxy:SetAttribute("Diggable", true)
    CollectionService:AddTag(proxy, FIND_TAG)
end

function Memory.hide(record)
    local proxy = record.Proxy

    if proxy then
        proxy:SetAttribute("Diggable", false)
        CollectionService:RemoveTag(proxy, FIND_TAG)
    end
end

function Memory.forget(key)
    local record = Memory.Records[key]

    if record and record.Proxy then
        record.Proxy:Destroy()
    end

    Memory.Records[key] = nil
end

function Memory.clear()
    for key in Memory.Records do
        Memory.forget(key)
    end

    table.clear(Memory.Notified)

    if Memory.Folder then
        Memory.Folder:Destroy()
        Memory.Folder = nil
    end
end

function Memory.track()
    local mine = getMine()

    if mine and mine ~= Memory.Mine then
        if Memory.Mine then
            Memory.clear()
        end

        Memory.Mine = mine
    end
end

function Memory.onAdded(part)
    task.delay(0.3, function()
        if Library.Unloaded or not Memory.active() then
            return
        end

        if part:GetAttribute("Proxy") or not part:IsDescendantOf(workspace) then
            return
        end

        Memory.track()

        local key = Memory.key(part.Position)
        local record = Memory.Records[key]

        if not record then
            record = { Position = part.Position, Attributes = {} }
            Memory.Records[key] = record
        end

        record.Attributes = part:GetAttributes()
        record.Real = part
        record.NearSince = nil
        record.LastSeen = os.clock()
        Memory.hide(record)
    end)
end

function Memory.onRemoved(part)
    if part:GetAttribute("Proxy") or not Memory.active() then
        return
    end

    local key = Memory.key(part.Position)
    local record = Memory.Records[key]

    if not record or record.Real ~= part then
        return
    end

    record.Real = nil
    record.LastSeen = os.clock()
    record.SkipUntil = State.Skipped[part]

    local latest = part:GetAttributes()

    if next(latest) then
        record.Attributes = latest
    end

    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if root and (root.Position - record.Position).Magnitude <= Memory.forgetRadius() then
        Memory.forget(key)
        return
    end

    Memory.show(record)
end

function Memory.step()
    if not Memory.active() then
        Memory.WasActive = false

        if next(Memory.Records) or Memory.Folder then
            Memory.clear()
        end

        return
    end

    if not Memory.WasActive then
        Memory.WasActive = true

        for _, part in CollectionService:GetTagged(FIND_TAG) do
            Memory.onAdded(part)
        end
    end

    Memory.track()

    if Memory.Mine and not Memory.Mine:IsDescendantOf(workspace) then
        Memory.clear()
        Memory.Mine = nil
        return
    end

    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then
        return
    end

    local now = os.clock()
    local radius = Memory.forgetRadius()

    for key, record in Memory.Records do
        if not record.Real and now - (record.LastSeen or now) > Memory.MaxAgeSeconds then
            Memory.forget(key)
        elseif record.Real or (root.Position - record.Position).Magnitude > radius then
            record.NearSince = nil
        else
            record.NearSince = record.NearSince or now

            if now - record.NearSince >= Memory.ForgetSeconds then
                Memory.forget(key)
            end
        end
    end
end

function Memory.start()
    local old = workspace:FindFirstChild("DigForEggsMemory")

    if old then
        old:Destroy()
    end

    table.insert(connections, CollectionService:GetInstanceAddedSignal(FIND_TAG):Connect(Memory.onAdded))
    table.insert(connections, CollectionService:GetInstanceRemovedSignal(FIND_TAG):Connect(Memory.onRemoved))
end

local function hasPriorityRarities()
    return next(Options.EggRarities.Value) ~= nil
        or next(Options.ItemRarities.Value) ~= nil
        or #Filter.terms() > 0
end

local function getSeekOrigin(root, head)
    if getDepth(root) == nil then
        local mine = getMine()
        local frame = mine and mine:GetAttribute("DigFrame")

        if typeof(frame) == "CFrame" then
            return frame.Position
        end
    end

    return head.Position
end

local function pickSeekTarget(origin, wantEggs, wantItems, strict)
    local eggPriority = Options.EggRarities.Value
    local itemPriority = Options.ItemRarities.Value
    local eggHas = next(eggPriority) ~= nil
    local itemHas = next(itemPriority) ~= nil
    local filtered = strict or Toggles.OnlyPriorityRarities.Value
    local nameTerms = Filter.terms()
    local hasNames = #nameTerms > 0
    local damage = getHitDamage()
    local maxHits = Options.MaxTargetHits.Value
    local range = Options.TargetRange.Value
    local now = os.clock()
    local best, bestScore

    for _, part in CollectionService:GetTagged(FIND_TAG) do
        local isEgg = part:GetAttribute("FindKind") == "Egg"
        local skipUntil = State.Skipped[part]

        if
            part:IsDescendantOf(workspace)
            and part:GetAttribute("Diggable") == true
            and ((isEgg and wantEggs) or (not isEgg and wantItems))
            and not (skipUntil and skipUntil > now)
        then
            local priority = isEgg and eggPriority or itemPriority
            local kindHas = (isEgg and eggHas or itemHas) or hasNames
            local rarity = part:GetAttribute("Rarity")
            local inPriority = Filter.isPriority(part, priority, nameTerms)
            local offset = part.Position - origin
            local distance = offset.Magnitude
            local health = part:GetAttribute("Health")
            local hits = type(health) == "number" and health / damage or 0

            if (inPriority or not filtered) and (distance <= range or not strict) and hits <= maxHits then
                local score = distance

                if distance > range then
                    score += 1000000000
                end

                if kindHas then
                    score += inPriority and -(RarityRank[rarity] or 0) * 1000000 or 100000000
                end

                if not bestScore or score < bestScore then
                    best, bestScore = part, score
                end
            end
        end
    end

    return best
end

local function setHold(root)
    if not State.Hold then
        State.Hold = root.CFrame
    end
end

local function releaseHold()
    State.Hold = nil
end

local function holdPosition()
    table.insert(connections, RunService.Heartbeat:Connect(function()
        local hold = State.Hold

        if not hold then
            return
        end

        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if root then
            root.CFrame = hold
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end))
end

local function cellKey(ix, iy, iz)
    return ((ix + 64) * 128 + (iz + 64)) * 16384 + (iy + 8192)
end

local function toCell(position)
    return math.round(position.X / DigConfig.CellSize),
        math.round((position.Y - CELL_OFFSET) / DigConfig.CellSize),
        math.round(position.Z / DigConfig.CellSize)
end

local function cellCenter(cell)
    return Vector3.new(cell[1] * DigConfig.CellSize, cell[2] * DigConfig.CellSize + CELL_OFFSET, cell[3] * DigConfig.CellSize)
end

local function addBlock(part)
    if not part:IsA("BasePart") then
        return
    end

    local ix, iy, iz = toCell(part.Position)
    Grid.Solid[cellKey(ix, iy, iz)] = part
    Grid.MinIx = math.min(Grid.MinIx, ix)
    Grid.MaxIx = math.max(Grid.MaxIx, ix)
    Grid.MinIz = math.min(Grid.MinIz, iz)
    Grid.MaxIz = math.max(Grid.MaxIz, iz)
    Grid.MinIy = math.min(Grid.MinIy, iy)
end

local function removeBlock(part)
    if not part:IsA("BasePart") then
        return
    end

    local key = cellKey(toCell(part.Position))

    if Grid.Solid[key] == part then
        Grid.Solid[key] = nil
    end
end

local function clearGrid()
    for _, connection in Grid.Connections do
        connection:Disconnect()
    end

    table.clear(Grid.Connections)
    table.clear(Grid.Solid)
    Grid.Mine = nil
    Grid.MinIx = math.huge
    Grid.MaxIx = -math.huge
    Grid.MinIz = math.huge
    Grid.MaxIz = -math.huge
    Grid.MinIy = math.huge
end

local function syncGrid()
    local mine = getMine()

    if mine == Grid.Mine then
        return mine ~= nil
    end

    clearGrid()

    if not mine then
        return false
    end

    Grid.Mine = mine

    local frame = mine:GetAttribute("DigFrame")

    if typeof(frame) == "CFrame" then
        Grid.CenterX = frame.Position.X
        Grid.CenterZ = frame.Position.Z
    end

    for _, child in mine:GetChildren() do
        addBlock(child)
    end

    table.insert(Grid.Connections, mine.ChildAdded:Connect(addBlock))
    table.insert(Grid.Connections, mine.ChildRemoved:Connect(removeBlock))

    return true
end

local function clampToMine(position)
    local limit = DigConfig.Radius - DigConfig.CellSize / 2

    return Vector3.new(
        math.clamp(position.X, Grid.CenterX - limit, Grid.CenterX + limit),
        position.Y,
        math.clamp(position.Z, Grid.CenterZ - limit, Grid.CenterZ + limit)
    )
end

local function cellCost(ix, iy, iz, damage, digUnits, maxHits)
    if ix < Grid.MinIx or ix > Grid.MaxIx or iz < Grid.MinIz or iz > Grid.MaxIz or iy < Grid.MinIy then
        return nil
    end

    local limit = DigConfig.Radius - DigConfig.CellSize / 2

    if
        math.abs(ix * DigConfig.CellSize - Grid.CenterX) > limit
        or math.abs(iz * DigConfig.CellSize - Grid.CenterZ) > limit
    then
        return nil
    end

    local part = Grid.Solid[cellKey(ix, iy, iz)]

    if not part then
        return 1
    end

    if part:GetAttribute("Diggable") ~= true then
        return nil
    end

    local health = part:GetAttribute("Health")
    local hits = type(health) == "number" and math.max(1, health / damage) or 1

    if hits > maxHits then
        return nil
    end

    return 1 + math.ceil(hits) * digUnits
end

local function heapPush(heap, item)
    table.insert(heap, item)
    local index = #heap

    while index > 1 do
        local parent = index // 2

        if heap[parent][1] <= heap[index][1] then
            break
        end

        heap[parent], heap[index] = heap[index], heap[parent]
        index = parent
    end
end

local function heapPop(heap)
    local top = heap[1]
    local last = table.remove(heap)

    if #heap > 0 then
        heap[1] = last
        local index = 1

        while true do
            local left = index * 2
            local right = left + 1
            local smallest = index

            if left <= #heap and heap[left][1] < heap[smallest][1] then
                smallest = left
            end

            if right <= #heap and heap[right][1] < heap[smallest][1] then
                smallest = right
            end

            if smallest == index then
                break
            end

            heap[smallest], heap[index] = heap[index], heap[smallest]
            index = smallest
        end
    end

    return top
end

local function planPath(start, goal)
    local damage = getHitDamage()
    local digUnits = DigStats.cooldown(LocalPlayer) / 0.1
    local maxHits = Options.MaxTargetHits.Value
    local minY = math.min(start[2], goal[2]) - PLAN_MARGIN
    local maxY = math.max(start[2], goal[2]) + PLAN_MARGIN
    local startKey = cellKey(start[1], start[2], start[3])
    local goalKey = cellKey(goal[1], goal[2], goal[3])
    local best = { [startKey] = 0 }
    local came = {}
    local coords = { [startKey] = start }
    local closed = {}
    local heap = {}
    local expanded = 0

    heapPush(heap, { 0, startKey })

    while #heap > 0 and expanded < PLAN_NODES do
        local key = heapPop(heap)[2]

        if not closed[key] then
            closed[key] = true
            local cell = coords[key]

            if key == goalKey then
                local path = {}
                local walk = key

                while walk do
                    table.insert(path, 1, coords[walk])
                    walk = came[walk]
                end

                return path, best[key] * 0.1
            end

            expanded += 1

            if expanded % 800 == 0 then
                task.wait()
            end

            for _, direction in NEIGHBORS do
                local nx, ny, nz = cell[1] + direction[1], cell[2] + direction[2], cell[3] + direction[3]

                if ny >= minY and ny <= maxY then
                    local step = cellCost(nx, ny, nz, damage, digUnits, maxHits)

                    if step then
                        local nextKey = cellKey(nx, ny, nz)
                        local cost = best[key] + step

                        if not best[nextKey] or cost < best[nextKey] then
                            best[nextKey] = cost
                            came[nextKey] = key
                            coords[nextKey] = { nx, ny, nz }
                            heapPush(heap, { cost + math.abs(goal[1] - nx) + math.abs(goal[2] - ny) + math.abs(goal[3] - nz), nextKey })
                        end
                    end
                end
            end
        end
    end

    return nil
end

local function pathStep(character, root, head, target, elapsed)
    if not syncGrid() then
        return false
    end

    local origin = head.Position
    local offset = target.Position - origin
    local distance = offset.Magnitude
    local rayParams = makeRayParams(character)

    if distance <= DIG_REACH and distance > 0.5 then
        local direct = workspace:Raycast(origin, offset.Unit * (distance + 3), rayParams)

        if direct and direct.Instance == target then
            return true, direct, true
        end
    end

    local now = os.clock()
    local sx, sy, sz = toCell(root.Position)
    local tx, ty, tz = toCell(target.Position)

    if Nav.Target ~= target or not Nav.Path or now - Nav.PlannedAt > PATH_REPLAN then
        Nav.Path, Nav.Seconds = planPath({ sx, sy, sz }, { tx, ty, tz })
        Nav.Target = target
        Nav.PlannedAt = now
        Nav.Off = 0

        if Nav.Path and Nav.Seconds > Options.MaxRouteSeconds.Value then
            Memory.skip(target, now + SKIP_SECONDS)
            State.SeekTarget = nil
            Nav.Path = nil
            Nav.Target = nil

            return true, nil, false
        end
    end

    local path = Nav.Path

    if not path then
        return false
    end

    local index

    for i, cell in path do
        if cell[1] == sx and cell[2] == sy and cell[3] == sz then
            index = i
            break
        end
    end

    if not index then
        Nav.Off += 1

        if Nav.Off > 20 then
            Nav.Path = nil
        end

        return true, nil, true
    end

    Nav.Off = 0
    local nextCell = path[index + 1]

    if not nextCell then
        return true, nil, true
    end

    local block = Grid.Solid[cellKey(nextCell[1], nextCell[2], nextCell[3])]

    if block then
        local toBlock = block.Position - origin
        local hit = workspace:Raycast(origin, toBlock.Unit * math.min(DIG_REACH, toBlock.Magnitude + 3), rayParams)

        if hit and hit.Instance:GetAttribute("Diggable") == true then
            return true, hit, true
        end

        Nav.Path = nil

        return true, nil, true
    end

    local hold = State.Hold or root.CFrame
    local current = cellCenter(path[index])
    local nextCenter = cellCenter(nextCell)
    local axis = (nextCenter - current).Unit
    local relative = hold.Position - current
    local lateral = relative - axis * relative:Dot(axis)
    local goal = lateral.Magnitude > 0.3 and hold.Position - lateral or nextCenter
    local vector = goal - hold.Position
    local remaining = vector.Magnitude

    if remaining > 0.05 then
        local moved = hold + vector.Unit * math.min(Options.PathSpeed.Value * elapsed, remaining)
        State.Hold = moved.Rotation + clampToMine(moved.Position)
    end

    return true, nil, true
end

local function seekStep(character, root, head, wantEggs, wantItems, explore, strict)
    local now = os.clock()
    local elapsed = math.min(now - State.SeekTick, 0.25)
    State.SeekTick = now

    local target = State.SeekTarget

    if target and now - State.SeekPicked >= State.SeekLimit then
        Memory.skip(target, now + SKIP_SECONDS)
    end

    local keep = false

    if target then
        local skipUntil = State.Skipped[target]
        local isEgg = target:GetAttribute("FindKind") == "Egg"

        keep = State.SeekStrict == strict
            and target:IsDescendantOf(workspace)
            and target:GetAttribute("Diggable") == true
            and not (skipUntil and skipUntil > now)
            and ((isEgg and wantEggs) or (not isEgg and wantItems))
    end

    if not keep and (target ~= nil or now > State.SeekUntil or State.SeekStrict ~= strict) then
        target = pickSeekTarget(head.Position, wantEggs, wantItems, strict)
        State.SeekStrict = strict
        State.SeekTarget = target
        State.SeekPicked = now
        local limit = TARGET_LIMIT

        if target then
            local travel = (target.Position - getSeekOrigin(root, head)).Magnitude / Options.PathSpeed.Value
            limit = math.max(TARGET_LIMIT, travel * 2)
        end

        State.SeekLimit = limit
        State.SeekUntil = now + (target and SEEK_REFRESH or EXPLORE_REFRESH)
    end

    if not target and not explore then
        return nil, false
    end

    if target then
        local handled, pathHit, pathHolding = pathStep(character, root, head, target, elapsed)

        if handled then
            return pathHit, pathHolding
        end

        if Options.DigMode.Value == "One Block" then
            Memory.skip(target, now + SKIP_SECONDS)
            State.SeekTarget = nil
            return nil, false
        end
    end

    local origin = head.Position
    local aim = target and target.Position or origin + Vector3.new(0, -EXPLORE_STEP, 0)
    local offset = aim - origin
    local distance = offset.Magnitude

    if distance < 0.5 then
        return nil, true
    end

    local direction = offset.Unit
    local hit = workspace:Raycast(origin, direction * math.min(DIG_REACH, distance + 3), makeRayParams(character))
    local gap = hit and hit.Distance or math.min(DIG_REACH, distance)

    if distance > DIG_REACH - 3 and gap > PATH_CLEARANCE then
        local step = math.min(Options.PathSpeed.Value * elapsed, gap - PATH_CLEARANCE)
        local moved = (State.Hold or root.CFrame) + direction * step
        State.Hold = moved.Rotation + clampToMine(moved.Position)
    end

    if not hit then
        return nil, true
    end

    if hit.Instance:GetAttribute("Diggable") == true then
        local health = hit.Instance:GetAttribute("Health")
        local hits = type(health) == "number" and health / getHitDamage() or 0

        if hits <= Options.MaxTargetHits.Value then
            return hit, true
        end
    end

    if target then
        Memory.skip(target, now + SKIP_SECONDS)
    end

    State.SeekTarget = nil

    return nil, false
end

local function goToDigSite(humanoid, root)
    local mine = getMine()
    local frame = mine and mine:GetAttribute("DigFrame")

    if typeof(frame) == "CFrame" then
        local offset = root.Position - frame.Position
        local flatDistance = Vector3.new(offset.X, 0, offset.Z).Magnitude

        if flatDistance <= DIG_WALK_DISTANCE and math.abs(offset.Y) <= DIG_WALK_HEIGHT then
            humanoid:MoveTo(Vector3.new(frame.Position.X, root.Position.Y, frame.Position.Z))
            return
        end
    end

    if os.clock() - State.LastDigSiteTravel > TRAVEL_COOLDOWN then
        State.LastDigSiteTravel = os.clock()
        Surface:FireServer("DigSite")
    end
end

local function resetToSurfaceDue()
    if not Toggles.AutoResetSurface.Value then
        return false
    end

    local minutes = tonumber(Options.ResetMinutes.Value)

    return minutes ~= nil and minutes > 0 and os.clock() - State.LastSurfaceReset >= minutes * 60
end

local Scan = {
    Active = false,
    Requested = false,
    NextAt = 0,
    StartedAt = 0,
    LastTick = 0,
    LastCheck = 0,
    LowestCell = math.huge,
    SettleAt = 0,
    MaxSeconds = 300,
    SettleSeconds = 3,
    RetrySeconds = 5,
    CheckSeconds = 0.15,
    GridWaitSeconds = 5,
}

function Scan.interval()
    local minutes = tonumber(Options.ScanMinutes.Value)

    if minutes == nil or minutes <= 0 then
        return 600
    end

    return math.max(minutes * 60, 60)
end

function Scan.hasTarget(root, head)
    return hasPriorityRarities() and pickSeekTarget(getSeekOrigin(root, head), true, true, true) ~= nil
end

function Scan.finish(message, nextDelay)
    Scan.Active = false
    Scan.Requested = false
    Scan.NextAt = os.clock() + nextDelay
    releaseHold()
    Library:Notify(message, 4)
end

function Scan.blocked(root)
    local ix, iy, iz = toCell(root.Position)
    local damage = getHitDamage()
    local maxHits = Options.MaxTargetHits.Value
    local hard = 0

    for dx = -1, 1 do
        for dz = -1, 1 do
            local cx, cz = ix + dx, iz + dz

            if cx >= Grid.MinIx and cx <= Grid.MaxIx and cz >= Grid.MinIz and cz <= Grid.MaxIz then
                local part = Grid.Solid[cellKey(cx, iy - 1, cz)]

                if not part then
                    return false
                end

                local health = part:GetAttribute("Health")
                local hits = type(health) == "number" and math.max(1, health / damage) or 1

                if part:GetAttribute("Diggable") == true and hits <= maxHits then
                    return false
                end

                hard += 1
            end
        end
    end

    return hard > 0
end

function Scan.cancel()
    Scan.Active = false
    Scan.Requested = false
    Scan.NextAt = os.clock() + Scan.RetrySeconds
    releaseHold()
end

function Scan.step(humanoid, root, head)
    local now = os.clock()

    if not Scan.Active then
        local wanted = Scan.Requested
            or (Toggles.AutoScanMine.Value and now >= Scan.NextAt and hasPriorityRarities())

        if not wanted then
            return false
        end

        if not Scan.Requested then
            if now - Scan.LastCheck < 1 then
                return false
            end

            Scan.LastCheck = now

            if Scan.hasTarget(root, head) then
                return false
            end
        end

        if getDepth(root) == nil then
            if not Toggles.AutoGoToDigSite.Value then
                if Scan.Requested then
                    Scan.Requested = false
                    Library:Notify("Go to the dig site first", 3)
                end

                return false
            end

            goToDigSite(humanoid, root)
            return true
        end

        Scan.Active = true
        Scan.StartedAt = now
        Scan.LastTick = now
        Scan.LastCheck = now
        Scan.LowestCell = math.huge
        Scan.SettleAt = now
        setHold(root)
        Library:Notify("Scanning the mine", 3)

        return true
    end

    if getDepth(root) == nil or not syncGrid() then
        Scan.finish("Mine scan stopped", Scan.interval())
        return false
    end

    if now - Scan.StartedAt > Scan.MaxSeconds then
        Scan.finish("Mine scan timed out", Scan.interval())
        return false
    end

    if now - Scan.LastCheck >= Scan.CheckSeconds then
        Scan.LastCheck = now

        if Scan.hasTarget(root, head) then
            Scan.finish("Mine scan found a target", Scan.RetrySeconds)
            return false
        end
    end

    if Grid.MinIy == math.huge then
        if now - Scan.StartedAt > Scan.GridWaitSeconds then
            Scan.finish("Mine scan stopped", Scan.interval())
            return false
        end

        return true
    end

    if Grid.MinIy ~= Scan.LowestCell then
        Scan.LowestCell = Grid.MinIy
        Scan.SettleAt = now
    end

    local _, cellY = toCell(root.Position)

    if cellY <= Grid.MinIy + 1 and now - Scan.SettleAt >= Scan.SettleSeconds then
        Scan.finish("Mine scan finished", Scan.interval())
        return false
    end

    if Scan.blocked(root) then
        local depth = math.floor(getDepth(root) or 0)
        Scan.finish(string.format("Mine scan stopped at %d studs, deeper blocks are too hard for you", depth), Scan.interval())
        return false
    end

    local elapsed = math.min(now - Scan.LastTick, 0.25)
    Scan.LastTick = now

    local hold = State.Hold or root.CFrame
    local floorY = Grid.MinIy * DigConfig.CellSize + CELL_OFFSET
    local targetY = math.max(hold.Position.Y - Options.ScanSpeed.Value * elapsed, floorY)
    local moved = hold + Vector3.new(0, targetY - hold.Position.Y, 0)
    State.Hold = moved.Rotation + clampToMine(moved.Position)

    return true
end

local teleportToTraining

local function waitTrainMode(head, root)
    local active = Toggles.TrainWhileWaiting.Value
        and Toggles.OnlyPriorityRarities.Value
        and hasPriorityRarities()

    State.WaitActive = active

    if not active then
        State.WaitPeeking = false
        return nil
    end

    local now = os.clock()

    local inMine = getDepth(root) ~= nil

    if inMine ~= State.WaitInMine or now - State.WaitCheckAt >= WAIT_CHECK_INTERVAL then
        local current = State.SeekTarget
        local skipUntil = current and State.Skipped[current]
        local keeping = inMine
            and current ~= nil
            and State.SeekStrict
            and current:IsDescendantOf(workspace)
            and current:GetAttribute("Diggable") == true
            and not (skipUntil and skipUntil > now)

        State.WaitInMine = inMine
        State.WaitCheckAt = now
        State.WaitHasTarget = keeping or pickSeekTarget(getSeekOrigin(root, head), true, true, true) ~= nil
    end

    if State.WaitHasTarget then
        State.WaitPeeking = false
        State.WaitNextPeek = now + WAIT_PEEK_INTERVAL
        return nil
    end

    if not Toggles.PeekDigSite.Value then
        State.WaitPeeking = false
        return "Train"
    end

    if not State.WaitPeeking then
        if now < State.WaitNextPeek then
            return "Train"
        end

        State.WaitPeeking = true
        State.WaitPeekStart = now
        State.WaitPeekArrived = nil
    end

    if not State.WaitPeekArrived and getDepth(root) ~= nil then
        State.WaitPeekArrived = now
    end

    local arrived = State.WaitPeekArrived

    if (arrived and now - arrived >= WAIT_PEEK_SECONDS) or now - State.WaitPeekStart >= WAIT_PEEK_TIMEOUT then
        State.WaitPeeking = false
        State.WaitNextPeek = now + WAIT_PEEK_INTERVAL
        return "Train"
    end

    return "Peek"
end

local function digStep()
    if not Toggles.AutoDig.Value then
        State.LastSurfaceReset = os.clock()
    end

    if not Toggles.AutoDig.Value or State.Placing or State.Busy then
        if Scan.Active then
            Scan.cancel()
        end

        releaseHold()
        return
    end

    local character, humanoid, root, head = getCharacter()

    if not character then
        Scan.cancel()
        return
    end

    if Scan.step(humanoid, root, head) then
        return
    end

    local waitMode = waitTrainMode(head, root)
    local training = LocalPlayer:GetAttribute("AfkTraining")

    if waitMode == "Train" then
        State.SeekTarget = nil
        releaseHold()

        if not training and os.clock() - State.WaitTravelAt > WAIT_TRAVEL_COOLDOWN then
            State.WaitTravelAt = os.clock()
            teleportToTraining()
        end

        return
    end

    if waitMode == "Peek" then
        releaseHold()

        if training or getDepth(root) == nil then
            goToDigSite(humanoid, root)
        end

        return
    end

    if training then
        State.SeekTarget = nil
        releaseHold()

        local cycleReturn = Toggles.AutoTrainCycle.Value and not State.CycleTraining and Toggles.AutoGoToDigSite.Value

        if cycleReturn or State.WaitActive then
            goToDigSite(humanoid, root)
        end

        return
    end

    local depth = getDepth(root)

    if resetToSurfaceDue() then
        State.LastSurfaceReset = os.clock()
        State.SeekTarget = nil
        releaseHold()

        if depth and depth > DigConfig.UndergroundUiDepth then
            Surface:FireServer("Surface")
        end

        return
    end

    if depth == nil then
        releaseHold()

        if Toggles.AutoGoToDigSite.Value then
            goToDigSite(humanoid, root)
        end

        return
    end

    local shovel = Equipment.shovel(character)

    if not shovel or not shovel.Enabled then
        releaseHold()
        return
    end

    local hit
    local holding = false
    local ready = os.clock() - State.LastDig >= DigStats.cooldown(LocalPlayer)

    if Toggles.AutoDigCursor.Value then
        if ready then
            hit = findCursorTarget(character, head)
        end
    else
        local targets = Options.DigTargets.Value
        local hasPriority = hasPriorityRarities()

        if hasPriority and Toggles.OnlyPriorityRarities.Value then
            hit, holding = seekStep(character, root, head, true, true, false, true)
        else
            if hasPriority and Toggles.PreferPriorityRarities.Value then
                hit, holding = seekStep(character, root, head, true, true, false, true)
            end

            if not hit and not holding then
                local seeking = targets.Eggs == true or targets.Items == true

                if seeking then
                    hit, holding = seekStep(character, root, head, targets.Eggs == true, targets.Items == true, targets.Random ~= true, false)
                end

                if ready and not hit and not holding and (not seeking or targets.Random == true) then
                    hit = findModeTarget(character, root, head)
                end
            end
        end
    end

    if holding then
        setHold(root)
    else
        releaseHold()
    end

    if not hit then
        return
    end

    local now = os.clock()

    if now - State.LastDig < DigStats.cooldown(LocalPlayer) then
        return
    end

    State.LastDig = now
    Dig:FireServer(hit.Position, hit.Normal, nil)
end

local function nearestDistance(point, taken)
    local nearest = math.huge

    for _, other in taken do
        local dx = point.X - other.X
        local dz = point.Z - other.Z
        nearest = math.min(nearest, math.sqrt(dx * dx + dz * dz))
    end

    return nearest
end

local function getTakenPositions(placement)
    local taken = {}
    local eggCount = 0
    local eggs = workspace:FindFirstChild("RuntimeEggs")
    local planted = eggs and eggs:FindFirstChild("Planted")

    if planted then
        for _, egg in planted:GetChildren() do
            if egg:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
                eggCount += 1
                local frame = egg:GetAttribute("GroundFrame")

                if typeof(frame) == "CFrame" then
                    table.insert(taken, frame.Position)
                end
            end
        end
    end

    local now = os.clock()

    for index = #placement.Rejected, 1, -1 do
        local rejected = placement.Rejected[index]

        if now - rejected.At > REJECTED_SECONDS then
            table.remove(placement.Rejected, index)
        else
            table.insert(taken, rejected.Position)
        end
    end

    return taken, eggCount
end

local function pickSpot(plot, taken)
    local lawn = plot:FindFirstChild("Lawn")
    local frame = plot:GetAttribute("PlotFrame")
    local size = plot:GetAttribute("PlotSize")

    if not lawn or typeof(frame) ~= "CFrame" or type(size) ~= "number" then
        return nil
    end

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Include
    rayParams.FilterDescendantsInstances = { lawn }

    local spacing = EggConfig.PlantSpacing + 0.3
    local bounds = PlotUpgradeConfig.bounds(size, PLOT_MARGIN)
    local centerZ = PlotUpgradeConfig.centerZ(size)
    local candidates = {}

    for x = bounds.x0, bounds.x1, spacing do
        for z = bounds.z0, bounds.z1, spacing do
            table.insert(candidates, Vector3.new(x, 0, z))
        end
    end

    local bestPosition
    local bestScore = -math.huge

    for _, candidate in candidates do
        local origin = frame:PointToWorldSpace(Vector3.new(candidate.X, 4, candidate.Z))
        local hit = workspace:Raycast(origin, Vector3.new(0, -8, 0), rayParams)

        if hit and hit.Normal.Y >= 0.9 then
            local nearest = nearestDistance(hit.Position, taken)

            if nearest >= spacing then
                local fromCenter = candidate.X * candidate.X + (candidate.Z - centerZ) ^ 2
                local score = math.min(nearest, SPREAD_CAP) * 1000 - fromCenter

                if score > bestScore then
                    bestPosition, bestScore = hit.Position, score
                end
            end
        end
    end

    return bestPosition
end

local function placeItem(placement)
    if os.clock() < placement.BlockedUntil then
        return false
    end

    local _, humanoid, root = getCharacter()
    local plot = getOwnPlot()

    if not (humanoid and plot) then
        return false
    end

    local tool = pickEggTool()

    if not tool then
        return false
    end

    local taken, eggCount = getTakenPositions(placement)

    if placement.ItemId == "Egg" and eggCount >= EggConfig.MaxPlantedEggs then
        return false
    end

    local spot = pickSpot(plot, taken)

    if not spot then
        return false
    end

    if getDepth(root) ~= nil then
        State.Placing = true
        releaseHold()
        Surface:FireServer("Plot")
        task.wait(1.5)
        return true
    end

    if not equipTool(humanoid, tool) then
        return false
    end

    placement.LastSpot = spot
    placement.Remote:FireServer(spot)

    return true
end

local function placeStep()
    if State.Busy or not Toggles.AutoPlaceEggs.Value then
        State.Placing = false
        return
    end

    State.Placing = placeItem(EggPlacement)
end

local function petStep()
    if not Toggles.AutoPlaceBestPets.Value then
        return
    end

    local needed = LocalPlayer:GetAttribute("PetEquipBestNeeded") == true

    if not needed and os.clock() - State.LastEquipBest < EQUIP_BEST_INTERVAL then
        return
    end

    State.LastEquipBest = os.clock()

    pcall(function()
        PetCollection:InvokeServer("EquipBest", nil, 1)
    end)
end

local function placeLoopStep()
    placeStep()
    petStep()
end

local function watchPlacement(remote, placement)
    table.insert(connections, remote.OnClientEvent:Connect(function(success, message)
        if success then
            return
        end

        local text = string.lower(tostring(message))

        if string.find(text, "space", 1, true) or string.find(text, "grass", 1, true) then
            if placement.LastSpot then
                table.insert(placement.Rejected, { Position = placement.LastSpot, At = os.clock() })
            end

            if #placement.Rejected > REJECTED_LIMIT then
                table.clear(placement.Rejected)
            end

            return
        end

        if not string.find(text, "hold", 1, true) then
            placement.BlockedUntil = os.clock() + BLOCKED_SECONDS
        end
    end))
end

local function openStep()
    if not Toggles.AutoOpenEggs.Value then
        return
    end

    pcall(function()
        EggCollection:InvokeServer("HatchAll")
    end)
end

local UpgradeEntries = {
    {
        Name = "Dig Power",
        level = function()
            return TrainingUpgradeConfig.level(LocalPlayer:GetAttribute("TrainingLevel"))
        end,
        cost = function(level)
            local offer = TrainingUpgradeConfig.offer(level)
            return offer and offer.CashCost
        end,
        buy = function(level)
            local sign = getOwnSign(TrainingUpgradeConfig.SignTag)
            return sign and UpgradeTraining:InvokeServer(sign, "Cash", level)
        end,
    },
    {
        Name = "Plot",
        level = function()
            return PlotUpgradeConfig.level(LocalPlayer:GetAttribute("PlotLevel"))
        end,
        cost = function(level)
            local offer = PlotUpgradeConfig.offer(level)
            return offer and offer.CashCost
        end,
        buy = function(level)
            local sign = getOwnSign(PlotUpgradeConfig.SignTag)
            return sign and UpgradePlot:InvokeServer(sign, "Cash", level)
        end,
    },
    {
        Name = "Hatch Luck",
        level = function()
            return BoothUpgradeConfig.level("HoleLuck", LocalPlayer:GetAttribute("HatchLuckLevel"))
        end,
        cost = function(level)
            return BoothUpgradeConfig.cost("HoleLuck", level)
        end,
        buy = function(level)
            return BoothUpgrades:InvokeServer("Buy", "HoleLuck", level)
        end,
    },
    {
        Name = "Animal Income",
        level = function()
            return BoothUpgradeConfig.level("AnimalIncome", LocalPlayer:GetAttribute("AnimalIncomeLevel"))
        end,
        cost = function(level)
            return BoothUpgradeConfig.cost("AnimalIncome", level)
        end,
        buy = function(level)
            return BoothUpgrades:InvokeServer("Buy", "AnimalIncome", level)
        end,
    },
}

local UpgradeNames = {}

for _, entry in UpgradeEntries do
    table.insert(UpgradeNames, entry.Name)
end

local ShovelValues = {}
local ShovelIds = {}

for _, tier in ShovelCatalog.Tiers do
    if not tier.RobuxOnly and tier.Cost and tier.Cost > 0 then
        local label = string.format("%s - %s", tier.Name, formatNumber(tier.Cost))
        table.insert(ShovelValues, label)
        ShovelIds[label] = tier.Id
    end
end

local ShovelMessages = {
    Purchased = "Shovel purchased and equipped",
    Equipped = "Shovel equipped",
    Owned = "You already own this shovel",
    NotEnoughCash = "Not enough cash",
    NotOwned = "Buy this shovel first",
    TooFar = "Could not reach the shovel stall",
    RobuxOnly = "This shovel is Robux only",
    Failed = "Purchase failed",
}

local function requestShovel(action, id)
    local success, result = pcall(function()
        return ShovelMarket:InvokeServer(action, id)
    end)

    if success and type(result) == "table" and result.Code then
        return result.Code
    end

    return "Failed"
end

local function getStallPosition(name)
    local map = workspace:FindFirstChild("RuntimeMap")
    local markets = map and map:FindFirstChild("Markets")
    local stall = markets and markets:FindFirstChild(name)
    local frame = stall and stall:GetAttribute("MarketSpawnCFrame")

    if typeof(frame) == "CFrame" then
        return frame.Position
    end

    return nil
end

local function shovelAction(action, id)
    local code = requestShovel(action, id)

    if code ~= "TooFar" then
        return code
    end

    local stallPosition = getStallPosition("Shovels")
    local _, humanoid, root = getCharacter()

    if not (stallPosition and humanoid) then
        return code
    end

    State.Busy = true
    releaseHold()

    local origin = root.CFrame

    local success, result = pcall(function()
        root.CFrame = CFrame.new(stallPosition + Vector3.new(0, 3, 0))
        root.AssemblyLinearVelocity = Vector3.zero

        local answer = "TooFar"

        for _ = 1, 5 do
            task.wait(0.06)
            answer = requestShovel(action, id)

            if answer ~= "TooFar" then
                break
            end
        end

        return answer
    end)

    if root.Parent then
        root.CFrame = origin
        root.AssemblyLinearVelocity = Vector3.zero
    end

    State.Busy = false

    return success and result or "Failed"
end

local function requestLoot(action, quote)
    local success, result = pcall(function()
        return LootMarket:InvokeServer(action, quote)
    end)

    if success and type(result) == "table" then
        return result
    end

    return nil
end

local function sellKind(kind)
    for _ = 1, 3 do
        local snapshot = requestLoot("Open")

        if not snapshot then
            return 0
        end

        local result

        if kind == "Items" then
            if (snapshot.Total or 0) <= 0 then
                return 0
            end

            result = requestLoot("SellAll")
        elseif kind == "Eggs" then
            local eggs = snapshot.SpareEggs

            if not (eggs and eggs.Count > 0) then
                return 0
            end

            result = requestLoot("SellSpareEggs", eggs.Quote)
        else
            local pets = snapshot.StoredPets

            if not (pets and pets.Count > 0) then
                return 0
            end

            result = requestLoot("SellStoredPets", pets.Quote)
        end

        local added = result and result.CashAdded or 0

        if added > 0 then
            return added
        end

        task.wait(0.1)
    end

    return 0
end

local function sellSelected(silent)
    local selected = Options.SellTypes.Value

    if next(selected) == nil then
        if not silent then
            Library:Notify("Select what to sell first", 3)
        end

        return
    end

    local snapshot = requestLoot("Open")

    if not snapshot then
        return
    end

    local eggs = selected.Eggs and snapshot.SpareEggs
    local pets = selected.Pets and snapshot.StoredPets
    local sellItems = selected.Items and (snapshot.Total or 0) > 0
    local sellEggs = eggs and eggs.Count > 0
    local sellPets = pets and pets.Count > 0

    if not (sellItems or sellEggs or sellPets) then
        if not silent then
            Library:Notify("Nothing to sell", 3)
        end

        return
    end

    State.Busy = true
    releaseHold()

    local _, _, root = getCharacter()
    local origin = root and root.CFrame

    local success, added = pcall(function()
        local stallPosition = getStallPosition("SellLoot")

        if stallPosition and root and (root.Position - stallPosition).Magnitude > SELL_TRAVEL_DISTANCE then
            root.CFrame = CFrame.new(stallPosition + Vector3.new(0, 3, 0))
            root.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.15)
        end

        local total = 0

        for _, kind in { "Items", "Eggs", "Pets" } do
            if selected[kind] then
                total += sellKind(kind)
            end
        end

        return total
    end)

    if root and origin and root.Parent then
        root.CFrame = origin
        root.AssemblyLinearVelocity = Vector3.zero
    end

    State.Busy = false

    if success and added and added > 0 then
        Library:Notify("Sold for " .. formatNumber(added) .. " cash", 4)
    elseif not silent then
        Library:Notify("Nothing was sold", 3)
    end
end

local function autoSellStep()
    if Toggles.AutoSell.Value and not State.Busy and not State.Placing then
        sellSelected(true)
    end
end

local function buySelectedShovel()
    local id = ShovelIds[Options.ShovelSelect.Value]

    if not id then
        Library:Notify("Select a shovel first", 3)
        return
    end

    local code = shovelAction("Buy", id)

    if code == "Owned" then
        code = shovelAction("Equip", id)
    end

    State.NextShovel = nil
    Library:Notify(ShovelMessages[code] or code, 3)
end

local function shovelStep()
    local cash = LocalPlayer:GetAttribute("Cash")

    if type(cash) ~= "number" then
        return
    end

    if not State.NextShovel then
        local success, snapshot = pcall(function()
            return ShovelMarket:InvokeServer("Snapshot")
        end)

        if not success or type(snapshot) ~= "table" or type(snapshot.Owned) ~= "table" then
            return
        end

        for _, tier in ShovelCatalog.Tiers do
            if not tier.RobuxOnly and tier.Cost and not snapshot.Owned[tier.Id] then
                State.NextShovel = tier
                break
            end
        end
    end

    local tier = State.NextShovel

    if not tier or cash < tier.Cost then
        return
    end

    local code = shovelAction("Buy", tier.Id)

    if code == "Purchased" or code == "Owned" then
        State.NextShovel = nil
    end

    if code == "Purchased" then
        Library:Notify(tier.Name .. " purchased", 3)
    end
end

function teleportToTraining()
    local plot = getOwnPlot()
    local zone = plot and plot:FindFirstChild("AfkShovelZone")
    local dirt = zone and zone:FindFirstChild("TrainingDirt")
    local _, _, root = getCharacter()

    if not (dirt and root) then
        Library:Notify("Training spot not found", 3)
        return
    end

    State.Busy = true
    releaseHold()

    local success = pcall(function()
        if (root.Position - dirt.Position).Magnitude > TRAINING_TRAVEL_DISTANCE then
            Surface:FireServer("Plot")
            task.wait(1.5)
        end

        root.CFrame = CFrame.new(dirt.Position + Vector3.new(0, 4, 0))
    end)

    State.Busy = false

    if not success then
        Library:Notify("Teleport failed", 3)
    end
end

local function stopTrainAnywhere()
    if Train.Connection then
        Train.Connection:Disconnect()
        Train.Connection = nil
    end

    local clone = Train.Clone
    local real = Train.Real
    Train.Clone = nil
    Train.Real = nil

    if real and real.Parent then
        local root = real:FindFirstChild("HumanoidRootPart")
        local humanoid = real:FindFirstChildOfClass("Humanoid")
        local cloneRoot = clone and clone:FindFirstChild("HumanoidRootPart")
        local camera = workspace.CurrentCamera

        if root then
            root.Anchored = false

            if cloneRoot then
                root.CFrame = cloneRoot.CFrame
            end
        end

        if camera and humanoid then
            camera.CameraSubject = humanoid
        end
    end

    if clone then
        clone:Destroy()
    end
end

local function startTrainAnywhere()
    if Train.Clone then
        return
    end

    teleportToTraining()

    local deadline = os.clock() + 4

    while not LocalPlayer:GetAttribute("AfkTraining") and os.clock() < deadline do
        task.wait(0.1)
    end

    local character, humanoid, root = getCharacter()
    local camera = workspace.CurrentCamera

    if not (character and camera) or not LocalPlayer:GetAttribute("AfkTraining") then
        Library:Notify("Could not start training", 3)
        Toggles.TrainAnywhere:SetValue(false)
        return
    end

    character.Archivable = true
    local clone = character:Clone()
    clone.Name = "TrainingClone"

    for _, descendant in clone:GetDescendants() do
        if descendant:IsA("Script") or (descendant:IsA("LocalScript") and descendant.Name ~= "Animate") then
            descendant:Destroy()
        end
    end

    local cloneHumanoid = clone:FindFirstChildOfClass("Humanoid")
    local cloneRoot = clone:FindFirstChild("HumanoidRootPart")

    if not (cloneHumanoid and cloneRoot) then
        clone:Destroy()
        Toggles.TrainAnywhere:SetValue(false)
        return
    end

    cloneRoot.CFrame = root.CFrame * CFrame.new(0, 0, -6)
    clone.Parent = workspace
    root.Anchored = true
    camera.CameraSubject = cloneHumanoid

    Train.Clone = clone
    Train.Real = character
    Train.Connection = RunService.RenderStepped:Connect(function()
        if not (clone.Parent and character.Parent) or humanoid.Health <= 0 then
            task.defer(function()
                Toggles.TrainAnywhere:SetValue(false)
            end)
            return
        end

        cloneHumanoid:Move(humanoid.MoveDirection, false)
        cloneHumanoid.Jump = humanoid.Jump

        if camera.CameraSubject ~= cloneHumanoid then
            camera.CameraSubject = cloneHumanoid
        end
    end)
end

local function cycleSeconds(input, fallback)
    local minutes = tonumber(input.Value)

    if minutes == nil or minutes <= 0 then
        return fallback * 60
    end

    return minutes * 60
end

local function trainCycleStep()
    local now = os.clock()

    if not Toggles.AutoTrainCycle.Value then
        if State.CycleTraining then
            State.CycleTraining = false
            State.Busy = false
        end

        State.CycleArmed = false
        State.CyclePhase = "Farm"
        return
    end

    if not State.CycleArmed then
        State.CycleArmed = true
        State.CyclePhase = "Farm"
        State.CycleUntil = now + cycleSeconds(Options.FarmMinutes, 10)
        return
    end

    if State.CyclePhase == "Farm" then
        if now < State.CycleUntil or State.Busy or Scan.Active then
            return
        end

        State.CyclePhase = "Train"
        State.CycleUntil = now + cycleSeconds(Options.TrainMinutes, 2)
        State.CycleTraining = true
        Library:Notify("Training now", 3)
        teleportToTraining()
        State.Busy = true
        return
    end

    if now >= State.CycleUntil then
        State.CycleTraining = false
        State.Busy = false
        State.CyclePhase = "Farm"
        State.CycleUntil = now + cycleSeconds(Options.FarmMinutes, 10)
        Library:Notify("Back to farming", 3)
        return
    end

    if not LocalPlayer:GetAttribute("AfkTraining") then
        State.Busy = false
        teleportToTraining()
        State.Busy = true
    end
end

local function upgradeStep()
    if LocalPlayer:GetAttribute("CurrenciesReady") ~= true then
        return
    end

    local selected = Options.BaseUpgrades.Value

    for _, entry in UpgradeEntries do
        if Toggles.AutoBaseUpgrades.Value and selected[entry.Name] then
            local cash = LocalPlayer:GetAttribute("Cash")
            local level = entry.level()
            local cost = entry.cost(level)

            if type(cash) == "number" and cost and cash >= cost then
                pcall(entry.buy, level)
            end
        end
    end

    if Toggles.AutoBuyShovel.Value then
        shovelStep()
    end
end

local function dailyStep()
    if not Toggles.AutoClaimDaily.Value then
        return
    end

    local success, result = pcall(function()
        return DailyGetState:InvokeServer()
    end)

    local state = success and type(result) == "table" and (result.State or result)

    if state and state.CanClaim then
        pcall(function()
            DailyClaim:InvokeServer(state.TotalClaims)
        end)
    end
end

local function indexStep()
    if not Toggles.AutoClaimIndex.Value then
        return
    end

    local available = LocalPlayer:GetAttribute("PetIndexAvailable")

    if type(available) ~= "number" or available <= 0 then
        return
    end

    for _, rarity in RARITY_ORDER do
        for _, huge in { false, true } do
            pcall(function()
                PetIndex:InvokeServer("ClaimAll", nil, rarity, huge)
            end)
        end
    end
end

local function claimStep()
    dailyStep()
    indexStep()
end

function Esp.describe(part)
    local name = part:GetAttribute("MaterialName") or part:GetAttribute("FindName") or part:GetAttribute("EggType") or part:GetAttribute("FindId")

    if part:GetAttribute("Proxy") then
        return tostring(name) .. " (remembered)"
    end

    return tostring(name)
end

function Esp.setLabel(part, from)
    if not Esp.Label then
        return
    end

    local text = "Target: none"

    if part then
        local distance = from and math.floor((part.Position - from).Magnitude) or 0
        text = string.format("Target: %s | %s | %d studs", Esp.describe(part), tostring(part:GetAttribute("Rarity")), distance)
    end

    if text ~= Esp.LabelText then
        Esp.LabelText = text
        Esp.Label:SetText(text)
    end
end

local function getFindValue(part)
    local artifact = ArtifactCatalog.Types[part:GetAttribute("FindId")]
    local price = artifact and artifact.SellPrice

    if type(price) == "number" then
        return formatNumber(price)
    end

    return nil
end

local function getEspFolder()
    if Esp.Folder and Esp.Folder.Parent then
        return Esp.Folder
    end

    local parent = game:GetService("CoreGui")

    if gethui then
        local success, container = pcall(gethui)

        if success and container then
            parent = container
        end
    end

    local folder = Instance.new("Folder")
    folder.Name = "DigForEggsEsp"
    folder.Parent = parent
    Esp.Folder = folder

    return folder
end

local function createEspEntry(part)
    local gui = Instance.new("BillboardGui")
    gui.Name = "FindEsp"
    gui.Adornee = part
    gui.AlwaysOnTop = true
    gui.LightInfluence = 0
    gui.Size = UDim2.fromOffset(180, 52)
    gui.Parent = getEspFolder()

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextStrokeTransparency = 0.3
    label.Parent = gui

    return { Gui = gui, Label = label, Highlight = nil }
end

local function setChams(entry, part, color)
    local model = color and part:FindFirstChildWhichIsA("Model")

    if not model then
        if entry.Highlight then
            entry.Highlight:Destroy()
            entry.Highlight = nil
        end

        return
    end

    if entry.Highlight and entry.Highlight.Parent ~= model then
        entry.Highlight:Destroy()
        entry.Highlight = nil
    end

    if not entry.Highlight then
        local highlight = Instance.new("Highlight")
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillTransparency = 0.25
        highlight.OutlineTransparency = 0
        highlight.Parent = model
        entry.Highlight = highlight
    end

    entry.Highlight.FillColor = color
    entry.Highlight.OutlineColor = color
end

local function removeEspEntry(part)
    local entry = Esp.Entries[part]

    if entry then
        setChams(entry, part, nil)
        entry.Gui:Destroy()
        Esp.Entries[part] = nil
    end
end

local function clearEsp()
    Esp.Target = nil

    for part in Esp.Entries do
        removeEspEntry(part)
    end

    if Esp.Folder then
        Esp.Folder:Destroy()
        Esp.Folder = nil
    end
end

local function getPreviewTarget()
    local current = State.SeekTarget
    local mine = getMine()

    if Toggles.AutoDig.Value and current and mine and current:IsDescendantOf(mine) and current:GetAttribute("Diggable") == true then
        return current
    end

    local _, _, root, head = getCharacter()

    if not head then
        return nil
    end

    local origin = getSeekOrigin(root, head)
    local hasPriority = hasPriorityRarities()

    if hasPriority and Toggles.OnlyPriorityRarities.Value then
        return pickSeekTarget(origin, true, true, true)
    end

    if hasPriority and Toggles.PreferPriorityRarities.Value then
        local priorityTarget = pickSeekTarget(origin, true, true, true)

        if priorityTarget then
            return priorityTarget
        end
    end

    local targets = Options.DigTargets.Value

    if targets.Eggs == true or targets.Items == true then
        return pickSeekTarget(origin, targets.Eggs == true, targets.Items == true, false)
    end

    return nil
end

local function espStep()
    local camera = workspace.CurrentCamera
    local wantEggs = Toggles.EspEggs.Value
    local wantItems = Toggles.EspItems.Value
    local wantTarget = Toggles.ShowSeekTarget.Value

    if not camera or not (wantEggs or wantItems or wantTarget) then
        Esp.setLabel(nil)
        clearEsp()
        return
    end

    local cameraPosition = camera.CFrame.Position
    local maxDistance = Options.EspDistance.Value
    local seen = {}
    local visible = {}
    local target = wantTarget and getPreviewTarget() or nil
    Esp.Target = target
    Esp.setLabel(target, cameraPosition)

    for _, part in CollectionService:GetTagged(FIND_TAG) do
        local isEgg = part:GetAttribute("FindKind") == "Egg"
        local distance = (part.Position - cameraPosition).Magnitude

        if part == target or (((isEgg and wantEggs) or (not isEgg and wantItems)) and distance <= maxDistance) then
            table.insert(visible, { Part = part, IsEgg = isEgg, Distance = distance, IsTarget = part == target })
        end
    end

    table.sort(visible, function(a, b)
        return a.Distance < b.Distance
    end)

    for index, info in visible do
        local part = info.Part
        seen[part] = true

        local entry = Esp.Entries[part] or createEspEntry(part)
        Esp.Entries[part] = entry

        local color = info.IsTarget and Options.TargetEspColor.Value or info.IsEgg and Options.EggEspColor.Value or Options.ItemEspColor.Value
        local name = Esp.describe(part)
        local rarity = part:GetAttribute("Rarity")
        local value = not info.IsEgg and getFindValue(part)
        local detail = rarity or "Unknown"

        if value then
            detail = string.format("%s | %s cash", detail, value)
        end

        if info.IsTarget then
            name = "> " .. name
        end

        entry.Label.Text = string.format("%s\n%s\n%dm", name, detail, math.floor(info.Distance))
        entry.Label.TextColor3 = color
        setChams(entry, part, (info.IsTarget or (Toggles.EspChams.Value and index <= CHAMS_LIMIT)) and color or nil)
    end

    for part in Esp.Entries do
        if not seen[part] then
            removeEspEntry(part)
        end
    end
end

local function playerStep()
    local _, humanoid = getCharacter()

    if not humanoid then
        return
    end

    local enabled = Toggles.WalkSpeedEnabled.Value

    if enabled then
        humanoid.WalkSpeed = Options.WalkSpeed.Value
    elseif State.SpeedApplied then
        humanoid.WalkSpeed = DEFAULT_WALK_SPEED
    end

    State.SpeedApplied = enabled
end

local function trackPlayer()
    table.insert(connections, LocalPlayer.Idled:Connect(function()
        if Toggles.AntiAfk.Value then
            local virtualUser = game:GetService("VirtualUser")
            virtualUser:CaptureController()
            virtualUser:ClickButton2(Vector2.new())
        end
    end))

    table.insert(connections, UserInputService.JumpRequest:Connect(function()
        if not Toggles.InfiniteJump.Value then
            return
        end

        local _, humanoid = getCharacter()

        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end))
end

local function trackTracer()
    if not Drawing then
        return
    end

    local line = Drawing.new("Line")
    line.Thickness = 1.5
    line.Visible = false
    Esp.Line = line

    table.insert(connections, RunService.RenderStepped:Connect(function()
        local camera = workspace.CurrentCamera
        local target = Esp.Target

        if not (camera and target and target:IsDescendantOf(workspace) and Toggles.TargetTracer.Value) then
            line.Visible = false
            return
        end

        local point = camera:WorldToViewportPoint(target.Position)

        if point.Z <= 0 then
            line.Visible = false
            return
        end

        local size = camera.ViewportSize
        line.From = Vector2.new(size.X / 2, size.Y)
        line.To = Vector2.new(point.X, point.Y)
        line.Color = Options.TargetEspColor.Value
        line.Visible = true
    end))
end

local function trackCursor()
    table.insert(connections, UserInputService.TouchStarted:Connect(function(touch, processed)
        if not processed then
            Cursor.Touches[touch] = touch.Position
        end
    end))

    table.insert(connections, UserInputService.TouchMoved:Connect(function(touch)
        if Cursor.Touches[touch] then
            Cursor.Touches[touch] = touch.Position
        end
    end))

    table.insert(connections, UserInputService.TouchEnded:Connect(function(touch)
        Cursor.Touches[touch] = nil
    end))
end

local function runLoop(name, getDelay, step)
    task.spawn(function()
        local lastError = nil

        while not Library.Unloaded do
            local success, err = pcall(step)

            if not success and err ~= lastError then
                lastError = err
                warn("[Dig For Eggs] " .. name .. ": " .. tostring(err))
            end

            if Library.Unloaded then
                return
            end

            local delay = getDelay()

            if delay <= 0.5 then
                task.wait(delay)
            else
                local waited = 0

                repeat
                    task.wait(0.25)
                    waited += 0.25
                until Library.Unloaded or waited >= getDelay()
            end
        end
    end)
end

local Window = Library:CreateWindow({
    Title = "Cryptic x Dig For Eggs",
    Footer = ".gg/XDpsSW7Ybs",
    Icon = 120217226033572,
    NotifySide = "Right",
    Center = true,
    AutoShow = true,
    ToggleKeybind = Enum.KeyCode.RightControl,
    Folder = "DigForEggs",
})

local Tabs = {
    Farming = Window:AddTab("Farming", "pickaxe"),
    Economy = Window:AddTab("Economy", "coins"),
    Server = Window:AddTab("Server", "server"),
    Misc = Window:AddTab("Misc", "settings"),
}

local function buildDigGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Left",
        Name = "Auto Dig",
        IconName = "pickaxe",
    })

    Group:AddToggle("AutoDig", {
        Text = "Auto Dig",
        Default = false,
        Tooltip = "Digs blocks around you at the dig site",
    })

    Group:AddToggle("AutoGoToDigSite", {
        Text = "Auto Go To Dig Site",
        Default = true,
        Tooltip = "Brings you back to the dig site when Auto Dig is on",
    })

    Group:AddToggle("AutoDigCursor", {
        Text = "Auto Dig Only On Cursor",
        Default = false,
        Tooltip = "Only digs where your cursor points or where you hold your finger",
    })

    Group:AddDropdown("DigMode", {
        Text = "Dig Mode",
        Values = DigModeOrder,
        Default = 1,
        Multi = false,
        Searchable = true,
        Tooltip = "Which blocks Auto Dig picks (ignored by Only On Cursor). One Block digs a one block wide tunnel and only the block in the way to a target",
    })

    Group:AddToggle("AutoResetSurface", {
        Text = "Auto Reset To Surface",
        Default = false,
        Tooltip = "Goes back to the surface on a timer so Auto Dig starts again from the top",
    })

    Group:AddInput("ResetMinutes", {
        Text = "Reset Every (Minutes)",
        Default = "10",
        Numeric = true,
        Finished = true,
        Placeholder = "Minutes",
    })

    Group:AddDropdown("DigTargets", {
        Text = "Dig Targets",
        Values = { "Eggs", "Items", "Random" },
        Default = { "Random" },
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "Eggs and Items are dug up on purpose, Random digs the blocks around you",
    })

    Group:AddSlider("DigRadius", {
        Text = "Dig Radius",
        Default = 16,
        Min = 6,
        Max = 24,
        Rounding = 0,
        Suffix = " studs",
    })

    Group:AddSlider("DigDelay", {
        Text = "Dig Delay",
        Default = 0.05,
        Min = 0.03,
        Max = 0.5,
        Rounding = 2,
        Suffix = "s",
        Tooltip = "The shovel cooldown caps the real speed, lower only helps to never miss a hit",
    })
end

local function buildPlaceGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Left",
        Name = "Auto Place",
        IconName = "egg",
    })

    Group:AddToggle("AutoPlaceEggs", {
        Text = "Auto Place Eggs",
        Default = false,
        Tooltip = "Plants eggs from your inventory on your plot",
    })

    Group:AddDropdown("PlantRarities", {
        Text = "Plant Priority Rarities",
        Values = RARITY_ORDER,
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "Eggs are planted in the order you clicked. Nothing selected plants random eggs",
        Callback = updatePlantOrder,
    })

    State.PlantOrderLabel = Group:AddLabel("Plant order: random")

    Group:AddToggle("AutoPlaceBestPets", {
        Text = "Auto Place Best Pets",
        Default = false,
        Tooltip = "Equips your best pets whenever better ones are available",
    })

    Group:AddSlider("PlaceDelay", {
        Text = "Place Delay",
        Default = 0.3,
        Min = 0.1,
        Max = 3,
        Rounding = 1,
        Suffix = "s",
    })
end

local function buildOpenGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Right",
        Name = "Auto Open",
        IconName = "package-open",
    })

    Group:AddToggle("AutoOpenEggs", {
        Text = "Auto Open Eggs",
        Default = false,
        Tooltip = "Opens all grown eggs as soon as they are ready",
    })

    Group:AddSlider("OpenDelay", {
        Text = "Open Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })
end

local function buildSeekGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Right",
        Name = "Target Seeking",
        IconName = "crosshair",
    })

    Group:AddDropdown("EggRarities", {
        Text = "Egg Priority Rarities",
        Values = RARITY_ORDER,
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "These egg rarities are dug up first, the rarest one comes first. Nothing selected ignores eggs in the priority modes",
    })

    Group:AddDropdown("ItemRarities", {
        Text = "Item Priority Rarities",
        Values = RARITY_ORDER,
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "These item rarities are dug up first, the rarest one comes first. Nothing selected ignores items in the priority modes",
    })

    Group:AddInput("TargetNames", {
        Text = "Priority Names",
        Default = "",
        Finished = true,
        Placeholder = "Event, Zero Egg",
        Tooltip = "Comma separated words. Finds with one of these words in their name count like a priority rarity, for example Event for all event eggs",
    })

    Group:AddToggle("NotifyPriorityFind", {
        Text = "Notify On Priority Find",
        Default = false,
        Tooltip = "Shows a message when a new find with a priority rarity or priority name shows up. Finds that were already there are not reported",
    })

    table.insert(connections, CollectionService:GetInstanceAddedSignal(FIND_TAG):Connect(function(part)
        task.delay(0.5, function()
            if Library.Unloaded or not Toggles.NotifyPriorityFind.Value or part:GetAttribute("Proxy") then
                return
            end

            local noticeKey = Memory.key(part.Position)

            if Memory.Notified[noticeKey] then
                return
            end

            if not part:IsDescendantOf(workspace) then
                return
            end

            local isEgg = part:GetAttribute("FindKind") == "Egg"
            local rarity = part:GetAttribute("Rarity")
            local priority = isEgg and Options.EggRarities.Value or Options.ItemRarities.Value

            if not Filter.isPriority(part, priority, Filter.terms()) then
                return
            end

            Memory.Notified[noticeKey] = true

            local _, _, root = getCharacter()
            local distance = root and math.floor((part.Position - root.Position).Magnitude) or 0

            Library:Notify(string.format("%s (%s) %d studs away", Esp.describe(part), tostring(rarity), distance), 6)
        end)
    end))

    local ScanGroup = Tab:AddGroupbox({
        Side = "Right",
        Name = "Mine Scan",
        IconName = "scan",
    })

    ScanGroup:AddButton({
        Text = "Scan Mine Now",
        Func = function()
            if not Toggles.AutoDig.Value then
                Library:Notify("Turn on Auto Dig first", 3)
                return
            end

            if not Scan.Active then
                Scan.Requested = true
            end
        end,
        Tooltip = "Flies down through the mine once so eggs and items load in. Stops early when a priority find shows up, and at the depth where blocks need more hits than Max Hits Per Target",
    })

    ScanGroup:AddToggle("RememberFinds", {
        Text = "Remember Finds",
        Default = true,
        Tooltip = "Remembers where eggs and items were when they loaded, so ESP and target seeking still see them after the game unloads them. Cleared when the mine is new",
    })

    ScanGroup:AddToggle("AutoScanMine", {
        Text = "Auto Scan Mine",
        Default = false,
        Tooltip = "Scans the mine on a timer while Auto Dig is on and no priority find is loaded. Needs priority rarities or names. The game only loads finds near you",
    })

    ScanGroup:AddInput("ScanMinutes", {
        Text = "Scan Every (Minutes)",
        Default = "10",
        Numeric = true,
        Finished = true,
        Placeholder = "Minutes",
    })

    ScanGroup:AddSlider("ScanSpeed", {
        Text = "Scan Fly Speed",
        Default = 200,
        Min = 50,
        Max = 600,
        Rounding = 0,
        Suffix = " studs/s",
        Tooltip = "How fast you fly down while scanning. Too fast can outrun the loading or get you flagged",
    })

    Group:AddToggle("OnlyPriorityRarities", {
        Text = "Only Priority Rarities",
        Default = false,
        Tooltip = "Waits until a selected egg or item rarity is inside the target range, then goes there. Digs nothing else",
    })

    Group:AddToggle("TrainWhileWaiting", {
        Text = "Train While Waiting",
        Default = false,
        Tooltip = "With Only Priority Rarities on, goes to the training spot while no priority find is in range and comes back when one shows up",
    })

    Group:AddToggle("PeekDigSite", {
        Text = "Peek At Dig Site",
        Default = false,
        Tooltip = "While training, visits the dig site now and then to look for finds. Only needed if finds are not detected from the training spot",
    })

    local TargetToggle = Group:AddToggle("ShowSeekTarget", {
        Text = "Show Current Target",
        Default = false,
        Tooltip = "Marks the egg or item Auto Dig would go for right now, even if ESP is off",
    })

    TargetToggle:AddColorPicker("TargetEspColor", {
        Default = Color3.fromRGB(255, 70, 70),
        Title = "Target ESP Color",
    })

    Esp.Label = Group:AddLabel("Target: none")

    Group:AddToggle("TargetTracer", {
        Text = "Target Tracer",
        Default = true,
        Tooltip = "Draws a line from the bottom of your screen to the current target",
    })

    Group:AddToggle("PreferPriorityRarities", {
        Text = "Prefer Priority Rarities",
        Default = false,
        Tooltip = "Digs normally, but goes for a priority rarity find as soon as one is inside the target range",
    })

    Group:AddSlider("TargetRange", {
        Text = "Target Range",
        Default = 100000,
        Min = 50,
        Max = 100000,
        Rounding = 0,
        Suffix = " studs",
        Tooltip = "Finds inside this range come first, farther ones only if nothing is left",
    })

    Group:AddSlider("PathSpeed", {
        Text = "Tunnel Fly Speed",
        Default = 60,
        Min = 20,
        Max = 300,
        Rounding = 0,
        Suffix = " studs/s",
        Tooltip = "How fast you fly through tunnels toward a target. Very high values can get you flagged",
    })

    Group:AddSlider("MaxRouteSeconds", {
        Text = "Max Route Time",
        Default = 120,
        Min = 10,
        Max = 600,
        Rounding = 0,
        Suffix = "s",
        Tooltip = "Estimates how long the way to a target takes, including every block in the way. Targets that take longer are skipped for a while",
    })

    Group:AddSlider("MaxTargetHits", {
        Text = "Max Hits Per Target",
        Default = 150,
        Min = 5,
        Max = 2000,
        Rounding = 0,
        Tooltip = "Skips finds that would take more hits than this to break",
    })
end

local function buildSellGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Left",
        Name = "Sell",
        IconName = "coins",
    })

    Group:AddDropdown("SellTypes", {
        Text = "Sell Types",
        Values = { "Items", "Eggs", "Pets" },
        Default = { "Items" },
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "Items = loot from the mine, Eggs = spare eggs, Pets = stored pets",
    })

    Group:AddButton({
        Text = "Sell Selected Now",
        Func = function()
            task.spawn(sellSelected, false)
        end,
        Tooltip = "Goes to the sell stand and sells the selected types once",
    })

    Group:AddToggle("AutoSell", {
        Text = "Auto Sell",
        Default = false,
        Tooltip = "Sells the selected types again and again",
        Callback = function(value)
            if value then
                task.spawn(autoSellStep)
            end
        end,
    })

    Group:AddSlider("SellDelay", {
        Text = "Sell Delay",
        Default = 60,
        Min = 1,
        Max = 600,
        Rounding = 0,
        Suffix = "s",
    })
end

local function buildBaseUpgradeGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Left",
        Name = "Base Upgrades",
        IconName = "trending-up",
    })

    Group:AddToggle("AutoBaseUpgrades", {
        Text = "Auto Buy Base Upgrades",
        Default = false,
        Tooltip = "Buys the selected upgrades as soon as you have enough cash",
    })

    Group:AddDropdown("BaseUpgrades", {
        Text = "Upgrades",
        Values = UpgradeNames,
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
    })

    Group:AddSlider("UpgradeDelay", {
        Text = "Upgrade Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

end

local function buildTrainingGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Right",
        Name = "Training",
        IconName = "dumbbell",
    })

    Group:AddButton({
        Text = "Teleport To Training Spot",
        Func = function()
            task.spawn(teleportToTraining)
        end,
        Tooltip = "Takes you to the training spot on your plot",
    })

    Group:AddToggle("AutoTrainCycle", {
        Text = "Auto Train Cycle",
        Default = false,
        Tooltip = "Switches between farming and training on its own, because the server only counts training on the pad",
    })

    Group:AddInput("TrainMinutes", {
        Text = "Train For (Minutes)",
        Default = "2",
        Numeric = true,
        Finished = true,
        Placeholder = "Minutes",
    })

    Group:AddInput("FarmMinutes", {
        Text = "Farm For (Minutes)",
        Default = "10",
        Numeric = true,
        Finished = true,
        Placeholder = "Minutes",
    })

    Group:AddToggle("TrainAnywhere", {
        Text = "Train And Look Around",
        Default = false,
        Tooltip = "Trains on the pad while you walk around with a copy of your character. The copy cannot dig, only look",
        Callback = function(value)
            task.spawn(value and startTrainAnywhere or stopTrainAnywhere)
        end,
    })
end

local function buildShovelGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Right",
        Name = "Shovel Shop",
        IconName = "shovel",
    })

    Group:AddDropdown("ShovelSelect", {
        Text = "Shovel",
        Values = ShovelValues,
        Default = 1,
        Multi = false,
        Searchable = true,
    })

    Group:AddButton({
        Text = "Buy Selected Shovel",
        Func = function()
            task.spawn(buySelectedShovel)
        end,
        Tooltip = "Buys the shovel, or equips it if you already own it",
    })

    Group:AddToggle("AutoBuyShovel", {
        Text = "Auto Buy Next Shovel",
        Default = false,
        Tooltip = "Buys the next shovel as soon as you have enough cash",
    })
end

local function buildFarmingTab(Tab)
    buildDigGroup(Tab)
    buildPlaceGroup(Tab)
    buildSeekGroup(Tab)
    buildOpenGroup(Tab)
    buildTrainingGroup(Tab)
end

local function buildEspGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Left",
        Name = "ESP",
        IconName = "eye",
    })

    local EggToggle = Group:AddToggle("EspEggs", {
        Text = "ESP Eggs",
        Default = false,
        Tooltip = "Shows eggs buried in the mine",
    })

    EggToggle:AddColorPicker("EggEspColor", {
        Default = Color3.fromRGB(255, 200, 60),
        Title = "Egg ESP Color",
    })

    local ItemToggle = Group:AddToggle("EspItems", {
        Text = "ESP Items",
        Default = false,
        Tooltip = "Shows artifacts and other items buried in the mine",
    })

    ItemToggle:AddColorPicker("ItemEspColor", {
        Default = Color3.fromRGB(80, 200, 255),
        Title = "Item ESP Color",
    })

    Group:AddToggle("EspChams", {
        Text = "ESP Chams",
        Default = true,
        Tooltip = "Colors the egg or item model itself so you see it through walls (closest 31)",
    })

    Group:AddSlider("EspDistance", {
        Text = "ESP Distance",
        Default = 500,
        Min = 50,
        Max = 100000,
        Rounding = 0,
        Suffix = " studs",
    })
end

local function buildRewardsGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Right",
        Name = "Rewards",
        IconName = "gift",
    })

    Group:AddToggle("AutoClaimDaily", {
        Text = "Auto Claim Daily Rewards",
        Default = false,
        Tooltip = "Claims your daily reward as soon as it is ready",
    })

    Group:AddToggle("AutoClaimIndex", {
        Text = "Auto Claim Index",
        Default = false,
        Tooltip = "Claims all pet index rewards you have unlocked",
    })
end

local function buildEconomyTab(Tab)
    buildBaseUpgradeGroup(Tab)
    buildShovelGroup(Tab)
    buildSellGroup(Tab)
    buildRewardsGroup(Tab)
end

local function buildPlayerGroup(Tab)
    local Group = Tab:AddGroupbox({
        Side = "Left",
        Name = "Player",
        IconName = "user",
    })

    Group:AddToggle("AntiAfk", {
        Text = "Anti AFK",
        Default = true,
        Tooltip = "Keeps you from being kicked for idling",
    })

    Group:AddToggle("WalkSpeedEnabled", {
        Text = "Walk Speed",
        Default = false,
    })

    Group:AddSlider("WalkSpeed", {
        Text = "Speed",
        Default = 32,
        Min = 16,
        Max = 120,
        Rounding = 0,
    })

    Group:AddToggle("InfiniteJump", {
        Text = "Infinite Jump",
        Default = false,
    })

    Group:AddToggle("DisableRendering", {
        Text = "Disable 3D Rendering",
        Default = false,
        Tooltip = "Saves a lot of GPU while you farm AFK",
        Callback = function(value)
            pcall(function()
                RunService:Set3dRenderingEnabled(not value)
            end)
        end,
    })
end

local function buildMiscTab(Tab)
    buildEspGroup(Tab)
    buildPlayerGroup(Tab)
end

local function buildServerTab(Tab)
    local HttpService = game:GetService("HttpService")
    local PAGES = 3
    local HOP_TIMEOUT = 20
    local PAGE_DELAY = 0.3
    local PENDING_SECONDS = 15
    local MIN_HOP_SECONDS = 60
    local Hop = { Busy = false, LastHop = os.clock(), Pending = 0, Token = 0 }

    local function pickByNumber(list, key, lowest)
        local best

        for _, server in list do
            local value = server[key]

            if type(value) == "number" then
                if not best then
                    best = server
                elseif lowest and value < best[key] then
                    best = server
                elseif not lowest and value > best[key] then
                    best = server
                end
            end
        end

        return best or list[math.random(#list)]
    end

    local Modes = {
        ["Random"] = {
            Order = "Desc",
            Pick = function(list)
                return list[math.random(#list)]
            end,
        },
        ["Fewest Players"] = {
            Order = "Asc",
            Pick = function(list)
                return pickByNumber(list, "playing", true)
            end,
        },
        ["Most Players"] = {
            Order = "Desc",
            Pick = function(list)
                return pickByNumber(list, "playing", false)
            end,
        },
        ["Best Ping"] = {
            Order = "Desc",
            Pick = function(list)
                return pickByNumber(list, "ping", true)
            end,
        },
        ["Best FPS"] = {
            Order = "Desc",
            Pick = function(list)
                return pickByNumber(list, "fps", false)
            end,
        },
    }

    local ModeNames = { "Random", "Fewest Players", "Most Players", "Best Ping", "Best FPS" }

    local function fetchServers(order)
        local servers = {}
        local failed = false
        local cursor

        for page = 1, PAGES do
            if page > 1 then
                task.wait(PAGE_DELAY)
            end

            local url = string.format(
                "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&excludeFullGames=true&limit=100",
                game.PlaceId,
                order
            )

            if cursor then
                url ..= "&cursor=" .. HttpService:UrlEncode(cursor)
            end

            local success, data = pcall(function()
                return HttpService:JSONDecode(game:HttpGet(url))
            end)

            if not success or type(data) ~= "table" or type(data.data) ~= "table" then
                failed = true
                break
            end

            for _, server in data.data do
                if
                    server.id ~= game.JobId
                    and type(server.playing) == "number"
                    and type(server.maxPlayers) == "number"
                    and server.playing < server.maxPlayers
                then
                    table.insert(servers, server)
                end
            end

            cursor = data.nextPageCursor

            if type(cursor) ~= "string" then
                break
            end
        end

        return servers, failed
    end

    local function teleportToJob(jobId)
        Hop.Pending = os.clock()

        local success = pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer)
        end)

        if not success then
            Hop.Pending = 0
        end

        return success
    end

    local function hopServer()
        if Hop.Busy then
            return
        end

        Hop.Busy = true
        Hop.LastHop = os.clock()
        Hop.Token += 1

        local token = Hop.Token

        local success, started = pcall(function()
            local mode = Modes[Options.HopMode.Value] or Modes.Random
            local servers, failed = fetchServers(mode.Order)

            if #servers == 0 then
                Library:Notify(failed and "Server list failed, try again later" or "No other server found", 3)
                return false
            end

            local server = mode.Pick(servers)

            Library:Notify("Hopping to a server with " .. tostring(server.playing) .. " players", 3)

            if not teleportToJob(server.id) then
                Library:Notify("Teleport failed", 3)
                return false
            end

            return true
        end)

        if not (success and started) then
            Hop.Busy = false

            if not success then
                Library:Notify("Server hop failed", 3)
            end

            return
        end

        task.delay(HOP_TIMEOUT, function()
            if Hop.Token == token then
                Hop.Busy = false
            end
        end)
    end

    local function rejoinSameServer()
        if game.PrivateServerId ~= "" then
            Library:Notify("Rejoin does not work in private servers", 3)
            return
        end

        local success

        if #Players:GetPlayers() <= 1 then
            Hop.Pending = os.clock()

            success = pcall(function()
                TeleportService:Teleport(game.PlaceId, LocalPlayer)
            end)
        else
            success = teleportToJob(game.JobId)
        end

        if not success then
            Hop.Pending = 0
            Library:Notify("Teleport failed", 3)
        end
    end

    local function joinJobId()
        local jobId = string.gsub(tostring(Options.JoinJobId.Value), "%s", "")

        if jobId == "" then
            Library:Notify("Enter a Job Id first", 3)
            return
        end

        if not teleportToJob(jobId) then
            Library:Notify("Teleport failed", 3)
        end
    end

    local function copyJobId()
        if not setclipboard then
            Library:Notify("Clipboard is not supported", 3)
            return
        end

        if pcall(setclipboard, game.JobId) then
            Library:Notify("Job Id copied", 3)
        else
            Library:Notify("Could not copy the Job Id", 3)
        end
    end

    local Group = Tab:AddGroupbox({
        Side = "Left",
        Name = "Server Hop",
        IconName = "server",
    })

    Group:AddButton({
        Text = "Rejoin Same Server",
        Func = function()
            task.spawn(rejoinSameServer)
        end,
        DoubleClick = true,
        Tooltip = "Rejoins this exact server. Alone in the server it joins a new one instead",
    })

    Group:AddDropdown("HopMode", {
        Text = "Hop Mode",
        Values = ModeNames,
        Default = 1,
        Multi = false,
        Tooltip = "Random = any server, Fewest/Most Players = emptiest or fullest, Best Ping/FPS = healthiest server (random if the list has no data)",
    })

    Group:AddButton({
        Text = "Server Hop",
        Func = function()
            task.spawn(hopServer)
        end,
        DoubleClick = true,
        Tooltip = "Joins another public server using the selected mode. Full servers are skipped",
    })

    Group:AddToggle("AutoServerHop", {
        Text = "Auto Server Hop",
        Default = false,
        Tooltip = "Hops to another server on a timer (at least 60 seconds). The script has to be loaded again after every hop",
    })

    Group:AddInput("HopMinutes", {
        Text = "Hop Every (Minutes)",
        Default = "30",
        Numeric = true,
        Finished = true,
        Placeholder = "Minutes",
    })

    local JoinGroup = Tab:AddGroupbox({
        Side = "Right",
        Name = "Job Id",
        IconName = "link",
    })

    JoinGroup:AddInput("JoinJobId", {
        Text = "Job Id",
        Default = "",
        Finished = true,
        Placeholder = "Paste a Job Id",
    })

    JoinGroup:AddButton({
        Text = "Join Job Id",
        Func = function()
            task.spawn(joinJobId)
        end,
        Tooltip = "Joins the server with the Job Id above",
    })

    JoinGroup:AddButton({
        Text = "Copy Current Job Id",
        Func = copyJobId,
    })

    table.insert(connections, TeleportService.TeleportInitFailed:Connect(function(player, _, message)
        if player ~= LocalPlayer or os.clock() - Hop.Pending > PENDING_SECONDS then
            return
        end

        Hop.Pending = 0
        Hop.Busy = false
        Library:Notify("Teleport failed: " .. tostring(message), 4)
    end))

    runLoop("Server Hop", function()
        return 1
    end, function()
        if not Toggles.AutoServerHop.Value then
            Hop.LastHop = os.clock()
            return
        end

        if Hop.Busy or State.Busy or State.Placing then
            return
        end

        if os.clock() - Hop.LastHop >= math.max(cycleSeconds(Options.HopMinutes, 30), MIN_HOP_SECONDS) then
            task.spawn(hopServer)
        end
    end)
end

buildFarmingTab(Tabs.Farming)
buildEconomyTab(Tabs.Economy)
buildMiscTab(Tabs.Misc)
buildServerTab(Tabs.Server)

Memory.start()
trackCursor()
trackTracer()
trackPlayer()
holdPosition()
watchPlacement(Plant, EggPlacement)

runLoop("Auto Dig", function()
    local remaining = DigStats.cooldown(LocalPlayer) - (os.clock() - State.LastDig)
    return math.clamp(remaining, 0.01, Options.DigDelay.Value)
end, digStep)

runLoop("Auto Place", function()
    return Options.PlaceDelay.Value
end, placeLoopStep)

runLoop("Auto Open", function()
    return Options.OpenDelay.Value
end, openStep)

runLoop("Upgrades", function()
    return Options.UpgradeDelay.Value
end, upgradeStep)

runLoop("Claims", function()
    return CLAIM_INTERVAL
end, claimStep)

runLoop("Auto Sell", function()
    return Options.SellDelay.Value
end, autoSellStep)

runLoop("Train Cycle", function()
    return 1
end, trainCycleStep)

runLoop("Player", function()
    return PLAYER_INTERVAL
end, playerStep)

runLoop("Memory", function()
    return 1
end, Memory.step)

runLoop("ESP", function()
    return ESP_INTERVAL
end, espStep)

Library:OnUnload(function()
    releaseHold()
    clearGrid()

    pcall(function()
        RunService:Set3dRenderingEnabled(true)
    end)

    stopTrainAnywhere()
    Memory.clear()
    clearEsp()

    if Esp.Line then
        pcall(function()
            Esp.Line:Remove()
        end)

        Esp.Line = nil
    end

    for _, connection in connections do
        connection:Disconnect()
    end

    table.clear(connections)

    if getgenv().DigForEggsLibrary == Library then
        getgenv().DigForEggsLibrary = nil
    end
end)

Library:Notify({
    Title = "Dig For Eggs",
    Description = "Script loaded successfully.",
    Time = 4,
})
