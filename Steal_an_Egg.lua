if getgenv().CrypticStealAnEgg2 then
    pcall(function()
        getgenv().CrypticStealAnEgg2:Unload()
    end)
    getgenv().CrypticStealAnEgg2 = nil
end

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/Obsidian_UI.lua"))()

getgenv().CrypticStealAnEgg2 = Library

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local GroupService = game:GetService("GroupService")
local PathfindingService = game:GetService("PathfindingService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Save = require(ReplicatedStorage.Shared.Save)
local BaseUpgrade = require(ReplicatedStorage.Client.BaseUpgrade)
local EggState = require(ReplicatedStorage.Client.EggState)
local PlotState = require(ReplicatedStorage.Client.PlotState)
local okRuntimeInstanceRegistry, RuntimeInstanceRegistry = pcall(require, ReplicatedStorage.Client.Modules:FindFirstChild("RuntimeInstanceRegistry"))

if not okRuntimeInstanceRegistry then
    RuntimeInstanceRegistry = nil
end
local AssetsData = require(ReplicatedStorage.Data.Assets)
local AreasData = require(ReplicatedStorage.Data.Areas)
local TrailsData = require(ReplicatedStorage.Data.Trails)
local AssetItems = require(ReplicatedStorage.Shared.Util.AssetItems)
local EggRecords = require(ReplicatedStorage.Shared.Util.EggRecords)
local Constants = require(ReplicatedStorage.Shared.Globals.Constants)
local ScrambleTradeInData = require(ReplicatedStorage.Data.ScrambleTradeIn)
local AreaEggSlotIdentity = require(ReplicatedStorage.Shared.Util.AreaEggSlotIdentity)
local ScrambleMasteryData = require(ReplicatedStorage.Data.ScrambleMastery)
local okAreaEggCycle, AreaEggCycle = pcall(require, ReplicatedStorage.Shared.Util.AreaEggCycle)

if not okAreaEggCycle then
    AreaEggCycle = nil
end

local function getTreadmillUpgrade()
    return require(LocalPlayer.PlayerScripts.GUI.TreadmillUpgrade.Client)
end

local function getCharacterRoot()
    local character = LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function isCharacterAlive()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    return humanoid ~= nil and humanoid.Health > 0
end

local function notify(title, description, icon, duration)
    Library:Notify({
        Title = title,
        Description = description,
        Icon = icon,
        Time = duration or 3
    })
end

local function findReadyHatchPrompt()
    for _, descendant in ipairs(Workspace:GetDescendants()) do
        if descendant:IsA("ProximityPrompt") and descendant.Enabled and descendant.ActionText == "Hatch!" then
            return descendant
        end
    end

    return nil
end

local function placeEggByUid(targetUid)
    local plot = PlotState.ResolvePlot()

    if not plot then
        return false
    end

    local rootPart = getCharacterRoot()

    if not rootPart or not PlotState.ContainsLocalPoint(rootPart.Position) then
        return false
    end

    local petArea = plot.PetArea
    local size = petArea.Size
    local offsetX = (math.random() - 0.5) * size.X * 0.6
    local offsetZ = (math.random() - 0.5) * size.Z * 0.6
    local origin = (petArea.CFrame * CFrame.new(offsetX, 10, offsetZ)).Position

    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Include
    raycastParams.FilterDescendantsInstances = { petArea }

    local result = Workspace:Raycast(origin, Vector3.new(0, -20, 0), raycastParams)

    if not result then
        return false
    end

    local localCFrame = plot.CenterPoint.CFrame:ToObjectSpace(CFrame.new(result.Position))

    return EggState.PlantEgg(targetUid, localCFrame)
end

local function collectOwnedEggEntries(filterPredicate)
    local list = {}
    local seen = {}
    local owned = EggState.ReadOwnedEggs()

    for _, entry in ipairs(owned) do
        if entry.OwnerUserId == LocalPlayer.UserId then
            for uid, record in pairs(entry.Records) do
                if not seen[uid] and filterPredicate(uid, record) then
                    seen[uid] = true
                    table.insert(list, { Uid = uid, Category = record.AssetCategory })
                end
            end
        end
    end

    local save = Save.Peek()

    if save and save.EggInventory then
        for uid, raw in pairs(save.EggInventory) do
            if not seen[uid] then
                local ok, record = pcall(EggRecords.Decode, raw)

                if ok and filterPredicate(uid, record) then
                    seen[uid] = true
                    table.insert(list, { Uid = uid, Category = record.AssetCategory })
                end
            end
        end
    end

    return list
end

local function collectPlaceableEggs()
    return collectOwnedEggEntries(function(uid, record)
        return record.Placement == nil
    end)
end

local function collectReadyToHatchEggs()
    return collectOwnedEggEntries(function(uid, record)
        return record.Placement ~= nil and EggState.IsReadyToHatch(uid)
    end)
end

local function placeNextEgg()
    local placeable = collectPlaceableEggs()

    if #placeable == 0 then
        return false
    end

    return placeEggByUid(placeable[1].Uid)
end

local function placeAllEggsOnce()
    local placedAny = false

    for _, item in ipairs(collectPlaceableEggs()) do
        if placeEggByUid(item.Uid) then
            placedAny = true
        end

        task.wait(0.1)
    end

    return placedAny
end

local SelectedPlaceEggCategories = {}

local function placeSelectedEggsOnce()
    for _, item in ipairs(collectPlaceableEggs()) do
        if SelectedPlaceEggCategories[item.Category] then
            placeEggByUid(item.Uid)
            task.wait(0.1)
        end
    end
end

local function hatchEggOnce(uid)
    local okBegin, successBegin = pcall(EggState.BeginHatch, uid)

    if not (okBegin and successBegin == true) then
        return false
    end

    task.wait(1)

    local okFinish, successFinish = pcall(EggState.FinishHatch, uid)

    return okFinish and successFinish == true
end

local function openAllEggsOnce()
    for _, item in ipairs(collectReadyToHatchEggs()) do
        hatchEggOnce(item.Uid)
        task.wait(0.2)
    end
end

local SelectedOpenEggCategories = {}

local function openSelectedEggsOnce()
    for _, item in ipairs(collectReadyToHatchEggs()) do
        if SelectedOpenEggCategories[item.Category] then
            hatchEggOnce(item.Uid)
            task.wait(0.2)
        end
    end
end

local RARITY_NAMES = {}

for rarityName in pairs(AssetsData.ByRarity) do
    table.insert(RARITY_NAMES, rarityName)
end

local function rarityRankValue(rarityName)
    local category = next(AssetsData.ByRarity[rarityName])
    local entry = category and AssetsData.Directory[category]

    return entry and entry.Rarity and entry.Rarity.Rank or 0
end

table.sort(RARITY_NAMES, function(a, b)
    return rarityRankValue(a) > rarityRankValue(b)
end)

local AreaNames = {}

for name in pairs(AreasData.Directory) do
    table.insert(AreaNames, name)
end

table.sort(AreaNames)

local TrailNames = {}

for id, data in pairs(TrailsData.Directory) do
    if data.DisplayInShop then
        table.insert(TrailNames, id)
    end
end

table.sort(TrailNames, function(a, b)
    return TrailsData.Directory[a].Price < TrailsData.Directory[b].Price
end)

local Lab = {
    State = nil,
    FetchedAt = 0,
    TargetBannerId = nil,
    OnlyTargetBanner = false,
    Missing = nil,
    NeedsOnly = false
}

function Lab.Fetch(force)
    if not force and Lab.State and os.clock() - Lab.FetchedAt < 5 then
        return Lab.State
    end

    local ok, state = pcall(function()
        return Remotes.ScrambleTradeIn.AskState:InvokeServer()
    end)

    if ok and typeof(state) == "table" then
        Lab.State = state
        Lab.FetchedAt = os.clock()
    end

    return Lab.State
end

function Lab.CountUnplacedEggs()
    local save = Save.Peek()
    local counts = {}

    for _, raw in pairs(save and save.EggInventory or {}) do
        if raw.Placement == nil and raw.AssetCategory then
            counts[raw.AssetCategory] = (counts[raw.AssetCategory] or 0) + 1
        end
    end

    return counts
end

function Lab.MissingCounts(state)
    state = state or Lab.Fetch()

    if not state or state.Unlocked ~= true or not state.Requirements then
        return nil
    end

    local wanted = {}

    for _, category in ipairs(state.Requirements) do
        wanted[category] = (wanted[category] or 0) + 1
    end

    local owned = Lab.CountUnplacedEggs()
    local missing = {}

    for category, amount in pairs(wanted) do
        local short = amount - (owned[category] or 0)

        if short > 0 then
            missing[category] = short
        end
    end

    return missing
end

function Lab.Needs(category)
    return Lab.Missing ~= nil and (Lab.Missing[category] or 0) > 0
end

function Lab.RefreshMissing()
    Lab.Missing = Lab.MissingCounts()

    return Lab.Missing
end

local SelectedStealAreas = {}
local SelectedPriorityRarities = {}
local PrioritizeRarities = false
local function walkTweenSpeed()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    return math.max(1, humanoid and humanoid.WalkSpeed or 16)
end
local StealBusy = false
local StealNotificationsEnabled = true
local StealCarryTimeout = 6
local StealStuckStreakLimit = 5
local StealAvoidTraps = true
local TRAP_CLEARANCE = 8
local StealAvoidPlayers = true
local PlayerClearance = 15
local StealFocusUid, StealFocusUntil = nil, 0

local function isPriorityCategory(category)
    for rarityName in pairs(SelectedPriorityRarities) do
        local bucket = AssetsData.ByRarity[rarityName]

        if bucket and bucket[category] then
            return true
        end
    end

    return false
end

local function rawTweenTo(targetCFrame, speed, minDuration)
    local root = getCharacterRoot()

    if not root then
        return false
    end

    local distance = (root.Position - targetCFrame.Position).Magnitude
    local duration = math.max(distance / math.max(speed, 1), minDuration or 0.05)

    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero

    local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = targetCFrame })
    tween:Play()
    tween.Completed:Wait()

    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero

    return true
end

local StealAbortReason = nil

local function safeTweenTo(targetCFrame)
    if not isCharacterAlive() then
        StealAbortReason = "You died"
        return false
    end

    rawTweenTo(targetCFrame, walkTweenSpeed())

    task.wait(0.15)

    if not isCharacterAlive() then
        StealAbortReason = "You died"
        return false
    end

    local root = getCharacterRoot()

    if not root then
        StealAbortReason = "Character missing"
        return false
    end

    if (root.Position - targetCFrame.Position).Magnitude > 30 then
        StealAbortReason = "Position got corrected"
        return false
    end

    return true
end

local function computeWalkPath(startPos, endPos)
    local path = PathfindingService:CreatePath({
        AgentRadius = 2,
        AgentHeight = 5,
        AgentCanJump = true,
        WaypointSpacing = 12
    })

    local ok = pcall(function()
        path:ComputeAsync(startPos, endPos)
    end)

    if ok and path.Status == Enum.PathStatus.Success then
        return path:GetWaypoints()
    end

    return nil
end

local function tweenAlongPath(targetPosition)
    local root = getCharacterRoot()

    if not root then
        return false
    end

    local waypoints = computeWalkPath(root.Position, targetPosition)

    if not waypoints then
        return safeTweenTo(CFrame.new(targetPosition))
    end

    local success = true

    for index, waypoint in ipairs(waypoints) do
        if not isCharacterAlive() then
            StealAbortReason = "You died"
            success = false
            break
        end

        local currentRoot = getCharacterRoot()

        if not currentRoot then
            success = false
            break
        end

        local hopTarget = CFrame.new(waypoint.Position.X, currentRoot.Position.Y, waypoint.Position.Z)
        local distance = (currentRoot.Position - hopTarget.Position).Magnitude
        local duration = math.max(distance / walkTweenSpeed(), 0.02)

        currentRoot.AssemblyLinearVelocity = Vector3.zero
        currentRoot.AssemblyAngularVelocity = Vector3.zero

        local tween = TweenService:Create(currentRoot, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = hopTarget })
        tween:Play()
        tween.Completed:Wait()

        currentRoot.AssemblyLinearVelocity = Vector3.zero
        currentRoot.AssemblyAngularVelocity = Vector3.zero

        local isCheckpoint = index % 5 == 0 or index == #waypoints

        if isCheckpoint and not isCharacterAlive() then
            StealAbortReason = "You died"
            success = false
            break
        end
    end

    return success
end

local function walkToOwnPlot()
    local plot = PlotState.ResolvePlot()

    if not plot then
        return false
    end

    local root = getCharacterRoot()

    if root and PlotState.ContainsLocalPoint(root.Position) then
        return true
    end

    if not plot.RespawnPointCFrame then
        return false
    end

    if not tweenAlongPath(plot.RespawnPointCFrame.Position + Vector3.new(0, 3, 0)) then
        return false
    end

    root = getCharacterRoot()

    return root ~= nil and PlotState.ContainsLocalPoint(root.Position)
end

local FALLBACK_SAFE_POINT = CFrame.new(
    540.357544, 70.5743103, -361.908142,
    -0.0867122859, 2.38592683e-08, -0.996233404,
    -5.29295185e-08, 1, 2.85564692e-08,
    0.996233404, 5.52063497e-08, -0.0867122859
)

local SAFE_POINT = FALLBACK_SAFE_POINT

local Field = { Areas = nil, StartArea = nil }

function Field.AreasFolder()
    if Field.Areas and Field.Areas.Parent then
        return Field.Areas
    end

    local world = Workspace:FindFirstChild("World")
    Field.Areas = world and world:FindFirstChild("Areas")

    return Field.Areas
end

function Field.GetStartArea()
    if Field.StartArea and Field.StartArea.Parent then
        return Field.StartArea
    end

    local areas = Field.AreasFolder()
    local part = areas and areas:FindFirstChild("StartArea")

    Field.StartArea = (part and part:IsA("BasePart")) and part or nil

    return Field.StartArea
end

function Field.RefreshSafePoint()
    local startArea = Field.GetStartArea()

    SAFE_POINT = startArea and CFrame.new(startArea.Position + Vector3.new(0, 3, 0)) or FALLBACK_SAFE_POINT
end

Field.RefreshSafePoint()

local PrioritizeClosest = false

local function candidateCost(record)
    local eggPosition = record.BottomCFrame.Position
    local root = getCharacterRoot()
    local origin = root and root.Position or SAFE_POINT.Position

    if PrioritizeClosest then
        return (origin - eggPosition).Magnitude
    end

    return (origin - eggPosition).Magnitude + (eggPosition - SAFE_POINT.Position).Magnitude
end

local GuardAreasFolder = nil

local function getGuardArea(areaId)
    GuardAreasFolder = GuardAreasFolder or Workspace:FindFirstChild("GuardAreas", true)

    return GuardAreasFolder and GuardAreasFolder:FindFirstChild(areaId)
end

local function guardIsAsleep(areaId)
    local area = getGuardArea(areaId)
    local guard = area and area:FindFirstChild("Guard")

    return guard ~= nil and guard:GetAttribute("GuardState") == "Sleeping"
end

local StealReturn = { Enabled = false }

local function getStealSpeed()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    return math.max(1, humanoid and humanoid.WalkSpeed or 16)
end

local StealUidRejects = {}
local StealUidBlockedUntil = {}

local REJECT_COOLDOWNS = { 8, 20, 45, 90 }

local function registerRejectedEgg(uid)
    local rejectCount = math.min((StealUidRejects[uid] or 0) + 1, #REJECT_COOLDOWNS)

    StealUidRejects[uid] = rejectCount
    StealUidBlockedUntil[uid] = os.clock() + REJECT_COOLDOWNS[rejectCount]
end

local function clearRejectedEggs()
    table.clear(StealUidRejects)
    table.clear(StealUidBlockedUntil)
end

local function isEggBlocked(uid)
    local blockedUntil = StealUidBlockedUntil[uid]

    return blockedUntil ~= nil and os.clock() < blockedUntil
end

local function getOutrunSpeed()
    return getStealSpeed()
end

local function canEscapeArea(areaId)
    local area = getGuardArea(areaId)
    local guardSpeeds = area and area:GetAttribute("GuardEscapeSpeeds")

    if typeof(guardSpeeds) ~= "Vector2" then
        return true
    end

    return getOutrunSpeed() >= guardSpeeds.Y * 1.05
end

local function rarityRank(category)
    for index, rarityName in ipairs(RARITY_NAMES) do
        local bucket = AssetsData.ByRarity[rarityName]

        if bucket and bucket[category] then
            return index
        end
    end

    return #RARITY_NAMES + 1
end

local function rarityNameOf(category)
    for _, rarityName in ipairs(RARITY_NAMES) do
        local bucket = AssetsData.ByRarity[rarityName]

        if bucket and bucket[category] then
            return rarityName
        end
    end

    return "Unknown"
end

local function readDropdownSet(option, fallback)
    if not option then
        return fallback
    end

    local set = {}

    for name, active in pairs(option.Value or {}) do
        if active then
            set[name] = true
        end
    end

    return set
end

local function syncStealSettings()
    local options = Library.Options
    local toggles = Library.Toggles

    SelectedStealAreas = readDropdownSet(options.Steal_Areas, SelectedStealAreas)
    SelectedPriorityRarities = readDropdownSet(options.Steal_PriorityRarities, SelectedPriorityRarities)

    if toggles.Steal_PrioritizeRarities then
        PrioritizeRarities = toggles.Steal_PrioritizeRarities.Value
    end

    if toggles.Steal_PrioritizeClosest then
        PrioritizeClosest = toggles.Steal_PrioritizeClosest.Value
    end

    if toggles.Steal_AvoidTraps then
        StealAvoidTraps = toggles.Steal_AvoidTraps.Value
    end

    if toggles.Steal_AvoidPlayers then
        StealAvoidPlayers = toggles.Steal_AvoidPlayers.Value
    end

    if options.Steal_PlayerClearance then
        PlayerClearance = options.Steal_PlayerClearance.Value
    end

    if toggles.Steal_LabNeedsOnly then
        Lab.NeedsOnly = toggles.Steal_LabNeedsOnly.Value
    end

    if Lab.NeedsOnly then
        Lab.RefreshMissing()
    end
end

local function isStealableState(record)
    return record.State == "Slot" or record.State == "Dropped"
end

local function classifyRecord(record)
    if Lab.NeedsOnly then
        local needed = Lab.Needs(record.AssetCategory)

        return needed, needed
    end

    local isPriority = PrioritizeRarities and isPriorityCategory(record.AssetCategory)

    return isPriority, isPriority or SelectedStealAreas[record.AreaId] == true
end

local function eggBlockReason(record)
    if not canEscapeArea(record.AreaId) then
        return record.AreaId .. " needs more speed than you have"
    end

    if record.State == "Slot" and not guardIsAsleep(record.AreaId) then
        return "Waiting for the guards to fall asleep"
    end

    if isEggBlocked(record.Uid) then
        return "Waiting for rejected eggs to cool down"
    end

    return nil
end

local function pickBestRecord(records, useRarity)
    local best, bestRank, bestVersion, bestCost = nil, math.huge, math.huge, math.huge

    for _, record in ipairs(records) do
        local rank = useRarity and rarityRank(record.AssetCategory) or 0
        local version = record.Version or 1
        local cost = candidateCost(record)
        local better = false

        if rank ~= bestRank then
            better = rank < bestRank
        elseif version ~= bestVersion then
            better = version < bestVersion
        else
            better = cost < bestCost
        end

        if better then
            best = record
            bestRank = rank
            bestVersion = version
            bestCost = cost
        end
    end

    return best
end

local function describeSelectedRarityEggs()
    local selected = readDropdownSet(Library.Options.Steal_PriorityRarities, {})

    if next(selected) == nil then
        return "Select rarities to see their eggs on the map"
    end

    local rows = {}

    for _, record in ipairs(EggState.ReadFieldEggs().Records) do
        local rarityName = rarityNameOf(record.AssetCategory)

        if selected[rarityName] and record.State ~= "Claimed" then
            local suffix = ""

            if record.State == "Dropped" then
                suffix = " - on the ground"
            elseif record.State == "Carried" then
                local carrier = Players:GetPlayerByUserId(record.CarrierUserId or 0)
                suffix = " - carried by " .. (carrier and carrier.Name or "a player")
            elseif record.State == "GuardCarried" then
                suffix = " - carried by the guard"
            end

            table.insert(rows, {
                Rank = table.find(RARITY_NAMES, rarityName) or 99,
                Text = rarityName .. ": " .. record.AssetCategory .. " (" .. record.AreaId .. ")" .. suffix
            })
        end
    end

    if #rows == 0 then
        return "No eggs of the selected rarities on the map"
    end

    table.sort(rows, function(a, b)
        if a.Rank ~= b.Rank then
            return a.Rank < b.Rank
        end

        return a.Text < b.Text
    end)

    local lines = { "Eggs on the map: " .. #rows }

    for index = 1, math.min(#rows, 12) do
        table.insert(lines, rows[index].Text)
    end

    if #rows > 12 then
        table.insert(lines, "and " .. (#rows - 12) .. " more")
    end

    return table.concat(lines, "\n")
end

local function clearStealFocus()
    StealFocusUid = nil
    StealFocusUntil = 0
end

local function pickStealTarget()
    local focus = nil
    local priorityDropped, prioritySlots, areaDropped, areaSlots = {}, {}, {}, {}
    local blockedReason = nil
    local focusValid = StealFocusUid ~= nil and os.clock() < StealFocusUntil

    if not focusValid then
        clearStealFocus()
    end

    for _, record in ipairs(EggState.ReadFieldEggs().Records) do
        local isPriority, isWanted = classifyRecord(record)
        local isFocus = focusValid and record.Uid == StealFocusUid

        if isStealableState(record) and (isWanted or isFocus) and not AreaEggSlotIdentity.LooksLikeFirstAreaUid(record.Uid) then
            local reason = eggBlockReason(record)

            if reason then
                blockedReason = reason
            else
                if isFocus then
                    focus = record
                end

                if isPriority then
                    table.insert(record.State == "Dropped" and priorityDropped or prioritySlots, record)
                elseif isWanted then
                    table.insert(record.State == "Dropped" and areaDropped or areaSlots, record)
                end
            end
        end
    end

    local useRarity = PrioritizeRarities and not Lab.NeedsOnly
    local best, wasPriority = nil, false

    if #priorityDropped > 0 then
        best, wasPriority = pickBestRecord(priorityDropped, useRarity), true
    elseif #prioritySlots > 0 then
        best, wasPriority = pickBestRecord(prioritySlots, useRarity), true
    elseif #areaDropped > 0 then
        best, wasPriority = pickBestRecord(areaDropped, false), false
    elseif #areaSlots > 0 then
        best, wasPriority = pickBestRecord(areaSlots, false), false
    end

    if focus and best and focus.Uid ~= best.Uid then
        local focusRank = useRarity and rarityRank(focus.AssetCategory) or 0
        local bestRank = useRarity and rarityRank(best.AssetCategory) or 0

        if bestRank < focusRank then
            clearStealFocus()
            focus = nil
        end
    end

    if focus then
        return focus, (classifyRecord(focus))
    end

    if best then
        return best, wasPriority
    end

    return nil, false, blockedReason
end

local function findEggCarryPrompt(position)
    local closestPrompt, closestDistance = nil, math.huge

    for _, part in ipairs(Workspace:GetChildren()) do
        if part.Name == "SmartPromptPart" and part:IsA("BasePart") then
            local prompt = part:FindFirstChildOfClass("ProximityPrompt")

            if prompt and prompt.Name == "CarryAreaEgg" then
                local distance = (part.Position - position).Magnitude

                if distance < closestDistance then
                    closestDistance = distance
                    closestPrompt = prompt
                end
            end
        end
    end

    if closestPrompt and closestDistance <= 5 then
        return closestPrompt
    end

    return nil
end

local function waitUntil(predicate, timeout, interval)
    local deadline = os.clock() + timeout

    while os.clock() < deadline do
        if predicate() then
            return true
        end

        task.wait(interval or 0.2)
    end

    return predicate()
end

local CurrentlyCarryingUid = nil
local StealLastClaimAt = 0
local StealConnections = {}

pcall(function()
    table.insert(StealConnections, EggState.CarryChanged:Connect(function(state)
        if state and state.IsCarrying then
            CurrentlyCarryingUid = state.Uid
        else
            CurrentlyCarryingUid = nil
        end
    end))

    table.insert(StealConnections, EggState.FieldClaimed:Connect(function()
        StealLastClaimAt = os.clock()
    end))

    table.insert(StealConnections, EggState.FieldRefreshed:Connect(function()
        clearRejectedEggs()
    end))
end)

Library:OnUnload(function()
    for _, connection in ipairs(StealConnections) do
        connection:Disconnect()
    end

    table.clear(StealConnections)
end)

local StealEggsStolenCount = 0
local StealCarryStuckStreak = 0
local StealLastToastAt = 0
local StealSessionStartClock = nil
local StealWaitReason = nil

local function carriedByMe(uid)
    return CurrentlyCarryingUid ~= nil and (uid == nil or CurrentlyCarryingUid == uid)
end

local function markAbort(reason)
    StealAbortReason = StealAbortReason or reason
end

local function waitUntilCharacterReady()
    local lastDismountAt = os.clock()

    return waitUntil(function()
        local root = getCharacterRoot()

        if not root or not isCharacterAlive() then
            return false
        end

        if root.Anchored then
            if os.clock() - lastDismountAt > 3 then
                lastDismountAt = os.clock()

                pcall(function()
                    Remotes.Treadmill.AskDoff:InvokeServer()
                end)
            end

            return false
        end

        local ragdollEndTime = LocalPlayer:GetAttribute("RagdollEndTime")

        return not (type(ragdollEndTime) == "number" and ragdollEndTime > Workspace:GetServerTimeNow())
    end, 15, 0.2)
end

local function startWalking(humanoid)
    local heading = Vector3.zero
    local updatedAt = os.clock()
    local connection

    connection = RunService.RenderStepped:Connect(function()
        if os.clock() - updatedAt > 0.5 then
            connection:Disconnect()
            return
        end

        humanoid:Move(heading, false)
    end)

    return function(newHeading)
        heading = newHeading
        updatedAt = os.clock()
    end, function()
        connection:Disconnect()
        humanoid:Move(Vector3.zero, false)
    end
end

local function moveAlong(points, shouldStop)
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not humanoid or not getCharacterRoot() then
        markAbort("Character missing")
        return false
    end

    local index = 1
    local bestDistance = math.huge
    local lastProgressAt = os.clock()
    local arrived = false
    local setHeading, stopWalking = startWalking(humanoid)

    while true do
        if shouldStop and shouldStop() then
            break
        end

        local root = getCharacterRoot()

        if not root or not isCharacterAlive() then
            markAbort("You died while traveling")
            break
        end

        local position = root.Position

        while index <= #points and ((points[index] - position) * Vector3.new(1, 0, 1)).Magnitude < (index == #points and 2.5 or 4) do
            index = index + 1
        end

        if index > #points then
            arrived = true
            break
        end

        local remaining = ((points[#points] - position) * Vector3.new(1, 0, 1)).Magnitude

        if remaining < bestDistance - 2 then
            bestDistance = remaining
            lastProgressAt = os.clock()
        elseif os.clock() - lastProgressAt > 3 then
            markAbort("Got stuck while walking")
            break
        end

        local heading = (points[index] - position) * Vector3.new(1, 0, 1)

        setHeading(heading.Magnitude > 0.05 and heading.Unit or Vector3.zero)

        RunService.Heartbeat:Wait()
    end

    stopWalking()

    return arrived
end

local function flatVector(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

local function collectObstacles()
    local obstacles = {}
    local hasPlayers = false

    if StealAvoidTraps then
        local transient = Workspace:FindFirstChild("Transient")

        for _, trap in ipairs(transient and transient:GetChildren() or {}) do
            if trap.Name == "PlayerTrap" and trap:IsA("BasePart") and trap:GetAttribute("Owner") ~= LocalPlayer.Name then
                table.insert(obstacles, { Position = trap.Position, Radius = TRAP_CLEARANCE })
            end
        end
    end

    if StealAvoidPlayers then
        for _, player in ipairs(Players:GetPlayers()) do
            local character = player ~= LocalPlayer and player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")

            if root then
                hasPlayers = true
                table.insert(obstacles, { Position = root.Position, Radius = PlayerClearance })
            end
        end
    end

    return obstacles, hasPlayers
end

local function nearestFlatPointOnSegment(from, to, point)
    local segment = flatVector(to - from)
    local lengthSquared = segment:Dot(segment)

    if lengthSquared < 0.001 then
        return from
    end

    local fraction = math.clamp(flatVector(point - from):Dot(segment) / lengthSquared, 0, 1)

    return from + (to - from) * fraction
end

local function detourAroundObstacles(startPosition, points, obstacles)
    local result = {}
    local from = startPosition

    for _, to in ipairs(points) do
        for _ = 1, 8 do
            local blocker, blockingPoint = nil, nil

            for _, obstacle in ipairs(obstacles) do
                local nearest = nearestFlatPointOnSegment(from, to, obstacle.Position)
                local endsInside = flatVector(to - obstacle.Position).Magnitude < obstacle.Radius

                local startsInside = flatVector(from - obstacle.Position).Magnitude < obstacle.Radius

                if not endsInside and not startsInside and flatVector(nearest - obstacle.Position).Magnitude < obstacle.Radius then
                    blocker = obstacle
                    blockingPoint = nearest
                    break
                end
            end

            if not blocker then
                break
            end

            local away = flatVector(blockingPoint - blocker.Position)

            if away.Magnitude < 0.5 then
                local direction = flatVector(to - from)
                away = Vector3.new(-direction.Z, 0, direction.X)
            end

            local waypoint = Vector3.new(blocker.Position.X, from.Y, blocker.Position.Z) + away.Unit * (blocker.Radius + 2)

            table.insert(result, waypoint)
            from = waypoint
        end

        table.insert(result, to)
        from = to
    end

    return result
end

local function planRoute(startPosition, position)
    local points = {}
    local waypoints = computeWalkPath(startPosition, position)

    for _, waypoint in ipairs(waypoints or {}) do
        table.insert(points, waypoint.Position + Vector3.new(0, 3, 0))
    end

    table.insert(points, position)

    local obstacles, hasPlayers = collectObstacles()

    if #obstacles > 0 then
        points = detourAroundObstacles(startPosition, points, obstacles)
    end

    return points, hasPlayers
end

local ROUTE_REPLAN_SECONDS = 2

local function travelTo(position, shouldStop)
    for _ = 1, 80 do
        local root = getCharacterRoot()

        if not root or not isCharacterAlive() then
            markAbort("You died")
            return false
        end

        local points, hasPlayers = planRoute(root.Position, position)
        local legStartedAt = os.clock()
        local replanRequested = false

        local reached = moveAlong(points, function()
            if shouldStop and shouldStop() then
                return true
            end

            if hasPlayers and os.clock() - legStartedAt > ROUTE_REPLAN_SECONDS then
                replanRequested = true
                return true
            end

            return false
        end)

        if reached then
            return true
        end

        if not replanRequested then
            return false
        end
    end

    return false
end

local function resetTimingBlocks(eggPosition)
    if not AreaEggCycle then
        return nil
    end

    local now = Workspace:GetServerTimeNow()
    local okSeconds, secondsLeft = pcall(AreaEggCycle.SecondsUntilReset, now)

    if not okSeconds then
        return nil
    end

    local period = Workspace:GetAttribute("AreaEggCyclePeriodSeconds") or 300

    if period - secondsLeft < 7 then
        return "Waiting for the egg reset to finish"
    end

    local root = getCharacterRoot()

    if not root then
        return nil
    end

    local tripDistance = (root.Position - eggPosition).Magnitude + (eggPosition - SAFE_POINT.Position).Magnitude
    local tripSeconds = tripDistance / math.max(getStealSpeed(), 1) + 6

    if secondsLeft < tripSeconds + 12 then
        return "Waiting for the next egg reset"
    end

    return nil
end

local function pickUpEgg(target)
    StealFocusUid = target.Uid
    StealFocusUntil = os.clock() + StealCarryTimeout + 10

    local startRecord = EggState.ReadFieldEgg(target.Uid) or target

    if not travelTo(startRecord.BottomCFrame.Position + Vector3.new(0, 3, 0)) then
        return false
    end

    local lastAttempt = 0
    local goneSince = nil
    local outcome = "timeout"

    waitUntil(function()
        if not isCharacterAlive() then
            outcome = "died"
            return true
        end

        if carriedByMe(target.Uid) then
            outcome = "carried"
            return true
        end

        local current = EggState.ReadFieldEgg(target.Uid)

        if not current or not isStealableState(current) then
            goneSince = goneSince or os.clock()

            if os.clock() - goneSince > 1.5 then
                outcome = "taken"
                return true
            end

            return false
        end

        goneSince = nil

        local eggPosition = current.BottomCFrame.Position + Vector3.new(0, 3, 0)
        local root = getCharacterRoot()

        if root and (root.Position - eggPosition).Magnitude > 3 then
            moveAlong({ eggPosition })
        end

        if os.clock() - lastAttempt > 0.4 then
            local prompt = findEggCarryPrompt(current.BottomCFrame.Position)

            if prompt then
                if prompt.Enabled then
                    lastAttempt = os.clock()
                    fireproximityprompt(prompt)
                end
            else
                lastAttempt = os.clock()
                pcall(EggState.CarryFieldEgg, target.Uid, nil)
            end
        end

        return false
    end, StealCarryTimeout, 0.1)

    if outcome == "died" then
        markAbort("You died while picking up the egg")
    elseif outcome == "taken" then
        markAbort("The egg was taken by someone else")
    elseif outcome == "timeout" then
        markAbort("Could not pick up the egg in time")
    end

    return outcome == "carried"
end

local function flyTo(target, shouldStop)
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not humanoid or not getCharacterRoot() then
        markAbort("Character missing")
        return false
    end

    local route = { target }
    local index = 1
    local routeBuiltAt = 0
    local bestDistance = math.huge
    local lastProgressAt = os.clock()
    local reached = false
    local setHeading, stopWalking = startWalking(humanoid)

    while true do
        if shouldStop and shouldStop() then
            break
        end

        local root = getCharacterRoot()

        if not root or not isCharacterAlive() then
            markAbort("You died while traveling")
            break
        end

        local position = root.Position
        local distance = flatVector(target - position).Magnitude

        if distance < 5 then
            reached = true
            break
        end

        if distance < bestDistance - 2 then
            bestDistance = distance
            lastProgressAt = os.clock()
        elseif os.clock() - lastProgressAt > 3 then
            markAbort("Got stuck on the way back")
            break
        end

        if os.clock() - routeBuiltAt > 0.3 then
            local obstacles = collectObstacles()

            route = #obstacles > 0 and detourAroundObstacles(position, { target }, obstacles) or { target }
            index = 1
            routeBuiltAt = os.clock()
        end

        while index < #route and flatVector(route[index] - position).Magnitude < 6 do
            index = index + 1
        end

        local heading = flatVector(route[index] - position)

        setHeading(heading.Magnitude > 0.1 and heading.Unit or Vector3.zero)

        RunService.Heartbeat:Wait()
    end

    stopWalking()

    return reached
end

local function bankEgg(direct)
    local claimStamp = StealLastClaimAt

    Field.RefreshSafePoint()

    local function droppedEgg()
        return not carriedByMe()
    end

    local reached

    if direct then
        reached = flyTo(SAFE_POINT.Position, droppedEgg)
    else
        reached = travelTo(SAFE_POINT.Position, droppedEgg)
    end

    if not isCharacterAlive() then
        markAbort("You died while carrying the egg")
        return false
    end

    local claimed = waitUntil(function()
        return StealLastClaimAt > claimStamp
    end, reached and 3 or 1.5, 0.1)

    if claimed then
        return true
    end

    if not carriedByMe() then
        markAbort("The egg was lost on the way (guard hit or reset)")
    elseif reached then
        markAbort("The server did not accept the egg")
    end

    return false
end

local function stealToast(title, isWarning, throttled)
    if not StealNotificationsEnabled then
        return
    end

    local now = os.clock()

    if throttled and now - StealLastToastAt < 2 then
        return
    end

    StealLastToastAt = now

    print("[Auto Steal] " .. title)
    pcall(notify, "Auto Steal", title, isWarning and "alert-triangle" or "check-circle", 3)
end

local function registerBankResult(banked, label)
    if banked then
        clearStealFocus()
        StealCarryStuckStreak = 0
        StealEggsStolenCount = StealEggsStolenCount + 1
        stealToast(label, false, false)
        return
    end

    if not isCharacterAlive() or not carriedByMe() then
        return
    end

    StealCarryStuckStreak = StealCarryStuckStreak + 1

    if StealCarryStuckStreak >= StealStuckStreakLimit then
        pcall(EggState.DropFieldEgg, nil)
        StealCarryStuckStreak = 0
        markAbort("Egg could not be deposited, dropped it to recover")
    end
end

local function stealOnce()
    if StealBusy then
        return false
    end

    StealBusy = true
    StealAbortReason = nil
    StealWaitReason = nil

    local success = false

    local ok, err = pcall(function()
        syncStealSettings()

        if not isCharacterAlive() then
            markAbort("Character is not alive")
            return
        end

        if not waitUntilCharacterReady() then
            markAbort("Character is busy (treadmill or ragdoll)")
            return
        end

        if LocalPlayer.Character:GetAttribute("IsTrapped") == true then
            StealWaitReason = "You are stuck in a trap"
            return
        end

        if carriedByMe() then
            success = bankEgg()
            registerBankResult(success, "Banked the egg you were already carrying")
            return
        end

        if Lab.NeedsOnly then
            if not Lab.Fetch() or Lab.Fetch().Unlocked ~= true then
                markAbort("The Dr Scramble lab is not unlocked yet")
                return
            end

            if next(Lab.Missing or {}) == nil then
                StealWaitReason = "Dr Scramble lab eggs are complete, trade them in"
                return
            end
        elseif next(SelectedStealAreas) == nil and not (PrioritizeRarities and next(SelectedPriorityRarities)) then
            markAbort("Select an area, a priority rarity, or turn on Only Dr Scramble Lab Eggs")
            return
        end

        local target, wasPriority, blockedReason = pickStealTarget()

        if not target then
            clearStealFocus()

            if blockedReason then
                StealWaitReason = blockedReason
            elseif Lab.NeedsOnly then
                StealWaitReason = "Waiting for eggs the Dr Scramble lab needs"
            elseif next(SelectedStealAreas) == nil then
                StealWaitReason = "Waiting for eggs of the selected rarities"
            else
                StealWaitReason = "Waiting for eggs in the selected areas"
            end

            return
        end

        local eggPosition = target.BottomCFrame.Position
        local timingReason = resetTimingBlocks(eggPosition)

        if timingReason then
            StealWaitReason = timingReason
            return
        end

        if not pickUpEgg(target) then
            if not EggState.ReadFieldEgg(target.Uid) then
                clearStealFocus()
            end

            registerRejectedEgg(target.Uid)

            if isCharacterAlive() and not carriedByMe() then
                travelTo(SAFE_POINT.Position)
            end

            return
        end

        success = bankEgg()

        local label = Lab.NeedsOnly and "Lab steal: " or (wasPriority and "Priority steal: " or "Stole: ")

        registerBankResult(
            success,
            label .. target.AssetCategory .. " [" .. rarityNameOf(target.AssetCategory) .. "] (" .. target.AreaId .. ")"
        )
    end)

    if not ok then
        StealAbortReason = "Steal error: " .. tostring(err)
    end

    if StealAbortReason then
        stealToast(StealAbortReason, true, true)
    end

    StealBusy = false

    return success
end

local function returnWithEgg()
    if StealBusy or not StealReturn.Enabled then
        return
    end

    StealBusy = true
    StealAbortReason = nil

    local ok, err = pcall(function()
        if not isCharacterAlive() then
            return
        end

        if getCharacterRoot() and getCharacterRoot().Anchored then
            waitUntilCharacterReady()
        end

        for _ = 1, 5 do
            if not carriedByMe() or not isCharacterAlive() then
                break
            end

            if bankEgg(true) then
                registerBankResult(true, "Returned safely with the egg")
                break
            end
        end
    end)

    if not ok then
        StealAbortReason = "Return error: " .. tostring(err)
    end

    if StealAbortReason then
        stealToast(StealAbortReason, true, true)
    end

    StealBusy = false
end

local RecoverEgg = { Enabled = false, Speed = 120 }
local RECOVER_RISE_HEIGHT = 10
local RECOVER_MAX_ATTEMPTS = 12
local RECOVER_STEP_INTERVAL = 0.05
local RECOVER_MIN_SPEED = 40

local function recoverHop(target, speed)
    local stepSize = speed * RECOVER_STEP_INTERVAL

    for _ = 1, 1200 do
        local root = getCharacterRoot()

        if not root or not isCharacterAlive() or not carriedByMe() then
            return false
        end

        local offset = target - root.Position
        local arrived = offset.Magnitude <= stepSize
        local nextPosition = arrived and target or root.Position + offset.Unit * stepSize

        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = root.CFrame - root.CFrame.Position + nextPosition

        if arrived then
            return true
        end

        task.wait(RECOVER_STEP_INTERVAL)
    end

    return false
end

local function recoverEgg()
    if StealBusy then
        return
    end

    StealBusy = true
    StealAbortReason = nil

    local ok, err = pcall(function()
        if not isCharacterAlive() then
            return
        end

        if getCharacterRoot() and getCharacterRoot().Anchored then
            waitUntilCharacterReady()
        end

        local speed = RecoverEgg.Speed

        for _ = 1, RECOVER_MAX_ATTEMPTS do
            local root = getCharacterRoot()

            if not root or not carriedByMe() or not isCharacterAlive() then
                break
            end

            Field.RefreshSafePoint()

            local claimStamp = StealLastClaimAt
            local goal = SAFE_POINT.Position
            local height = math.max(root.Position.Y, goal.Y) + RECOVER_RISE_HEIGHT

            if recoverHop(Vector3.new(root.Position.X, height, root.Position.Z), speed)
                and recoverHop(Vector3.new(goal.X, height, goal.Z), speed) then
                recoverHop(goal, speed)
            end

            local claimed = waitUntil(function()
                return StealLastClaimAt > claimStamp or not isCharacterAlive()
            end, carriedByMe() and 2 or 0.7, 0.05)

            if claimed and StealLastClaimAt > claimStamp then
                registerBankResult(true, "Recovered the egg")
                break
            end

            speed = math.max(RECOVER_MIN_SPEED, speed * 0.8)
        end
    end)

    if not ok then
        StealAbortReason = "Recover error: " .. tostring(err)
    end

    if StealAbortReason then
        stealToast(StealAbortReason, true, true)
    end

    StealBusy = false
end

pcall(function()
    table.insert(StealConnections, EggState.CarryChanged:Connect(function(state)
        if not (state and state.IsCarrying) then
            return
        end

        if RecoverEgg.Enabled then
            task.defer(recoverEgg)
        elseif StealReturn.Enabled then
            task.defer(returnWithEgg)
        end
    end))
end)

local function dumpStealDiagnostics()
    local lines = {}

    local function add(text)
        table.insert(lines, text)
    end

    local function addAttributes(label, instance)
        if not instance then
            return
        end

        for name, value in pairs(instance:GetAttributes()) do
            add(label .. " attribute " .. name .. " = " .. tostring(value))
        end
    end

    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = getCharacterRoot()

    if humanoid then
        add(string.format(
            "Humanoid: WalkSpeed=%s JumpPower=%s JumpHeight=%s Health=%s/%s",
            tostring(humanoid.WalkSpeed),
            tostring(humanoid.JumpPower),
            tostring(humanoid.JumpHeight),
            tostring(humanoid.Health),
            tostring(humanoid.MaxHealth)
        ))
    end

    if root then
        add("Position: " .. tostring(root.Position))
        add("Distance to safe point: " .. math.floor((root.Position - SAFE_POINT.Position).Magnitude))
    end

    addAttributes("Character", character)
    addAttributes("Humanoid", humanoid)
    addAttributes("Player", LocalPlayer)

    add("Carrying uid: " .. tostring(CurrentlyCarryingUid))
    add("Steal speed: " .. math.floor(getStealSpeed()))

    local eggStateFunctions = {}

    for key, value in pairs(EggState) do
        if type(value) == "function" then
            table.insert(eggStateFunctions, key)
        end
    end

    table.sort(eggStateFunctions)
    add("EggState functions: " .. table.concat(eggStateFunctions, ", "))

    local okField, field = pcall(EggState.ReadFieldEggs)

    if okField and field then
        add("Field eggs: " .. #field.Records)
    end

    if root then
        for _, descendant in ipairs(Workspace:GetDescendants()) do
            if descendant:IsA("Humanoid") and descendant.Parent ~= character then
                local model = descendant.Parent
                local part = model and (model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart", true))

                if part and not Players:GetPlayerFromCharacter(model) then
                    local distance = (part.Position - root.Position).Magnitude

                    if distance < 300 then
                        add(string.format(
                            "NPC %s (%s) distance=%d walkspeed=%s",
                            model:GetFullName(),
                            model.ClassName,
                            distance,
                            tostring(descendant.WalkSpeed)
                        ))
                        addAttributes("  " .. model.Name, model)
                    end
                end
            end
        end
    end

    local workspaceChildren = {}

    for _, child in ipairs(Workspace:GetChildren()) do
        table.insert(workspaceChildren, child.Name .. ":" .. child.ClassName)
    end

    add("Workspace children: " .. table.concat(workspaceChildren, ", "))

    local report = table.concat(lines, "\n")

    print(report)

    if setclipboard then
        pcall(setclipboard, report)
    end

    return report
end

local function findTreadmillRoot()
    if not RuntimeInstanceRegistry then
        return nil
    end

    local slot = PlotState.ResolveLocalSlot()

    if not slot then
        return nil
    end

    local model = RuntimeInstanceRegistry.Peek("TreadmillPlotRender", tostring(slot))

    return model and model:FindFirstChild("Root")
end

local function currentWalkSpeed()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    return (humanoid and humanoid.WalkSpeed) or 16
end

local function tweenToCFrame(targetCFrame, speed)
    local root = getCharacterRoot()

    if not root then
        return false
    end

    local distance = (root.Position - targetCFrame.Position).Magnitude
    local duration = math.max(distance / math.max(speed, 1), 0.05)

    local wasAnchored = root.Anchored
    root.Anchored = true

    local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = targetCFrame })
    tween:Play()
    tween.Completed:Wait()

    root.Anchored = wasAnchored

    return true
end

local function tweenToInstance(part)
    if not part then
        return false
    end

    return tweenToCFrame(part.CFrame + Vector3.new(0, 6, 0), math.max(currentWalkSpeed(), 1))
end

local function findTrailShopPad()
    local stands = Workspace:FindFirstChild("Stands")
    local pads = stands and stands:FindFirstChild("Pads")

    return pads and pads:FindFirstChild("TrailShop")
end

local function cheapestUnownedTrail()
    local save = Save.Peek()

    if not save then
        return nil
    end

    for _, id in ipairs(TrailNames) do
        if not save.TrailInventory[id] then
            return id
        end
    end

    return nil
end

local function bestOwnedTrail()
    local save = Save.Peek()

    if not save then
        return nil
    end

    local bestId, bestSpeed = nil, -1

    for id, data in pairs(TrailsData.Directory) do
        if save.TrailInventory[id] == true and data.SpeedMultiplier > bestSpeed then
            bestId = id
            bestSpeed = data.SpeedMultiplier
        end
    end

    return bestId
end

local function collectSellablePets()
    local save = Save.Peek()
    local list = {}

    if not save or not save.Inventory then
        return list
    end

    for uid, raw in pairs(save.Inventory) do
        local ok, itemData = pcall(AssetItems.Decode, raw)

        if ok and itemData.IsFavorite ~= true and itemData.InFuse ~= true then
            local equipped = table.find(save.EquippedAssets or {}, uid) ~= nil

            if not equipped then
                table.insert(list, { Uid = uid, Category = itemData.Category })
            end
        end
    end

    return list
end

local function collectSellableEggs()
    local save = Save.Peek()
    local list = {}

    if not save or not save.EggInventory then
        return list
    end

    for uid, raw in pairs(save.EggInventory) do
        if raw.Placement == nil then
            local ok, record = pcall(EggRecords.Decode, raw)

            if ok then
                table.insert(list, { Uid = uid, Category = record.AssetCategory })
            end
        end
    end

    return list
end

local function uniqueCategories(list)
    local seen = {}
    local names = {}

    for _, item in ipairs(list) do
        if not seen[item.Category] then
            seen[item.Category] = true
            table.insert(names, item.Category)
        end
    end

    table.sort(names)

    return names
end

local SelectedSellPetCategories = {}
local SelectedSellEggCategories = {}

local function sellSelectedPets()
    local list = collectSellablePets()
    local uids = {}

    for _, item in ipairs(list) do
        if SelectedSellPetCategories[item.Category] then
            table.insert(uids, item.Uid)
        end
    end

    if #uids > 0 then
        Remotes.PetSatchel.SellSelection:FireServer({ Assets = uids, Eggs = {} })
    end
end

local function sellSelectedEggs()
    local list = collectSellableEggs()
    local uids = {}

    for _, item in ipairs(list) do
        if SelectedSellEggCategories[item.Category] then
            table.insert(uids, item.Uid)
        end
    end

    if #uids > 0 then
        Remotes.PetSatchel.SellSelection:FireServer({ Assets = {}, Eggs = uids })
    end
end

local function sellAllEggsOnce()
    local list = collectSellableEggs()
    local uids = {}

    for _, item in ipairs(list) do
        table.insert(uids, item.Uid)
    end

    if #uids > 0 then
        Remotes.PetSatchel.SellSelection:FireServer({ Assets = {}, Eggs = uids })
    end
end

local function collectFusableCategories()
    local list = collectSellablePets()
    local counts = {}

    for _, item in ipairs(list) do
        counts[item.Category] = (counts[item.Category] or 0) + 1
    end

    local names = {}

    for category, count in pairs(counts) do
        if count >= 3 then
            table.insert(names, category)
        end
    end

    table.sort(names)

    return names
end

local function ejectFusedPetsSafely(uids)
    for _, uid in ipairs(uids) do
        pcall(function()
            Remotes.Fusery.EjectPet:InvokeServer(uid)
        end)
    end
end

local function fuseCategoryOnce(category)
    if not category then
        return false
    end

    local list = collectSellablePets()
    local uids = {}

    for _, item in ipairs(list) do
        if item.Category == category then
            table.insert(uids, item.Uid)

            if #uids == 3 then
                break
            end
        end
    end

    if #uids < 3 then
        return false
    end

    local loadedUids = {}

    for _, uid in ipairs(uids) do
        local ok = Remotes.Fusery.LoadPet:InvokeServer(uid)

        if not ok then
            ejectFusedPetsSafely(loadedUids)
            return false
        end

        table.insert(loadedUids, uid)
    end

    local beginOk = Remotes.Fusery.BeginFuse:InvokeServer()

    if not beginOk then
        ejectFusedPetsSafely(loadedUids)
        return false
    end

    task.wait(0.6)

    local finishOk, finishErr = Remotes.Fusery.FinishReveal:InvokeServer()

    if not finishOk then
        notify("Fuse Machine", tostring(finishErr or "Failed to grant fused egg"), "alert-triangle", 4)
    end

    return finishOk == true
end

local function claimFreeGift()
    local save = Save.Peek()

    if not save then
        return false
    end

    if save.ClaimedGroupReward == true then
        return true
    end

    local isMember = false
    local okCheck, memberResult = pcall(function()
        return LocalPlayer:IsInGroupAsync(Constants.GROUP_ID)
    end)

    if okCheck and memberResult then
        isMember = true
    elseif okCheck then
        local okPrompt, promptResult = pcall(function()
            return GroupService:PromptJoinAsync(Constants.GROUP_ID)
        end)

        if okPrompt and (promptResult == Enum.GroupMembershipStatus.Joined or promptResult == Enum.GroupMembershipStatus.AlreadyMember) then
            isMember = true
        else
            return false
        end
    else
        return false
    end

    local ok = Remotes.GroupPerk.RedeemPerk:InvokeServer(isMember)

    return ok == true
end

local function claimOfflineMoneyOnce()
    local ok, success = pcall(function()
        return Remotes.AwayEarnings.AskCollect:InvokeServer({ Kind = "Claim" })
    end)

    return ok and success == true
end

local function findBatTool()
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")

    for _, container in ipairs({ character, backpack }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and item.Name:lower():find("bat") then
                    return item
                end
            end
        end
    end

    return nil
end

local function equipBatToolOnce()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not humanoid then
        return false
    end

    local tool = findBatTool()

    if not tool then
        return false
    end

    if tool.Parent ~= character then
        pcall(function()
            humanoid:EquipTool(tool)
        end)
    end

    return true
end

local function findNearestPart(parts, fromPosition)
    local nearest, nearestDistance = nil, math.huge

    for _, part in ipairs(parts) do
        local distance = (part.Position - fromPosition).Magnitude

        if distance < nearestDistance then
            nearest = part
            nearestDistance = distance
        end
    end

    return nearest
end

local function findDroneTargets()
    local visuals = Workspace:FindFirstChild("ScrambleLocalVisuals")
    local targets = {}

    if not visuals then
        return targets
    end

    for _, model in ipairs(visuals:GetChildren()) do
        if model.Name:find("PersonalDrone_") then
            local hitbox = model:FindFirstChild("Hitbox")

            if hitbox and hitbox:IsA("BasePart") then
                local health = hitbox:GetAttribute("Health")

                if health == nil or health > 0 then
                    table.insert(targets, hitbox)
                end
            end
        end
    end

    return targets
end

local function swingBatOnce()
    local tool = findBatTool()

    if not tool or tool.Parent ~= LocalPlayer.Character then
        return false
    end

    return pcall(function()
        tool:Activate()
    end)
end

local function swingBatAt(part)
    if not part then
        return
    end

    if not tweenAlongPath(part.Position) then
        return
    end

    local deadline = os.clock() + 5

    while os.clock() < deadline do
        local currentRoot = getCharacterRoot()

        if not currentRoot or not part.Parent then
            break
        end

        if (currentRoot.Position - part.Position).Magnitude > 12 then
            break
        end

        swingBatOnce()

        task.wait(0.5)
    end
end

local SERVER_LIST_HOSTS = { "games.roblox.com", "games.roproxy.com" }

local function requestJson(url)
    local requester = request or http_request or (syn and syn.request)

    for attempt = 1, 2 do
        local body

        if requester then
            local ok, response = pcall(requester, { Url = url, Method = "GET" })

            if ok and response and response.StatusCode == 200 and response.Body ~= "" then
                body = response.Body
            end
        end

        if not body then
            local ok, result = pcall(game.HttpGet, game, url)

            if ok and result ~= "" then
                body = result
            end
        end

        if body then
            local ok, data = pcall(HttpService.JSONDecode, HttpService, body)

            if ok and type(data) == "table" then
                return data
            end
        end

        if attempt == 1 then
            task.wait(1.5)
        end
    end

    return nil
end

local function fetchServerList()
    local candidates = {}
    local seen = { [game.JobId] = true }

    for _, sortOrder in ipairs({ "Asc", "Desc" }) do
        for _, host in ipairs(SERVER_LIST_HOSTS) do
            local cursor = ""
            local gotData = false

            for _ = 1, 4 do
                local url = "https://" .. host .. "/v1/games/" .. game.PlaceId
                    .. "/servers/Public?sortOrder=" .. sortOrder .. "&excludeFullGames=true&limit=100"
                    .. (cursor ~= "" and ("&cursor=" .. cursor) or "")

                local data = requestJson(url)

                if not data or type(data.data) ~= "table" then
                    break
                end

                gotData = true

                for _, server in ipairs(data.data) do
                    if not seen[server.id] and server.playing and server.maxPlayers and server.playing < server.maxPlayers then
                        seen[server.id] = true
                        table.insert(candidates, server)
                    end
                end

                cursor = data.nextPageCursor

                if type(cursor) ~= "string" or cursor == "" then
                    break
                end

                task.wait(0.4)
            end

            if gotData then
                break
            end
        end
    end

    return candidates
end

local function rejoinSameServer()
    return pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
end

local function tryTeleportToServer(serverId)
    local failed = false

    local connection = TeleportService.TeleportInitFailed:Connect(function(player)
        if player == LocalPlayer then
            failed = true
        end
    end)

    local ok = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, serverId, LocalPlayer)
    end)

    if ok then
        waitUntil(function()
            return failed
        end, 6, 0.25)
    end

    connection:Disconnect()

    return ok and not failed
end

local function hopServer(mode)
    local candidates = fetchServerList()

    if #candidates > 0 then
        if mode == "Lowest Players" then
            table.sort(candidates, function(a, b)
                return a.playing < b.playing
            end)
        elseif mode == "Highest Players" then
            table.sort(candidates, function(a, b)
                return a.playing > b.playing
            end)
        else
            for index = #candidates, 2, -1 do
                local swapIndex = math.random(1, index)
                candidates[index], candidates[swapIndex] = candidates[swapIndex], candidates[index]
            end
        end

        for attempt = 1, math.min(#candidates, 6) do
            if tryTeleportToServer(candidates[attempt].id) then
                return true
            end
        end
    end

    notify("Server Hop", "No server from the list worked, using a random teleport instead", "alert-triangle", 3)

    local ok = pcall(function()
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)

    if not ok then
        notify("Server Hop", "Teleport failed", "alert-triangle", 3)
    end

    return ok
end

local Window = Library:CreateWindow({
    Title = "Cryptic - Steal an Egg - [Beta]",
    Footer = ".gg/XDpsSW7Ybs",
    Icon = 120217226033572,
    NotifySide = "Right",
    Center = true,
    AutoShow = true,
    ToggleKeybind = Enum.KeyCode.RightControl,
    Folder = "CrypticStealAnEgg2",
})

local Toggles = Library.Toggles
local Options = Library.Options

local function buildToggleDropdownValues(names)
    return names
end

local function selectedSetFromDropdown(targetSet, dropdownValue)
    table.clear(targetSet)

    for name, active in pairs(dropdownValue or {}) do
        if active then
            targetSet[name] = true
        end
    end
end

local Tabs = {
    Upgrades = Window:AddTab("Upgrades", "arrow-up-circle"),
    Eggs = Window:AddTab("Eggs", "egg"),
    Pets = Window:AddTab("Pets", "paw-print"),
    SellFuse = Window:AddTab("Sell & Fuse", "coins"),
    Steal = Window:AddTab("Steal Eggs", "footprints"),
    Combat = Window:AddTab("Combat", "sword"),
    DrScramble = Window:AddTab("Dr Scramble", "bot"),
    ScrambleLab = Window:AddTab("Scramble Lab", "flask-conical"),
    ScrambleBoss = Window:AddTab("Scramble Boss", "skull"),
    Misc = Window:AddTab("Misc", "gift"),
    Server = Window:AddTab("Server", "server"),
}

local function buildUpgradesTab(Tab)
    local BaseBox = Tab:AddGroupbox({ Side = "Left", Name = "Base Upgrades", IconName = "arrow-up-circle" })

    local AutoUpgradeBaseEnabled = false

    BaseBox:AddToggle("Upgrades_AutoBase", {
        Text = "Auto Upgrade Base",
        Default = false,
        Callback = function(State)
            AutoUpgradeBaseEnabled = State

            if State then
                task.spawn(function()
                    while AutoUpgradeBaseEnabled do
                        pcall(function()
                            BaseUpgrade.PurchaseNextTier()
                        end)
                        task.wait(Options.Upgrades_AutoBaseDelay.Value)
                    end
                end)
            end
        end
    })

    BaseBox:AddSlider("Upgrades_AutoBaseDelay", {
        Text = "Auto Upgrade Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    BaseBox:AddButton({
        Text = "Upgrade Base Once",
        Func = function()
            task.spawn(function()
                pcall(function()
                    BaseUpgrade.PurchaseNextTier()
                end)
            end)
        end
    })

    local TreadmillBox = Tab:AddGroupbox({ Side = "Right", Name = "Treadmill Upgrades", IconName = "footprints" })

    local AutoUpgradeTreadmillEnabled = false

    TreadmillBox:AddToggle("Upgrades_AutoTreadmill", {
        Text = "Auto Upgrade Treadmill",
        Default = false,
        Callback = function(State)
            AutoUpgradeTreadmillEnabled = State

            if State then
                task.spawn(function()
                    while AutoUpgradeTreadmillEnabled do
                        pcall(function()
                            getTreadmillUpgrade().RequestCashUpgrade()
                        end)
                        task.wait(Options.Upgrades_AutoTreadmillDelay.Value)
                    end
                end)
            end
        end
    })

    TreadmillBox:AddSlider("Upgrades_AutoTreadmillDelay", {
        Text = "Auto Upgrade Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    TreadmillBox:AddButton({
        Text = "Upgrade Treadmill Once",
        Func = function()
            task.spawn(function()
                pcall(function()
                    getTreadmillUpgrade().RequestCashUpgrade()
                end)
            end)
        end
    })

    TreadmillBox:AddButton({
        Text = "TP to Treadmill",
        Func = function()
            task.spawn(function()
                local part = findTreadmillRoot()

                if not tweenToInstance(part) then
                    return
                end

                task.wait(0.2)

                local root = getCharacterRoot()

                if root then
                    tweenToCFrame(root.CFrame * CFrame.new(0, 0, 2), math.max(currentWalkSpeed(), 1))
                end
            end)
        end
    })

    local SelectedTrailId = TrailNames[1]

    local function buildTrailDropdownValues()
        local list = {}

        for _, id in ipairs(TrailNames) do
            table.insert(list, TrailsData.Directory[id].DisplayName)
        end

        return list
    end

    local function trailIdFromDisplayName(displayName)
        for _, id in ipairs(TrailNames) do
            if TrailsData.Directory[id].DisplayName == displayName then
                return id
            end
        end

        return nil
    end

    local TrailBox = Tab:AddGroupbox({ Side = "Left", Name = "Trail Shop", IconName = "sparkle" })

    local AutoUpgradeTrailEnabled = false

    TrailBox:AddToggle("Upgrades_AutoTrail", {
        Text = "Auto Upgrade Trail",
        Default = false,
        Callback = function(State)
            AutoUpgradeTrailEnabled = State

            if State then
                task.spawn(function()
                    while AutoUpgradeTrailEnabled do
                        pcall(function()
                            local id = cheapestUnownedTrail()

                            if id then
                                Remotes.Trailwear.AskPurchase:InvokeServer(id)
                            end
                        end)
                        task.wait(Options.Upgrades_AutoTrailDelay.Value)
                    end
                end)
            end
        end
    })

    TrailBox:AddSlider("Upgrades_AutoTrailDelay", {
        Text = "Auto Upgrade Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    TrailBox:AddButton({
        Text = "Buy Next Trail (Manual)",
        Func = function()
            local id = cheapestUnownedTrail()

            if id then
                Remotes.Trailwear.AskPurchase:InvokeServer(id)
            end
        end
    })

    TrailBox:AddButton({
        Text = "TP to Trail Shop",
        Func = function()
            task.spawn(function()
                tweenToInstance(findTrailShopPad())
            end)
        end
    })

    TrailBox:AddDropdown("Upgrades_SelectedTrail", {
        Text = "Select Trail",
        Values = buildTrailDropdownValues(),
        Default = 1,
        Multi = false,
        Callback = function(Selected)
            local id = trailIdFromDisplayName(Selected)

            if id then
                SelectedTrailId = id
            end
        end
    })

    TrailBox:AddButton({
        Text = "Buy / Equip Selected",
        Func = function()
            if not SelectedTrailId then
                return
            end

            local save = Save.Peek()
            local owned = save and save.TrailInventory[SelectedTrailId] == true

            if owned then
                Remotes.Trailwear.AskChoose:InvokeServer(SelectedTrailId)
            else
                Remotes.Trailwear.AskPurchase:InvokeServer(SelectedTrailId)
            end
        end
    })

    TrailBox:AddButton({
        Text = "Equip Best Owned Trail",
        Func = function()
            local id = bestOwnedTrail()

            if id then
                Remotes.Trailwear.AskChoose:InvokeServer(id)
            end
        end
    })
end

local function buildEggsTab(Tab)
    local HatchBox = Tab:AddGroupbox({ Side = "Left", Name = "Hatching", IconName = "egg" })

    local AutoOpenEggsEnabled = false

    HatchBox:AddToggle("Eggs_AutoOpen", {
        Text = "Auto Open Eggs",
        Default = false,
        Callback = function(State)
            AutoOpenEggsEnabled = State

            if State then
                task.spawn(function()
                    while AutoOpenEggsEnabled do
                        pcall(function()
                            local prompt = findReadyHatchPrompt()

                            if prompt then
                                fireproximityprompt(prompt)
                            end
                        end)
                        task.wait(Options.Eggs_AutoOpenDelay.Value)
                    end
                end)
            end
        end
    })

    HatchBox:AddSlider("Eggs_AutoOpenDelay", {
        Text = "Auto Open Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    HatchBox:AddButton({
        Text = "Open All Eggs Once",
        Func = function()
            task.spawn(function()
                pcall(openAllEggsOnce)
            end)
        end
    })

    local OpenEggDropdown = HatchBox:AddDropdown("Eggs_OpenCategories", {
        Text = "Egg Categories to Open",
        Values = {},
        Multi = true,
        Callback = function(Value)
            selectedSetFromDropdown(SelectedOpenEggCategories, Value)
        end
    })

    local function refreshOpenEggDropdown()
        local values = buildToggleDropdownValues(uniqueCategories(collectReadyToHatchEggs()))

        task.spawn(function()
            OpenEggDropdown:SetValues(values)
        end)
    end

    task.spawn(refreshOpenEggDropdown)

    HatchBox:AddButton({
        Text = "Open Selected",
        Func = function()
            task.spawn(function()
                pcall(openSelectedEggsOnce)
            end)
        end
    })

    local PlaceBox = Tab:AddGroupbox({ Side = "Right", Name = "Placement", IconName = "map-pin" })

    local AutoPlaceEggsEnabled = false

    PlaceBox:AddToggle("Eggs_AutoPlace", {
        Text = "Auto Place Eggs",
        Default = false,
        Tooltip = "Also picks up eggs granted by the Fuse Machine and other satchel-only sources. Walks you home first if you are not at your base.",
        Callback = function(State)
            AutoPlaceEggsEnabled = State

            if State then
                task.spawn(function()
                    while AutoPlaceEggsEnabled do
                        pcall(function()
                            if walkToOwnPlot() then
                                placeNextEgg()
                            end
                        end)
                        task.wait(Options.Eggs_AutoPlaceDelay.Value)
                    end
                end)
            end
        end
    })

    PlaceBox:AddSlider("Eggs_AutoPlaceDelay", {
        Text = "Auto Place Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    PlaceBox:AddButton({
        Text = "Place All Eggs Once",
        Func = function()
            task.spawn(function()
                pcall(function()
                    if walkToOwnPlot() then
                        placeAllEggsOnce()
                    end
                end)
            end)
        end
    })

    local PlaceEggDropdown = PlaceBox:AddDropdown("Eggs_PlaceCategories", {
        Text = "Egg Categories to Place",
        Values = buildToggleDropdownValues(uniqueCategories(collectPlaceableEggs())),
        Multi = true,
        Callback = function(Value)
            selectedSetFromDropdown(SelectedPlaceEggCategories, Value)
        end
    })

    PlaceBox:AddButton({
        Text = "Place Selected",
        Func = function()
            task.spawn(function()
                pcall(function()
                    if walkToOwnPlot() then
                        placeSelectedEggsOnce()
                    end
                end)
            end)
        end
    })

    local StatusBox = Tab:AddGroupbox({ Side = "Right", Name = "Status", IconName = "list" })

    local EggStatusLabel = StatusBox:AddLabel({ Text = "Placeable: 0 | Ready to hatch: 0", DoesWrap = true })

    task.spawn(function()
        while true do
            local okCount, placeableCount, readyCount = pcall(function()
                return #collectPlaceableEggs(), #collectReadyToHatchEggs()
            end)

            if okCount then
                task.spawn(function()
                    EggStatusLabel:SetText(string.format(
                        "Placeable: %d | Ready to hatch: %d",
                        placeableCount,
                        readyCount
                    ))
                end)
            end

            task.wait(2)
        end
    end)
end

local function buildPetsTab(Tab)
    local PetsBox = Tab:AddGroupbox({ Side = "Left", Name = "Pet Automation", IconName = "paw-print" })

    local AutoPlaceBestPetsEnabled = false

    PetsBox:AddToggle("Pets_AutoPlaceBest", {
        Text = "Auto Place Best Pets",
        Default = false,
        Callback = function(State)
            AutoPlaceBestPetsEnabled = State

            if State then
                task.spawn(function()
                    while AutoPlaceBestPetsEnabled do
                        pcall(function()
                            Remotes.Haul.WearBest:InvokeServer()
                        end)
                        task.wait(Options.Pets_AutoPlaceBestDelay.Value)
                    end
                end)
            end
        end
    })

    PetsBox:AddSlider("Pets_AutoPlaceBestDelay", {
        Text = "Auto Place Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    PetsBox:AddButton({
        Text = "Equip Best Pets Once",
        Func = function()
            task.spawn(function()
                pcall(function()
                    Remotes.Haul.WearBest:InvokeServer()
                end)
            end)
        end
    })
end

local function buildSellFuseTab(Tab)
    local SellPetsBox = Tab:AddGroupbox({ Side = "Left", Name = "Sell Pets", IconName = "coins" })

    local AutoSellAllPetsEnabled = false

    SellPetsBox:AddToggle("Sell_AutoAllPets", {
        Text = "Auto Sell All Pets",
        Default = false,
        Callback = function(State)
            AutoSellAllPetsEnabled = State

            if State then
                task.spawn(function()
                    while AutoSellAllPetsEnabled do
                        pcall(function()
                            Remotes.PetSatchel.SellEveryPet:FireServer()
                        end)
                        task.wait(Options.Sell_AutoAllPetsDelay.Value)
                    end
                end)
            end
        end
    })

    SellPetsBox:AddSlider("Sell_AutoAllPetsDelay", {
        Text = "Auto Sell Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    SellPetsBox:AddButton({
        Text = "Sell All Pets Once",
        Func = function()
            Remotes.PetSatchel.SellEveryPet:FireServer()
        end
    })

    local SellPetsDropdown = SellPetsBox:AddDropdown("Sell_PetCategories", {
        Text = "Pet Categories",
        Values = buildToggleDropdownValues(uniqueCategories(collectSellablePets())),
        Multi = true,
        Callback = function(Value)
            selectedSetFromDropdown(SelectedSellPetCategories, Value)
        end
    })

    SellPetsBox:AddButton({
        Text = "Sell Selected",
        Func = function()
            sellSelectedPets()
        end
    })

    local FuseBox = Tab:AddGroupbox({ Side = "Left", Name = "Fuse Machine", IconName = "flame" })

    local SelectedFuseCategory = nil

    local FuseDropdown = FuseBox:AddDropdown("Fuse_Category", {
        Text = "Fusable Categories (3+ owned)",
        Values = collectFusableCategories(),
        Multi = false,
        Callback = function(Selected)
            SelectedFuseCategory = Selected
        end
    })

    local AutoFuseEnabled = false

    FuseBox:AddToggle("Fuse_Auto", {
        Text = "Auto Fuse",
        Default = false,
        Tooltip = "Fusing 3 pets of the same category grants a fused egg, which then shows up under the Eggs tab to be placed and hatched.",
        Callback = function(State)
            AutoFuseEnabled = State

            if State then
                task.spawn(function()
                    while AutoFuseEnabled do
                        pcall(function()
                            local categories = collectFusableCategories()

                            if #categories > 0 then
                                fuseCategoryOnce(categories[1])
                            end
                        end)
                        task.wait(Options.Fuse_AutoDelay.Value)
                    end
                end)
            end
        end
    })

    FuseBox:AddSlider("Fuse_AutoDelay", {
        Text = "Auto Fuse Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    FuseBox:AddButton({
        Text = "Fuse Selected Category Once",
        Func = function()
            local category = SelectedFuseCategory

            task.spawn(function()
                fuseCategoryOnce(category)
            end)
        end
    })

    local SellEggsBox = Tab:AddGroupbox({ Side = "Right", Name = "Sell Eggs", IconName = "coins" })

    local AutoSellAllEggsEnabled = false

    SellEggsBox:AddToggle("Sell_AutoAllEggs", {
        Text = "Auto Sell All Eggs",
        Default = false,
        Callback = function(State)
            AutoSellAllEggsEnabled = State

            if State then
                task.spawn(function()
                    while AutoSellAllEggsEnabled do
                        pcall(sellAllEggsOnce)
                        task.wait(Options.Sell_AutoAllEggsDelay.Value)
                    end
                end)
            end
        end
    })

    SellEggsBox:AddSlider("Sell_AutoAllEggsDelay", {
        Text = "Auto Sell Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    SellEggsBox:AddButton({
        Text = "Sell All Eggs Once",
        Func = function()
            task.spawn(sellAllEggsOnce)
        end
    })

    local SellEggsDropdown = SellEggsBox:AddDropdown("Sell_EggCategories", {
        Text = "Egg Categories",
        Values = buildToggleDropdownValues(uniqueCategories(collectSellableEggs())),
        Multi = true,
        Callback = function(Value)
            selectedSetFromDropdown(SelectedSellEggCategories, Value)
        end
    })

    SellEggsBox:AddButton({
        Text = "Sell Selected",
        Func = function()
            sellSelectedEggs()
        end
    })
end

local function buildStealTab(Tab)
    local TargetingBox = Tab:AddGroupbox({ Side = "Left", Name = "Targeting", IconName = "crosshair" })

    local AreaDropdown = TargetingBox:AddDropdown("Steal_Areas", {
        Text = "Areas",
        Values = AreaNames,
        Multi = true,
        SelectAllButtons = true,
        Searchable = true,
        Callback = function(Value)
            selectedSetFromDropdown(SelectedStealAreas, Value)
        end
    })

    TargetingBox:AddToggle("Steal_PrioritizeClosest", {
        Text = "Prioritize Closest Egg",
        Default = false,
        Callback = function(State)
            PrioritizeClosest = State
        end
    })

    local MovementBox = Tab:AddGroupbox({ Side = "Left", Name = "Movement", IconName = "move" })

    MovementBox:AddToggle("Steal_AutoReturn", {
        Text = "Auto Return With Egg",
        Default = false,
        Tooltip = "When you pick up an egg yourself, runs you straight back to the safe area at full walk speed without stops, around traps and players.",
        Callback = function(State)
            StealReturn.Enabled = State

            if State and carriedByMe() then
                task.defer(returnWithEgg)
            end
        end
    })

    MovementBox:AddToggle("Steal_RecoverEgg", {
        Text = "Recover Egg",
        Default = false,
        Tooltip = "When you pick up an egg yourself, rises up, then moves to the claim point in rapid short steps, retrying slower each time until the egg is claimed. Takes priority over Auto Return.",
        Callback = function(State)
            RecoverEgg.Enabled = State

            if State and carriedByMe() then
                task.defer(recoverEgg)
            end
        end
    })

    MovementBox:AddSlider("Steal_RecoverSpeed", {
        Text = "Recover Speed",
        Tooltip = "Gets slower automatically after each failed attempt.",
        Default = 120,
        Min = 40,
        Max = 400,
        Rounding = 0,
        Suffix = " studs/s",
        Callback = function(Value)
            RecoverEgg.Speed = Value
        end
    })

    MovementBox:AddToggle("Steal_AvoidTraps", {
        Text = "Avoid Traps",
        Default = true,
        Tooltip = "Walks around traps other players placed on the map.",
        Callback = function(State)
            StealAvoidTraps = State
        end
    })

    MovementBox:AddToggle("Steal_AvoidPlayers", {
        Text = "Avoid Players",
        Default = true,
        Tooltip = "Keeps some distance from other players while walking.",
        Callback = function(State)
            StealAvoidPlayers = State
        end
    })

    MovementBox:AddSlider("Steal_PlayerClearance", {
        Text = "Player Distance",
        Default = 15,
        Min = 5,
        Max = 50,
        Rounding = 0,
        Suffix = " studs",
        Callback = function(Value)
            PlayerClearance = Value
        end
    })

    MovementBox:AddSlider("Steal_CarryTimeout", {
        Text = "Carry Pickup Timeout",
        Default = 6,
        Min = 2,
        Max = 20,
        Rounding = 0,
        Suffix = "s",
        Callback = function(Value)
            StealCarryTimeout = Value
        end
    })

    MovementBox:AddSlider("Steal_StuckStreakLimit", {
        Text = "Stuck Streak Before Drop",
        Default = 5,
        Min = 1,
        Max = 15,
        Rounding = 0,
        Callback = function(Value)
            StealStuckStreakLimit = Value
        end
    })

    local ActionsBox = Tab:AddGroupbox({ Side = "Left", Name = "Actions", IconName = "play" })

    local AutoStealEnabled = false
    local StealPausedForDeath = false

    Library:OnUnload(function()
        AutoStealEnabled = false
    end)

    local function bindAutoStealDeathHandler(character)
        local humanoid = character:WaitForChild("Humanoid", 5)

        if not humanoid then
            return
        end

        humanoid.Died:Connect(function()
            if AutoStealEnabled then
                StealPausedForDeath = true
                stealToast("paused, you died. Resuming after respawn.", true, false)
            end
        end)
    end

    LocalPlayer.CharacterAdded:Connect(function(character)
        bindAutoStealDeathHandler(character)

        if StealPausedForDeath then
            StealPausedForDeath = false

            task.spawn(function()
                task.wait(2)

                if AutoStealEnabled then
                    stealToast("resumed after respawn", false, false)
                end
            end)
        end
    end)

    if LocalPlayer.Character then
        bindAutoStealDeathHandler(LocalPlayer.Character)
    end

    ActionsBox:AddToggle("Steal_Auto", {
        Text = "Auto Steal",
        Default = false,
        Callback = function(State)
            AutoStealEnabled = State

            if State then
                StealSessionStartClock = os.clock()
                StealEggsStolenCount = 0
                StealCarryStuckStreak = 0

                task.spawn(function()
                    while AutoStealEnabled do
                        if StealPausedForDeath then
                            task.wait(0.5)
                        else
                            local before = StealEggsStolenCount
                            stealOnce()

                            if StealEggsStolenCount > before then
                                task.wait(0.05)
                            elseif StealAbortReason or StealWaitReason then
                                task.wait(1)
                            else
                                task.wait(0.1)
                            end
                        end
                    end
                end)
            end
        end
    })

    ActionsBox:AddButton({
        Text = "Steal One Time",
        Func = function()
            task.spawn(stealOnce)
        end
    })

    ActionsBox:AddButton({
        Text = "Dump Steal Diagnostics",
        Func = function()
            task.spawn(function()
                pcall(dumpStealDiagnostics)
            end)
        end
    })

    ActionsBox:AddToggle("Steal_Notifications", {
        Text = "Steal Notifications",
        Default = true,
        Callback = function(State)
            StealNotificationsEnabled = State
        end
    })

    local StatsBox = Tab:AddGroupbox({ Side = "Left", Name = "Stats", IconName = "bar-chart" })

    local StealStatsLabel = StatsBox:AddLabel({ Text = "Eggs stolen: 0 | Status: idle | Rate: 0.0/min", DoesWrap = true })

    task.spawn(function()
        while true do
            local statusText = "idle"
            local rate = 0

            if StealPausedForDeath then
                statusText = "paused (dead)"
            elseif AutoStealEnabled and StealWaitReason then
                statusText = StealWaitReason
            elseif AutoStealEnabled then
                local uptime = StealSessionStartClock and math.max(os.clock() - StealSessionStartClock, 1) or 1
                statusText = string.format("running (%ds)", math.floor(uptime))
                rate = StealEggsStolenCount / (uptime / 60)
            end

            StealStatsLabel:SetText(string.format(
                "Eggs stolen: %d | Status: %s | Rate: %.1f/min",
                StealEggsStolenCount,
                statusText,
                rate
            ))
            task.wait(1)
        end
    end)

    local RarityBox = Tab:AddGroupbox({ Side = "Right", Name = "Rarity Priority", IconName = "gem" })

    RarityBox:AddToggle("Steal_PrioritizeRarities", {
        Text = "Prioritize Selected Rarities",
        Default = false,
        Tooltip = "Steals eggs of the selected rarities from any area first. Eggs from the selected areas are stolen too. With no area selected, only the selected rarities are stolen.",
        Callback = function(State)
            PrioritizeRarities = State
        end
    })

    local RarityDropdown = RarityBox:AddDropdown("Steal_PriorityRarities", {
        Text = "Priority Rarities",
        Values = RARITY_NAMES,
        Multi = true,
        SelectAllButtons = true,
        Searchable = true,
        Callback = function(Value)
            selectedSetFromDropdown(SelectedPriorityRarities, Value)
        end
    })

    local RarityEggsLabel = RarityBox:AddLabel({ Text = "Select rarities to see their eggs", DoesWrap = true })
    local RarityEggsListAlive = true

    Library:OnUnload(function()
        RarityEggsListAlive = false
    end)

    task.spawn(function()
        while RarityEggsListAlive do
            local ok, text = pcall(describeSelectedRarityEggs)

            if ok then
                task.spawn(function()
                    RarityEggsLabel:SetText(text)
                end)
            end

            task.wait(1)
        end
    end)

    local LabBox = Tab:AddGroupbox({ Side = "Right", Name = "Dr Scramble Lab Eggs", IconName = "flask-conical" })

    LabBox:AddToggle("Steal_LabNeedsOnly", {
        Text = "Only Dr Scramble Lab Eggs",
        Default = false,
        Tooltip = "Steals only the eggs the laboratory machine still needs for the Dr Scramble egg. Overrides the areas and the rarity priority.",
        Callback = function(State)
            Lab.NeedsOnly = State

            if State then
                task.spawn(function()
                    pcall(Lab.RefreshMissing)
                end)
            end
        end
    })

    local LabEspEnabled = false
    local LabEspAlive = true
    local LabEspTargets = {}
    local LabEspTexts = {}
    local LabEspRefreshedAt = 0

    local function clearLabEsp()
        for _, text in pairs(LabEspTexts) do
            pcall(function()
                text:Remove()
            end)
        end

        table.clear(LabEspTexts)
        table.clear(LabEspTargets)
    end

    local function refreshLabEspTargets()
        table.clear(LabEspTargets)

        if os.clock() - LabEspRefreshedAt > 3 then
            LabEspRefreshedAt = os.clock()
            pcall(Lab.RefreshMissing)
        end

        local okField, field = pcall(EggState.ReadFieldEggs)

        if not okField or not field then
            return
        end

        for _, record in ipairs(field.Records) do
            if record.State ~= "Claimed" and Lab.Needs(record.AssetCategory) then
                LabEspTargets[record.Uid] = {
                    Position = record.BottomCFrame.Position + Vector3.new(0, 4, 0),
                    Label = record.AssetCategory .. " (" .. record.AreaId .. ")"
                }
            end
        end
    end

    local function renderLabEsp()
        local camera = Workspace.CurrentCamera
        local root = getCharacterRoot()

        if not camera then
            return
        end

        for uid, text in pairs(LabEspTexts) do
            if not LabEspTargets[uid] then
                pcall(function()
                    text:Remove()
                end)

                LabEspTexts[uid] = nil
            end
        end

        for uid, target in pairs(LabEspTargets) do
            local text = LabEspTexts[uid]

            if not text then
                text = Drawing.new("Text")
                text.Size = 16
                text.Center = true
                text.Outline = true
                text.Color = Color3.fromRGB(255, 215, 0)
                LabEspTexts[uid] = text
            end

            local screenPoint, onScreen = camera:WorldToViewportPoint(target.Position)

            if onScreen then
                local distance = root and math.floor((root.Position - target.Position).Magnitude) or 0

                text.Text = target.Label .. " [" .. distance .. "]"
                text.Position = Vector2.new(screenPoint.X, screenPoint.Y)
                text.Visible = true
            else
                text.Visible = false
            end
        end
    end

    local LabEspConnection = RunService.RenderStepped:Connect(function()
        if LabEspEnabled then
            pcall(renderLabEsp)
        end
    end)

    task.spawn(function()
        while LabEspAlive do
            if LabEspEnabled then
                pcall(refreshLabEspTargets)
            end

            task.wait(0.5)
        end
    end)

    Library:OnUnload(function()
        LabEspAlive = false
        LabEspConnection:Disconnect()
        clearLabEsp()
    end)

    LabBox:AddToggle("Steal_LabEsp", {
        Text = "Lab Egg ESP",
        Default = false,
        Tooltip = "Shows the eggs on the map that the Dr Scramble machine still needs, with area and distance.",
        Callback = function(State)
            if State and not Drawing then
                notify("Lab Egg ESP", "Your executor has no Drawing library", "alert-triangle", 4)
                Library.Toggles.Steal_LabEsp:SetValue(false)
                return
            end

            LabEspEnabled = State

            if not State then
                clearLabEsp()
            end
        end
    })

    local LabNeedsLabel = LabBox:AddLabel({ Text = "Recipe: unknown", DoesWrap = true })
    local LabNeedsAlive = true

    Library:OnUnload(function()
        LabNeedsAlive = false
    end)

    local function describeLabNeeds()
        local state = Lab.Fetch()

        if not state or not state.Requirements then
            return "Recipe: unknown"
        end

        if state.Unlocked ~= true then
            return "The laboratory is not unlocked yet"
        end

        local owned = Lab.CountUnplacedEggs()
        local missing = Lab.MissingCounts(state) or {}
        local wanted = {}
        local lines = { "Dr Scramble egg: " .. tostring(state.BannerDisplayName) }

        for _, category in ipairs(state.Requirements) do
            wanted[category] = (wanted[category] or 0) + 1
        end

        for category, amount in pairs(wanted) do
            local have = math.min(owned[category] or 0, amount)
            local mark = (missing[category] or 0) > 0 and "[--]" or "[OK]"

            table.insert(lines, mark .. " " .. category .. " " .. have .. "/" .. amount)
        end

        if next(missing) == nil then
            table.insert(lines, "All eggs ready, trade them in at the Scramble Lab tab")
        end

        return table.concat(lines, "\n")
    end

    task.spawn(function()
        while LabNeedsAlive do
            local ok, text = pcall(describeLabNeeds)

            if ok then
                task.spawn(function()
                    LabNeedsLabel:SetText(text)
                end)
            end

            task.wait(3)
        end
    end)
end

local function buildCombatTab(Tab)
    local BatBox = Tab:AddGroupbox({ Side = "Left", Name = "Baseball Bat", IconName = "sword" })

    local AutoEquipBatEnabled = false

    BatBox:AddToggle("Combat_AutoEquipBat", {
        Text = "Auto Equip Bat",
        Default = false,
        Callback = function(State)
            AutoEquipBatEnabled = State

            if State then
                task.spawn(function()
                    while AutoEquipBatEnabled do
                        pcall(equipBatToolOnce)
                        task.wait(1)
                    end
                end)
            end
        end
    })

    BatBox:AddButton({
        Text = "Equip Bat Once",
        Func = function()
            task.spawn(equipBatToolOnce)
        end
    })

    local AutoSwingEnabled = false

    BatBox:AddToggle("Combat_AutoSwing", {
        Text = "Auto Swing Bat",
        Default = false,
        Tooltip = "Repeatedly swings the equipped bat. Works for any bat-hit target (drones, boss parts, event mobs).",
        Callback = function(State)
            AutoSwingEnabled = State

            if State then
                task.spawn(function()
                    while AutoSwingEnabled do
                        if findBatTool() then
                            swingBatOnce()
                        end
                        task.wait(Options.Combat_AutoSwingInterval.Value)
                    end
                end)
            end
        end
    })

    BatBox:AddSlider("Combat_AutoSwingInterval", {
        Text = "Swing Interval",
        Default = 0.5,
        Min = 0.1,
        Max = 3,
        Rounding = 1,
        Suffix = "s",
    })

    BatBox:AddButton({
        Text = "Swing Once",
        Func = function()
            task.spawn(swingBatOnce)
        end
    })

end

local ScrambleTabBuilders = (function()
    local function fetchScrambleSnapshot()
        local ok, snapshot = pcall(function()
            return Remotes.Scramble.Request:InvokeServer("Snapshot")
        end)

        if ok and typeof(snapshot) == "table" then
            return snapshot
        end

        return nil
    end

    local function sendScrambleRequest(action, argument, extra)
        local ok, result = pcall(function()
            return Remotes.Scramble.Request:InvokeServer(action, argument, extra)
        end)

        if ok and typeof(result) == "table" then
            return result
        end

        return nil
    end

    local function isScrambleEventLive(snapshot)
        return snapshot ~= nil
            and snapshot.Ready == true
            and snapshot.Enabled == true
            and snapshot.WorldReady == true
            and Workspace:GetServerTimeNow() < (snapshot.EventEndsAt or 0)
    end

    local function claimScrambleMasteryOnce()
        local snapshot = fetchScrambleSnapshot()
        local state = snapshot and snapshot.State

        if not state then
            return
        end

        for _, milestone in ipairs(ScrambleMasteryData.Milestones) do
            if state.Mastery >= milestone.Kills and not state.ClaimedMilestoneIds[milestone.Id] then
                sendScrambleRequest("Milestone", milestone.Id)
            end
        end

        local claimableInfinite = ScrambleMasteryData.ClaimableInfiniteCount(state)

        for index = state.InfiniteRewardsClaimed + 1, state.InfiniteRewardsClaimed + claimableInfinite do
            sendScrambleRequest("Milestone", ScrambleMasteryData.InfiniteMilestoneId .. ":" .. index)
        end
    end

    local SelectedScrambleShopItems = {}

    local function scrambleShopLabels()
        local snapshot = fetchScrambleSnapshot()
        local labels = {}

        for _, product in ipairs(snapshot and snapshot.Shop or {}) do
            table.insert(labels, product.Label)
        end

        return labels
    end

    local function buyScrambleShopSelectedOnce()
        local snapshot = fetchScrambleSnapshot()

        if not isScrambleEventLive(snapshot) then
            return
        end

        for _, product in ipairs(snapshot.Shop or {}) do
            local state = snapshot.State

            if SelectedScrambleShopItems[product.Label] and state and state.Samples >= product.Price then
                local result = sendScrambleRequest("Shop", product.Id, {
                    Quote = product.Quote,
                    Sequence = state.ShopSequence
                })

                if result and result.Snapshot then
                    snapshot = result.Snapshot
                end
            end
        end
    end

    local function claimScrambleVaultOnce()
        local snapshot = fetchScrambleSnapshot()
        local state = snapshot and snapshot.State

        if not isScrambleEventLive(snapshot) or not state then
            return false
        end

        if not state.Discovered then
            local discovered = sendScrambleRequest("Discover")

            return discovered ~= nil and discovered.Ok == true
        end

        if state.Completed or state.TotalParts ~= 5 or snapshot.VaultRewardReady ~= true then
            return false
        end

        local result = sendScrambleRequest("Vault")

        return result ~= nil and result.Ok == true
    end

    local ScrambleDrops = {}

    local function trackScrambleDrops()
        local addedConnection = Remotes.Scramble.Drops.OnClientEvent:Connect(function(drops)
            for _, drop in pairs(drops) do
                if drop.OwnerUserId == nil or drop.OwnerUserId == LocalPlayer.UserId then
                    ScrambleDrops[drop.Id] = drop
                end
            end
        end)

        local removedConnection = Remotes.Scramble.RemoveDrops.OnClientEvent:Connect(function(ids)
            for _, id in pairs(ids) do
                ScrambleDrops[id] = nil
            end
        end)

        Library:OnUnload(function()
            addedConnection:Disconnect()
            removedConnection:Disconnect()
        end)
    end

    local function collectScrambleDropOnce()
        local root = getCharacterRoot()

        if not root then
            return false
        end

        local now = Workspace:GetServerTimeNow()
        local nearest, nearestDistance = nil, math.huge

        for id, drop in pairs(ScrambleDrops) do
            if drop.ExpiresAt <= now then
                ScrambleDrops[id] = nil
            else
                local distance = (drop.Origin - root.Position).Magnitude

                if distance < nearestDistance then
                    nearest = drop
                    nearestDistance = distance
                end
            end
        end

        if not nearest then
            return false
        end

        if nearestDistance > 8 then
            tweenAlongPath(nearest.Origin + Vector3.new(0, 3, 0))
        end

        return true
    end

    local function fetchScrambleTradeInState()
        return Lab.Fetch(true)
    end

    local function scrambleBannerChoices()
        local names = {}
        local idsByName = {}

        for _, id in ipairs(ScrambleTradeInData.BannerIds()) do
            local name = ScrambleTradeInData.GetBannerDisplayName(id)

            table.insert(names, name)
            idsByName[name] = id
        end

        return names, idsByName
    end

    local function rollScrambleBannerOnce(targetId)
        if not targetId then
            return false
        end

        local state = fetchScrambleTradeInState()

        if not state or state.Unlocked ~= true or state.BannerId == targetId then
            return false
        end

        if (state.FreeRefreshesRemaining or 0) <= 0 then
            return false
        end

        local ok, result = pcall(function()
            return Remotes.ScrambleTradeIn.AskRefresh:InvokeServer()
        end)

        return ok and result == true
    end

    local function collectScrambleEggUids(requirements)
        local save = Save.Peek()

        if not save or not save.EggInventory or not requirements then
            return nil
        end

        local usedUids = {}
        local uids = {}

        for _, category in ipairs(requirements) do
            local foundUid = nil

            for uid, egg in pairs(save.EggInventory) do
                if not usedUids[uid] and egg.Placement == nil and egg.AssetCategory == category then
                    foundUid = uid
                    break
                end
            end

            if not foundUid then
                return nil
            end

            usedUids[foundUid] = true
            table.insert(uids, foundUid)
        end

        return uids
    end

    local function placeScrambleEggsOnce()
        local state = fetchScrambleTradeInState()

        if not state or state.Unlocked ~= true or state.PendingReward == true then
            return false
        end

        if Lab.OnlyTargetBanner and Lab.TargetBannerId and state.BannerId ~= Lab.TargetBannerId then
            return false
        end

        local uids = collectScrambleEggUids(state.Requirements)

        if not uids or #uids < ScrambleTradeInData.RequirementCount then
            return false
        end

        local ok, success = pcall(function()
            return Remotes.ScrambleTradeIn.AskTradeIn:InvokeServer(uids)
        end)

        return ok and success == true
    end

    local function claimScrambleEggOnce()
        local state = fetchScrambleTradeInState()

        if not state or state.PendingReward ~= true then
            return false
        end

        local ok = pcall(function()
            Remotes.ScrambleTradeIn.AskFinishReveal:InvokeServer()
        end)

        return ok
    end

    local ScrambleBossHazardMath = require(ReplicatedStorage.Shared.Util.ScrambleBossHazards)

    local ScrambleBot = {
        Hazards = {},
        CrocUntil = 0,
        BallCoil = nil,
        DodgeUntil = 0,
        LastSwing = 0,
        LastStruggle = 0,
        Tween = nil,
        DodgeMargin = 3,
        DashSpeed = 100,
        RescueEnabled = true,
    }

    local function findScrambleArena()
        return Workspace:FindFirstChild("ScrambleArena")
    end

    local function isInScrambleArena()
        local arena = findScrambleArena()
        local root = getCharacterRoot()
        local center = arena and arena:GetAttribute("Center")
        local radius = arena and arena:GetAttribute("Radius")

        if not root or typeof(center) ~= "Vector3" or type(radius) ~= "number" then
            return false
        end

        return (root.Position - center).Magnitude <= radius + 50
    end

    local function enterScrambleArenaOnce()
        local ok, result = pcall(function()
            return Remotes.ScrambleBoss.EnterArena:InvokeServer()
        end)

        return ok and result == true
    end

    local function trackScrambleBossEvents()
        local hazardConnection = Remotes.ScrambleBoss.Hazard.OnClientEvent:Connect(function(spec)
            if type(spec) == "table" and spec.Id ~= nil and spec.At ~= nil then
                ScrambleBot.Hazards[spec.Id] = spec
            end
        end)

        local fxConnection = Remotes.ScrambleBoss.Fx.OnClientEvent:Connect(function(name, payload)
            payload = payload or {}

            if name == "CrocTarget" and payload.UserId == LocalPlayer.UserId then
                ScrambleBot.CrocUntil = os.clock() + 7
            elseif name == "CrocLeave" then
                ScrambleBot.CrocUntil = 0
            elseif name == "BallTarget" and payload.UserId == LocalPlayer.UserId then
                ScrambleBot.BallCoil = payload.Coil
            elseif name == "BallTargetClear" then
                ScrambleBot.BallCoil = nil
            elseif name == "Defeated" then
                table.clear(ScrambleBot.Hazards)
            end
        end)

        Library:OnUnload(function()
            hazardConnection:Disconnect()
            fxConnection:Disconnect()
        end)
    end

    local function hazardContains(spec, elapsed, position, airborne)
        local ok, hit = pcall(ScrambleBossHazardMath.Contains, spec, elapsed, position, airborne, ScrambleBot.DodgeMargin)

        return ok and hit == true
    end

    local function isScrambleSpotDangerous(position, airborne, fromOffset, toOffset)
        local now = Workspace:GetServerTimeNow()

        for id, spec in pairs(ScrambleBot.Hazards) do
            local okActive, active = pcall(ScrambleBossHazardMath.ActiveSeconds, spec)

            if not okActive or now > spec.At + active + 1 then
                ScrambleBot.Hazards[id] = nil
            else
                local offset = fromOffset

                while offset <= toOffset do
                    local elapsed = now + offset - spec.At

                    if elapsed >= 0 and elapsed <= active and hazardContains(spec, elapsed, position, airborne) then
                        return true
                    end

                    offset = offset + 0.1
                end
            end
        end

        return false
    end

    local function clampToScrambleArena(position)
        local arena = findScrambleArena()
        local center = arena and arena:GetAttribute("Center")
        local radius = arena and arena:GetAttribute("Radius")
        local floorY = arena and arena:GetAttribute("FloorY")

        if typeof(center) ~= "Vector3" or type(radius) ~= "number" or type(floorY) ~= "number" then
            return position
        end

        local flat = Vector3.new(position.X - center.X, 0, position.Z - center.Z)
        local limit = radius - 30

        if flat.Magnitude > limit then
            flat = flat.Unit * limit
        end

        return Vector3.new(center.X + flat.X, floorY + 3, center.Z + flat.Z)
    end

    local function dashScrambleTo(position, urgent)
        local root = getCharacterRoot()

        if not root then
            return false
        end

        if not urgent and os.clock() < ScrambleBot.DodgeUntil then
            return false
        end

        if urgent then
            ScrambleBot.DodgeUntil = os.clock() + 0.4

            if ScrambleBot.Tween then
                ScrambleBot.Tween:Cancel()
            end
        end

        local target = clampToScrambleArena(position)
        local distance = (root.Position - target).Magnitude
        local duration = math.max(distance / math.max(ScrambleBot.DashSpeed, 20), 0.03)
        local rotation = root.CFrame - root.Position

        root.AssemblyLinearVelocity = Vector3.zero

        local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(target) * rotation })

        ScrambleBot.Tween = tween
        tween:Play()
        tween.Completed:Wait()

        if ScrambleBot.Tween == tween then
            ScrambleBot.Tween = nil
        end

        return true
    end

    local function findSafeScrambleSpot(origin, preferred)
        local bestSpot, bestScore = nil, math.huge

        for _, radius in ipairs({ 6, 12, 20, 30, 45, 65 }) do
            for index = 0, 15 do
                local angle = index / 16 * math.pi * 2
                local candidate = clampToScrambleArena(origin + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius))

                if not isScrambleSpotDangerous(candidate, false, 0.05, 1.2) then
                    local score = (candidate - origin).Magnitude

                    if preferred then
                        score = score + (candidate - preferred).Magnitude * 0.3
                    end

                    if score < bestScore then
                        bestSpot = candidate
                        bestScore = score
                    end
                end
            end

            if bestSpot then
                return bestSpot
            end
        end

        return nil
    end

    local function dodgeScrambleHazardsOnce()
        local root = getCharacterRoot()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if not root or not humanoid or humanoid.Health <= 0 then
            return false
        end

        local position = root.Position

        if not isScrambleSpotDangerous(position, false, 0, 0.5) then
            return false
        end

        if not isScrambleSpotDangerous(position, true, 0.05, 0.5) and not isScrambleSpotDangerous(position, false, 0.55, 1.2) then
            if humanoid.FloorMaterial ~= Enum.Material.Air then
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end

            return true
        end

        local safeSpot = findSafeScrambleSpot(position, nil)

        if safeSpot then
            dashScrambleTo(safeSpot, true)

            return true
        end

        return false
    end

    local function struggleScrambleGrabOnce()
        if LocalPlayer:GetAttribute("ScrambleGrabbed") ~= true then
            return false
        end

        if os.clock() - ScrambleBot.LastStruggle >= 0.07 then
            ScrambleBot.LastStruggle = os.clock()
            Remotes.ScrambleBoss.HazardHit:FireServer(-2)
        end

        return true
    end

    local function fleeScrambleCrocOnce()
        if os.clock() >= ScrambleBot.CrocUntil then
            return false
        end

        local arena = findScrambleArena()
        local croc = arena and arena:FindFirstChild("Croc")
        local root = getCharacterRoot()

        if not croc or not root then
            return false
        end

        local away = Vector3.new(root.Position.X - croc:GetPivot().Position.X, 0, root.Position.Z - croc:GetPivot().Position.Z)

        if away.Magnitude < 0.1 then
            away = Vector3.new(1, 0, 0)
        end

        local center = arena:GetAttribute("Center")

        if typeof(center) == "Vector3" then
            local fromCenter = Vector3.new(root.Position.X - center.X, 0, root.Position.Z - center.Z)

            if fromCenter.Magnitude > (arena:GetAttribute("Radius") or 450) - 90 then
                away = (CFrame.Angles(0, math.rad(70), 0) * away.Unit) * 1 + (-fromCenter.Unit) * 0.6
            end
        end

        local target = findSafeScrambleSpot(root.Position + away.Unit * 35, nil) or (root.Position + away.Unit * 35)

        dashScrambleTo(target, true)

        return true
    end

    local function positionForScrambleBallOnce()
        local arena = findScrambleArena()

        if not arena or arena:GetAttribute("Phase") ~= "Ball" or arena:GetAttribute("BallTarget") ~= LocalPlayer.UserId then
            return false
        end

        if arena:GetAttribute("BallStunned") == true then
            return false
        end

        local coilName = arena:GetAttribute("BallCoil")

        if type(coilName) ~= "string" or coilName == "" then
            coilName = ScrambleBot.BallCoil
        end

        local coils = arena:FindFirstChild("Coils")
        local coil = coils and type(coilName) == "string" and coils:FindFirstChild(coilName)
        local ball = arena:FindFirstChild("Ball")
        local ballRoot = ball and ball.PrimaryPart
        local root = getCharacterRoot()

        if not coil or not ballRoot or not root then
            return false
        end

        local coilTop = coil:FindFirstChild("Top")
        local coilPosition = coilTop and coilTop:IsA("BasePart") and coilTop.Position or coil:GetPivot().Position
        local approach = Vector3.new(coilPosition.X - ballRoot.Position.X, 0, coilPosition.Z - ballRoot.Position.Z)

        if approach.Magnitude < 0.1 then
            return false
        end

        local behindCoil = coilPosition + approach.Unit * 8

        if (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(behindCoil.X, 0, behindCoil.Z)).Magnitude > 4 then
            dashScrambleTo(behindCoil, true)
        end

        return true
    end

    local function surfaceDistance(part, position)
        local localPoint = part.CFrame:PointToObjectSpace(position)
        local half = part.Size / 2
        local clamped = Vector3.new(
            math.clamp(localPoint.X, -half.X, half.X),
            math.clamp(localPoint.Y, -half.Y, half.Y),
            math.clamp(localPoint.Z, -half.Z, half.Z)
        )

        return (localPoint - clamped).Magnitude, part.CFrame:PointToWorldSpace(clamped)
    end

    local function findScrambleTarget(root)
        local arena = findScrambleArena()

        if not arena or not root then
            return nil
        end

        local phase = arena:GetAttribute("Phase")

        if phase == "Ball" then
            local ball = arena:FindFirstChild("Ball")

            if arena:GetAttribute("BallStunned") == true and ball and ball.PrimaryPart then
                return ball.PrimaryPart
            end

            return nil
        end

        if phase == "Human" or phase == "Final" then
            local human = arena:FindFirstChild("ScrambleHuman")

            if not human or human:GetAttribute("Immune") == true then
                return nil
            end

            return human:FindFirstChild("Hitbox", true) or human.PrimaryPart or human:FindFirstChildWhichIsA("BasePart", true)
        end

        if phase ~= "Mech" and phase ~= "Ejecting" then
            return nil
        end

        local drones = {}

        for _, part in ipairs(CollectionService:GetTagged("BatDamagable")) do
            if part:IsA("BasePart") and part:FindFirstAncestor("Drones") and part:IsDescendantOf(arena) then
                local health = part:GetAttribute("Health")

                if type(health) == "number" and health > 0 then
                    table.insert(drones, part)
                end
            end
        end

        local nearestDrone = findNearestPart(drones, root.Position)

        if nearestDrone then
            return nearestDrone
        end

        local mech = arena:FindFirstChild("Mech")

        return mech and mech:FindFirstChild("Hitbox")
    end

    local function findScrambleRescueTarget()
        local arena = findScrambleArena()
        local victim = arena and arena:GetAttribute("GrabVictim") or 0

        if not ScrambleBot.RescueEnabled or victim == 0 or victim == LocalPlayer.UserId then
            return nil
        end

        local mech = arena:FindFirstChild("Mech")

        return mech and mech:FindFirstChild("GrabRescue")
    end

    local function attackScrambleTargetOnce(target)
        local root = getCharacterRoot()

        if not root or not target or not target.Parent then
            return false
        end

        local distance, closestPoint = surfaceDistance(target, root.Position)

        if distance > 7 then
            local outward = root.Position - closestPoint
            local direction = outward.Magnitude > 0.1 and outward.Unit or Vector3.new(1, 0, 0)
            local standPoint = closestPoint + Vector3.new(direction.X, 0, direction.Z).Unit * 4
            local arena = findScrambleArena()
            local floorY = arena and arena:GetAttribute("FloorY") or root.Position.Y
            local destination = Vector3.new(standPoint.X, floorY + 3, standPoint.Z)

            if isScrambleSpotDangerous(destination, false, 0.05, 1) then
                return false
            end

            dashScrambleTo(destination, false)

            return true
        end

        if os.clock() - ScrambleBot.LastSwing >= 0.35 then
            ScrambleBot.LastSwing = os.clock()
            swingBatOnce()
        end

        return true
    end

    local function scrambleDodgeStep()
        if Workspace:GetAttribute("Event_ScrambleBoss") ~= true or not isInScrambleArena() then
            return false
        end

        if struggleScrambleGrabOnce() then
            return true
        end

        if dodgeScrambleHazardsOnce() then
            return true
        end

        if fleeScrambleCrocOnce() then
            return true
        end

        return positionForScrambleBallOnce()
    end

    local function scrambleBossStep()
        if Workspace:GetAttribute("Event_ScrambleBoss") ~= true then
            return false
        end

        if not isInScrambleArena() then
            enterScrambleArenaOnce()
            task.wait(3)

            return true
        end

        equipBatToolOnce()

        if os.clock() < ScrambleBot.DodgeUntil or LocalPlayer:GetAttribute("ScrambleGrabbed") == true then
            return true
        end

        local root = getCharacterRoot()
        local target = findScrambleRescueTarget() or findScrambleTarget(root)

        if not target then
            return false
        end

        return attackScrambleTargetOnce(target)
    end

    local function scrambleAutoStep()
        equipBatToolOnce()

        local drones = findDroneTargets()
        local root = getCharacterRoot()

        if #drones > 0 and root then
            swingBatAt(findNearestPart(drones, root.Position))
            return true
        end

        return false
    end

    local function buildScrambleTab(Tab)
        local InfoBox = Tab:AddGroupbox({ Side = "Left", Name = "Status", IconName = "info" })

        local StatusLabel = InfoBox:AddLabel({ Text = "Drones alive: 0\nSamples: unknown", DoesWrap = true })

        task.spawn(function()
            while true do
                local ok, text = pcall(function()
                    local snapshot = fetchScrambleSnapshot()
                    local state = snapshot and snapshot.State
                    local samples = state and state.Samples or "unknown"
                    local parts = state and state.TotalParts or 0

                    return "Drones alive: " .. #findDroneTargets() .. "\nSamples: " .. samples .. "\nVault parts: " .. parts .. "/5"
                end)

                if ok then
                    task.spawn(function()
                        StatusLabel:SetText(text)
                    end)
                end

                task.wait(3)
            end
        end)

        local FarmBox = Tab:AddGroupbox({ Side = "Left", Name = "Drone Farming", IconName = "sword" })

        local AutoFarmEnabled = false

        FarmBox:AddToggle("Scramble_AutoFarm", {
            Text = "Auto Farm Drones",
            Default = false,
            Callback = function(State)
                AutoFarmEnabled = State

                if State then
                    task.spawn(function()
                        while AutoFarmEnabled do
                            pcall(scrambleAutoStep)
                            task.wait(Options.Scramble_AutoFarmDelay.Value)
                        end
                    end)
                end
            end
        })

        FarmBox:AddSlider("Scramble_AutoFarmDelay", {
            Text = "Step Delay",
            Default = 1,
            Min = 0.1,
            Max = 10,
            Rounding = 1,
            Suffix = "s",
        })

        FarmBox:AddButton({
            Text = "Run One Step",
            Func = function()
                task.spawn(scrambleAutoStep)
            end
        })

        local AutoCollectEnabled = false

        FarmBox:AddToggle("Scramble_AutoCollect", {
            Text = "Auto Collect Drops",
            Default = false,
            Tooltip = "Walks to your Samples and Drone Part drops.",
            Callback = function(State)
                AutoCollectEnabled = State

                if State then
                    task.spawn(function()
                        while AutoCollectEnabled do
                            pcall(collectScrambleDropOnce)
                            task.wait(0.5)
                        end
                    end)
                end
            end
        })

        local VaultBox = Tab:AddGroupbox({ Side = "Right", Name = "Vault & Mastery", IconName = "trophy" })

        local AutoVaultEnabled = false

        VaultBox:AddToggle("Scramble_AutoVault", {
            Text = "Auto Claim Vault",
            Default = false,
            Tooltip = "Discovers the experiment and opens the vault once all 5 parts are collected.",
            Callback = function(State)
                AutoVaultEnabled = State

                if State then
                    task.spawn(function()
                        while AutoVaultEnabled do
                            pcall(claimScrambleVaultOnce)
                            task.wait(3)
                        end
                    end)
                end
            end
        })

        VaultBox:AddButton({
            Text = "Claim Vault Once",
            Func = function()
                task.spawn(function()
                    pcall(claimScrambleVaultOnce)
                end)
            end
        })

        local AutoMasteryEnabled = false

        VaultBox:AddToggle("Scramble_AutoMastery", {
            Text = "Auto Claim Mastery",
            Default = false,
            Callback = function(State)
                AutoMasteryEnabled = State

                if State then
                    task.spawn(function()
                        while AutoMasteryEnabled do
                            pcall(claimScrambleMasteryOnce)
                            task.wait(Options.Scramble_AutoMasteryDelay.Value)
                        end
                    end)
                end
            end
        })

        VaultBox:AddSlider("Scramble_AutoMasteryDelay", {
            Text = "Claim Delay",
            Default = 5,
            Min = 1,
            Max = 60,
            Rounding = 0,
            Suffix = "s",
        })

        VaultBox:AddButton({
            Text = "Claim Mastery Once",
            Func = function()
                task.spawn(function()
                    pcall(claimScrambleMasteryOnce)
                end)
            end
        })

        local ShopBox = Tab:AddGroupbox({ Side = "Right", Name = "Sample Shop", IconName = "shopping-cart" })

        local ShopDropdown = ShopBox:AddDropdown("Scramble_ShopItems", {
            Text = "Shop Items",
            Values = {},
            Multi = true,
            Callback = function(Value)
                selectedSetFromDropdown(SelectedScrambleShopItems, Value)
            end
        })

        task.spawn(function()
            local ok, labels = pcall(scrambleShopLabels)

            if ok then
                ShopDropdown:SetValues(labels)
            end
        end)

        local AutoBuyEnabled = false

        ShopBox:AddToggle("Scramble_AutoBuy", {
            Text = "Auto Buy Selected",
            Default = false,
            Callback = function(State)
                AutoBuyEnabled = State

                if State then
                    task.spawn(function()
                        while AutoBuyEnabled do
                            pcall(buyScrambleShopSelectedOnce)
                            task.wait(Options.Scramble_AutoBuyDelay.Value)
                        end
                    end)
                end
            end
        })

        ShopBox:AddSlider("Scramble_AutoBuyDelay", {
            Text = "Auto Buy Delay",
            Default = 2,
            Min = 0.5,
            Max = 30,
            Rounding = 1,
            Suffix = "s",
        })

        ShopBox:AddButton({
            Text = "Buy Selected Once",
            Func = function()
                task.spawn(function()
                    pcall(buyScrambleShopSelectedOnce)
                end)
            end
        })

        trackScrambleDrops()
    end

    local function buildScrambleLabTab(Tab)
        local RollBox = Tab:AddGroupbox({ Side = "Left", Name = "Banner Roll", IconName = "refresh-cw" })

        local bannerNames, bannerIdsByName = scrambleBannerChoices()

        Lab.TargetBannerId = bannerIdsByName[bannerNames[1]]

        RollBox:AddDropdown("ScrambleLab_TargetBanner", {
            Text = "Dr Scramble Egg",
            Values = bannerNames,
            Default = 1,
            Multi = false,
            Tooltip = "Picks which of the three Dr Scramble eggs you want. All three need the same eggs but give different pets.",
            Callback = function(Selected)
                Lab.TargetBannerId = bannerIdsByName[Selected]
            end
        })

        RollBox:AddToggle("ScrambleLab_OnlyTargetBanner", {
            Text = "Trade In Only On This Egg",
            Default = false,
            Tooltip = "Holds the eggs back until the selected Dr Scramble egg is active.",
            Callback = function(State)
                Lab.OnlyTargetBanner = State
            end
        })

        local AutoRollEnabled = false

        RollBox:AddToggle("ScrambleLab_AutoRoll", {
            Text = "Auto Roll Banner",
            Default = false,
            Tooltip = "Uses your free refreshes until the target banner shows up.",
            Callback = function(State)
                AutoRollEnabled = State

                if State then
                    task.spawn(function()
                        while AutoRollEnabled do
                            pcall(rollScrambleBannerOnce, Lab.TargetBannerId)
                            task.wait(Options.ScrambleLab_AutoRollDelay.Value)
                        end
                    end)
                end
            end
        })

        RollBox:AddSlider("ScrambleLab_AutoRollDelay", {
            Text = "Roll Delay",
            Default = 1,
            Min = 0.1,
            Max = 10,
            Rounding = 1,
            Suffix = "s",
        })

        RollBox:AddButton({
            Text = "Roll Once",
            Func = function()
                task.spawn(function()
                    pcall(rollScrambleBannerOnce, Lab.TargetBannerId)
                end)
            end
        })

        local MachineBox = Tab:AddGroupbox({ Side = "Right", Name = "Laboratory Trade-In", IconName = "sparkles" })

        local AutoPlaceEnabled = false

        MachineBox:AddToggle("ScrambleLab_AutoPlace", {
            Text = "Auto Trade In Eggs",
            Default = false,
            Callback = function(State)
                AutoPlaceEnabled = State

                if State then
                    task.spawn(function()
                        while AutoPlaceEnabled do
                            pcall(placeScrambleEggsOnce)
                            task.wait(2)
                        end
                    end)
                end
            end
        })

        MachineBox:AddButton({
            Text = "Trade In Eggs Once",
            Func = function()
                task.spawn(function()
                    pcall(placeScrambleEggsOnce)
                end)
            end
        })

        local AutoClaimEnabled = false

        MachineBox:AddToggle("ScrambleLab_AutoClaim", {
            Text = "Auto Claim Lab Egg",
            Default = false,
            Callback = function(State)
                AutoClaimEnabled = State

                if State then
                    task.spawn(function()
                        while AutoClaimEnabled do
                            pcall(claimScrambleEggOnce)
                            task.wait(2)
                        end
                    end)
                end
            end
        })

        MachineBox:AddButton({
            Text = "Claim Lab Egg Once",
            Func = function()
                task.spawn(function()
                    pcall(claimScrambleEggOnce)
                end)
            end
        })

        local StateLabel = MachineBox:AddLabel({ Text = "Requirements: unknown", DoesWrap = true })

        local function refreshStateLabel()
            local state = fetchScrambleTradeInState()

            if not state or not state.Requirements then
                StateLabel:SetText("Requirements: unknown")

                return
            end

            local save = Save.Peek()
            local ownedCounts = {}

            for _, egg in pairs(save and save.EggInventory or {}) do
                if egg.Placement == nil then
                    ownedCounts[egg.AssetCategory] = (ownedCounts[egg.AssetCategory] or 0) + 1
                end
            end

            local usedCounts = {}
            local lines = {
                "Active egg: " .. tostring(state.BannerDisplayName),
                "Wanted egg: " .. tostring(Lab.TargetBannerId),
                "Free refreshes: " .. tostring(state.FreeRefreshesRemaining),
                "Pity: " .. tostring(state.PityCount) .. "/" .. tostring(state.PityThreshold),
            }

            if Lab.OnlyTargetBanner and Lab.TargetBannerId and state.BannerId ~= Lab.TargetBannerId then
                table.insert(lines, "Holding the eggs back until the wanted egg is active")
            end

            for index, category in ipairs(state.Requirements) do
                usedCounts[category] = (usedCounts[category] or 0) + 1

                local mark = (ownedCounts[category] or 0) >= usedCounts[category] and "[OK]" or "[--]"

                table.insert(lines, mark .. " " .. index .. ". " .. category)
            end

            StateLabel:SetText(table.concat(lines, "\n"))
        end

        pcall(refreshStateLabel)

        MachineBox:AddButton({
            Text = "Refresh Requirements",
            Func = function()
                task.spawn(function()
                    pcall(refreshStateLabel)
                end)
            end
        })
    end

    local function buildScrambleBossTab(Tab)
        local StatusBox = Tab:AddGroupbox({ Side = "Left", Name = "Status", IconName = "activity" })

        local StatusLabel = StatusBox:AddLabel({ Text = "Scramble Boss: unknown", DoesWrap = true })

        local function refreshStatusLabel()
            local live = Workspace:GetAttribute("Event_ScrambleBoss") == true
            local arena = findScrambleArena()
            local lines = { "Scramble Boss: " .. (live and "live" or "not running") }

            if live and arena then
                local phase = arena:GetAttribute("Phase")
                local health = arena:GetAttribute("Health")
                local maxHealth = arena:GetAttribute("MaxHealth")

                table.insert(lines, "Phase: " .. tostring(phase))

                if (phase == "Mech" or phase == "Ejecting") and health and maxHealth then
                    table.insert(lines, "Boss health: " .. math.floor(health) .. "/" .. math.floor(maxHealth))
                elseif phase == "Ball" then
                    table.insert(lines, "Core stage: " .. tostring(arena:GetAttribute("CoreStage")) .. "/3")
                elseif phase == "Human" or phase == "Final" then
                    table.insert(lines, "Hits: " .. tostring(arena:GetAttribute("HumanHits")) .. "/" .. tostring(arena:GetAttribute("HumanNeeded")))
                end
            end

            local activeHazards = 0

            for _ in pairs(ScrambleBot.Hazards) do
                activeHazards = activeHazards + 1
            end

            table.insert(lines, "In arena: " .. tostring(isInScrambleArena()))
            table.insert(lines, "Tracked attacks: " .. activeHazards)
            task.spawn(function()
                StatusLabel:SetText(table.concat(lines, "\n"))
            end)
        end

        pcall(refreshStatusLabel)

        task.spawn(function()
            while true do
                pcall(refreshStatusLabel)
                task.wait(1)
            end
        end)

        local FightBox = Tab:AddGroupbox({ Side = "Right", Name = "Boss Fight", IconName = "skull" })

        FightBox:AddLabel({
            Text = "Auto Boss Fight enters the arena and attacks the right target of each phase: drones then mech, the stunned ball core, and Dr. Scramble at the end. Turn on Auto Dodge as well so attacks get avoided. Needs a bat.",
            DoesWrap = true
        })

        local AutoFightEnabled = false

        FightBox:AddToggle("ScrambleBoss_AutoFight", {
            Text = "Auto Boss Fight",
            Default = false,
            Callback = function(State)
                AutoFightEnabled = State

                if State then
                    task.spawn(function()
                        while AutoFightEnabled do
                            pcall(scrambleBossStep)
                            task.wait(Options.ScrambleBoss_AutoFightDelay.Value)
                        end
                    end)
                end
            end
        })

        FightBox:AddSlider("ScrambleBoss_AutoFightDelay", {
            Text = "Step Delay",
            Default = 0.1,
            Min = 0.05,
            Max = 2,
            Rounding = 2,
            Suffix = "s",
        })

        FightBox:AddToggle("ScrambleBoss_Rescue", {
            Text = "Rescue Grabbed Players",
            Default = true,
            Tooltip = "Hits the mech's rescue point when a teammate is grabbed.",
            Callback = function(State)
                ScrambleBot.RescueEnabled = State
            end
        })

        FightBox:AddButton({
            Text = "Enter Arena",
            Func = function()
                task.spawn(function()
                    pcall(enterScrambleArenaOnce)
                end)
            end
        })

        FightBox:AddButton({
            Text = "Run One Step",
            Func = function()
                task.spawn(function()
                    pcall(scrambleBossStep)
                end)
            end
        })

        local DodgeBox = Tab:AddGroupbox({ Side = "Right", Name = "Dodging", IconName = "shield" })

        DodgeBox:AddLabel({
            Text = "Reads every attack the boss announces and checks it with the game's own hit math. Jumps over rings, lines, sweeps and beams, moves out of everything else, breaks free when grabbed, runs from the croc and leads the ball into the called coil.",
            DoesWrap = true
        })

        local AutoDodgeEnabled = false

        DodgeBox:AddToggle("ScrambleBoss_AutoDodge", {
            Text = "Auto Dodge",
            Default = false,
            Callback = function(State)
                AutoDodgeEnabled = State

                if State then
                    task.spawn(function()
                        while AutoDodgeEnabled do
                            pcall(scrambleDodgeStep)
                            task.wait(0.05)
                        end
                    end)
                end
            end
        })

        DodgeBox:AddSlider("ScrambleBoss_DodgeMargin", {
            Text = "Safety Margin",
            Default = 3,
            Min = 0,
            Max = 10,
            Rounding = 1,
            Suffix = " studs",
            Callback = function(Value)
                ScrambleBot.DodgeMargin = Value
            end
        })

        DodgeBox:AddSlider("ScrambleBoss_DashSpeed", {
            Text = "Dodge Speed",
            Default = 100,
            Min = 30,
            Max = 250,
            Rounding = 0,
            Suffix = " studs/s",
            Callback = function(Value)
                ScrambleBot.DashSpeed = Value
            end
        })

        trackScrambleBossEvents()
    end

    return { buildScrambleTab, buildScrambleLabTab, buildScrambleBossTab }
end)()

local function buildServerTab(Tab)
    local RejoinBox = Tab:AddGroupbox({ Side = "Left", Name = "Rejoin", IconName = "refresh-cw" })

    RejoinBox:AddLabel({
        Text = "Rejoins the exact same server you are in right now.",
        DoesWrap = true
    })

    RejoinBox:AddButton({
        Text = "Rejoin Same Server",
        Risky = true,
        Func = function()
            task.spawn(rejoinSameServer)
        end
    })

    local HopBox = Tab:AddGroupbox({ Side = "Right", Name = "Server Hop", IconName = "shuffle" })

    local SelectedHopMode = "Random"

    HopBox:AddDropdown("Server_HopMode", {
        Text = "Hop Mode",
        Values = { "Random", "Lowest Players", "Highest Players" },
        Default = 1,
        Multi = false,
        Callback = function(Selected)
            SelectedHopMode = Selected
        end
    })

    HopBox:AddButton({
        Text = "Hop Server Now",
        Risky = true,
        Func = function()
            task.spawn(function()
                hopServer(SelectedHopMode)
            end)
        end
    })

    local AutoHopEnabled = false

    HopBox:AddToggle("Server_AutoHop", {
        Text = "Auto Hop On Interval",
        Default = false,
        Callback = function(State)
            AutoHopEnabled = State

            if State then
                task.spawn(function()
                    while AutoHopEnabled do
                        task.wait(Options.Server_AutoHopInterval.Value * 60)

                        if AutoHopEnabled then
                            hopServer(SelectedHopMode)
                        end
                    end
                end)
            end
        end
    })

    HopBox:AddSlider("Server_AutoHopInterval", {
        Text = "Auto Hop Interval",
        Default = 15,
        Min = 1,
        Max = 60,
        Rounding = 0,
        Suffix = " min",
    })
end

local function buildMiscTab(Tab)
    local ClaimableBox = Tab:AddGroupbox({ Side = "Left", Name = "Index Rewards", IconName = "book-open" })

    local AutoClaimIndexEnabled = false

    ClaimableBox:AddToggle("Misc_AutoClaimIndex", {
        Text = "Auto Claim Index",
        Default = false,
        Callback = function(State)
            AutoClaimIndexEnabled = State

            if State then
                task.spawn(function()
                    while AutoClaimIndexEnabled do
                        pcall(function()
                            Remotes.Codex.AskRedeemAll:InvokeServer()
                        end)
                        task.wait(Options.Misc_AutoClaimIndexDelay.Value)
                    end
                end)
            end
        end
    })

    ClaimableBox:AddSlider("Misc_AutoClaimIndexDelay", {
        Text = "Auto Claim Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    ClaimableBox:AddButton({
        Text = "Claim Index Once",
        Func = function()
            task.spawn(function()
                pcall(function()
                    Remotes.Codex.AskRedeemAll:InvokeServer()
                end)
            end)
        end
    })

    local OfflineMoneyBox = Tab:AddGroupbox({ Side = "Left", Name = "Offline Money", IconName = "wallet" })

    local AutoClaimOfflineMoneyEnabled = false

    OfflineMoneyBox:AddToggle("Misc_AutoClaimOfflineMoney", {
        Text = "Auto Claim Offline Money",
        Default = false,
        Callback = function(State)
            AutoClaimOfflineMoneyEnabled = State

            if State then
                task.spawn(function()
                    while AutoClaimOfflineMoneyEnabled do
                        pcall(claimOfflineMoneyOnce)
                        task.wait(Options.Misc_AutoClaimOfflineMoneyDelay.Value)
                    end
                end)
            end
        end
    })

    OfflineMoneyBox:AddSlider("Misc_AutoClaimOfflineMoneyDelay", {
        Text = "Auto Claim Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    OfflineMoneyBox:AddButton({
        Text = "Claim Offline Money Once",
        Func = function()
            task.spawn(function()
                pcall(claimOfflineMoneyOnce)
            end)
        end
    })

    local FreeGiftBox = Tab:AddGroupbox({ Side = "Right", Name = "Free Gift", IconName = "gift" })

    local AutoClaimFreeGiftEnabled = false

    FreeGiftBox:AddToggle("Misc_AutoClaimFreeGift", {
        Text = "Auto Claim Free Gift",
        Default = false,
        Callback = function(State)
            AutoClaimFreeGiftEnabled = State

            if State then
                task.spawn(function()
                    while AutoClaimFreeGiftEnabled do
                        pcall(claimFreeGift)
                        task.wait(Options.Misc_AutoClaimFreeGiftDelay.Value)
                    end
                end)
            end
        end
    })

    FreeGiftBox:AddSlider("Misc_AutoClaimFreeGiftDelay", {
        Text = "Auto Claim Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    FreeGiftBox:AddButton({
        Text = "Claim Free Gift Once",
        Func = function()
            task.spawn(claimFreeGift)
        end
    })
end

local buildersByTab = {
    { Tabs.Upgrades, buildUpgradesTab, "Upgrades" },
    { Tabs.Eggs, buildEggsTab, "Eggs" },
    { Tabs.Pets, buildPetsTab, "Pets" },
    { Tabs.SellFuse, buildSellFuseTab, "Sell & Fuse" },
    { Tabs.Steal, buildStealTab, "Steal Eggs" },
    { Tabs.Combat, buildCombatTab, "Combat" },
    { Tabs.DrScramble, ScrambleTabBuilders[1], "Dr Scramble" },
    { Tabs.ScrambleLab, ScrambleTabBuilders[2], "Scramble Lab" },
    { Tabs.ScrambleBoss, ScrambleTabBuilders[3], "Scramble Boss" },
    { Tabs.Misc, buildMiscTab, "Misc" },
    { Tabs.Server, buildServerTab, "Server" },
}

for _, entry in ipairs(buildersByTab) do
    local tab, builder, name = entry[1], entry[2], entry[3]
    local ok, err = pcall(builder, tab)

    if not ok then
        warn(name .. " tab failed to build: " .. tostring(err))
    end
end

Library:OnUnload(function()
    if getgenv().CrypticStealAnEgg2 == Library then
        getgenv().CrypticStealAnEgg2 = nil
    end
end)

notify("Cryptic - Steal an Egg", "Loaded successfully.", "check-circle", 4)
