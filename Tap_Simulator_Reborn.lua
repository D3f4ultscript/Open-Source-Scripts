if getgenv().TapSimRebornLibrary then
    pcall(function()
        getgenv().TapSimRebornLibrary:Unload()
    end)
    getgenv().TapSimRebornLibrary = nil
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local libraryUrl = "https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/Obsidian_UI.lua"

local success, Library = pcall(function()
    return loadstring(game:HttpGet(libraryUrl))()
end)

if not success or not Library then
    return
end

getgenv().TapSimRebornLibrary = Library

local TapEvent = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("TapService"):WaitForChild("RE"):WaitForChild("TapRequested")
local RebirthEvent = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("RebirthService"):WaitForChild("RE"):WaitForChild("RebirthRequested")

local RebirthButtonConfig = require(ReplicatedStorage.Shared.Progression.RebirthButtonConfig)
local RebirthConfig = require(ReplicatedStorage.Shared.Progression.RebirthConfig)
local DataController = require(ReplicatedStorage.Controllers.Core.DataController)
local SkillTreeFormula = require(ReplicatedStorage.Shared.Progression.SkillTreeFormula)
local SkillTreeRequirements = require(ReplicatedStorage.Shared.Progression.SkillTreeRequirements)
local SkillBoard = require(ReplicatedStorage.Shared.Progression.SkillBoard)
local WorldConfig = require(ReplicatedStorage.Shared.Progression.WorldConfig)
local RiftIslandConfig = require(ReplicatedStorage.Shared.Progression.RiftIslandConfig)
local UnlockSkill = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("SkillTreeService"):WaitForChild("RF"):WaitForChild("Unlock")

local EggRemotes = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("EggService"):WaitForChild("RE")
local HatchResult = EggRemotes:WaitForChild("EggHatchResult")
local LaunchEggConfig = require(ReplicatedStorage.Shared.Pets.LaunchEggConfig)
local EggPricing = require(ReplicatedStorage.Shared.Pets.EggPricing)
local GamepassPerks = require(ReplicatedStorage.Shared.Monetization.GamepassPerks)
local BoostFormula = require(ReplicatedStorage.Shared.Items.BoostFormula)
local HatchRenderer = require(ReplicatedStorage.Modules.Client.Pets.HatchRenderer)
local SoundController = require(ReplicatedStorage.Controllers.Audio.SoundController)
local ClaimQuest = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("QuestService"):WaitForChild("RF"):WaitForChild("ClaimQuest")
local ClaimTapChest = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("TapChestService"):WaitForChild("RF"):WaitForChild("Claim")
local IslandTravel = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("IslandService"):WaitForChild("RF"):WaitForChild("Travel")
local MachineCraft = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("MachineService"):WaitForChild("RE"):WaitForChild("MachineCraftRequested")
local IslandConfig = require(ReplicatedStorage.Shared.Progression.IslandConfig)
local PetActionRequested = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("PetService"):WaitForChild("RE"):WaitForChild("PetActionRequested")
local PetIndexClaimAll = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("PetIndexService"):WaitForChild("RE"):WaitForChild("ClaimAllRequested")
local TapChestConfig = require(ReplicatedStorage.Shared.Game.TapChestConfig)
local IslandBreakableConfig = require(ReplicatedStorage.Shared.Game.IslandBreakableConfig)
local ShrineConfig = require(ReplicatedStorage.Shared.Game.ShrineConfig)
local DigConfig = require(ReplicatedStorage.Shared.Minigames.DigConfig)
local ShrineChoose = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("ShrineService"):WaitForChild("RF"):WaitForChild("Choose")
local DigBegin = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("DigService"):WaitForChild("RF"):WaitForChild("Begin")
local DigHit = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("DigService"):WaitForChild("RF"):WaitForChild("Hit")
local DigCancel = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("DigService"):WaitForChild("RF"):WaitForChild("Cancel")
local CollectionService = game:GetService("CollectionService")
local MachineConfig = require(ReplicatedStorage.Shared.Pets.MachineConfig)
local MachineCraftResult = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("MachineService"):WaitForChild("RE"):WaitForChild("MachineCraftResult")
local PhysicalUpgradeConfig = require(ReplicatedStorage.Shared:FindFirstChild("PhysicalUpgradeConfig", true))
local PhysicalUpgradePurchase = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("PhysicalUpgradeService"):WaitForChild("RF"):WaitForChild("Purchase")
local IslandUnlock = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("IslandService"):WaitForChild("RE"):WaitForChild("IslandUnlockRequested")
local ColosseumEvents = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("ColosseumService"):WaitForChild("RE")
local ColosseumFunctions = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("ColosseumService"):WaitForChild("RF")
local FormatNumber = require(ReplicatedStorage.Modules.Client.Common.FormatNumber)

local Toggles = Library.Toggles
local Options = Library.Options

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local BEST_AFFORDABLE = "Best Affordable"
local NEAREST_EGG = "Nearest Egg"
local QUEST_RETRY_SECONDS = 5
local MINI_CHEST_TIMEOUT = 8
local BIG_CHEST_RETRY_SECONDS = 30
local BIG_CHEST_NEAR_RETRY_SECONDS = 3
local STREAM_TIMEOUT = 3
local CHEST_LOAD_TIMEOUT = 1.5
local BREAKABLE_SPAWN_WAIT = 6
local BREAKABLE_FIGHT_TIME = 60
local BREAKABLE_RETRY_SECONDS = 15
local BREAKABLE_OTHER_PREFIX = "Island"
local GOLD_RESULT_TIMEOUT = 5
local JUMP_UPGRADE = "+1 Jump"
local DIG_GAME_TIMEOUT = 40
local DIG_BEGIN_ATTEMPTS = 3
local DIG_ISLAND = "Autumn"
local DIG_NEAR_DISTANCE = 300
local DIG_LOAD_TIMEOUT = 4
local DIG_SOFT_ERRORS = { TooSoon = true, StaleRound = true, Busy = true }
local WORLD_BUY_RETRY_SECONDS = 20
local WORLD_PORTAL_TIMEOUT = 6
local DEFENSE_TIMEOUT = 900
local DEFENSE_COOLDOWN_SECONDS = 1800
local DEFENSE_ATTACK_DELAY = 0.21
local DEFENSE_RETURN_DELAY = 2
local DEFENSE_MAX_FAILURES = 3
local DEFENSE_CRITICAL_DELAY = 4.1
local HATCH_SOUNDS = {
    Crack = true,
    Impact = true,
    HatchSpecial = true,
    HatchLegendary = true,
    HatchMythic = true,
    Victory = true,
    CelWin = true,
    Woosh = true,
    Grow = true,
    EggWin_ = true,
    EggWin2 = true,
}
local HATCH_NEAR_DISTANCE = 6
local failedSkills = {}
local questAttempts = {}
local bigChestAttempts = {}
local bigChestInfo = {}
local chestSpots = getgenv().TapSimChestPositions or {}
getgenv().TapSimChestPositions = chestSpots
local digZoneSpot = getgenv().TapSimDigZone or {}
getgenv().TapSimDigZone = digZoneSpot
local originalHatchPlay = HatchRenderer.Play
local originalSoundPlay = SoundController.Play

local function getData()
    local ok, data = pcall(function()
        return DataController:GetReplica().Data
    end)
    return ok and data or nil
end

local function formatAmount(amount)
    local formatted, text = pcall(FormatNumber.Adaptive, FormatNumber, amount)
    if formatted and type(text) == "string" then
        return text
    end
    text = string.format("%d", math.floor(amount))
    return (text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local rebirthValues = { BEST_AFFORDABLE }
local rebirthIndexByValue = {}
for index = 1, RebirthButtonConfig.MaximumLaunchOptions do
    local value = `Button {index} ({formatAmount(RebirthConfig.GetAmountFromIndex(index))}x)`
    table.insert(rebirthValues, value)
    rebirthIndexByValue[value] = index
end

local function resolveRebirthIndex(data, selected)
    local world = WorldConfig.Get(data)
    local worldKey = world ~= WorldConfig.Main and world.Key or nil
    local unlockedCount = RebirthButtonConfig.GetOptionCount(WorldConfig.GetRebirthButtons(data, world), world.Key)
    local coins = WorldConfig.GetCoins(data, world)
    local rebirths = WorldConfig.GetRebirths(data, world)

    local function affordable(index)
        local amount = RebirthConfig.GetAmountFromIndex(index)
        return RebirthConfig.GetPrice(amount, rebirths, nil, worldKey) <= coins
    end

    if selected == BEST_AFFORDABLE then
        for index = unlockedCount, 1, -1 do
            if affordable(index) then
                return index
            end
        end
        return nil
    end

    local index = math.min(rebirthIndexByValue[selected] or 1, unlockedCount)
    return affordable(index) and index or nil
end

local function findCheapestSkill(data)
    local unlocked = data.SkillTree and data.SkillTree.Unlocked or {}
    local currencies = data.Currencies or {}
    local cheapestName, cheapestPrice

    for name, node in pairs(SkillTreeFormula.Nodes) do
        local skill = node.Data
        local prerequisite = SkillBoard.Prerequisite(name)
        local canTry = not failedSkills[name]
            and unlocked[name] ~= true
            and skill.Origin ~= true
            and skill.Category ~= true
            and (prerequisite == nil or unlocked[prerequisite] == true)
            and not SkillTreeFormula.IsWithheld(data, name)
            and SkillTreeRequirements.GetLockedShop(data, skill) == nil
            and SkillTreeRequirements.GetLockedIsland(data, skill) == nil

        if canTry then
            local price = SkillTreeFormula.GetPrice(data, name)
            local balance = tonumber(currencies[SkillTreeFormula.GetCurrency(name)]) or 0
            if price <= balance and (cheapestPrice == nil or price < cheapestPrice) then
                cheapestName, cheapestPrice = name, price
            end
        end
    end

    return cheapestName
end

local eggNames = {}
for name, config in pairs(LaunchEggConfig) do
    if config.Price and config.Price > 0 then
        table.insert(eggNames, name)
    end
end
table.sort(eggNames, function(a, b)
    return LaunchEggConfig[a].Price < LaunchEggConfig[b].Price
end)

local eggValues = { NEAREST_EGG }
for _, name in ipairs(eggNames) do
    table.insert(eggValues, name)
end

local function nextTapSequence()
    local value = math.max((getgenv().TapSimTapSequence or 0) + 1, os.time() * 10)
    getgenv().TapSimTapSequence = value
    return value
end

local function getRoot()
    local character = LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function safeReturn(target)
    local root = getRoot()
    if not root or typeof(target) ~= "CFrame" then
        return
    end
    local position = target.Position
    pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, position, STREAM_TIMEOUT)

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    params.RespectCanCollide = true
    local function findGround()
        return workspace:Raycast(position + Vector3.new(0, 3, 0), Vector3.new(0, -80, 0), params)
    end

    local ground = findGround()
    local deadline = os.clock() + 2.5
    while not ground and os.clock() < deadline do
        task.wait(0.1)
        ground = findGround()
    end

    local safeY = ground and ground.Position.Y + 3.5 or position.Y + 4
    local safePosition = Vector3.new(position.X, safeY, position.Z)
    root = getRoot()
    if not root then
        return
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = CFrame.new(safePosition) * (target - position)

    task.wait(0.4)
    root = getRoot()
    if root and root.Position.Y < safePosition.Y - 15 then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = CFrame.new(safePosition + Vector3.new(0, 4, 0))
    end
end

local Worlds = {
    Targets = {},
    Islands = {},
    Attempts = {},
    Visited = {},
    WorldByIsland = {},
}

function Worlds.ServiceName(world)
    return world == WorldConfig.Main and "IslandService" or `{world.Key}IslandService`
end

function Worlds.FindConfig(world)
    if world == WorldConfig.Main then
        return IslandConfig
    end
    local key = world.Key:lower()
    for _, module in ipairs(ReplicatedStorage.Shared.Progression:GetChildren()) do
        local prefix = module:IsA("ModuleScript") and module.Name:match("^(.+)IslandConfig$")
        if prefix and key:find(prefix:lower(), 1, true) then
            local ok, config = pcall(require, module)
            if ok and type(config) == "table" and type(config.Islands) == "table" then
                return config
            end
        end
    end
    return nil
end

function Worlds.Remote(world, kind, name)
    local service = ReplicatedStorage.RemoteServices:FindFirstChild(Worlds.ServiceName(world))
    local folder = service and service:FindFirstChild(kind)
    return folder and folder:FindFirstChild(name)
end

function Worlds.Current(data)
    return data and WorldConfig.Get(data) or WorldConfig.Main
end

function Worlds.Discover()
    local worldList = {}
    for _, world in pairs(WorldConfig.Worlds) do
        table.insert(worldList, world)
    end
    table.sort(worldList, function(a, b)
        return (a.Order or 0) < (b.Order or 0)
    end)

    for _, world in ipairs(worldList) do
        local isMain = world == WorldConfig.Main
        local config = Worlds.FindConfig(world)
        local islands = config and config.Islands or {}
        local names = {}
        for name in pairs(islands) do
            table.insert(names, name)
        end
        table.sort(names, function(a, b)
            return (islands[a].Order or 0) < (islands[b].Order or 0)
        end)

        table.insert(Worlds.Targets, {
            Name = "Spawn",
            Label = isMain and "Spawn" or `{world.Name} Spawn`,
            World = world.Key,
        })
        for index, name in ipairs(names) do
            local entry = {
                Name = name,
                Label = isMain and name or `{world.Name}: {name}`,
                Price = islands[name].Price,
                PortalName = islands[name].PortalName,
                Previous = names[index - 1] or "Spawn",
                World = world.Key,
                Config = config,
            }
            Worlds.WorldByIsland[name] = world.Key
            table.insert(Worlds.Islands, entry)
            table.insert(Worlds.Targets, entry)
        end
        if isMain and IslandConfig.EventIslands and IslandConfig.EventIslands.Halloween then
            table.insert(Worlds.Targets, { Name = "Halloween", Label = "Halloween", World = world.Key })
        end
    end
end

Worlds.Discover()

function Worlds.NextLocked(data)
    local key = Worlds.Current(data).Key
    for _, entry in ipairs(Worlds.Islands) do
        if entry.World == key and data.Progression.UnlockedIslands[entry.Name] ~= true then
            return entry
        end
    end
    return nil
end

function Worlds.NextText(data)
    local world = Worlds.Current(data)
    local entry = Worlds.NextLocked(data)
    return entry and `Next: {entry.Name} ({formatAmount(entry.Price or 0)} {world.CoinName})` or `All {world.Name} islands unlocked`
end

function Worlds.Travel(name, worldKey)
    local current = Worlds.Current(getData())
    local target = worldKey and WorldConfig.GetByKey(worldKey) or current
    local remote = Worlds.Remote(target, "RF", "Travel")
    if not remote then
        return nil
    end
    local ok, result = pcall(remote.InvokeServer, remote, { Island = name, Source = target == current and "Portal" or "Menu" })
    return ok and type(result) == "table" and result or nil
end

function Worlds.PurchaseOther(entry, data)
    local world = WorldConfig.GetByKey(entry.World)
    local config = entry.Config
    local unlock = Worlds.Remote(world, "RE", "IslandUnlockRequested")
    local root = getRoot()
    if not unlock or not config or not root then
        return
    end

    local function findPortal()
        local ok, portal = pcall(function()
            local hub = config.Find and config.HubPath and config.Find(config.HubPath)
            local model = hub and hub:FindFirstChild(entry.PortalName or entry.Name)
            if not model and config.Find and config.NextFolder then
                local folder = config.Find({ config.NextFolder })
                model = folder and folder:FindFirstChild(entry.Name)
            end
            return model and model:FindFirstChild("Portal")
        end)
        return ok and portal or nil
    end

    local origin = root.CFrame
    local portal = findPortal()
    local deadline = os.clock() + WORLD_PORTAL_TIMEOUT
    while not portal and os.clock() < deadline and not Library.Unloaded do
        task.wait(0.25)
        portal = findPortal()
    end

    root = getRoot()
    if portal and root then
        pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, portal.Position, STREAM_TIMEOUT)
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = portal.CFrame
        task.wait(1.5)
        pcall(unlock.FireServer, unlock, { Action = "Recheck", Island = entry.Name })
        task.wait(0.5)
        pcall(unlock.FireServer, unlock, { Action = "Purchase", Island = entry.Name })
        task.wait(1.5)
    end

    if getRoot() then
        safeReturn(origin)
    end
end

function Worlds.Purchase(entry, data)
    if entry.World ~= WorldConfig.Main.Key then
        Worlds.PurchaseOther(entry, data)
        return
    end

    local root = getRoot()
    if not root then
        return
    end

    local origin = root.CFrame
    local home = data.Progression.Island or "Spawn"
    Worlds.Travel(entry.Previous)

    local portal
    local deadline = os.clock() + WORLD_PORTAL_TIMEOUT
    repeat
        task.wait(0.25)
        local nextPortals = workspace:FindFirstChild("NextPortals")
        local model = nextPortals and nextPortals:FindFirstChild(entry.Name)
        portal = model and model:FindFirstChild("Portal")
    until portal or os.clock() >= deadline

    root = getRoot()
    if portal and root then
        root.CFrame = portal.CFrame
        task.wait(1.5)
        pcall(IslandUnlock.FireServer, IslandUnlock, { Action = "Recheck", Island = entry.Name })
        task.wait(0.5)
        pcall(IslandUnlock.FireServer, IslandUnlock, { Action = "Purchase", Island = entry.Name })
        task.wait(1.5)
    end

    Worlds.Travel(home)
    task.wait(1)
    root = getRoot()
    if root then
        safeReturn(origin)
    end
end

function Worlds.BuyNext(data, visitOnly)
    local entry = Worlds.NextLocked(data)
    local entryKey = entry and `{entry.World}:{entry.Name}`
    local retryAt = entry and Worlds.Attempts[entryKey]
    if not entry or (retryAt and os.clock() < retryAt) then
        return false
    end
    local affordable = WorldConfig.GetCoins(data, WorldConfig.GetByKey(entry.World)) >= (entry.Price or math.huge)
    if not affordable and not (visitOnly and not Worlds.Visited[entryKey]) then
        return false
    end
    Worlds.Visited[entryKey] = true
    Worlds.Attempts[entryKey] = os.clock() + WORLD_BUY_RETRY_SECONDS
    Worlds.Purchase(entry, data)
    return true
end

function Worlds.Teleport(target)
    local answer = Worlds.Travel(target.Name, target.World)
    if answer and answer.Success == true then
        return
    end
    Library:Notify(`{target.Label}: {answer and answer.Reason or "Teleport failed"}`, 4)
end

local function getMaxHatchAmount(data)
    local hasEightEggs = GamepassPerks.Has(data, "x8Egg") or BoostFormula.HasType(data, "OctoHatch")
    return hasEightEggs and 8 or 3
end

local HATCH_AMOUNTS = { 8, 3, 1 }

local function resolveHatchAmount(data, egg)
    local config = LaunchEggConfig[egg]
    if not config then
        return nil
    end
    local limit = getMaxHatchAmount(data)
    for _, amount in ipairs(HATCH_AMOUNTS) do
        if amount <= limit and EggPricing.GetTotal(data, egg, config.Price, amount) <= WorldConfig.GetCoins(data, WorldConfig.ForEgg(config)) then
            return amount
        end
    end
    return nil
end

getgenv().TapSimEggPositions = getgenv().TapSimEggPositions or {}

local function getEggPosition(name)
    local eggs = workspace:FindFirstChild("Eggs")
    local egg = eggs and eggs:FindFirstChild(name)
    if egg then
        getgenv().TapSimEggPositions[name] = egg:GetPivot().Position
    end
    return getgenv().TapSimEggPositions[name]
end

local function resolveHatchEgg(data, selected)
    local unlocked = data.Eggs and data.Eggs.Unlocked or {}

    local function canHatch(name)
        return LaunchEggConfig[name] ~= nil and unlocked[name] == true
    end

    if selected ~= NEAREST_EGG then
        return canHatch(selected) and selected or nil
    end

    local root = getRoot()
    if not root then
        return nil
    end

    local nearestName, nearestDistance
    for _, name in ipairs(eggNames) do
        local position = unlocked[name] == true and getEggPosition(name)
        local distance = position and (root.Position - position).Magnitude
        if distance and (nearestDistance == nil or distance < nearestDistance) then
            nearestName, nearestDistance = name, distance
        end
    end
    return nearestName and canHatch(nearestName) and nearestName or nil
end

local function getBigChestReadyAt(islandName)
    local config = TapChestConfig.ForIsland(islandName)
    local data = getData()
    if not config or not data then
        return nil
    end
    local ok, readyAt = pcall(TapChestConfig.GetReadyAt, data, config.Id)
    return ok and tonumber(readyAt) or 0
end

function Worlds.UpdateChestStatus()
    local now = os.time()
    local mini = 0
    for _, child in ipairs(workspace:GetChildren()) do
        if child.Name == "ClickerChest" then
            mini += 1
        end
    end
    Worlds.MiniLabel:SetText(`Mini chests: {mini} spawned`)

    local total, ready, soonest, soonestIsland = 0, 0, nil, nil
    local islands = workspace:FindFirstChild("Ts2Islands")
    for _, island in ipairs(islands and islands:GetChildren() or {}) do
        local readyAt = getBigChestReadyAt(island.Name)
        if readyAt then
            total += 1
            if readyAt <= now then
                ready += 1
            elseif not soonest or readyAt < soonest then
                soonest, soonestIsland = readyAt, island.Name
            end
        end
    end
    local text = `Big chests: {ready}/{total} ready`
    if soonest then
        local remaining = soonest - now
        text ..= ` | next: {soonestIsland} in {math.floor(remaining / 60)}m {remaining % 60}s`
    end
    Worlds.BigLabel:SetText(text)
end

local Go = {}

Go.HalloweenCenter = Vector3.new(-1750, -500, -2020)
Go.HalloweenRadius = 700

function Go.CurrentIsland()
    local root = getRoot()
    if root and (root.Position - Go.HalloweenCenter).Magnitude <= Go.HalloweenRadius then
        return "Halloween"
    end
    local data = getData()
    return data and data.Progression.Island
end

function Go.WaitForIsland(name, timeout)
    local deadline = os.clock() + timeout
    repeat
        if Go.CurrentIsland() == name then
            return true
        end
        task.wait(0.25)
    until os.clock() >= deadline
    return false
end

function Go.Back(session)
    if session.Home and Go.CurrentIsland() ~= session.Home then
        Worlds.Travel(session.Home)
        Go.WaitForIsland(session.Home, 8)
        task.wait(0.5)
    end
    local root = getRoot()
    if root then
        safeReturn(session.Origin)
    end
end

function Go.Place(position, lift)
    local root = getRoot()
    if not root then
        return false
    end
    pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, position, STREAM_TIMEOUT)

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    params.RespectCanCollide = true
    local function findGround()
        return workspace:Raycast(position + Vector3.new(0, 3, 0), Vector3.new(0, -80, 0), params)
    end

    local ground = findGround()
    local deadline = os.clock() + 4
    while not ground and os.clock() < deadline and not Library.Unloaded do
        task.wait(0.15)
        ground = findGround()
    end
    if not ground then
        return false
    end

    root = getRoot()
    if not root then
        return false
    end
    local spot = Vector3.new(position.X, ground.Position.Y + (lift or 3.5), position.Z)
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = CFrame.new(spot)
    Go.Anchor = spot

    task.wait(0.35)
    root = getRoot()
    if root and root.Position.Y < spot.Y - 8 then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = CFrame.new(spot + Vector3.new(0, 4, 0))
    end
    return true
end

function Go.To(island, findTarget)
    local data = getData()
    local root = getRoot()
    if not data or not root then
        return nil
    end

    local session = { Home = Go.CurrentIsland(), Origin = root.CFrame }
    if island and island ~= session.Home then
        Worlds.Travel(island)
        if not Go.WaitForIsland(island, 8) then
            Go.Back(session)
            return nil
        end
        task.wait(0.5)
    end

    if findTarget then
        local target
        local deadline = os.clock() + 5
        repeat
            target = findTarget()
            if not target then
                task.wait(0.25)
            end
        until target or os.clock() >= deadline
        root = getRoot()
        if not target or not root then
            Go.Back(session)
            return nil
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = (typeof(target) == "CFrame" and target or target:GetPivot()) * CFrame.new(0, 4, 0)
        task.wait(0.5)
    end
    return session
end

local function breakMiniChest(chest, isActive)
    local root = getRoot()
    if not root then
        return
    end
    local origin = root.CFrame

    local deadline = os.clock() + MINI_CHEST_TIMEOUT
    while chest.Parent and os.clock() < deadline and isActive() and not Library.Unloaded do
        root = getRoot()
        if not root then
            return
        end
        root.CFrame = CFrame.new(chest:GetPivot().Position + Vector3.new(0, 3, 6))
        local tapSequence = nextTapSequence()
        pcall(TapEvent.FireServer, TapEvent, {
            Auto = false,
            ClientSequence = tapSequence,
        })
        task.wait(0.1)
    end

    root = getRoot()
    if root then
        safeReturn(origin)
    end
end

local function normalizeName(name)
    return (tostring(name):gsub("%s", ""):lower())
end

local function streamAround(position)
    pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, position, STREAM_TIMEOUT)
end

local function getSpotPosition(key)
    local folder = workspace:FindFirstChild("IslandBreakableSpots")
    local position = folder and folder:GetAttribute(key)
    return typeof(position) == "Vector3" and position or nil
end

local function getIslandPosition(islandName)
    local wanted = normalizeName(islandName)
    for key, spot in pairs(IslandBreakableConfig.Spots) do
        if normalizeName(key) == wanted or normalizeName(spot.Island) == wanted then
            return getSpotPosition(key)
        end
    end
    return nil
end

local function getChestPosition(chest)
    local front = chest:GetAttribute("TapChestFront")
    if typeof(front) == "CFrame" then
        return front.Position
    end
    return chest:GetBoundingBox().Position
end

local function findBigChest(island, root)
    local chest = island:FindFirstChild("TapChest")
    if not chest then
        local position = chestSpots[island.Name] or getIslandPosition(island.Name)
        if not position then
            return nil
        end
        if not Go.Place(position, 4) then
            return nil
        end
        local deadline = os.clock() + CHEST_LOAD_TIMEOUT
        repeat
            task.wait(0.25)
            chest = island:FindFirstChild("TapChest")
        until chest or os.clock() >= deadline
    end
    if chest then
        chestSpots[island.Name] = getChestPosition(chest)
    end
    return chest
end

local function claimBigChests()
    local islands = workspace:FindFirstChild("Ts2Islands")
    if not islands then
        return
    end

    for _, island in ipairs(islands:GetChildren()) do
        local root = getRoot()
        local searchKey = `search {island.Name}`
        local searchAt = bigChestAttempts[searchKey]
        local loaded = island:FindFirstChild("TapChest")
        if root and (getBigChestReadyAt(island.Name) or math.huge) <= os.time() and (loaded or not searchAt or os.clock() >= searchAt) then
            local origin = root.CFrame
            local chest = findBigChest(island, root)
            local chestId = chest and chest:GetAttribute("TapChestId")
            local retryAt = chestId and bigChestAttempts[chestId]
            if not chestId then
                bigChestAttempts[searchKey] = os.clock() + BIG_CHEST_RETRY_SECONDS
            elseif not retryAt or os.clock() >= retryAt then
                root = getRoot()
                if root then
                    root.CFrame = CFrame.new(getChestPosition(chest) + Vector3.new(0, 3, 6))
                end
                task.wait(0.2)

                local ok, result = pcall(ClaimTapChest.InvokeServer, ClaimTapChest, chestId)
                local tooFar = ok and type(result) == "table" and result.Success ~= true
                    and tostring(result.Reason):lower():find("closer") ~= nil
                local readyIn = ok and type(result) == "table" and tonumber(result.ReadyAt) and result.ReadyAt - os.time() or 0
                bigChestInfo[chestId] = {
                    Island = island.Name,
                    ReadyAt = readyIn > 0 and os.time() + readyIn or nil,
                }
                local wait = tooFar and BIG_CHEST_NEAR_RETRY_SECONDS or math.max(BIG_CHEST_RETRY_SECONDS, readyIn)
                bigChestAttempts[chestId] = os.clock() + wait
            end

            root = getRoot()
            if root and (root.Position - origin.Position).Magnitude > 1 then
                safeReturn(origin)
            end
        end
    end
end

local function claimMiniChests(isActive)
    local chests = {}
    for _, child in ipairs(workspace:GetChildren()) do
        if child.Name == "ClickerChest" then
            table.insert(chests, child)
        end
    end
    for _, chest in ipairs(chests) do
        if chest.Parent and isActive() and not Library.Unloaded then
            breakMiniChest(chest, isActive)
        end
    end
end

local Breakables = {
    Broken = 0,
    Attempts = {},
    Text = "idle",
    Label = nil,
}

function Breakables.SetText(text)
    Breakables.Text = text
    if Breakables.Label then
        Breakables.Label:SetText(`Breakables: {Breakables.Broken} broken | {text}`)
    end
end

function Breakables.Find(matches)
    local targets = {}
    local folder = workspace:FindFirstChild("Breakables")
    for _, model in ipairs(folder and folder:GetChildren() or {}) do
        local typeId = model:GetAttribute("BreakableType")
        local owner = model:GetAttribute("BreakableOwner")
        local alive = model:GetAttribute("BreakableBroken") ~= true and model:GetAttribute("BreakableDespawned") ~= true
        if alive and type(typeId) == "string" and (owner == nil or owner == LocalPlayer.UserId) and matches(typeId) then
            table.insert(targets, model)
        end
    end
    return targets
end

function Breakables.NextSpot(data, from)
    local now = workspace:GetServerTimeNow()
    local bestKey, bestSpot, bestPosition, bestDistance
    for key, spot in pairs(IslandBreakableConfig.Spots) do
        local retryAt = Breakables.Attempts[key]
        local position = getSpotPosition(key)
        local unlockedOk, unlocked = pcall(IslandBreakableConfig.IsUnlocked, data, spot)
        local readyOk, readyAt = pcall(IslandBreakableConfig.GetReadyAt, data, spot.Id)
        local ready = readyOk and (tonumber(readyAt) or 0) <= now
        if position and unlockedOk and unlocked and ready and (not retryAt or os.clock() >= retryAt) then
            local distance = (position - from).Magnitude
            if not bestDistance or distance < bestDistance then
                bestKey, bestSpot, bestPosition, bestDistance = key, spot, position, distance
            end
        end
    end
    return bestKey, bestSpot, bestPosition
end

local function isIslandTarget(typeId)
    return typeId:sub(1, #BREAKABLE_OTHER_PREFIX) == BREAKABLE_OTHER_PREFIX
end

function Breakables.Fight(matches, isActive)
    local targets = Breakables.Find(matches)
    local deadline = os.clock() + BREAKABLE_FIGHT_TIME
    while #targets > 0 and os.clock() < deadline and isActive() and not Library.Unloaded do
        Breakables.SetText(`breaking {#targets}`)
        for _, target in ipairs(targets) do
            if target.Parent and isActive() then
                breakMiniChest(target, isActive)
                if not target.Parent or target:GetAttribute("BreakableBroken") == true then
                    Breakables.Broken += 1
                end
            end
        end
        task.wait(0.3)
        targets = Breakables.Find(matches)
    end
end

local function breakIslandBreakables(isActive)
    local data = getData()
    local root = getRoot()
    if not data or not root then
        return
    end

    if #Breakables.Find(isIslandTarget) > 0 then
        local home = root.CFrame
        Breakables.Fight(isIslandTarget, isActive)
        root = getRoot()
        if root then
            safeReturn(home)
        end
        return
    end

    local key, spot, position = Breakables.NextSpot(data, root.Position)
    if not key then
        Breakables.SetText("waiting for cooldowns")
        return
    end

    local function isSpotType(typeId)
        return typeId == spot.Type
    end

    Breakables.Attempts[key] = os.clock() + BREAKABLE_RETRY_SECONDS
    Breakables.SetText(`going to {spot.Title}`)
    local origin = root.CFrame
    if not Go.Place(position, 4) then
        Breakables.SetText(`{spot.Title} area not loaded`)
        return
    end

    local targets = Breakables.Find(isSpotType)
    local deadline = os.clock() + BREAKABLE_SPAWN_WAIT
    while #targets == 0 and os.clock() < deadline and isActive() and not Library.Unloaded do
        task.wait(0.5)
        targets = Breakables.Find(isSpotType)
    end

    if #targets > 0 then
        Breakables.Fight(isSpotType, isActive)
        Breakables.Attempts[key] = os.clock() + 2
    else
        Breakables.SetText(`{spot.Title} did not spawn`)
    end

    root = getRoot()
    if root then
        safeReturn(origin)
    end
end

local function breakLooseBreakables(isActive)
    local function isLoose(typeId)
        return typeId:sub(1, #BREAKABLE_OTHER_PREFIX) ~= BREAKABLE_OTHER_PREFIX
    end
    if #Breakables.Find(isLoose) == 0 then
        return
    end
    local root = getRoot()
    local origin = root and root.CFrame
    Breakables.Fight(isLoose, isActive)
    root = getRoot()
    if root and origin then
        safeReturn(origin)
    end
end

local MACHINE_MODEL_NAMES = {
    Golden = { "GoldenMachine" },
    Diamond = { "DiamondMachine" },
    Shiny = { "RainbowMachine", "ShinyMachine" },
    Enchant = { "Enchant" },
}
local MACHINE_NEAR_DISTANCE = 40
local MACHINE_HIDE_GUIS = { CraftingRoll = true, Golden = true, Diamond = true, Shiny = true, Rainbow = true }
local machineSpots = getgenv().TapSimMachinePositions or {}
getgenv().TapSimMachinePositions = machineSpots
machineSpots.Enchant = machineSpots.Enchant or Vector3.new(127.14, 7687.35, -1802.73)
machineSpots.Shiny = machineSpots.Shiny or Vector3.new(-106.9, 11104.24, -2021.28)
machineSpots.Diamond = machineSpots.Diamond or Vector3.new(-193.06, 5451.34, -2005.18)
machineSpots.Golden = machineSpots.Golden or Vector3.new(-147.5, 5451.9, -2049.24)

local Machines = {
    SearchCooldown = 120,
    HoldSeconds = 2,
    HoldUntil = 0,
    FullLatch = false,
    Probes = {},
    WorkAt = 0,
    WorkResult = false,
    Origin = nil,
    Hidden = {},
    SearchedAt = {},
}

function Machines.Equipped(data)
    local set = {}
    local equipped = data.Pets and data.Pets.Equipped
    for _, id in pairs(type(equipped) == "table" and equipped or {}) do
        set[id] = true
    end
    return set
end

function Machines.Hold(seconds)
    Machines.HoldUntil = math.max(Machines.HoldUntil, os.clock() + seconds)
end

function Machines.HasWork()
    if os.clock() - Machines.WorkAt < 0.8 then
        return Machines.WorkResult
    end
    Machines.WorkAt = os.clock()
    local data = getData()
    if not data then
        Machines.WorkResult = false
        return false
    end
    local result = false
    for _, probe in ipairs(Machines.Probes) do
        local ok, hasWork = pcall(probe, data)
        if ok and hasWork then
            result = true
            break
        end
    end
    if not result then
        Machines.FullLatch = false
        Machines.Anchor = nil
    end
    Machines.WorkResult = result
    return result
end

function Machines.Away()
    if Machines.Busy == true then
        return true
    end
    if Machines.HasWork() then
        Machines.Hold(Machines.HoldSeconds)
        return true
    end
    return os.clock() < Machines.HoldUntil
end

function Machines.Run(callback, ...)
    while Machines.Busy and not Library.Unloaded do
        task.wait(0.05)
    end
    Machines.Busy = true
    local results = table.pack(pcall(callback, ...))
    Machines.Busy = false
    return table.unpack(results, 1, results.n)
end

function Machines.FindModel(machine)
    local islands = workspace:FindFirstChild("Ts2Islands")
    for _, name in ipairs(MACHINE_MODEL_NAMES[machine] or {}) do
        local model = workspace:FindFirstChild(name)
        if model then
            return model
        end
        for _, island in ipairs(islands and islands:GetChildren() or {}) do
            model = island:FindFirstChild(name, true)
            if model then
                return model
            end
        end
    end
    return nil
end

function Machines.PositionOf(model)
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") and CollectionService:HasTag(part, "InteractionPoint") then
            return part.Position
        end
    end
    local ok, position = pcall(function()
        return model:GetBoundingBox().Position
    end)
    return ok and position or model:GetPivot().Position
end

function Machines.Locate(machine)
    local model = Machines.FindModel(machine)
    if model then
        machineSpots[machine] = Machines.PositionOf(model)
        return machineSpots[machine]
    end
    if machineSpots[machine] then
        return machineSpots[machine]
    end
    local searchedAt = Machines.SearchedAt[machine]
    if searchedAt and os.clock() - searchedAt < Machines.SearchCooldown then
        return nil
    end
    Machines.SearchedAt[machine] = os.clock()
    for key in pairs(IslandBreakableConfig.Spots) do
        local position = getSpotPosition(key)
        if position then
            streamAround(position)
            model = Machines.FindModel(machine)
            if model then
                machineSpots[machine] = Machines.PositionOf(model)
                return machineSpots[machine]
            end
        end
    end
    return nil
end

function Machines.GoTo(machine)
    local root = getRoot()
    local position = root and Machines.Locate(machine)
    if not position then
        return false
    end
    if (root.Position - position).Magnitude > MACHINE_NEAR_DISTANCE then
        Machines.Origin = Machines.Origin or root.CFrame
        if not Go.Place(position + Vector3.new(0, 0, 8), 3.5) then
            return false
        end
        Machines.Anchor = Go.Anchor
    end
    return true
end

function Machines.Guard()
    local anchor = Machines.Anchor
    local root = getRoot()
    if anchor and root and root.Position.Y < anchor.Y - 25 then
        Go.Place(anchor, 3.5)
    end
end

function Machines.ReturnHome()
    local origin = Machines.Origin
    Machines.Origin = nil
    Machines.Anchor = nil
    if not origin or not getRoot() then
        return
    end
    for _ = 1, 3 do
        pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, origin.Position, 8)
        safeReturn(origin)
        local root = getRoot()
        if root and (root.Position - origin.Position).Magnitude < 40 then
            return
        end
        task.wait(1)
    end
end

function Machines.HideObject(object)
    if Machines.Hidden[object] then
        return
    end
    local state = { Visible = object.Visible }
    state.Connection = object:GetPropertyChangedSignal("Visible"):Connect(function()
        if object.Visible then
            object.Visible = false
        end
    end)
    Machines.Hidden[object] = state
    object.Visible = false
end

function Machines.SetHidden(hidden)
    for object, state in pairs(Machines.Hidden) do
        if not hidden or not object.Parent then
            state.Connection:Disconnect()
            if object.Parent then
                object.Visible = state.Visible
            end
            Machines.Hidden[object] = nil
        end
    end
    if not hidden then
        if Machines.TabsConnection then
            Machines.TabsConnection:Disconnect()
            Machines.TabsConnection = nil
        end
        return
    end

    local tabs = LocalPlayer.PlayerGui:FindFirstChild("Tabs")
    if not tabs then
        return
    end
    if not Machines.TabsConnection then
        Machines.TabsConnection = tabs.ChildAdded:Connect(function()
            task.defer(Machines.SetHidden, true)
        end)
    end
    for name in pairs(MACHINE_HIDE_GUIS) do
        local gui = tabs:FindFirstChild(name)
        for _, child in ipairs(gui and gui:GetChildren() or {}) do
            if child:IsA("GuiObject") then
                Machines.HideObject(child)
            end
        end
    end
end

local anyCrafterOn

local Crafter = {}
Crafter.__index = Crafter

local CRAFT_SORT_MODES = { "Lowest Power", "Highest Power", "Lowest Level", "Highest Level", "Lowest Weight", "Highest Weight", "Name" }
local CLAIM_RETRY_SECONDS = 10
local START_WAIT_SECONDS = 3

local function countEntries(list)
    local count = 0
    for _ in pairs(list) do
        count += 1
    end
    return count
end

local function formatDuration(seconds)
    if seconds >= 3600 then
        return string.format("%.1fh", seconds / 3600)
    elseif seconds >= 60 then
        return string.format("%dm", math.floor(seconds / 60))
    end
    return `{seconds}s`
end

function Crafter.new(machine, title, prefix)
    local config = MachineConfig[machine]
    local timed = config.Durations ~= nil
    local self = setmetatable({
        Machine = machine,
        Title = title,
        Prefix = prefix,
        Config = config,
        Timed = timed,
        MinPets = timed and (config.MinPets or 1) or 1,
        MaxPets = countEntries(timed and config.Durations or config.Chances),
        Crafted = 0,
        Failures = 0,
        PausedUntil = 0,
        Result = nil,
        StatusLabel = nil,
        Syncing = false,
        Signature = nil,
        Selected = {},
        KeyByLabel = {},
        ClaimAttempts = {},
        ClaimTries = {},
    }, Crafter)

    local lines = {}
    if timed then
        for count, seconds in pairs(config.Durations) do
            lines[count] = `{count} pets = {formatDuration(seconds)}`
        end
    else
        for count, chance in pairs(config.Chances) do
            lines[count] = `{count} = {chance}%`
        end
    end
    self.InfoText = table.concat(lines, ", ")
    return self
end

function Crafter:Name(suffix)
    return self.Prefix .. suffix
end

function Crafter:Toggle(suffix)
    return Toggles[self.Prefix .. suffix]
end

function Crafter:Option(suffix)
    return Options[self.Prefix .. suffix]
end

function Crafter.Enchants(pet)
    local enchants = pet.Enchants or pet.Enchant
    if type(enchants) ~= "table" then
        return enchants and tostring(enchants) or nil
    end
    local names = {}
    for key, value in pairs(enchants) do
        local name = type(key) == "number" and (type(value) == "table" and value.Name or value) or key
        table.insert(names, tostring(name))
    end
    table.sort(names)
    return #names > 0 and table.concat(names, ", ") or nil
end

function Crafter:CraftCount()
    return math.clamp(self:Option("PetCount").Value, self.MinPets, self.MaxPets)
end

function Crafter:Key(pet)
    local parts = { tostring(pet.Name) }
    if self:Toggle("ShowType").Value then
        table.insert(parts, tostring(pet.Tier))
    end
    if self:Toggle("ShowLevel").Value then
        table.insert(parts, `Lv {pet.Level or 1}`)
    end
    if self:Toggle("ShowEnchants").Value then
        if pet.Mutation then
            table.insert(parts, tostring(pet.Mutation))
        end
        if pet.Affinity then
            table.insert(parts, tostring(pet.Affinity))
        end
        local enchants = Crafter.Enchants(pet)
        if enchants then
            table.insert(parts, enchants)
        end
    end
    if pet.Locked then
        table.insert(parts, "Locked")
    end
    if pet.Equip then
        table.insert(parts, "Equipped")
    end
    return table.concat(parts, " | ")
end

function Crafter:GetGroups(data)
    local groups, list = {}, {}
    local skipProtected = self:Toggle("SkipProtected").Value
    local equipped = Machines.Equipped(data)
    for id, pet in pairs(data.Pets and data.Pets.Owned or {}) do
        if type(pet) == "table" and pet.Tier == self.Config.SourceTier and pet.Frozen == nil then
            local isEquipped = pet.Equip == true or equipped[pet.Id or id] == true
            if not (skipProtected and (isEquipped or pet.Locked == true or pet.Mutation ~= nil)) then
                local key = self:Key(pet)
                local group = groups[key]
                if not group then
                    group = { Key = key, Entries = {} }
                    groups[key] = group
                    table.insert(list, group)
                end
                table.insert(group.Entries, { Id = pet.Id or id, Pet = pet })
            end
        end
    end
    table.sort(list, function(a, b)
        return a.Key < b.Key
    end)
    return list
end

function Crafter:Sort(entries)
    local mode = self:Option("SortBy").Value
    local function key(entry)
        local pet = entry.Pet
        if mode == "Lowest Power" then
            return pet.Power or 0
        elseif mode == "Highest Power" then
            return -(pet.Power or 0)
        elseif mode == "Lowest Level" then
            return pet.Level or 0
        elseif mode == "Highest Level" then
            return -(pet.Level or 0)
        elseif mode == "Lowest Weight" then
            return pet.Weight or 0
        elseif mode == "Highest Weight" then
            return -(pet.Weight or 0)
        end
        return 0
    end
    table.sort(entries, function(a, b)
        if mode == "Name" then
            if a.Pet.Name ~= b.Pet.Name then
                return tostring(a.Pet.Name) < tostring(b.Pet.Name)
            end
        else
            local keyA, keyB = key(a), key(b)
            if keyA ~= keyB then
                return keyA < keyB
            end
        end
        return tostring(a.Id) < tostring(b.Id)
    end)
end

function Crafter:Pick(data, ignoreSelection)
    local count = self:CraftCount()
    local pool = {}
    local useAll = ignoreSelection or Crafter.OnlyWhenFull()
    for _, group in ipairs(self:GetGroups(data)) do
        if useAll or self.Selected[group.Key] then
            for _, entry in ipairs(group.Entries) do
                table.insert(pool, entry)
            end
        end
    end
    do
        local byName = {}
        local bestName
        for _, entry in ipairs(pool) do
            local name = tostring(entry.Pet.Name)
            byName[name] = byName[name] or {}
            table.insert(byName[name], entry)
            if not bestName or #byName[name] > #byName[bestName] then
                bestName = name
            end
        end
        pool = bestName and byName[bestName] or {}
        if self.Timed then
            count = math.min(count, #pool)
        end
        if count < self.MinPets then
            return nil
        end
    end
    if #pool < count then
        return nil
    end
    self:Sort(pool)
    local ids = {}
    for index = 1, count do
        ids[index] = pool[index].Id
    end
    return ids
end

function Crafter.EndOf(entry)
    if type(entry) ~= "table" then
        return nil
    end
    return tonumber(entry.EndTime or entry.ReadyAt or entry.FinishAt or entry.EndsAt)
end

function Crafter:QueueInfo(data)
    local queued, ready, nextIn = 0, 0, nil
    local now = os.time()
    for _, entry in pairs(self:GetQueue(data)) do
        queued += 1
        local endsAt = Crafter.EndOf(entry)
        if endsAt and endsAt > now then
            nextIn = math.min(nextIn or math.huge, endsAt - now)
        else
            ready += 1
        end
    end
    return queued, ready, nextIn
end

function Crafter:UpdateStatus(queued, note)
    if not self.StatusLabel then
        return
    end
    if self.Timed then
        local data = getData()
        local count, ready, nextIn = self:QueueInfo(data or { Machines = {} })
        local nextText = nextIn and ` | next in {formatDuration(nextIn)}` or ""
        self.StatusLabel:SetText(`Started: {self.Crafted} | Pods: {count}/{self.Config.MaxQueue} | Ready: {ready}{nextText}`)
    else
        self.StatusLabel:SetText(note and `Crafted: {self.Crafted} | {note}` or `Crafted: {self.Crafted}`)
    end
end

function Crafter:GetQueue(data)
    local machine = data.Machines and data.Machines[self.Machine]
    return machine and machine.Queue or {}
end

function Crafter:Fire(request)
    self.Result = nil
    pcall(MachineCraft.FireServer, MachineCraft, request)
end

function Crafter:BuildRequest(data)
    local craftAll = Toggles[self:Name("CraftAll")]
    if craftAll and craftAll.Value then
        return { Action = "CraftAll", Machine = self.Machine }
    end
    local petIds = self:Pick(data)
    return petIds and { Action = "Craft", Machine = self.Machine, PetIds = petIds }
end

function Crafter:CraftNow(request)
    self:Fire(request)
    local deadline = os.clock() + GOLD_RESULT_TIMEOUT
    while self.Result == nil and os.clock() < deadline and not Library.Unloaded do
        task.wait()
    end

    local result = self.Result
    if result ~= nil and not (type(result) == "table" and result.Success == false) then
        self.Crafted += 1
        self:Succeed()
        self:UpdateStatus()
    else
        self:Fail()
    end
end

function Crafter:Succeed()
    self.Failures = 0
end

function Crafter:Fail()
    self.Failures += 1
    if self.Failures >= 3 then
        self.Failures = 0
        self.PausedUntil = os.clock() + 20
    end
end

function Crafter:ClaimableCount(data)
    local count = 0
    local now = os.clock()
    for key, entry in pairs(self:GetQueue(data)) do
        local isTable = type(entry) == "table"
        local id = type(key) == "string" and key or isTable and (entry.CraftId or entry.Id) or (type(entry) == "string" and entry) or key
        local readyAt = Crafter.EndOf(entry)
        local notReady = readyAt ~= nil and readyAt > 1e9 and os.time() < readyAt
        if not notReady and (self.ClaimAttempts[id] or 0) <= now then
            count += 1
        end
    end
    return count
end

function Crafter:HasWork(data)
    local auto = self:Toggle("Auto").Value
    local claim = self.Timed and self:Toggle("AutoClaim").Value
    if not (auto or claim) or not self:Toggle("GoToMachine").Value or os.clock() < self.PausedUntil then
        return false
    end
    local allowed = self:InventoryAllows(data)
    if self.Timed then
        if claim and self:ClaimableCount(data) > 0 then
            return true
        end
        local queued = self:QueueInfo(data)
        return allowed and auto and queued < self.Config.MaxQueue and self:Pick(data) ~= nil
    end
    if not (allowed and auto) then
        return false
    end
    local craftAll = Toggles[self:Name("CraftAll")]
    if craftAll and craftAll.Value then
        return self:Pick(data, true) ~= nil
    end
    return self:BuildRequest(data) ~= nil
end

function Crafter:ClaimReady(data)
    local now = os.clock()
    for key, entry in pairs(self:GetQueue(data)) do
        local isTable = type(entry) == "table"
        local id = type(key) == "string" and key or isTable and (entry.CraftId or entry.Id) or (type(entry) == "string" and entry) or key
        local readyAt = Crafter.EndOf(entry)
        local notReady = readyAt ~= nil and readyAt > 1e9 and os.time() < readyAt
        if not notReady and (self.ClaimAttempts[id] or 0) <= now then
            self.ClaimTries[id] = (self.ClaimTries[id] or 0) + 1
            self.ClaimAttempts[id] = now + (self.ClaimTries[id] >= 3 and CLAIM_RETRY_SECONDS * 6 or CLAIM_RETRY_SECONDS)
            self:Fire({ Machine = self.Machine, Action = "Claim", CraftId = id })
        end
    end
end

function Crafter:StartQueue(data)
    local queued = countEntries(self:GetQueue(data))
    if queued >= self.Config.MaxQueue then
        self:UpdateStatus(queued)
        return
    end

    local petIds = self:Pick(data)
    if not petIds then
        self:UpdateStatus(queued)
        return
    end

    self:Fire({ Machine = self.Machine, Action = "Start", PetIds = petIds })
    local started = false
    local deadline = os.clock() + START_WAIT_SECONDS
    while os.clock() < deadline and not Library.Unloaded do
        task.wait(0.1)
        local current = getData()
        if current and countEntries(self:GetQueue(current)) > queued then
            self.Crafted += 1
            queued += 1
            started = true
            break
        end
    end
    if started then
        self:Succeed()
    else
        self:Fail()
    end
    self:UpdateStatus(queued)
end

function Crafter.OnlyWhenFull()
    local toggle = Toggles.CraftOnlyWhenFull
    return toggle ~= nil and toggle.Value
end

function Crafter:InventoryAllows(data)
    if not Crafter.OnlyWhenFull() or Machines.FullLatch then
        return true
    end
    local pets = data.Pets
    local limit = pets and tonumber(pets.StorageLimit)
    if not limit then
        return true
    end
    if countEntries(pets.Owned or {}) >= limit then
        Machines.FullLatch = true
        return true
    end
    return false
end

function Crafter:Craft()
    local data = getData()
    if not data then
        return
    end
    if os.clock() < self.PausedUntil then
        self:UpdateStatus(nil, "paused after errors")
        return
    end
    local allowed = self:InventoryAllows(data)
    if self.Timed then
        local queued = self:QueueInfo(data)
        local claiming = self:Toggle("AutoClaim").Value and self:ClaimableCount(data) > 0
        local starting = allowed and self:Toggle("Auto").Value and queued < self.Config.MaxQueue and self:Pick(data) ~= nil
        if not claiming and not starting then
            self:UpdateStatus()
            return
        end
        if self:Toggle("GoToMachine").Value then
            Machines.GoTo(self.Machine)
        end
        if claiming then
            self:ClaimReady(data)
            task.wait(0.4)
            data = getData() or data
        end
        if allowed and self:Toggle("Auto").Value then
            self:StartQueue(data)
        end
        self:UpdateStatus()
        return
    end
    local request = allowed and self:BuildRequest(data)
    if not request then
        self:UpdateStatus(nil, allowed and "no pets to craft, select pets" or "waiting for full inventory")
        return
    end
    if self:Toggle("GoToMachine").Value then
        Machines.GoTo(self.Machine)
    end
    self:CraftNow(request)
end

function Crafter:ReadSelection()
    if self.Syncing then
        return
    end
    table.clear(self.Selected)
    for label, ticked in pairs(self:Option("Pets").Value) do
        local key = ticked and self.KeyByLabel[label]
        if key then
            self.Selected[key] = true
        end
    end
end

function Crafter:Refresh()
    local data = getData()
    if not data then
        return
    end

    local labels, keyByLabel, ticked = {}, {}, {}
    for _, group in ipairs(self:GetGroups(data)) do
        local label = `{group.Key} | x{#group.Entries}`
        table.insert(labels, label)
        keyByLabel[label] = group.Key
        if self.Selected[group.Key] then
            ticked[label] = true
        end
    end

    local signature = table.concat(labels, "\n")
    if signature == self.Signature then
        return
    end
    self.Signature = signature
    self.KeyByLabel = keyByLabel

    self.Syncing = true
    self:Option("Pets"):SetValues(labels)
    self:Option("Pets"):SetValue(ticked)
    self.Syncing = false
end

function Crafter:BuildUI(Box)
    Box:AddToggle(self:Name("Auto"), {
        Text = self.Timed and "Auto Start" or "Auto Craft",
        Default = false,
        Tooltip = self.Timed and ("Puts the same pets into free pods, more pets = shorter timer. " .. self.InfoText)
            or ("Crafts " .. self.Config.TargetTier .. " pets over and over. " .. self.InfoText),
        Callback = function(value)
            local goTo = Toggles[self:Name("GoToMachine")]
            if not value and goTo and goTo.Value and not anyCrafterOn() then
                Machines.ReturnHome()
            end
        end,
    })

    if self.Timed then
        Box:AddToggle(self:Name("AutoClaim"), {
            Text = "Auto Claim",
            Default = false,
            Tooltip = "Claims every pod as soon as its timer is done. Works without Auto Start",
            Callback = function(value)
                local goTo = Toggles[self:Name("GoToMachine")]
                if not value and goTo and goTo.Value and not anyCrafterOn() then
                    Machines.ReturnHome()
                end
            end,
        })
    end

    Box:AddToggle(self:Name("GoToMachine"), {
        Text = "Go To Machine",
        Default = true,
        Tooltip = "Finds the machine in the world and teleports next to it, returns when all auto crafts are off",
    })

    Box:AddSlider(self:Name("Delay"), {
        Text = "Craft Delay",
        Default = self.Timed and 5 or 0.25,
        Min = 0.05,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    if not self.Timed then
        Box:AddToggle(self:Name("CraftAll"), {
            Text = "Craft All",
            Default = false,
            Tooltip = "Uses the Craft All feature of the game instead of the pets below",
        })
    end

    Box:AddDropdown(self:Name("Pets"), {
        Text = "Pets",
        Values = {},
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "Same pets are combined. The machine only accepts pets of the same name, so the name you own the most of is used",
    })

    Box:AddDropdown(self:Name("SortBy"), {
        Text = "Use First",
        Values = CRAFT_SORT_MODES,
        Default = 1,
        Multi = false,
    })

    Box:AddSlider(self:Name("PetCount"), {
        Text = "Pets Per Craft",
        Default = self.MaxPets,
        Min = self.MinPets,
        Max = self.MaxPets,
        Rounding = 0,
    })

    Box:AddToggle(self:Name("SkipProtected"), {
        Text = "Skip Equipped / Locked / Mutated",
        Default = true,
    })

    Box:AddToggle(self:Name("ShowLevel"), {
        Text = "Show Level",
        Default = false,
        Tooltip = "Lists pets with different levels separately",
    })

    Box:AddToggle(self:Name("ShowEnchants"), {
        Text = "Show Enchants",
        Default = false,
        Tooltip = "Lists pets with different enchants separately",
    })

    Box:AddToggle(self:Name("ShowType"), {
        Text = "Show Type",
        Default = false,
        Tooltip = "Shows Normal / Golden / Diamond next to the name",
    })

    self.StatusLabel = Box:AddLabel(self.Timed and "Started: 0 | Queue: 0" or "Crafted: 0")

    self:Option("Pets"):OnChanged(function()
        self:ReadSelection()
    end)
    local function rebuildList()
        self.Signature = nil
        self:Refresh()
    end
    self:Toggle("SkipProtected"):OnChanged(rebuildList)
    self:Toggle("ShowLevel"):OnChanged(rebuildList)
    self:Toggle("ShowEnchants"):OnChanged(rebuildList)
    self:Toggle("ShowType"):OnChanged(rebuildList)
    self:Option("PetCount"):OnChanged(rebuildList)
end

local CraftersList = {
    Crafter.new("Golden", "Gold Crafting", "Gold"),
    Crafter.new("Diamond", "Diamond Crafting", "Diamond"),
    Crafter.new("Shiny", "Rainbow Crafting", "Rainbow"),
}

function anyCrafterOn()
    if Toggles.AutoEnchant and Toggles.AutoEnchant.Value then
        return true
    end
    for _, crafter in ipairs(CraftersList) do
        local auto = crafter:Toggle("Auto")
        local claim = crafter.Timed and crafter:Toggle("AutoClaim")
        if (auto and auto.Value) or (claim and claim.Value) then
            return true
        end
    end
    return false
end

local HoneyPotConfig = require(ReplicatedStorage.Shared.Items.HoneyPotConfig)
local HoneyPotRemotes = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("HoneyPotService"):WaitForChild("RF")

local Honey = {
    Crafted = 0,
    Claimed = 0,
    Labels = {},
    RecipeByLabel = {},
    ClaimAttempts = {},
    TableArgs = false,
    PausedUntil = 0,
    StatusLabel = nil,
}

for _, recipe in ipairs(HoneyPotConfig.Recipes) do
    local inputs = {}
    for _, input in ipairs(recipe.Inputs) do
        table.insert(inputs, `{input.Amount}x {input.Key}`)
    end
    local label = `{recipe.Key} [{recipe.Category}] | {table.concat(inputs, ", ")} | {formatDuration(recipe.Seconds)}`
    Honey.RecipeByLabel[label] = recipe
    table.insert(Honey.Labels, label)
end

function Honey.GetSlots(data)
    local honeyPot = data.HoneyPot
    return type(honeyPot) == "table" and type(honeyPot.Slots) == "table" and honeyPot.Slots or {}
end

function Honey.GetMachine()
    return workspace:FindFirstChild(HoneyPotConfig.MachineName, true)
end

function Honey.Invoke(name, positional, tabled)
    local remote = HoneyPotRemotes[name]
    local ok, result = pcall(remote.InvokeServer, remote, table.unpack(Honey.TableArgs and { tabled } or positional))
    if not ok and not Honey.TableArgs then
        ok, result = pcall(remote.InvokeServer, remote, tabled)
        if ok then
            Honey.TableArgs = true
        end
    end
    return ok and type(result) == "table" and result or nil
end

function Honey.UpdateStatus(busy, text)
    if Honey.StatusLabel then
        Honey.StatusLabel:SetText(`Crafted: {Honey.Crafted} | Claimed: {Honey.Claimed} | Pots busy: {busy}{text and " | " .. text or ""}`)
    end
end

function Honey.ReadySlots(data)
    local ready, busy = {}, 0
    local now = os.time()
    local clock = os.clock()
    for key, entry in pairs(Honey.GetSlots(data)) do
        busy += 1
        local index = type(key) == "number" and key or tonumber(tostring(key):match("%d+"))
        local finishAt = type(entry) == "table" and tonumber(entry.FinishAt or entry.ReadyAt or entry.EndsAt or entry.EndTime) or nil
        local notReady = finishAt ~= nil and finishAt > 1e9 and now < finishAt
        if index and not notReady and (Honey.ClaimAttempts[index] or 0) <= clock then
            table.insert(ready, index)
        end
    end
    table.sort(ready)
    return ready, busy
end

function Honey.Claim(index)
    Honey.ClaimAttempts[index] = os.clock() + 8
    local result = Honey.Invoke("Claim", { index }, { Slot = index })
    if result and result.Success then
        Honey.Claimed += 1
        Honey.ClaimAttempts[index] = nil
        return true
    end
    return false
end

function Honey.Craft(recipe, data)
    local craftable = HoneyPotConfig.MaxCraftable(data, recipe)
    if craftable <= 0 then
        return "NoItems"
    end
    local amount = math.clamp(math.min(craftable, Options.HoneyAmount.Value), 1, HoneyPotConfig.MaxAmount)
    local result = Honey.Invoke("Craft", { recipe.Key, amount }, { Key = recipe.Key, Recipe = recipe.Key, Amount = amount })
    if result and result.Success then
        Honey.Crafted += 1
        return "Ok"
    end
    return tostring(result and (result.Error or result.Reason) or "Failed")
end

function Honey.Plan(data)
    local ready, busy = Honey.ReadySlots(data)
    local recipes = {}
    if Toggles.HoneyCraft.Value then
        for _, label in ipairs(Honey.Labels) do
            local recipe = Options.HoneyRecipes.Value[label] and Honey.RecipeByLabel[label]
            if recipe and HoneyPotConfig.MaxCraftable(data, recipe) > 0 then
                table.insert(recipes, recipe)
            end
        end
    end
    if not Toggles.HoneyClaim.Value then
        ready = {}
    end
    return ready, recipes, busy
end

function Honey.HasWork(data)
    if not Toggles.HoneyTeleport.Value or os.clock() < Honey.PausedUntil then
        return false
    end
    local ready, recipes = Honey.Plan(data)
    return #ready > 0 or #recipes > 0
end

function Honey.Tick()
    local data = getData()
    if not data then
        return
    end

    local ready, recipes, busy = Honey.Plan(data)
    if #ready == 0 and #recipes == 0 then
        Honey.UpdateStatus(busy)
        return
    end

    local machine = Honey.GetMachine()
    local root = getRoot()
    if not root then
        return
    end

    local session
    local isNear = machine and (root.Position - machine:GetPivot().Position).Magnitude <= HoneyPotConfig.Range - 5
    if not isNear then
        if not Toggles.HoneyTeleport.Value then
            Honey.UpdateStatus(busy, "too far from the pot")
            return
        end
        session = Go.To(not machine and "Halloween" or nil, Honey.GetMachine)
        if not session then
            Honey.PausedUntil = os.clock() + 20
            Honey.UpdateStatus(busy, "pot not found")
            return
        end
    end

    for _, index in ipairs(ready) do
        if not Honey.Claim(index) then
            Honey.PausedUntil = os.clock() + 30
        end
        task.wait(0.15)
    end

    local note
    for _, recipe in ipairs(recipes) do
        local current = getData()
        local outcome = current and Honey.Craft(recipe, current)
        if outcome and outcome ~= "Ok" then
            note = outcome:sub(1, 30)
            Honey.PausedUntil = os.clock() + 20
            break
        end
        task.wait(0.2)
    end

    if session then
        Go.Back(session)
    end
    local _, busyNow = Honey.ReadySlots(getData() or data)
    Honey.UpdateStatus(busyNow, note)
end

function Honey.BuildUI(Box)
    Box:AddToggle("HoneyCraft", {
        Text = "Auto Craft",
        Default = false,
        Tooltip = "Puts the ticked recipes into free pots whenever you own the ingredients",
    })

    Box:AddToggle("HoneyClaim", {
        Text = "Auto Claim",
        Default = true,
        Tooltip = "Takes the finished items out of the pots",
    })

    Box:AddSlider("HoneyDelay", {
        Text = "Check Delay",
        Default = 2,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    Box:AddDropdown("HoneyRecipes", {
        Text = "Recipes",
        Values = Honey.Labels,
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "Recipes higher in the list are crafted first",
    })

    Box:AddSlider("HoneyAmount", {
        Text = "Amount Per Craft",
        Default = 1,
        Min = 1,
        Max = HoneyPotConfig.MaxAmount,
        Rounding = 0,
    })

    Box:AddToggle("HoneyTeleport", {
        Text = "Teleport To Pot",
        Default = true,
        Tooltip = "The pot only works close by. Goes there and back when there is something to do",
    })

    Honey.StatusLabel = Box:AddLabel("Crafted: 0 | Claimed: 0 | Pots busy: 0")

    Box:AddButton({
        Text = "Craft And Claim Once",
        Func = function()
            local craftWas, claimWas = Toggles.HoneyCraft.Value, Toggles.HoneyClaim.Value
            Toggles.HoneyCraft:SetValue(true)
            Toggles.HoneyClaim:SetValue(true)
            task.spawn(function()
                pcall(Honey.Tick)
                Toggles.HoneyCraft:SetValue(craftWas)
                Toggles.HoneyClaim:SetValue(claimWas)
            end)
        end,
    })
end

local LuckyEggMachineConfig = require(ReplicatedStorage.Shared.Game.LuckyEggMachineConfig)

local LuckyEggs = {
    Activated = 0,
    PausedUntil = 0,
    StatusLabel = nil,
}

function LuckyEggs.ReadyIn(data)
    local machine = type(data.Machines) == "table" and data.Machines.LuckyEgg
    local last = type(machine) == "table" and tonumber(machine.Last) or 0
    return last + LuckyEggMachineConfig.CooldownSeconds - workspace:GetServerTimeNow()
end

function LuckyEggs.BoostLeft(data)
    local left = type(data.ActiveBoosts) == "table" and data.ActiveBoosts[LuckyEggMachineConfig.Boost]
    return type(left) == "number" and math.max(left, 0) or 0
end

function LuckyEggs.GetMachine()
    local machine = workspace:FindFirstChild("LuckyMachine", true)
    if machine then
        return machine
    end
    return CollectionService:GetTagged(LuckyEggMachineConfig.Tag)[1]
end

function LuckyEggs.UpdateStatus(data, note)
    if not LuckyEggs.StatusLabel then
        return
    end
    local readyIn = data and LuckyEggs.ReadyIn(data) or 0
    local text = readyIn > 0 and `Recharging: {formatDuration(math.ceil(readyIn))}` or "Ready"
    local boost = data and LuckyEggs.BoostLeft(data) or 0
    if boost > 0 then
        text ..= ` | Boost: {formatDuration(math.floor(boost))}`
    end
    LuckyEggs.StatusLabel:SetText(`{text} | Activated: {LuckyEggs.Activated}{note and " | " .. note or ""}`)
end

function LuckyEggs.HasWork(data)
    if not Toggles.LuckyEggsAuto.Value or os.clock() < LuckyEggs.PausedUntil then
        return false
    end
    return LuckyEggs.ReadyIn(data) <= 0
end

function LuckyEggs.Tick()
    local data = getData()
    if not data then
        return
    end
    if LuckyEggs.ReadyIn(data) > 0 then
        LuckyEggs.UpdateStatus(data)
        return
    end

    local root = getRoot()
    if not root then
        LuckyEggs.PausedUntil = os.clock() + 5
        return
    end

    local service = ReplicatedStorage.RemoteServices:FindFirstChild("LuckyEggMachineService")
    local remote = service and service:FindFirstChild("RF") and service.RF:FindFirstChild("Activate")
    if not remote then
        LuckyEggs.PausedUntil = os.clock() + 60
        LuckyEggs.UpdateStatus(data, "machine remote not found")
        return
    end

    local machine = LuckyEggs.GetMachine()
    local session
    local isNear = machine and (root.Position - machine:GetPivot().Position).Magnitude <= LuckyEggMachineConfig.UseDistance - 5
    if not isNear then
        if not Toggles.LuckyEggsTeleport.Value then
            LuckyEggs.PausedUntil = os.clock() + 20
            LuckyEggs.UpdateStatus(data, "too far from the machine")
            return
        end
        session = Go.To(LuckyEggMachineConfig.Island, LuckyEggs.GetMachine)
        if not session then
            LuckyEggs.PausedUntil = os.clock() + 60
            LuckyEggs.UpdateStatus(data, "machine not found")
            return
        end
    end

    local ok, result = pcall(remote.InvokeServer, remote)
    local note
    if ok and type(result) == "table" and result.Success == true then
        LuckyEggs.Activated += 1
        LuckyEggs.PausedUntil = os.clock() + 5
    else
        LuckyEggs.PausedUntil = os.clock() + 30
        note = tostring(ok and type(result) == "table" and result.Reason or "no answer"):sub(1, 30)
    end

    if session then
        Go.Back(session)
    end
    LuckyEggs.UpdateStatus(getData() or data, note)
end

function LuckyEggs.BuildUI(Box)
    Box:AddToggle("LuckyEggsAuto", {
        Text = "Auto Lucky Eggs",
        Default = false,
        Tooltip = "Activates the Lucky Eggs machine for a luck boost every time it is ready again",
    })

    Box:AddToggle("LuckyEggsTeleport", {
        Text = "Teleport To Machine",
        Default = true,
        Tooltip = "The machine only works close by. Goes there and back when it is ready",
    })

    LuckyEggs.StatusLabel = Box:AddLabel("Ready | Activated: 0")

    Box:AddButton({
        Text = "Activate Now",
        Func = function()
            task.spawn(function()
                LuckyEggs.PausedUntil = 0
                Machines.Run(LuckyEggs.Tick)
            end)
        end,
    })
end

local ExpeditionMapConfig = require(ReplicatedStorage.Shared.Game.ExpeditionMapConfig)
local ExpeditionFormula = require(ReplicatedStorage.Shared.Game.ExpeditionFormula)
local ExpeditionVoyages = require(ReplicatedStorage.Modules.Client.Game.ExpeditionVoyages)

local Expeditions = {
    Island = "Ice Age",
    World = "TimeRift",
    Auto = "Auto",
    CrewModes = { "Best Bonus", "Level Up" },
    IslandNames = { "Auto" },
    Errors = {
        TooFar = "not on the pad",
        SlotBusy = "crew still at sea",
        IslandLocked = "island locked",
        Locked = "finish your trade first",
        NotOwned = "a pet is gone",
    },
    FailPause = 120,
    PausedUntil = 0,
    Note = nil,
    NoteUntil = 0,
    StatusLabel = nil,
}

for _, mapId in ipairs(ExpeditionMapConfig.Regions) do
    for _, island in ipairs(ExpeditionMapConfig.Maps[mapId].Islands) do
        table.insert(Expeditions.IslandNames, island.Name)
    end
end

function Expeditions.ErrorText(reason)
    return Expeditions.Errors[reason or ""] or tostring(reason or "failed"):sub(1, 30)
end

function Expeditions.FindPad()
    for _, part in ipairs(CollectionService:GetTagged("InteractionPoint")) do
        if part.Name == ExpeditionMapConfig.PointName and part:IsA("BasePart") and part:IsDescendantOf(workspace) then
            return part
        end
    end
    return nil
end

function Expeditions.OnPad(root)
    local pad = Expeditions.FindPad()
    if not pad then
        return false
    end
    local offset = pad.CFrame:PointToObjectSpace(root.Position)
    local limit = pad.Size / 2 + Vector3.new(2, 4, 2)
    return math.abs(offset.X) <= limit.X and math.abs(offset.Y) <= limit.Y and math.abs(offset.Z) <= limit.Z
end

function Expeditions.Leave(session)
    if not session.Origin or not Toggles.ExpeditionReturn.Value then
        return
    end
    local data = getData()
    if Go.CurrentIsland() ~= session.Home or (data and Worlds.Current(data).Key ~= session.World) then
        Worlds.Travel(session.Home, session.World)
        Go.WaitForIsland(session.Home, 8)
        task.wait(0.5)
    end
    if getRoot() then
        safeReturn(session.Origin)
    end
end

function Expeditions.Reach()
    local data = getData()
    local root = getRoot()
    if not data or not root then
        return nil, "character not ready"
    end
    if Expeditions.OnPad(root) then
        return {}
    end
    if not Toggles.ExpeditionTeleport.Value then
        return nil, "stand on the pad"
    end

    Machines.Anchor = nil
    local session = { Origin = root.CFrame, Home = Go.CurrentIsland(), World = Worlds.Current(data).Key }
    if session.World ~= Expeditions.World or session.Home ~= Expeditions.Island then
        Worlds.Travel(Expeditions.Island, Expeditions.World)
        if not Go.WaitForIsland(Expeditions.Island, 8) then
            Expeditions.Leave(session)
            return nil, "could not travel to the pad"
        end
        task.wait(0.5)
    end

    local pad = Expeditions.FindPad()
    local deadline = os.clock() + 5
    while not pad and os.clock() < deadline do
        task.wait(0.25)
        pad = Expeditions.FindPad()
    end
    root = getRoot()
    if not pad or not root then
        Expeditions.Leave(session)
        return nil, "pad not found"
    end
    pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, pad.Position, STREAM_TIMEOUT)
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = pad.CFrame * CFrame.new(0, pad.Size.Y / 2 + 3, 0)
    task.wait(0.5)
    return session
end

function Expeditions.PickIsland(mapId)
    local selected = Options.ExpeditionIsland.Value
    if selected ~= Expeditions.Auto then
        for _, island in ipairs(ExpeditionMapConfig.Maps[mapId].Islands) do
            if island.Name == selected then
                local state = ExpeditionVoyages.State(mapId, island)
                if state == "Open" or state == "Done" then
                    return island
                end
                break
            end
        end
    end
    return ExpeditionVoyages.Suggested(mapId)
end

function Expeditions.PickCrew(data)
    local equipped = Machines.Equipped(data)
    local atSea = {}
    for _, mapId in ipairs(ExpeditionMapConfig.Regions) do
        local run = ExpeditionVoyages.RunIn(ExpeditionMapConfig.Maps[mapId].Slot)
        for _, id in ipairs(run and run.Crew or {}) do
            atSea[id] = true
        end
    end

    local includeEquipped = Toggles.ExpeditionEquipped.Value
    local candidates = {}
    for id, pet in pairs(data.Pets.Owned) do
        local free = pet.Frozen == nil and pet.FrozenAlso == nil and pet.PendingSerial ~= true and not atSea[id]
        if free and (includeEquipped or not equipped[id]) then
            table.insert(candidates, {
                Id = id,
                IsMax = ExpeditionFormula.IsMaxLevel(pet) and 1 or 0,
                Bonus = ExpeditionMapConfig.CrewBonus[pet.Rarity] or 3,
                Power = tonumber(pet.Power) or 0,
            })
        end
    end

    local levelFirst = Options.ExpeditionCrew.Value == "Level Up"
    table.sort(candidates, function(a, b)
        if levelFirst and a.IsMax ~= b.IsMax then
            return a.IsMax < b.IsMax
        end
        if a.Bonus ~= b.Bonus then
            return a.Bonus > b.Bonus
        end
        if a.IsMax ~= b.IsMax then
            return a.IsMax < b.IsMax
        end
        return a.Power < b.Power
    end)

    local crew = {}
    for index = 1, math.min(#candidates, ExpeditionMapConfig.MaxCrew) do
        crew[index] = candidates[index].Id
    end
    return crew
end

function Expeditions.Pending(data, manual)
    local actions = {}
    local auto = manual == nil and Toggles.ExpeditionAuto.Value
    for _, mapId in ipairs(ExpeditionMapConfig.Regions) do
        local map = ExpeditionMapConfig.Maps[mapId]
        local run = ExpeditionVoyages.RunIn(map.Slot)
        if run then
            if (auto or manual == "Collect") and ExpeditionVoyages.IsBack(run) then
                table.insert(actions, { Kind = "Collect", Slot = map.Slot })
            end
        elseif auto or manual == "Send" then
            local island = Expeditions.PickIsland(mapId)
            if island then
                table.insert(actions, { Kind = "Send", MapId = mapId, Island = island })
            end
        end
    end
    return actions
end

function Expeditions.Perform(action)
    if action.Kind == "Collect" then
        local result, reason = ExpeditionVoyages.Collect(action.Slot)
        if not result then
            return false, Expeditions.ErrorText(reason)
        end
        local deadline = os.clock() + 3
        while ExpeditionVoyages.RunIn(action.Slot) and os.clock() < deadline do
            task.wait(0.1)
        end
        return true
    end

    local data = getData()
    local crew = data and Expeditions.PickCrew(data)
    if not crew or #crew == 0 then
        return false, "no free pets", 60
    end
    local run, reason = ExpeditionVoyages.Send(action.MapId, action.Island.Id, crew)
    if reason == "Unsynced" then
        local slot = ExpeditionMapConfig.Maps[action.MapId].Slot
        local deadline = os.clock() + 3
        while not ExpeditionVoyages.RunIn(slot) and os.clock() < deadline do
            task.wait(0.1)
        end
        return true
    end
    if run then
        return true
    end
    return false, Expeditions.ErrorText(reason)
end

function Expeditions.UpdateStatus(data, note)
    if not Expeditions.StatusLabel then
        return
    end
    local parts = {}
    for _, mapId in ipairs(ExpeditionMapConfig.Regions) do
        local run = ExpeditionVoyages.RunIn(ExpeditionMapConfig.Maps[mapId].Slot)
        if run then
            local text = ExpeditionVoyages.IsBack(run) and "ready to collect"
                or `back in {ExpeditionVoyages.FormatTime(ExpeditionVoyages.Remaining(run))}`
            table.insert(parts, `{run.Island.Name}: {text}`)
        else
            table.insert(parts, "no crew at sea")
        end
    end
    local expeditions = data and data.Expeditions
    local trips = type(expeditions) == "table" and tonumber(expeditions.Voyages) or 0
    if note then
        Expeditions.Note = note
        Expeditions.NoteUntil = os.clock() + 20
    end
    local shownNote = os.clock() < Expeditions.NoteUntil and Expeditions.Note
    Expeditions.StatusLabel:SetText(`{table.concat(parts, " | ")} | Trips: {trips}{shownNote and " | " .. shownNote or ""}`)
end

function Expeditions.HasWork(data)
    if not Toggles.ExpeditionAuto.Value or os.clock() < Expeditions.PausedUntil then
        return false
    end
    return #Expeditions.Pending(data) > 0
end

function Expeditions.Tick(manual)
    local data = getData()
    if not data then
        return
    end

    local session, note
    local ok, err = pcall(function()
        for _ = 1, 2 do
            local actions = Expeditions.Pending(getData() or data, manual)
            if #actions == 0 then
                return
            end
            if not session then
                local reason
                session, reason = Expeditions.Reach()
                if not session then
                    note = reason
                    Expeditions.PausedUntil = os.clock() + Expeditions.FailPause
                    return
                end
            end
            for _, action in ipairs(actions) do
                local performed, reason, pause = Expeditions.Perform(action)
                if not performed then
                    note = reason
                    Expeditions.PausedUntil = os.clock() + (pause or Expeditions.FailPause)
                    return
                end
            end
        end
    end)
    if not ok then
        note = tostring(err):sub(1, 30)
        Expeditions.PausedUntil = os.clock() + Expeditions.FailPause
    end

    if session then
        pcall(Expeditions.Leave, session)
    end
    Expeditions.UpdateStatus(getData() or data, note)
end

function Expeditions.RecallAll()
    local data = getData()
    if not data then
        return
    end
    local slots = {}
    for _, mapId in ipairs(ExpeditionMapConfig.Regions) do
        local slot = ExpeditionMapConfig.Maps[mapId].Slot
        if ExpeditionVoyages.RunIn(slot) then
            table.insert(slots, slot)
        end
    end
    if #slots == 0 then
        Expeditions.UpdateStatus(data, "nothing at sea")
        return
    end

    local session, reason = Expeditions.Reach()
    if not session then
        Expeditions.UpdateStatus(data, reason)
        return
    end
    local note
    local ok, err = pcall(function()
        for _, slot in ipairs(slots) do
            local result, failure = ExpeditionVoyages.Recall(slot)
            if not result then
                note = Expeditions.ErrorText(failure)
            end
        end
    end)
    if not ok then
        note = tostring(err):sub(1, 30)
    end
    pcall(Expeditions.Leave, session)
    Expeditions.UpdateStatus(getData() or data, note or "crew recalled")
end

function Expeditions.BuildUI(Tab)
    local AutoBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Auto Expedition",
        IconName = "ship",
    })

    AutoBox:AddToggle("ExpeditionAuto", {
        Text = "Auto Expedition",
        Default = false,
        Tooltip = "Collects the rewards when the crew is back and sends the next crew right away",
    })

    AutoBox:AddDropdown("ExpeditionIsland", {
        Text = "Island",
        Values = Expeditions.IslandNames,
        Default = 1,
        Multi = false,
        Tooltip = "Auto = the next island you have not finished yet (first finish gives every reward for sure), after that the last unlocked one",
    })

    AutoBox:AddDropdown("ExpeditionCrew", {
        Text = "Crew",
        Values = Expeditions.CrewModes,
        Default = 1,
        Multi = false,
        Tooltip = "Best Bonus = rarest pets first for the best reward chances. Level Up = pets that are not max level first, so they gain XP",
    })

    AutoBox:AddToggle("ExpeditionEquipped", {
        Text = "Include Equipped Pets",
        Default = false,
        Tooltip = "Off = your equipped pets stay with you and only spare pets go on the trip",
    })

    AutoBox:AddToggle("ExpeditionTeleport", {
        Text = "Teleport To Pad",
        Default = true,
        Tooltip = "The game only accepts crews while you stand on the Expeditions pad. Goes there and back when something is to do",
    })

    AutoBox:AddToggle("ExpeditionReturn", {
        Text = "Return After",
        Default = true,
    })

    local StatusBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Status",
        IconName = "map",
    })

    Expeditions.StatusLabel = StatusBox:AddLabel("no crew at sea | Trips: 0", true)

    StatusBox:AddButton({
        Text = "Send Crew Now",
        Func = function()
            task.spawn(function()
                Machines.Run(Expeditions.Tick, "Send")
            end)
        end,
    })

    StatusBox:AddButton({
        Text = "Collect Now",
        Func = function()
            task.spawn(function()
                Machines.Run(Expeditions.Tick, "Collect")
            end)
        end,
    })

    StatusBox:AddButton({
        Text = "Recall Crew",
        Tooltip = "Brings the crew home early. You get no rewards for that trip",
        Func = function()
            task.spawn(function()
                Machines.Run(Expeditions.RecallAll)
            end)
        end,
    })
end

local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local Server = {
    Busy = false,
    Modes = { "Best Ping", "Lowest Players", "Highest Players", "Best FPS", "Random" },
}

function Server.Join(placeId, jobId)
    pcall(TeleportService.TeleportToPlaceInstance, TeleportService, placeId, jobId, LocalPlayer)
end

function Server.Fetch(pages, ascending)
    local httpRequest = request or http_request or (syn and syn.request)
    if not httpRequest then
        return nil, "No request function in this executor"
    end

    local servers, cursor = {}, nil
    for _ = 1, pages do
        local url = `https://games.roblox.com/v1/games/{game.PlaceId}/servers/Public?sortOrder={ascending and "Asc" or "Desc"}&excludeFullGames=true&limit=100`
        if cursor then
            url ..= "&cursor=" .. cursor
        end
        local ok, response = pcall(httpRequest, { Url = url, Method = "GET" })
        local decoded = ok and type(response) == "table" and response.StatusCode == 200
            and select(2, pcall(HttpService.JSONDecode, HttpService, response.Body))
        if type(decoded) ~= "table" then
            return #servers > 0 and servers or nil, "Could not load the server list"
        end
        for _, entry in ipairs(decoded.data or {}) do
            table.insert(servers, entry)
        end
        cursor = decoded.nextPageCursor
        if not cursor then
            break
        end
        task.wait(0.3)
    end
    return servers
end

function Server.Choose(servers)
    local mode = Options.ServerMode.Value
    local minPlayers, maxPlayers = Options.ServerMinPlayers.Value, Options.ServerMaxPlayers.Value
    local candidates = {}
    for _, entry in ipairs(servers) do
        local playing = tonumber(entry.playing) or 0
        local capacity = tonumber(entry.maxPlayers) or math.huge
        if entry.id ~= game.JobId and playing >= minPlayers and playing <= maxPlayers and playing < capacity then
            table.insert(candidates, entry)
        end
    end
    if #candidates == 0 then
        return nil
    end

    if mode == "Random" then
        return candidates[math.random(#candidates)]
    end
    table.sort(candidates, function(a, b)
        if mode == "Best Ping" then
            return (tonumber(a.ping) or math.huge) < (tonumber(b.ping) or math.huge)
        elseif mode == "Best FPS" then
            return (tonumber(a.fps) or 0) > (tonumber(b.fps) or 0)
        elseif mode == "Highest Players" then
            return (tonumber(a.playing) or 0) > (tonumber(b.playing) or 0)
        end
        return (tonumber(a.playing) or 0) < (tonumber(b.playing) or 0)
    end)
    return candidates[1]
end

function Server.Hop()
    if Server.Busy then
        return
    end
    Server.Busy = true

    Library:Notify("Searching for a server...", 3)
    local servers, failure = Server.Fetch(Options.ServerPages.Value, Options.ServerMode.Value == "Lowest Players")
    local target = servers and Server.Choose(servers)
    if not target then
        Library:Notify(failure or "No server matches your settings", 4)
        Server.Busy = false
        return
    end

    Library:Notify(`Joining a server with {target.playing} players`, 3)
    Server.Join(game.PlaceId, target.id)
    task.wait(10)
    Server.Busy = false
end

function Server.JoinJobId()
    local jobId = Options.ServerJobId.Value:gsub("%s", "")
    local placeId = tonumber(Options.ServerPlaceId.Value) or game.PlaceId
    if not jobId:match("^%x+%-%x+%-%x+%-%x+%-%x+$") then
        Library:Notify("That is not a valid Job ID", 3)
        return
    end
    Library:Notify("Joining server...", 3)
    Server.Join(placeId, jobId)
end

local Event = {
    BlessingNames = {},
    ShrineModes = { "Hold Selected", "Rotate After Max Tier", "Only If None Active" },
    ShrinePausedUntil = 0,
    LastSwitch = 0,
    DigGames = 0,
    DigOrigin = nil,
    ShrineLabel = nil,
    DigLabel = nil,
}

for _, key in ipairs(ShrineConfig.Order) do
    local blessing = ShrineConfig.Get(key)
    table.insert(Event.BlessingNames, blessing and blessing.Name or key)
end

function Event.WaitWhile(toggle, seconds)
    local deadline = os.clock() + seconds
    while os.clock() < deadline and toggle.Value and not Library.Unloaded do
        task.wait(0.2)
    end
end

function Event.SelectedBlessings()
    local keys = {}
    for _, key in ipairs(ShrineConfig.Order) do
        local blessing = ShrineConfig.Get(key)
        if Options.ShrineBlessings.Value[blessing and blessing.Name or key] then
            table.insert(keys, key)
        end
    end
    return keys
end

function Event.ChooseBlessing(key)
    local session = Go.To(not ShrineConfig.FindShrine() and "Autumn" or nil, ShrineConfig.FindShrine)
    if not session then
        return false, "Shrine not found"
    end
    task.wait(0.7)

    local ok, result = pcall(ShrineChoose.InvokeServer, ShrineChoose, key)

    if Toggles.ShrineReturn.Value then
        Go.Back(session)
    end

    local answered = ok and type(result) == "table"
    local success = answered and result.Success == true
    if success then
        Event.LastSwitch = os.clock()
    end
    return success, answered and result.Reason or "Request failed"
end

function Event.ShrineStatus()
    local current = LocalPlayer:GetAttribute(ShrineConfig.Attributes.Blessing)
    local blessing = ShrineConfig.Get(current)
    if not blessing then
        return "no blessing active"
    end
    local tier = tonumber(LocalPlayer:GetAttribute(ShrineConfig.Attributes.Tier)) or 1
    local since = tonumber(LocalPlayer:GetAttribute(ShrineConfig.Attributes.Since)) or os.time()
    local text = `{blessing.Name} {ShrineConfig.TierNames[tier] or tier} (x{ShrineConfig.Multipliers[tier] or 1})`
    local nextStart = ShrineConfig.TierStarts[tier + 1]
    if nextStart then
        local remaining = math.max(0, nextStart - (os.time() - since))
        text ..= ` | next tier in {math.floor(remaining / 60)}m {remaining % 60}s`
    else
        text ..= " | max tier"
    end
    return text
end

function Event.ShrineWanted()
    local keys = Event.SelectedBlessings()
    if #keys == 0 then
        return nil
    end

    local current = LocalPlayer:GetAttribute(ShrineConfig.Attributes.Blessing)
    local tier = tonumber(LocalPlayer:GetAttribute(ShrineConfig.Attributes.Tier)) or 1
    local since = tonumber(LocalPlayer:GetAttribute(ShrineConfig.Attributes.Since)) or os.time()
    local mode = Options.ShrineMode.Value
    local wanted

    if mode == "Hold Selected" then
        if not table.find(keys, current) then
            wanted = keys[1]
        end
    elseif mode == "Only If None Active" then
        if ShrineConfig.Get(current) == nil then
            wanted = keys[1]
        end
    else
        local heldAtMax = tier >= ShrineConfig.MaxTier and os.time() - since - ShrineConfig.TierStarts[ShrineConfig.MaxTier] or -1
        local due = ShrineConfig.Get(current) == nil or not table.find(keys, current)
            or heldAtMax >= Options.ShrineCycleMinutes.Value * 60
        if due and (#keys > 1 or not table.find(keys, current)) then
            wanted = keys[((table.find(keys, current) or 0) % #keys) + 1]
        end
    end

    return wanted ~= current and wanted or nil
end

function Event.ShrineHasWork()
    return Toggles.AutoShrine.Value and os.clock() >= Event.ShrinePausedUntil and Event.ShrineWanted() ~= nil
end

function Event.ShrineTick()
    Event.ShrineLabel:SetText(`Shrine: {Event.ShrineStatus()}`)

    local wanted = Event.ShrineWanted()
    if wanted then
        local success, reason = Event.ChooseBlessing(wanted)
        local text = success and `Chose {wanted}` or `Failed: {tostring(reason)}`
        if not success then
            Event.ShrinePausedUntil = os.clock() + 30
        end
        Event.ShrineLabel:SetText(text)
        if Toggles.ShrineNotify.Value then
            Library:Notify(text, 3)
        end
    end
end

function Event.GetDigZone()
    local islands = workspace:FindFirstChild("Ts2Islands")
    local autumn = islands and islands:FindFirstChild("Autumn")
    local site = autumn and autumn:FindFirstChild("Digsite")
    return site and site:FindFirstChild("DigZone") or workspace:FindFirstChild("DigZone", true)
end

function Event.DigAllowance()
    local data = getData()
    if not data or not data.Digging then
        return DigConfig.MaxGames, 0
    end
    return DigConfig.Allowance(data.Digging, os.time())
end

function Event.MoveToDig()
    local root = getRoot()
    if not root then
        return false
    end

    local zone = Event.GetDigZone()
    if zone then
        digZoneSpot.Position = zone.Position
    end
    if not zone or (root.Position - zone.Position).Magnitude > DIG_NEAR_DISTANCE then
        Event.DigOrigin = Event.DigOrigin or root.CFrame
        local position = digZoneSpot.Position or getIslandPosition(DIG_ISLAND)
        if position then
            Go.Place(position, 4)
            local deadline = os.clock() + DIG_LOAD_TIMEOUT
            repeat
                zone = Event.GetDigZone()
                if not zone then
                    task.wait(0.2)
                end
            until zone or os.clock() >= deadline
        end
        if not zone then
            local data = getData()
            Event.DigHome = Event.DigHome or data and data.Progression.Island or "Spawn"
            Worlds.Travel(DIG_ISLAND)
            local deadline = os.clock() + DIG_LOAD_TIMEOUT
            repeat
                task.wait(0.25)
                zone = Event.GetDigZone()
            until zone or os.clock() >= deadline
        end
    end

    root = getRoot()
    if not zone or not root then
        return false
    end
    digZoneSpot.Position = zone.Position
    Event.DigOrigin = Event.DigOrigin or root.CFrame
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = zone.CFrame * CFrame.new(0, 3, 0)
    return true
end

function Event.ReturnFromDig()
    if Event.DigHome and Toggles.DigReturn.Value then
        Worlds.Travel(Event.DigHome)
        task.wait(1)
    end
    Event.DigHome = nil
    local root = getRoot()
    if root and Event.DigOrigin and Toggles.DigReturn.Value then
        safeReturn(Event.DigOrigin)
    end
    Event.DigOrigin = nil
end

function Event.PlayDig()
    local root = getRoot()
    if not root then
        return "Error", "No character"
    end

    local left, resetIn = Event.DigAllowance()
    if left <= 0 then
        return "Wait", resetIn
    end

    if Toggles.DigTeleport.Value then
        if not Event.MoveToDig() then
            return "Error", "Digsite not loaded"
        end
        task.wait(0.2)
    end

    local session, failure
    for _ = 1, DIG_BEGIN_ATTEMPTS do
        local ok, answer = pcall(DigBegin.InvokeServer, DigBegin)
        if ok and type(answer) == "table" and not answer.Error then
            session = answer
            break
        end
        failure = ok and type(answer) == "table" and tostring(answer.Error) or "Request failed"
        if failure == "Cooldown" then
            return "Wait", select(2, Event.DigAllowance())
        end
        if failure == "Busy" then
            pcall(DigCancel.InvokeServer, DigCancel)
        elseif Toggles.DigTeleport.Value and failure:find("Stand") then
            Event.MoveToDig()
        end
        task.wait(1)
    end
    if not session then
        return "Error", failure
    end

    local round = session.Round
    local lastHit = os.clock()
    local deadline = os.clock() + DIG_GAME_TIMEOUT
    while round and os.clock() < deadline and Toggles.AutoDig.Value and not Library.Unloaded do
        local now = workspace:GetServerTimeNow()
        local inWindow = DigConfig.IsHit(round, now)
        if inWindow and Toggles.DigPerfect.Value then
            inWindow = math.abs(DigConfig.Cursor(round, now) - round.Center) <= round.Width * 0.4 / 2
        end

        if inWindow and os.clock() - lastHit >= DigConfig.MinHitInterval + Options.DigExtraDelay.Value then
            lastHit = os.clock()
            local hitOk, result = pcall(DigHit.InvokeServer, DigHit, session.Id, round.Sequence, now)
            local failure = hitOk and type(result) == "table" and result.Error
            if not hitOk or type(result) ~= "table" or (failure and not DIG_SOFT_ERRORS[failure]) then
                return "Error", failure and tostring(failure) or "Request failed"
            end
            if result.Complete then
                return "Complete", tostring(result.Reward)
            end
            round = result.Round or round
        else
            task.wait()
        end
    end

    pcall(DigCancel.InvokeServer, DigCancel)
    return "Error", "Game aborted"
end

getgenv().TapSimStarPositions = getgenv().TapSimStarPositions or {}

local Quests = {
    Config = require(ReplicatedStorage.Shared.Game.ShinyStarConfig),
    Collect = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("ShinyStarService"):WaitForChild("RF"):WaitForChild("Collect"),
    Positions = getgenv().TapSimStarPositions,
    Failed = {},
    LockedIslands = {},
    Home = nil,
    Origin = nil,
    Label = nil,
    Collected = 0,
    FailCooldown = 20,
    LockedCooldown = 120,
    ArriveWait = 0.4,
    FindTimeout = 5,
}

function Quests.UpdateStatus(text)
    local data = getData()
    local found = 0
    if data and data.ShinyStars and data.ShinyStars.Found then
        for _, star in ipairs(Quests.Config.Stars) do
            if data.ShinyStars.Found[star.Id] == true then
                found += 1
            end
        end
    end
    Quests.Label:SetText(`Found: {found}/{Quests.Config.Total} | {text}`)
    return found
end

function Quests.NextMissing(data)
    local found = data.ShinyStars and data.ShinyStars.Found or {}
    local now = os.clock()
    for _, star in ipairs(Quests.Config.Stars) do
        local blockedUntil = math.max(Quests.Failed[star.Id] or 0, Quests.LockedIslands[star.Island] or 0)
        if found[star.Id] ~= true and now >= blockedUntil then
            return star
        end
    end
    return nil
end

function Quests.FindPosition(star)
    local folder = workspace:FindFirstChild(Quests.Config.Folder)
    local model = folder and folder:FindFirstChild(star.Id)
    if model then
        local center = model:GetAttribute(Quests.Config.CenterAttribute)
        Quests.Positions[star.Id] = typeof(center) == "Vector3" and center or model:GetPivot().Position
    end
    return Quests.Positions[star.Id]
end

function Quests.Enter(island)
    if Go.CurrentIsland() == island then
        return true
    end
    Quests.Home = Quests.Home or Go.CurrentIsland()
    local answer = Worlds.Travel(island)
    if answer and answer.Success == false then
        return false
    end
    return Go.WaitForIsland(island, 8)
end

function Quests.GoHome()
    local home, origin = Quests.Home, Quests.Origin
    Quests.Home = nil
    Quests.Origin = nil
    if Go.Owner == "Stars" then
        Go.Owner = nil
    end
    if not Toggles.StarReturn.Value then
        return
    end
    if home and Go.CurrentIsland() ~= home then
        Worlds.Travel(home)
        Go.WaitForIsland(home, 8)
        task.wait(0.5)
    end
    if origin and getRoot() then
        safeReturn(origin)
    end
end

function Quests.Tick()
    local root = getRoot()
    local data = getData()
    if not root or not data then
        return false
    end
    if Go.Owner and Go.Owner ~= "Stars" then
        Quests.UpdateStatus("paused")
        return false
    end

    local star = Quests.NextMissing(data)
    if not star then
        if Quests.Origin or Quests.Home then
            Quests.GoHome()
        end
        local found = Quests.UpdateStatus("waiting")
        if found >= Quests.Config.Total then
            Toggles.CollectShinyStars:SetValue(false)
            Library:Notify("All Shiny Stars collected", 4)
        end
        return false
    end

    Go.Owner = "Stars"
    Quests.Origin = Quests.Origin or root.CFrame
    Quests.UpdateStatus(`going to {star.Id}`)

    if not Quests.Enter(star.Island) then
        Quests.LockedIslands[star.Island] = os.clock() + Quests.LockedCooldown
        Quests.UpdateStatus(`{star.Island} not reachable`)
        return true
    end

    local position
    local deadline = os.clock() + Quests.FindTimeout
    repeat
        position = Quests.FindPosition(star)
        if not position then
            task.wait(0.25)
        end
    until position or os.clock() >= deadline
    if not position then
        Quests.Failed[star.Id] = os.clock() + Quests.FailCooldown
        Quests.UpdateStatus(`{star.Id} not loaded`)
        return true
    end

    root = getRoot()
    if not root then
        return false
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
    task.wait(Quests.ArriveWait)

    local ok, answer = pcall(Quests.Collect.InvokeServer, Quests.Collect, star.Id)
    task.wait(0.5)
    local current = getData()
    if current and current.ShinyStars.Found[star.Id] == true then
        Quests.Collected += 1
        Quests.UpdateStatus(`collected {star.Id}`)
    else
        Quests.Failed[star.Id] = os.clock() + Quests.FailCooldown
        local reason = ok and type(answer) == "table" and tostring(answer.Reason) or tostring(answer)
        Quests.UpdateStatus(`{star.Id}: {reason:sub(1, 30)}`)
    end
    return true
end

Quests.Pigs = {
    Flight = require(ReplicatedStorage.Shared.Admin.PigFlight),
    Remotes = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("PigsCouldFlyService"):WaitForChild("RE"),
    HitRange = require(ReplicatedStorage.Shared.Admin.WorldEventConfig).Pig.HitRange,
    Active = {},
    LastHit = {},
    Caught = 0,
    Label = nil,
    HitInterval = 0.5,
    MoveMargin = 25,
    Connections = {},
}

function Quests.Pigs.Connect()
    local pigs = Quests.Pigs
    table.insert(pigs.Connections, pigs.Remotes.Launched.OnClientEvent:Connect(function(flight)
        if type(flight) == "table" and type(flight.Uid) == "string" then
            pigs.Active[flight.Uid] = flight
        end
    end))
    table.insert(pigs.Connections, pigs.Remotes.Caught.OnClientEvent:Connect(function(uid)
        pigs.Caught += 1
        if type(uid) == "string" then
            pigs.Active[uid] = nil
        end
    end))
    table.insert(pigs.Connections, pigs.Remotes.Retired.OnClientEvent:Connect(function(uid)
        if type(uid) == "string" then
            pigs.Active[uid] = nil
        end
    end))
end

function Quests.Pigs.UpdateStatus(text)
    local data = getData()
    local progress = data and data.Achievements and data.Achievements.Progress.FlyingPigs or 0
    Quests.Pigs.Label:SetText(`Pigs caught: {progress} | {text}`)
end

function Quests.Pigs.Tick()
    local pigs = Quests.Pigs
    local root = getRoot()
    if not root then
        return
    end

    local now = workspace:GetServerTimeNow()
    local canMove = not Go.Owner
    local count = 0
    for uid, flight in pairs(pigs.Active) do
        local age = now - flight.LaunchedAt
        if age >= pigs.Flight.Lifetime then
            pigs.Active[uid] = nil
        else
            count += 1
            local ok, placement = pcall(pigs.Flight.CFrame, flight, age)
            local position = ok and typeof(placement) == "CFrame" and placement.Position
            if position then
                if canMove and (root.Position - position).Magnitude > pigs.HitRange - pigs.MoveMargin then
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.CFrame = CFrame.new(position + Vector3.new(0, 4, 0))
                end
                if os.clock() - (pigs.LastHit[uid] or 0) >= pigs.HitInterval then
                    pigs.LastHit[uid] = os.clock()
                    pigs.Remotes.Hit:FireServer(uid)
                end
            end
        end
    end
    pigs.UpdateStatus(count > 0 and `chasing {count} pigs` or "waiting for the pig event")
end

function Quests.BuildUI(Tab)
    local QuestBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Quests",
        IconName = "scroll",
    })

    QuestBox:AddToggle("AutoClaimQuests", {
        Text = "Auto Claim Quests",
        Default = false,
        Callback = function()
            table.clear(questAttempts)
        end,
    })

    local StarBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Shiny Stars",
        IconName = "star",
    })

    StarBox:AddToggle("CollectShinyStars", {
        Text = "Collect All Shiny Stars",
        Default = false,
        Tooltip = "Visits every world, flies to each Shiny Star you have not found yet and collects it",
        Callback = function(value)
            if not value then
                Quests.GoHome()
            end
        end,
    })

    StarBox:AddToggle("StarReturn", {
        Text = "Return When Done",
        Default = true,
    })

    Quests.Label = StarBox:AddLabel("Found: 0/0 | idle")

    local PigBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Flying Pigs",
        IconName = "piggy-bank",
    })

    PigBox:AddToggle("AutoCatchPigs", {
        Text = "Auto Catch Flying Pigs",
        Default = false,
        Tooltip = "When the Pigs Could Fly event runs, flies to every pig and catches it. Counts for the When Pigs Fly profile quest",
    })

    Quests.Pigs.Label = PigBox:AddLabel("Pigs caught: 0 | idle")
    Quests.Pigs.Connect()
end

local Enchanting = {
    ButtonZ = 120,
    Modules = {},
    Rolls = 0,
    Kept = 0,
    Spent = 0,
    LastGems = nil,
    Selected = {},
    UseEquipped = false,
    EquippedLabel = "Equipped Pets",
    Failures = 0,
    PausedUntil = 0,
    SlotBox = nil,
    SlotRows = 0,
    ActiveSlots = 0,
    MaxSlotRows = 40,
    SlotWanted = {},
    PlanNote = nil,
    PlanLabel = nil,
    KeyByLabel = {},
    Signature = nil,
    Syncing = false,
    Rank = {},
    Names = {},
    Label = nil,
    Text = "idle",
    Logs = {},
    LogLines = 6,
    LogLabel = nil,
    Auto = nil,
    NoRemoteUntil = 0,
    PoolCache = {},
    Reasons = {
        VisitEnchantMachine = "not at the machine",
        AutoRunning = "auto enchant already runs on another pet",
        ClaimFirst = "claim the pet in the machine first",
        GemShare = "a roll costs too many gems",
    },
    Clicked = nil,
    IdAttributes = { "PetId", "PetUid", "Uid", "PetUUID" },
    DeniedWords = { "index", "egg", "hatch", "shop", "reward", "quest", "leader", "boss", "popup", "notif" },
    Bound = {},
    Appliers = {},
    PetNames = {},
    Warned = {},
    GuiConnection = nil,
    Wired = setmetatable({}, { __mode = "k" }),
    MenuFrame = nil,
    MenuPet = nil,
    MenuUseFrame = nil,
    ScanTick = 0,
    InputConnection = nil,
    Config = require(ReplicatedStorage.Shared.Pets.EnchantConfig),
    Remotes = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("EnchantService"):WaitForChild("RF"),
}

do
    local currentNames = { ["Rainbow Hunter"] = true, ["Golden Hunter"] = true, ["Secret Hunter"] = true }
    for _, entries in pairs(Enchanting.Config.Pools) do
        for _, entry in ipairs(entries) do
            currentNames[entry.Name] = true
        end
    end
    for _, names in pairs(Enchanting.Config.Singles) do
        for _, name in ipairs(names) do
            currentNames[name] = true
        end
    end
    for name, info in pairs(Enchanting.Config.Enchants) do
        Enchanting.Rank[name] = { Category = info.Family or name, Rank = info.Rank or 0 }
        if currentNames[name] then
            table.insert(Enchanting.Names, name)
        end
    end
end
table.sort(Enchanting.Names, function(a, b)
    local first, second = Enchanting.Rank[a], Enchanting.Rank[b]
    if first.Category ~= second.Category then
        return first.Category < second.Category
    end
    return first.Rank < second.Rank
end)

function Enchanting.SetText(text)
    Enchanting.Text = text
    if Enchanting.Label then
        Enchanting.Label:SetText(`Rolls: {Enchanting.Rolls} | Kept: {Enchanting.Kept} | Spent: {formatAmount(Enchanting.Spent)} gems | {text}`)
    end
end

function Enchanting.Log(text)
    table.insert(Enchanting.Logs, `{os.date("%H:%M:%S")} {text}`)
    while #Enchanting.Logs > Enchanting.LogLines do
        table.remove(Enchanting.Logs, 1)
    end
    if Enchanting.LogLabel then
        Enchanting.LogLabel:SetText(table.concat(Enchanting.Logs, "\n"))
    end
end

function Enchanting.ShortId(id)
    return string.sub(tostring(id), 1, 8)
end

function Enchanting.GetPets(data)
    local list = {}
    for id, pet in pairs(data.Pets and data.Pets.Owned or {}) do
        if type(pet) == "table" then
            table.insert(list, { Id = pet.Id or id, Pet = pet })
        end
    end
    table.sort(list, function(a, b)
        if a.Pet.Name ~= b.Pet.Name then
            return tostring(a.Pet.Name) < tostring(b.Pet.Name)
        end
        return tostring(a.Id) < tostring(b.Id)
    end)
    return list
end

function Enchanting.Canon(name)
    return Enchanting.Config.Aliases[name] or name
end

function Enchanting.Current(pet, slot)
    local value = slot == 1 and pet.Enchant or pet[`Enchant{slot}`]
    if type(value) == "table" then
        value = value.Name
    end
    return value and Enchanting.Canon(tostring(value)) or nil
end

function Enchanting.All(pet)
    local names = {}
    for slot = 1, Enchanting.SlotCount(pet) do
        table.insert(names, Enchanting.Current(pet, slot) or "-")
    end
    return table.concat(names, " + ")
end

function Enchanting.SlotCount(pet)
    local ok, count = pcall(Enchanting.Config.GetSlotCount, pet)
    return ok and tonumber(count) or 1
end

function Enchanting.UsePlan()
    return Toggles.EnchantMulti ~= nil and not Toggles.EnchantMulti.Value and not Toggles.EnchantSameAll.Value
end

function Enchanting.SlotChoice(index)
    local set = {}
    local option = Options[`EnchantSlot{index}`]
    for name, ticked in pairs(option and option.Value or {}) do
        if ticked then
            set[name] = true
        end
    end
    return set
end

function Enchanting.SelectedEntries(data)
    local list = {}
    local equipped = Enchanting.UseEquipped and Machines.Equipped(data)
    for _, entry in ipairs(Enchanting.GetPets(data)) do
        if Enchanting.Selected[entry.Id] or (equipped and (equipped[entry.Id] or entry.Pet.Equip == true)) then
            table.insert(list, entry)
        end
    end
    return list
end

function Enchanting.SlotList(data)
    local entries = Enchanting.SelectedEntries(data)
    local list = {}
    for _, entry in ipairs(entries) do
        for slot = 1, Enchanting.SlotCount(entry.Pet) do
            if #list < Enchanting.MaxSlotRows then
                table.insert(list, { Entry = entry, Slot = slot })
            end
        end
    end
    return list, entries
end

function Enchanting.FindSlotTarget(data)
    local list, entries = Enchanting.SlotList(data)
    Enchanting.SlotWanted = {}
    Enchanting.PlanNote = nil
    local picked = false
    local blocked
    for index, item in ipairs(list) do
        local raw = Enchanting.SlotChoice(index)
        local choice = Enchanting.Restrict(raw, item.Entry.Pet)
        if next(raw) ~= nil and next(choice) == nil then
            blocked = blocked or `slot {item.Slot} of {item.Entry.Pet.Name} was skipped: a {item.Entry.Pet.Affinity or "?"} pet cannot roll the enchants you picked there`
        end
        if next(choice) ~= nil then
            picked = true
            local current = Enchanting.Current(item.Entry.Pet, item.Slot)
            if not (current and choice[current]) then
                Enchanting.SlotWanted = choice
                return item.Entry, item.Slot, #entries
            end
        end
    end
    if #entries > 0 then
        Enchanting.PlanNote = blocked or (picked and "every slot has its enchant" or "pick enchants for the slots")
    end
    return nil, nil, #entries
end

function Enchanting.SyncSlots(data)
    local box = Enchanting.SlotBox
    if not box then
        return
    end
    local list = Enchanting.SlotList(data)
    Enchanting.ActiveSlots = #list
    for index = 1, math.max(#list, Enchanting.SlotRows) do
        local name = `EnchantSlot{index}`
        local option = Options[name]
        if index <= #list then
            if not option then
                box:AddDropdown(name, {
                    Text = `Slot {index}`,
                    Values = Enchanting.Names,
                    Default = {},
                    Multi = true,
                    AllowNull = true,
                    Searchable = true,
                    SelectAllButtons = true,
                    Tooltip = "The slot is rolled until it has one of the enchants you pick here",
                })
                option = Options[name]
                Enchanting.SlotRows = math.max(Enchanting.SlotRows, index)
            end
            local item = list[index]
            local text = `Slot {index}: {item.Entry.Pet.Name} ({Enchanting.ShortId(item.Entry.Id)}) #{item.Slot} | {item.Entry.Pet.Affinity or "?"} pet`
            if option.Text ~= text then
                option:SetText(text)
            end
            option:SetVisible(true)
        elseif option then
            option:SetVisible(false)
        end
    end
    if Enchanting.PlanLabel then
        Enchanting.PlanLabel:SetText(`Slots: {#list} of {Enchanting.MaxSlotRows} max`)
    end
end

function Enchanting.SyncNow()
    local data = getData()
    if data and Enchanting.UsePlan() then
        pcall(Enchanting.SyncSlots, data)
    end
end

function Enchanting.Wanted()
    local set = {}
    if Enchanting.UsePlan() then
        for index = 1, Enchanting.ActiveSlots do
            for name in pairs(Enchanting.SlotChoice(index)) do
                set[name] = true
            end
        end
        return set
    end
    local option = Toggles.EnchantMulti.Value and Options.EnchantWanted or Options.EnchantWantedAll
    for name, ticked in pairs(option.Value) do
        if ticked then
            set[name] = true
        end
    end
    return set
end

function Enchanting.OpenSlot(pet, wanted)
    for slot = 1, Enchanting.SlotCount(pet) do
        local current = Enchanting.Current(pet, slot)
        if not current or not wanted[current] then
            return slot
        end
    end
    return nil
end

function Enchanting.FindTarget(data, wanted)
    if Enchanting.UsePlan() then
        return Enchanting.FindSlotTarget(data)
    end
    Enchanting.PlanNote = nil
    local entries = Enchanting.SelectedEntries(data)
    for _, entry in ipairs(entries) do
        local rollable = Enchanting.Restrict(wanted, entry.Pet)
        if next(rollable) == nil then
            Enchanting.PlanNote = Enchanting.PlanNote or `{entry.Pet.Name} was skipped: a {entry.Pet.Affinity or "?"} pet cannot roll the enchants you picked`
        end
        local openSlot = next(rollable) ~= nil and Enchanting.OpenSlot(entry.Pet, rollable)
        if openSlot then
            return entry, openSlot, #entries
        end
    end
    return nil, nil, #entries
end

function Enchanting.HasWork(data)
    if not Toggles.AutoEnchant.Value or not Toggles.EnchantGoTo.Value or os.clock() < Enchanting.PausedUntil then
        return false
    end
    if Enchanting.Auto then
        return Enchanting.Auto.Stopped ~= nil
    end
    local wanted = Enchanting.Wanted()
    return next(wanted) ~= nil and Enchanting.FindTarget(data, wanted) ~= nil
end

function Enchanting.Fail()
    Enchanting.Failures += 1
    if Enchanting.Failures >= 3 then
        Enchanting.Failures = 0
        Enchanting.PausedUntil = os.clock() + 20
    end
end

function Enchanting.Call(name, payload)
    local remote = Enchanting.Remotes:FindFirstChild(name)
    if not remote then
        return false, "missing remote"
    end
    local ok, result = pcall(remote.InvokeServer, remote, payload)
    if not ok or type(result) ~= "table" then
        return false, "no answer"
    end
    if result.Success == false then
        return false, tostring(result.Reason or result.Error or "refused")
    end
    return true, result
end

function Enchanting.Rollable(pet)
    local affinity = tostring(pet.Affinity)
    local cached = Enchanting.PoolCache[affinity]
    if cached then
        return cached
    end
    local ok, pool = pcall(Enchanting.Config.GetPool, pet)
    if ok and type(pool) == "table" then
        local fromGame = {}
        for _, entry in ipairs(pool) do
            local name = type(entry) == "table" and entry.Name or entry
            if type(name) == "string" then
                fromGame[name] = true
            end
        end
        if next(fromGame) ~= nil then
            Enchanting.PoolCache[affinity] = fromGame
            return fromGame
        end
    end
    local set = {}
    for _, pool in pairs(Enchanting.Config.Pools) do
        for _, entry in ipairs(pool) do
            set[entry.Name] = true
        end
    end
    for _, name in ipairs(pet.Affinity and Enchanting.Config.Singles[pet.Affinity] or {}) do
        set[name] = true
    end
    return set
end

function Enchanting.Restrict(wanted, pet)
    local rollable = Enchanting.Rollable(pet)
    local set = {}
    for name in pairs(wanted) do
        if not rollable or rollable[name] then
            set[name] = true
        end
    end
    return set
end

function Enchanting.StartAuto(target, slot, wanted)
    local key, names = Enchanting.KeyOf(wanted)
    if #names == 0 then
        return false, "NotRollable"
    end
    local data = getData()
    local saved = data and data.Enchanting and data.Enchanting.Filters or {}
    local same = true
    local savedCount = 0
    for _ in pairs(saved) do
        savedCount += 1
    end
    for _, name in ipairs(names) do
        same = same and saved[name] == true
    end
    if not same or savedCount ~= #names then
        local ok, reason = Enchanting.Call("SetFilters", names)
        if not ok then
            return false, reason
        end
    end
    local pet = target.Pet
    local replace = slot == 1 and pet.Enchant or pet[`Enchant{slot}`]
    if type(replace) == "table" then
        replace = replace.Name
    end
    return Enchanting.Call("AutoStart", {
        PetId = target.Id,
        Slot = slot,
        Replace = replace and tostring(replace) or nil,
    })
end

function Enchanting.OnAutoEvent(event)
    local auto = Enchanting.Auto
    if type(event) ~= "table" or not auto or event.PetId ~= auto.PetId then
        return
    end
    auto.LastEvent = os.clock()
    auto.Rolls = event.Rolls or auto.Rolls
    if event.Kind == "Roll" then
        Enchanting.Rolls += 1
    end
    if type(event.Gems) == "number" then
        if auto.LastGems and auto.LastGems > event.Gems then
            Enchanting.Spent += auto.LastGems - event.Gems
        end
        auto.LastGems = event.Gems
    end
    if event.Stop then
        auto.Stopped = tostring(event.Stop)
        if auto.Stopped == "Matched" then
            Enchanting.Kept += 1
        end
    end
    Enchanting.SetText(`{auto.Name} slot {auto.Slot}: {auto.Stopped and "done, waiting to claim" or "rolling"} ({auto.Rolls} rolls)`)
end

function Enchanting.KeyOf(set)
    local names = {}
    for name in pairs(set) do
        table.insert(names, name)
    end
    table.sort(names)
    return table.concat(names, ","), names
end

function Enchanting.LiveWanted(data, auto)
    if not Enchanting.UsePlan() then
        return Enchanting.Restrict(Enchanting.Wanted(), auto.Pet)
    end
    for index, item in ipairs(Enchanting.SlotList(data)) do
        if item.Entry.Id == auto.PetId and item.Slot == auto.Slot then
            return Enchanting.Restrict(Enchanting.SlotChoice(index), auto.Pet)
        end
    end
    return auto.Wanted
end

function Enchanting.SyncFilters(data, auto)
    local wanted = Enchanting.LiveWanted(data, auto)
    local key, names = Enchanting.KeyOf(wanted)
    if #names == 0 then
        return
    end
    auto.Wanted = wanted
    local savedKey = Enchanting.KeyOf(data.Enchanting and data.Enchanting.Filters or {})
    if savedKey == key or os.clock() - (auto.FilterTried or 0) < 2 then
        return
    end
    auto.FilterTried = os.clock()
    local ok, reason = Enchanting.Call("SetFilters", names)
    Enchanting.Log(ok and `Filters set to this slot only ({#names} enchants)` or `Could not set the filters: {reason:sub(1, 40)}`)
end

function Enchanting.Remote()
    if os.clock() < Enchanting.NoRemoteUntil then
        return false
    end
    if Go.HatchGuard.Failures > 0 then
        return false
    end
    local ok, controller = pcall(require, ReplicatedStorage.Controllers.Pets.EggController)
    return ok and controller:GetAutoHatchEgg() ~= nil
end

function Enchanting.Finish(auto)
    local remote = Enchanting.Remote()
    if not remote and Toggles.EnchantGoTo.Value and not Machines.GoTo("Enchant") then
        Enchanting.SetText("could not reach the machine")
        Enchanting.Fail()
        return false
    end
    local ok, reason = Enchanting.Call("Claim")
    if not ok and remote and reason == "VisitEnchantMachine" then
        Enchanting.NoRemoteUntil = os.clock() + 30
    end
    auto.ClaimFails = ok and 0 or (auto.ClaimFails or 0) + 1
    if ok or auto.Stopped == "Silent" or auto.ClaimFails >= 3 then
        Enchanting.Auto = nil
    end
    if not ok then
        Enchanting.Log(`Claim failed: {reason:sub(1, 40)}`)
        Enchanting.Fail()
        return false
    end
    Enchanting.Failures = 0
    Enchanting.Log(`Claimed {auto.Name} slot {auto.Slot} after {auto.Rolls} rolls ({auto.Stopped})`)
    local deadline = os.clock() + 3
    repeat
        task.wait(0.2)
        local fresh = getData()
        local pet = fresh and fresh.Pets.Owned[auto.PetId]
        local current = type(pet) == "table" and Enchanting.Current(pet, auto.Slot)
    until (current and auto.Wanted[current]) or os.clock() >= deadline
    if auto.Stopped == "Silent" then
        Enchanting.SetText("no rolls for a while, restarting")
        Enchanting.Log("Rolls went quiet, restarting Auto Enchant")
        Enchanting.NoRemoteUntil = os.clock() + 30
        Enchanting.Fail()
        return false
    end
    if auto.Stopped ~= "Matched" then
        Enchanting.SetText(`stopped: {auto.Stopped}`)
        Library:Notify(`Auto Enchant stopped: {auto.Stopped}`, 5)
        Toggles.AutoEnchant:SetValue(false)
        return false
    end
    Machines.WorkAt = 0
    if Toggles.EnchantGoTo.Value and not Machines.HasWork() then
        Machines.ReturnHome()
    end
    return true
end

function Enchanting.Tick()
    local data = getData()
    if not data then
        return false
    end
    if os.clock() < Enchanting.PausedUntil then
        Enchanting.SetText("paused for a moment after errors")
        return false
    end

    local auto = Enchanting.Auto
    if auto then
        if not auto.Stopped and os.clock() - auto.LastEvent > 30 then
            auto.Stopped = "Silent"
        end
        if not auto.Stopped then
            Enchanting.SyncFilters(data, auto)
            Enchanting.SetText(`{auto.Name} slot {auto.Slot}: rolling ({auto.Rolls} rolls)`)
            return false
        end
        return Enchanting.Finish(auto)
    end

    local wanted = Enchanting.Wanted()
    if next(wanted) == nil then
        Enchanting.SetText("pick the enchants you want")
        return false
    end

    local target, slot, selectedCount = Enchanting.FindTarget(data, wanted)
    if not target then
        if selectedCount == 0 then
            Enchanting.SetText("pick a pet to enchant")
        else
            local note = Enchanting.PlanNote
            Enchanting.SetText(note or "all selected pets are done")
            Enchanting.Log(note and `Finished: {note}` or "Finished: every selected pet has its wanted enchants")
            Toggles.AutoEnchant:SetValue(false)
            Library:Notify(note and `Auto Enchant finished: {note}` or "Auto Enchant finished", 7)
        end
        return false
    end

    local remote = Enchanting.Remote()
    if not remote and Toggles.EnchantGoTo.Value and not Machines.GoTo("Enchant") then
        Enchanting.SetText("could not reach the machine")
        Enchanting.Fail()
        return false
    end
    local started = {
        PetId = target.Id,
        Slot = slot,
        Name = target.Pet.Name,
        Pet = target.Pet,
        Rolls = 0,
        LastEvent = os.clock(),
        Wanted = Enchanting.Restrict(Enchanting.UsePlan() and Enchanting.SlotWanted or wanted, target.Pet),
    }
    started.FilterKey = Enchanting.KeyOf(started.Wanted)
    Enchanting.Auto = started
    local ok, reason = Enchanting.StartAuto(target, slot, started.Wanted)
    if not ok and reason == "ClaimFirst" then
        Enchanting.Call("Claim")
        ok, reason = Enchanting.StartAuto(target, slot, started.Wanted)
    end
    if not ok and reason == "AutoRunning" then
        Enchanting.Call("AutoStop")
        Enchanting.Call("Claim")
        ok, reason = Enchanting.StartAuto(target, slot, started.Wanted)
    end
    if not ok and (reason == "NotRollable" or reason == "InvalidFilter") then
        Enchanting.Auto = nil
        local text = `{target.Pet.Name} is a {target.Pet.Affinity or "?"} pet and cannot roll the enchants you picked`
        Enchanting.SetText(text)
        Enchanting.Log(text)
        Library:Notify(text, 6)
        Toggles.AutoEnchant:SetValue(false)
        return false
    end
    if not ok then
        Enchanting.Auto = nil
        if remote and reason == "VisitEnchantMachine" then
            Enchanting.NoRemoteUntil = os.clock() + 30
            return false
        end
        local text = Enchanting.Reasons[reason] or reason:sub(1, 40)
        Enchanting.SetText(text)
        Enchanting.Log(`Start refused: {text}`)
        Enchanting.Fail()
        return false
    end

    if not Toggles.AutoEnchant.Value or Enchanting.Auto ~= started then
        Enchanting.Call("AutoStop")
        if Enchanting.Auto == started then
            Enchanting.Auto = nil
        end
        return false
    end
    Enchanting.Failures = 0
    Enchanting.Log(`Auto started on {target.Pet.Name} ({Enchanting.ShortId(target.Id)}) slot {slot}`)
    Enchanting.SetText(`{target.Pet.Name} slot {slot}: rolling`)
    Machines.WorkAt = 0
    if Toggles.EnchantGoTo.Value and not Machines.HasWork() then
        Machines.ReturnHome()
    end
    return true
end

function Enchanting.ClaimNow()
    Machines.Run(function()
        if Toggles.EnchantGoTo.Value then
            Machines.GoTo("Enchant")
        end
        local ok, reason = Enchanting.Call("Claim")
        if ok then
            Enchanting.Auto = nil
        end
        Enchanting.Log(ok and "Claimed the pet in the machine" or `Claim failed: {reason:sub(1, 40)}`)
        Machines.WorkAt = 0
        if Toggles.EnchantGoTo.Value and not Machines.HasWork() then
            Machines.ReturnHome()
        end
    end)
end

function Enchanting.InstallSpeedHook()
    if getgenv().TapSimEnchantSpeedHooked or not hookfunction then
        return
    end
    local speedFunction = require(ReplicatedStorage.Shared.Pets.EnchantSpeed)
    local original
    original = hookfunction(speedFunction, function(...)
        local forced = getgenv().TapSimEnchantMachineSpeed
        if forced then
            return forced
        end
        return original(...)
    end)
    getgenv().TapSimEnchantSpeedHooked = true
end

function Enchanting.SyncMachineSpeed()
    local toggle, slider = Toggles.EnchantMachineSpeedOnly, Options.EnchantMachineSpeed
    if toggle and slider and toggle.Value then
        pcall(Enchanting.InstallSpeedHook)
        getgenv().TapSimEnchantMachineSpeed = slider.Value
    else
        getgenv().TapSimEnchantMachineSpeed = nil
    end
end

function Enchanting.PetUnderMouse()
    local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local data = getData()
    if not gui or not data then
        return nil
    end
    local mouse = game:GetService("UserInputService"):GetMouseLocation()
    for _, object in ipairs(gui:GetGuiObjectsAtPosition(mouse.X, mouse.Y)) do
        local cell = object
        while cell and cell ~= gui do
            local id = cell.Name:match("^Pet_(.+)$")
            if id then
                local pet = Enchanting.OwnedById(data)[id]
                return pet, id
            end
            cell = cell.Parent
        end
    end
    return nil
end

function Enchanting.OwnedById(data)
    local byId = {}
    for key, pet in pairs(data.Pets and data.Pets.Owned or {}) do
        if type(pet) == "table" then
            byId[tostring(pet.Id or key)] = pet
        end
    end
    return byId
end

function Enchanting.FindCards()
    local cards = {}
    local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local tabs = gui and gui:FindFirstChild("Tabs")
    local inventory = tabs and tabs:FindFirstChild("Inventory")
    local menu = inventory and inventory:FindFirstChild("Menu")
    local pets = menu and menu.Categories:FindFirstChild("Pets")
    local surface = gui and gui:FindFirstChild("PetInfoCard")
    surface = surface and surface:FindFirstChild("InfoCardSurface")
    for _, holder in ipairs({ pets, surface }) do
        local info = holder and holder:FindFirstChild("Info")
        local card = info and info:FindFirstChild("Card")
        if card then
            table.insert(cards, card)
        end
    end
    return cards
end

function Enchanting.GetInfoCard()
    local cards = Enchanting.FindCards()
    for _, card in ipairs(cards) do
        if Enchanting.ReadCardText(card, { "PetBasicInfo", "PetName" }) then
            return card
        end
    end
    for _, card in ipairs(cards) do
        if Enchanting.ReadCardText(card, { "PetBasicInfo", "PetName" }, true) then
            return card
        end
    end
    return cards[1]
end

function Enchanting.ReadCardText(card, path, loose)
    local object = card
    for _, name in ipairs(path) do
        object = object and object:FindFirstChild(name)
    end
    if object and object:IsA("TextLabel") and object.Text ~= "" then
        local shown = true
        local parent = not loose and object
        while parent and parent ~= card do
            if parent:IsA("GuiObject") and not parent.Visible then
                shown = false
            end
            parent = parent.Parent
        end
        return shown and object.Text or nil
    end
    return nil
end

function Enchanting.GameModule(name, path)
    local cached = Enchanting.Modules[name]
    if cached == nil then
        local ok, module = pcall(function()
            return require(path())
        end)
        cached = ok and type(module) == "table" and module or false
        Enchanting.Modules[name] = cached
    end
    return cached or nil
end

function Enchanting.GameSelectedId()
    local controller = Enchanting.GameModule("Inventory", function()
        return ReplicatedStorage.Controllers.Pets.InventoryController
    end)
    if not controller then
        return nil
    end
    local ok, id = pcall(function()
        return controller:GetSelectedPetId() or controller:GetCardPetId()
    end)
    return ok and id and tostring(id) or nil
end

function Enchanting.GameMenuId()
    local quick = Enchanting.GameModule("QuickActions", function()
        return ReplicatedStorage.Modules.Client.Pets.InventoryQuickActions
    end)
    if not quick then
        return nil
    end
    local ok, id = pcall(function()
        return quick:GetPetId()
    end)
    return ok and id and tostring(id) or nil
end

function Enchanting.SelectedId()
    local data = getData()
    local gameId = Enchanting.GameSelectedId()
    if gameId and data and Enchanting.OwnedById(data)[gameId] then
        return gameId
    end
    local card = Enchanting.GetInfoCard()
    if not card or not data then
        return nil
    end

    local namePath = { "PetBasicInfo", "PetName" }
    local loose = Enchanting.ReadCardText(card, namePath) == nil
    local nameText = Enchanting.ReadCardText(card, namePath, loose)
    if not nameText then
        return nil
    end
    local name = nameText:match("^(.-) %(%x+%)$") or nameText
    local level = tonumber((Enchanting.ReadCardText(card, { "Stats", "Level", "Label" }, loose) or ""):match("%d+"))
    local first = Enchanting.ReadCardText(card, { "Stats", "Enchants", "Enchant1", "Title" }, loose)
    local second = Enchanting.ReadCardText(card, { "Stats", "Enchants", "Enchant2", "Title" }, loose)
    if first == "Empty slot" or first == "Locked" then
        first = nil
    end
    if second == "Empty slot" or second == "Locked" then
        second = nil
    end
    first = first and Enchanting.Canon(first)
    second = second and Enchanting.Canon(second)

    local candidates = {}
    local sameLevel = {}
    for id, pet in pairs(Enchanting.OwnedById(data)) do
        if tostring(pet.Name) == name
            and Enchanting.Current(pet, 1) == first
            and Enchanting.Current(pet, 2) == second
        then
            table.insert(candidates, id)
            if level and (pet.Level or 1) == level then
                table.insert(sameLevel, id)
            end
        end
    end
    if #sameLevel > 0 then
        candidates = sameLevel
    end
    if #candidates == 1 then
        return candidates[1]
    end
    if Enchanting.Clicked and table.find(candidates, Enchanting.Clicked) then
        return Enchanting.Clicked
    end
    if #candidates > 0 then
        table.sort(candidates)
        return candidates[1]
    end
    local byName = {}
    for id, pet in pairs(Enchanting.OwnedById(data)) do
        if tostring(pet.Name) == name and (not level or (pet.Level or 1) == level) then
            table.insert(byName, id)
        end
    end
    if #byName > 0 then
        table.sort(byName)
        return byName[1]
    end
    return nil, 0
end

function Enchanting.Resolve(label)
    local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local data = getData()
    if not gui or not data then
        return nil
    end

    local text = label.Text
    local base = text:match("^(.-) %(%x+%)$") or text
    local byId = Enchanting.OwnedById(data)

    local screen = label:FindFirstAncestorOfClass("ScreenGui")
    local screenName = screen and screen.Name or ""
    local id

    if screenName == "PetHoverUI" then
        local pet, hoveredId = Enchanting.PetUnderMouse()
        if pet and pet.Name == base then
            id = hoveredId
        end
    elseif label.Name == "PetName" and label:FindFirstAncestor("PetBasicInfo") then
        local selected = Enchanting.SelectedId()
        if selected and byId[selected] and byId[selected].Name == base then
            id = selected
        end
    end

    if not id then
        local object = label
        while object and object ~= gui and not id do
            local cellId = object.Name:match("^Pet_(.+)$")
            if cellId and byId[cellId] and byId[cellId].Name == base then
                id = cellId
            end
            for _, attribute in ipairs(Enchanting.IdAttributes) do
                local value = object:GetAttribute(attribute)
                if not id and type(value) == "string" and byId[value] and byId[value].Name == base then
                    id = value
                end
            end
            object = object.Parent
        end
    end

    if not id and not Enchanting.IsDeniedScreen(screenName) then
        local found, count = nil, 0
        for petId, pet in pairs(byId) do
            if tostring(pet.Name) == base then
                found, count = petId, count + 1
            end
        end
        if count == 1 then
            id = found
        end
    end

    return id and `{base} ({Enchanting.ShortId(id)})` or nil
end

function Enchanting.IsDeniedScreen(name)
    local lowered = name:lower()
    for _, word in ipairs(Enchanting.DeniedWords) do
        if lowered:find(word, 1, true) then
            return true
        end
    end
    return false
end

function Enchanting.Bind(label)
    if Enchanting.Bound[label] then
        return
    end
    local busy = false
    local function apply()
        if busy then
            return
        end
        busy = true
        local text = Enchanting.Resolve(label)
        if text and label.Text ~= text then
            label.Text = text
        end
        busy = false
    end
    Enchanting.Bound[label] = label:GetPropertyChangedSignal("Text"):Connect(apply)
    Enchanting.Appliers[label] = apply
    apply()
end

function Enchanting.Safe(name, callback, ...)
    local ok, err = pcall(callback, ...)
    if not ok and not Enchanting.Warned[name] then
        Enchanting.Warned[name] = true
        warn(`[TapSim] {name}: {tostring(err)}`)
    end
end

function Enchanting.IsPetLabel(label)
    local text = label.Text
    local base = text:match("^(.-) %(%x+%)$") or text
    if Enchanting.PetNames[base] then
        return true
    end
    if label.Name == "PetName" and label:FindFirstAncestor("PetBasicInfo") then
        return true
    end
    return (label.Name == "Title" or label.Name == "Shadow") and label:FindFirstAncestor("PetHoverUI") ~= nil
end

function Enchanting.Consider(label)
    if Enchanting.Bound[label] or not label.Parent then
        return
    end
    if label.Text == "" and not (label.Name == "PetName" or label.Name == "Title" or label.Name == "Shadow") then
        label:GetPropertyChangedSignal("Text"):Once(function()
            Enchanting.Consider(label)
        end)
        return
    end
    if Enchanting.IsPetLabel(label) then
        Enchanting.Bind(label)
    end
end

function Enchanting.RefreshNames()
    local data = getData()
    if not data then
        return false
    end
    local grew = false
    for _, pet in pairs(data.Pets and data.Pets.Owned or {}) do
        if type(pet) == "table" and not Enchanting.PetNames[tostring(pet.Name)] then
            Enchanting.PetNames[tostring(pet.Name)] = true
            grew = true
        end
    end
    return grew
end

function Enchanting.Scan()
    local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not gui then
        return
    end
    for label, connection in pairs(Enchanting.Bound) do
        if not label.Parent then
            connection:Disconnect()
            Enchanting.Bound[label] = nil
            Enchanting.Appliers[label] = nil
        end
    end
    for _, object in ipairs(gui:GetDescendants()) do
        if object:IsA("TextLabel") and not Enchanting.Bound[object] then
            Enchanting.Consider(object)
        end
    end
end

function Enchanting.HookGui()
    local gui = LocalPlayer:WaitForChild("PlayerGui")
    Enchanting.GuiConnection = gui.DescendantAdded:Connect(function(object)
        if object:IsA("TextLabel") then
            task.defer(Enchanting.Consider, object)
        elseif object.Name == "Card" or object.Name == "Actions" then
            task.defer(Enchanting.Safe, "copy button", Enchanting.SyncCopyButton)
        end
    end)
end

function Enchanting.CopyId(menuId)
    local id, count = menuId, nil
    if not id then
        id, count = Enchanting.SelectedId()
    end
    local data = getData()
    if not id or not data or not Enchanting.OwnedById(data)[id] then
        Library:Notify(count and count > 1 and "Several pets look identical, click the pet in the list again" or "Click a pet first", 4)
        return
    end
    if setclipboard then
        local shortId = Enchanting.ShortId(id)
        setclipboard(shortId)
        Library:Notify(`Copied pet ID {shortId}`, 3)
    else
        Library:Notify("Your executor cannot copy to the clipboard", 4)
    end
end

Enchanting.CopySpec = {
    Name = "CrypticCopyPetId",
    Title = "Copy Pet ID",
    Color = Color3.fromRGB(88, 101, 242),
    Row = 1,
    Press = function()
        Enchanting.CopyId()
    end,
}

Enchanting.UseSpec = {
    Name = "CrypticUsePetEnchant",
    Title = "Use for Enchant machine",
    Color = Color3.fromRGB(46, 160, 90),
    Row = 2,
    Press = function()
        Enchanting.UseForMachine((Enchanting.SelectedId()))
    end,
}

function Enchanting.UseMenuPet()
    Enchanting.UseForMachine(Enchanting.GameMenuId() or Enchanting.MenuPet)
    local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local quick = gui and gui:FindFirstChild("InventoryQuickActions")
    if quick then
        quick.Enabled = false
    end
end

function Enchanting.CopyMenuId()
    Enchanting.CopyId(Enchanting.GameMenuId() or Enchanting.MenuPet)
    local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local quick = gui and gui:FindFirstChild("InventoryQuickActions")
    if quick then
        quick.Enabled = false
    end
end

function Enchanting.SyncMenuButton()
    local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local quick = gui and gui:FindFirstChild("InventoryQuickActions")
    local panel = quick and quick:FindFirstChild("Panel")
    local template = panel and panel:FindFirstChild("Rename")
    if not template or not template:FindFirstChild("Button") then
        return
    end

    local entry = Enchanting.MenuFrame
    if not entry or not entry.Parent then
        entry = template:Clone()
        entry.Name = "CrypticCopyId"
        entry.LayoutOrder = 5
        entry.Button.Activated:Connect(function()
            Enchanting.CopyMenuId()
        end)
        entry.Parent = panel
        Enchanting.MenuFrame = entry
    end

    local title = entry:FindFirstChild("Main") and entry.Main:FindFirstChild("Title")
    if title and title.Text ~= "Copy ID" then
        title.Text = "Copy ID"
    end
    entry.Visible = true

    local useEntry = Enchanting.MenuUseFrame
    if not useEntry or not useEntry.Parent then
        useEntry = template:Clone()
        useEntry.Name = "CrypticUseEnchant"
        useEntry.LayoutOrder = 6
        useEntry.Button.Activated:Connect(function()
            Enchanting.UseMenuPet()
        end)
        useEntry.Parent = panel
        Enchanting.MenuUseFrame = useEntry
    end
    local useTitle = useEntry:FindFirstChild("Main") and useEntry.Main:FindFirstChild("Title")
    if useTitle and useTitle.Text ~= "Use for Enchant machine" then
        useTitle.Text = "Use for Enchant machine"
    end
    useEntry.Visible = true

    local layout = panel:FindFirstChildOfClass("UIListLayout")
    if layout then
        local wanted = layout.AbsoluteContentSize.Y + 11
        if math.abs(panel.Size.Y.Offset - wanted) > 0.5 then
            panel.Size = UDim2.new(panel.Size.X.Scale, panel.Size.X.Offset, 0, wanted)
        end
    end
end

function Enchanting.SyncCopyButton()
    for _, card in ipairs(Enchanting.FindCards()) do
        Enchanting.SyncCardButton(card, Enchanting.CopySpec)
        Enchanting.SyncCardButton(card, Enchanting.UseSpec)
    end
end

function Enchanting.SyncCardButton(card, spec)
    local actions = card and card:FindFirstChild("Actions")
    local template = actions and actions:FindFirstChild("Equip")
    if not template then
        return
    end

    local button = card:FindFirstChild(spec.Name)
    if button and not button:GetAttribute("CrypticFixed") then
        button:Destroy()
        button = nil
    end
    if not button then
        if not template:FindFirstChild("Button") or not template:FindFirstChild("Main") then
            return
        end
        button = template:Clone()
        button.Name = spec.Name
        button:SetAttribute("CrypticFixed", true)
        button.LayoutOrder = 0
        local zShift = Enchanting.ButtonZ - button.ZIndex
        for _, item in ipairs({ button, table.unpack(button:GetDescendants()) }) do
            if item:IsA("GuiObject") then
                item.ZIndex += zShift
            end
        end
        for _, descendant in ipairs(button:GetDescendants()) do
            if descendant.Name == "ControllerKeybind" then
                descendant.Visible = false
            end
        end
        local tagService = game:GetService("CollectionService")
        local templateMain = template:FindFirstChild("Main")
        local templateTitle = templateMain and templateMain:FindFirstChild("Title")
        for _, item in ipairs({ button, table.unpack(button:GetDescendants()) }) do
            for _, tag in ipairs(tagService:GetTags(item)) do
                tagService:RemoveTag(item, tag)
            end
        end
        local main = button:FindFirstChild("Main")
        local title = main and main:FindFirstChild("Title")
        if main and templateMain then
            main.BackgroundColor3 = spec.Color
        end
        if title and templateTitle then
            title.TextColor3 = Color3.new(1, 1, 1)
            title.TextTransparency = 0
        end
        button.Visible = false
        button.Parent = card
    end

    if not Enchanting.Wired[button] then
        local press = button:FindFirstChild("Button")
        if press then
            press.Activated:Connect(spec.Press)
            Enchanting.Wired[button] = true
        end
    end

    local tags = card:FindFirstChild("Tags")
    local cardSize = card.AbsoluteSize
    if not tags or cardSize.X <= 0 or cardSize.Y <= 0 then
        button.Visible = false
        return
    end
    local width = 0.46
    local height = 0.065
    button.AnchorPoint = Vector2.zero
    button.Position = UDim2.fromScale(
        (tags.AbsolutePosition.X - card.AbsolutePosition.X) / cardSize.X,
        (tags.AbsolutePosition.Y - card.AbsolutePosition.Y) / cardSize.Y - (height + 0.01) * spec.Row
    )
    button.Size = UDim2.fromScale(width, height)

    local title = button:FindFirstChild("Main") and button.Main:FindFirstChild("Title")
    if title and title:IsA("TextLabel") and title.Text ~= spec.Title then
        title.Text = spec.Title
    end

    local select = card:FindFirstChild("InfoBackground") and card.InfoBackground:FindFirstChild("Select")
    local selectShown = select and select.Visible
    button.Visible = not selectShown and Enchanting.ReadCardText(card, { "PetBasicInfo", "PetName" }) ~= nil
end

function Enchanting.ReadSelection()
    if Enchanting.Syncing then
        return
    end
    table.clear(Enchanting.Selected)
    Enchanting.UseEquipped = false
    if Toggles.EnchantMulti.Value then
        Enchanting.UseEquipped = Options.EnchantPets.Value[Enchanting.EquippedLabel] == true
        for label, ticked in pairs(Options.EnchantPets.Value) do
            local id = ticked and Enchanting.KeyByLabel[label]
            if id then
                Enchanting.Selected[id] = true
            end
        end
    else
        local id = Options.EnchantPet.Value and Enchanting.KeyByLabel[Options.EnchantPet.Value]
        if id then
            Enchanting.Selected[id] = true
        end
    end
    task.spawn(Enchanting.SyncNow)
end

function Enchanting.Refresh()
    local data = getData()
    if not data then
        return
    end

    if Enchanting.UsePlan() then
        Enchanting.SyncSlots(data)
    end

    local labels, keyByLabel, ticked = { Enchanting.EquippedLabel }, {}, {}
    ticked[Enchanting.EquippedLabel] = Enchanting.UseEquipped or nil
    local equipped = Machines.Equipped(data)
    local ordered = {}
    for _, entry in ipairs(Enchanting.GetPets(data)) do
        if equipped[entry.Id] then
            table.insert(ordered, entry)
        end
    end
    for _, entry in ipairs(Enchanting.GetPets(data)) do
        if not equipped[entry.Id] then
            table.insert(ordered, entry)
        end
    end
    for _, entry in ipairs(ordered) do
        local pet = entry.Pet
        local label = `{pet.Name} ({Enchanting.ShortId(entry.Id)}) | {pet.Tier} | Lv {pet.Level or 1} | {Enchanting.All(pet)}`
        table.insert(labels, label)
        keyByLabel[label] = entry.Id
        if Enchanting.Selected[entry.Id] then
            ticked[label] = true
        end
    end

    local signature = table.concat(labels, "\n")
    if signature == Enchanting.Signature then
        return
    end
    Enchanting.Signature = signature
    Enchanting.KeyByLabel = keyByLabel

    Enchanting.Syncing = true
    local singleLabels = table.move(labels, 2, #labels, 1, {})
    local pickedLabel
    for _, label in ipairs(singleLabels) do
        if not pickedLabel and Enchanting.Selected[keyByLabel[label]] then
            pickedLabel = label
        end
    end
    Options.EnchantPets:SetValues(labels)
    Options.EnchantPets:SetValue(ticked)
    Options.EnchantPet:SetValues(singleLabels)
    Options.EnchantPet:SetValue(pickedLabel)
    Enchanting.Syncing = false
end

function Enchanting.Stop()
    if Enchanting.Auto then
        Enchanting.Call("AutoStop")
        Enchanting.Auto = nil
        Enchanting.Log("Stopped. The pet stays in the machine until you claim it (Claim Pet Now) or start again")
    end
    if Toggles.EnchantGoTo.Value and not anyCrafterOn() then
        Machines.ReturnHome()
    end
end

function Enchanting.UseForMachine(id)
    local data = getData()
    local pet = data and id and Enchanting.OwnedById(data)[id]
    if not pet then
        Library:Notify("Click a pet first", 4)
        return
    end
    pcall(Enchanting.Refresh)
    local label
    for text, petId in pairs(Enchanting.KeyByLabel) do
        if petId == id then
            label = text
        end
    end
    if not label then
        Library:Notify("The pet is not in the list yet, try again in a moment", 4)
        return
    end
    if Toggles.EnchantMulti.Value then
        local value = table.clone(Options.EnchantPets.Value)
        value[label] = true
        Options.EnchantPets:SetValue(value)
    else
        Options.EnchantPet:SetValue(label)
    end
    Library:Notify(`{pet.Name} is selected for the Enchant machine`, 3)
end

function Enchanting.BuildUI(Box)
    Box:AddToggle("AutoEnchant", {
        Text = "Auto Enchant",
        Default = false,
        Tooltip = "Starts the game's own Auto Enchant on your pet. It keeps rolling on the server while you do other things, and you get the pet back when it has the enchants you want. Costs gems per roll",
        Callback = function(value)
            if value then
                Enchanting.Auto = nil
                Enchanting.Failures = 0
                Enchanting.PausedUntil = 0
            else
                task.spawn(Enchanting.Stop)
            end
        end,
    })

    Box:AddLabel({
        Text = "How to pick a pet: right click it in your inventory (on mobile hold it) and press Use for Enchant machine. Or open the pet info card and press the green Use for Enchant machine button.",
        DoesWrap = true,
    })

    Box:AddToggle("EnchantMulti", {
        Text = "Multiple Pets Mode",
        Default = false,
        Tooltip = "Off: one pet, and you pick the enchants for each slot. On: several pets one after the other, with one enchant list for all of them",
        Callback = function()
            task.spawn(Enchanting.ReadSelection)
        end,
    })

    local SingleBox = Box:AddDependencyBox()
    SingleBox:AddDropdown("EnchantPet", {
        Text = "Pet",
        Values = {},
        Multi = false,
        AllowNull = true,
        Searchable = true,
        Tooltip = "The pet that gets enchanted. You can also right click a pet in your inventory and press Use for Enchant machine",
    })
    SingleBox:AddToggle("EnchantSameAll", {
        Text = "Same Enchants For Every Slot",
        Default = false,
        Tooltip = "Off: every slot of the pet gets its own list. On: one list for all slots",
        Callback = function()
            task.spawn(Enchanting.SyncNow)
        end,
    })
    SingleBox:SetupDependencies({
        { Toggles.EnchantMulti, false },
    })

    local SameBox = Box:AddDependencyBox()
    SameBox:AddDropdown("EnchantWantedAll", {
        Text = "Wanted Enchants",
        Values = Enchanting.Names,
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "Every slot is rolled until it has one of these",
    })
    SameBox:SetupDependencies({
        { Toggles.EnchantMulti, false },
        { Toggles.EnchantSameAll, true },
    })

    local SlotBox = Box:AddDependencyBox()
    Enchanting.SlotBox = SlotBox
    Enchanting.PlanLabel = SlotBox:AddLabel("Slots: 0")
    SlotBox:SetupDependencies({
        { Toggles.EnchantMulti, false },
        { Toggles.EnchantSameAll, false },
    })

    local MultiBox = Box:AddDependencyBox()
    MultiBox:AddDropdown("EnchantPets", {
        Text = "Pets",
        Values = {},
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "The pets that get enchanted, one after the other. Equipped Pets = every pet you have equipped right now",
    })
    MultiBox:AddDropdown("EnchantWanted", {
        Text = "Wanted Enchants",
        Values = Enchanting.Names,
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "Every slot of every pet is rolled until it has one of these",
    })
    MultiBox:SetupDependencies({
        { Toggles.EnchantMulti, true },
    })

    Box:AddToggle("EnchantGoTo", {
        Text = "Go To Machine",
        Default = true,
        Tooltip = "Teleports to the Enchant machine to start and to claim, and back while the machine works. The rolling itself runs on the server, so you can leave",
    })

    Box:AddToggle("EnchantMachineSpeedOnly", {
        Text = "Only Speed Boost the Machine",
        Default = false,
        Tooltip = "You enchant in the game as usual and pick everything there, only the machine's roll animation runs at the Machine Speed set here",
        Callback = Enchanting.SyncMachineSpeed,
    })

    Box:AddSlider("EnchantMachineSpeed", {
        Text = "Machine Speed",
        Default = 8,
        Min = 1,
        Max = 8,
        Rounding = 1,
        Suffix = "x",
        Callback = Enchanting.SyncMachineSpeed,
    })

    Box:AddButton({
        Text = "Claim Pet Now",
        Func = function()
            task.spawn(Enchanting.ClaimNow)
        end,
        Tooltip = "Goes to the machine and takes the pet out. It keeps the enchant of the last roll, even if you did not want it",
    })

    Enchanting.Label = Box:AddLabel("Rolls: 0 | Kept: 0 | Spent: 0 gems | idle")
    Enchanting.LogLabel = Box:AddLabel({
        Text = "Log: nothing yet",
        DoesWrap = true,
    })

    Options.EnchantPets:OnChanged(Enchanting.ReadSelection)
    Options.EnchantPet:OnChanged(Enchanting.ReadSelection)
end

local Defense = {
    Opponents = {},
    Failures = {},
    Spot = getgenv().TapSimDefenseSpot or { Position = Vector3.new(-169.69, 2020.27, -1794.68) },
    Over = nil,
    Waves = 0,
    Runs = 0,
    Label = nil,
}

function Defense.Remove(id)
    local index = table.find(Defense.Opponents, id)
    if index then
        table.remove(Defense.Opponents, index)
    end
end

function Defense.LoadArena()
    local entrance = Defense.GetEntrance()
    if entrance then
        Defense.Spot.Position = entrance.Position
        return entrance
    end
    if Defense.Spot.Position then
        streamAround(Defense.Spot.Position)
    end
    local deadline = os.clock() + 3
    repeat
        entrance = Defense.GetEntrance()
        if not entrance then
            task.wait(0.25)
        end
    until entrance or os.clock() >= deadline
    if not entrance then
        Worlds.Travel("Spawn")
        Go.WaitForIsland("Spawn", 6)
        deadline = os.clock() + 5
        repeat
            entrance = Defense.GetEntrance()
            if not entrance then
                task.wait(0.25)
            end
        until entrance or os.clock() >= deadline
    end
    if entrance then
        Defense.Spot.Position = entrance.Position
    end
    return entrance
end

function Defense.GetEntrance()
    local island = workspace:FindFirstChild("WaveDefence Island")
    local arena = island and island:FindFirstChild("WaveDefense")
    return arena and arena:FindFirstChild("Colosseum")
end

function Defense.UpdateStatus(text)
    Defense.Label:SetText(`Runs: {Defense.Runs} | {text}`)
end

function Defense.Attack(id, critical)
    local remote = critical and ColosseumFunctions.CriticalAttackOpponent or ColosseumFunctions.AttackOpponent
    local ok, result = pcall(remote.InvokeServer, remote, id)
    local failed = not ok or type(result) ~= "table" or result.Success == false or result.Error ~= nil
    if failed then
        Defense.Failures[id] = (Defense.Failures[id] or 0) + 1
        if Defense.Failures[id] >= DEFENSE_MAX_FAILURES then
            Defense.Remove(id)
        end
    elseif result.Defeated == true or result.Killed == true or result.Dead == true then
        Defense.Remove(id)
    end
end

function Defense.IsShown(object)
    while object and not object:IsA("PlayerGui") do
        if (object:IsA("GuiObject") and not object.Visible) or (object:IsA("ScreenGui") and not object.Enabled) then
            return false
        end
        object = object.Parent
    end
    return object ~= nil
end

function Defense.PressButton(pattern)
    local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not gui or not firesignal then
        return false
    end
    for _, button in ipairs(gui:GetDescendants()) do
        if (button:IsA("TextButton") or button:IsA("ImageButton")) and Defense.IsShown(button) then
            local isMatch = button:IsA("TextButton") and button.Text:lower():match(pattern) ~= nil
            if not isMatch then
                for _, label in ipairs(button:GetDescendants()) do
                    if label:IsA("TextLabel") and label.Text:lower():match(pattern) then
                        isMatch = true
                        break
                    end
                end
            end
            if isMatch then
                for _, signal in ipairs({ button.MouseButton1Down, button.MouseButton1Up, button.MouseButton1Click, button.Activated }) do
                    pcall(firesignal, signal)
                end
                return true
            end
        end
    end
    return false
end

function Defense.PressPlay()
    return Defense.PressButton("^%s*play%s*$")
end

function Defense.Dismiss()
    return Defense.PressButton("^%s*not now%s*$")
end

function Defense.ClaimReward()
    local data = getData()
    local colosseum = data and data.Colosseum
    local pending = colosseum and colosseum.PendingReward
    if type(pending) ~= "table" or next(pending) == nil then
        return false
    end
    local hasRelic = type(colosseum.Relic) == "table" and next(colosseum.Relic) ~= nil
    local takeNew = not hasRelic or Options.DefenseRelic.Value == "Take New"
    pcall(ColosseumFunctions.ClaimMinigameReward.InvokeServer, ColosseumFunctions.ClaimMinigameReward, takeNew and "replace" or "keep")
    return true
end

function Defense.Start(entrance)
    local root = getRoot()
    if not root then
        return nil, "No character"
    end

    if Toggles.DefenseTeleport.Value then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = entrance.CFrame * CFrame.new(0, 3, 0)
        task.wait(1)
    end

    local menuDeadline = os.clock() + 3
    local pressed = false
    while not pressed and os.clock() < menuDeadline do
        pressed = Defense.PressPlay()
        if not pressed then
            task.wait(0.25)
        end
    end
    if pressed then
        local startDeadline = os.clock() + 4
        while #Defense.Opponents == 0 and Defense.Over == nil and os.clock() < startDeadline do
            task.wait(0.1)
        end
        if #Defense.Opponents > 0 or Defense.Over ~= nil then
            return {}
        end
    end

    local ok, answer = pcall(ColosseumFunctions.StartWaveDefense.InvokeServer, ColosseumFunctions.StartWaveDefense)
    if not ok or type(answer) ~= "table" then
        return nil, "Could not start"
    end
    if answer.OnCooldown then
        return nil, "Cooldown", tonumber(answer.Remaining) or 60
    end
    if answer.Error then
        return nil, tostring(answer.Error)
    end
    return answer
end

function Defense.Run()
    Defense.ClaimReward()
    Defense.Dismiss()
    local data = getData()
    local colosseum = data and data.Colosseum
    local readyAt = colosseum and (tonumber(colosseum.Cooldown) or 0) + DEFENSE_COOLDOWN_SECONDS or 0
    if os.time() < readyAt then
        return "Cooldown", readyAt - os.time()
    end

    local entrance = Defense.LoadArena()
    local root = getRoot()
    if not entrance or not root then
        return "Error", "Arena not loaded"
    end

    local origin = root.CFrame
    table.clear(Defense.Opponents)
    table.clear(Defense.Failures)
    Defense.Over = nil

    local answer, failure, remaining = Defense.Start(entrance)
    if not answer then
        Defense.Dismiss()
        root = getRoot()
        if root and Toggles.DefenseTeleport.Value then
            safeReturn(origin)
        end
        return failure, remaining or failure
    end

    Defense.Runs += 1
    local deadline = os.clock() + DEFENSE_TIMEOUT
    local nextCritical = 0
    while Defense.Over == nil and Toggles.AutoDefense.Value and not Library.Unloaded and os.clock() < deadline do
        local id = Defense.Opponents[1]
        if id then
            local critical = os.clock() >= nextCritical
            if critical then
                nextCritical = os.clock() + DEFENSE_CRITICAL_DELAY
            end
            Defense.Attack(id, critical)
            Defense.UpdateStatus(`fighting | targets: {#Defense.Opponents}`)
            task.wait(DEFENSE_ATTACK_DELAY)
        else
            Defense.UpdateStatus("fighting | waiting for pets")
            task.wait(0.1)
        end
    end

    if Defense.Over == nil then
        pcall(ColosseumFunctions.EndWaveDefense.InvokeServer, ColosseumFunctions.EndWaveDefense)
    else
        task.wait(DEFENSE_RETURN_DELAY)
    end
    pcall(ColosseumFunctions.ReturnFromArena.InvokeServer, ColosseumFunctions.ReturnFromArena)
    task.wait(0.5)
    Defense.ClaimReward()
    Defense.Dismiss()

    root = getRoot()
    if root and Toggles.DefenseTeleport.Value then
        safeReturn(origin)
    end

    local waves = type(Defense.Over) == "table" and tonumber(Defense.Over.WavesCompleted) or 0
    return "Complete", waves
end

local function buyRiftDoubleJump(line, nextIndex)
    local islandName = line.Islands and line.Islands[nextIndex]
    local function findRiftJumpMachine()
        local worldRoot = workspace:FindFirstChild(RiftIslandConfig.Root)
        local folder = worldRoot and worldRoot:FindFirstChild(islandName or RiftIslandConfig.Spawn.Folder)
        return folder and folder:FindFirstChild("double jump machine", true)
    end
    local root = getRoot()
    if not root then
        return
    end

    local island = islandName and RiftIslandConfig.Islands[islandName]
    streamAround(island and island.Floor or RiftIslandConfig.Spawn.Box.Position)
    local machine = findRiftJumpMachine()
    local deadline = os.clock() + 4
    while not machine and os.clock() < deadline and not Library.Unloaded do
        task.wait(0.25)
        machine = findRiftJumpMachine()
    end
    root = getRoot()
    if not machine or not root then
        Machines.RiftJumpRetryAt = os.clock() + 30
        return
    end

    local origin = root.CFrame
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = machine:GetPivot() * CFrame.new(0, 4, 0)
    task.wait(0.5)
    local ok, result = pcall(PhysicalUpgradePurchase.InvokeServer, PhysicalUpgradePurchase, {
        Index = nextIndex,
        Upgrade = PhysicalUpgradeConfig.RiftJumpLine,
    })
    if not (ok and type(result) == "table" and result.Success == true) then
        Machines.RiftJumpRetryAt = os.clock() + 30
    end
    task.wait(0.2)
    if getRoot() then
        safeReturn(origin)
    end
end

local function buyDoubleJump(data)
    local inRift = WorldConfig.Get(data) ~= WorldConfig.Main
    local line = PhysicalUpgradeConfig.Get(inRift and PhysicalUpgradeConfig.RiftJumpLine or JUMP_UPGRADE)
    if not line then
        return
    end
    local nextIndex = PhysicalUpgradeConfig.GetOwned(data, line) + 1
    local price = PhysicalUpgradeConfig.GetPrice(line, nextIndex)
    local balance = tonumber(data.Currencies[line.Currency]) or 0
    if not price or balance < price or PhysicalUpgradeConfig.GetLockedIsland(data, line, nextIndex) ~= nil then
        return
    end

    if inRift then
        if os.clock() >= (Machines.RiftJumpRetryAt or 0) then
            Machines.Run(buyRiftDoubleJump, line, nextIndex)
        end
        return
    end

    local island = line.Islands[nextIndex] or data.Progression.Island
    local session = Go.To(island, function()
        local folder = workspace.Ts2Islands:FindFirstChild(island)
        return folder and folder:FindFirstChild("double jump machine")
    end)
    if not session then
        return
    end
    pcall(PhysicalUpgradePurchase.InvokeServer, PhysicalUpgradePurchase, {
        Index = nextIndex,
        Upgrade = JUMP_UPGRADE,
    })
    Go.Back(session)
end

local function claimCompletedQuests(data)
    local now = os.clock()
    for name, quest in pairs(data.Quests or {}) do
        local lastAttempt = questAttempts[name]
        if quest.Completed == true and quest.Claimed ~= true and (not lastAttempt or now - lastAttempt >= QUEST_RETRY_SECONDS) then
            questAttempts[name] = now
            pcall(ClaimQuest.InvokeServer, ClaimQuest, { Quest = name })
        end
    end
end

HatchRenderer.Play = function(self, model, config, onDone, ...)
    if Toggles.HatchNoAnimation.Value then
        if onDone then
            task.spawn(onDone)
        end
        return
    end
    return originalHatchPlay(self, model, config, onDone, ...)
end

SoundController.Play = function(self, name, ...)
    if Toggles.HatchNoSounds.Value and HATCH_SOUNDS[name] then
        return
    end
    return originalSoundPlay(self, name, ...)
end

local hatchOrigin
Go.EggTravel = { Home = nil, Last = 0, Cooldown = 4, SearchedAt = {} }
Go.HatchGuard = { StartedAt = nil, StartedEgg = nil, Failures = 0, Attempt = 0, WaitUntil = 0 }
Go.HatchOffsets = {
    Vector3.new(0, 0, 4),
    Vector3.new(4, 0, 0),
    Vector3.new(0, 0, -4),
    Vector3.new(-4, 0, 0),
    Vector3.new(0, 0, 2),
}

function Go.ReachPosition(egg)
    local eggs = workspace:FindFirstChild("Eggs")
    local model = eggs and eggs:FindFirstChild(egg)
    if model and model:IsA("Model") then
        local holder = model:FindFirstChild("Egg")
        local part
        if holder and holder:IsA("BasePart") then
            part = holder
        elseif holder and holder:IsA("Model") then
            part = holder.PrimaryPart or holder:FindFirstChildWhichIsA("BasePart", true)
        end
        part = part or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
        local ok, idle = pcall(function()
            return require(ReplicatedStorage.Modules.Client.Pets.EggIdleAnimation).GetPosition(model)
        end)
        if ok and typeof(idle) == "Vector3" then
            return idle
        end
        if part then
            return part.Position
        end
    end
    return getEggPosition(egg)
end

function Go.FindEgg(egg)
    local position = getEggPosition(egg)
    if position then
        return position
    end
    local searchedAt = Go.EggTravel.SearchedAt[egg]
    if searchedAt and os.clock() - searchedAt < 6 then
        return nil
    end
    Go.EggTravel.SearchedAt[egg] = os.clock()

    local config = LaunchEggConfig[egg]
    local island = config and config.Island
    local points = {}
    if island then
        local ok, landings = pcall(require, ReplicatedStorage.Shared.Progression.IslandLandings)
        local landing = ok and type(landings) == "table" and landings[island]
        if landing and typeof(landing.Position) == "Vector3" then
            table.insert(points, landing.Position)
        end
        local parts = workspace:FindFirstChild("IslandParts")
        local part = parts and parts:FindFirstChild(island)
        if part and part:IsA("BasePart") then
            table.insert(points, part.Position)
        end
        local islandPosition = getIslandPosition(island)
        if islandPosition then
            table.insert(points, islandPosition)
        end
    elseif config and config.Zone and config.Zone ~= "Spawn" then
        local zones = workspace:FindFirstChild("Zones")
        local portals = zones and zones:FindFirstChild("Portals")
        local portal = portals and portals:FindFirstChild(config.Zone)
        local anchor = portal and (portal:IsA("BasePart") and portal or portal:FindFirstChildWhichIsA("BasePart", true))
        if anchor then
            table.insert(points, anchor.Position)
        end
    end

    for _, point in ipairs(points) do
        streamAround(point)
        local deadline = os.clock() + 1.5
        repeat
            position = getEggPosition(egg)
            if not position then
                task.wait(0.25)
            end
        until position or os.clock() >= deadline
        if position then
            return position
        end
    end
    return nil
end

function Go.EggTravel.Enter(egg)
    local config = LaunchEggConfig[egg]
    local target = config and config.Island or "Spawn"
    local current = Go.CurrentIsland()
    if not current or current == target or os.clock() - Go.EggTravel.Last < Go.EggTravel.Cooldown then
        return
    end
    local knownRoot = getRoot()
    local known = getEggPosition(egg)
    if knownRoot and known and (knownRoot.Position - known).Magnitude < 150 then
        return
    end
    Go.EggTravel.Last = os.clock()
    Go.EggTravel.Home = Go.EggTravel.Home or current
    local root = getRoot()
    hatchOrigin = hatchOrigin or (root and root.CFrame)
    Worlds.Travel(target)
    Go.WaitForIsland(target, 8)
    task.wait(0.5)
end

local function moveNearEgg(position, attempt, force)
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root or (not force and (root.Position - position).Magnitude <= HATCH_NEAR_DISTANCE) then
        return
    end
    hatchOrigin = hatchOrigin or root.CFrame
    local offsets = Go.HatchOffsets
    Go.Place(position + offsets[((attempt or 0) % #offsets) + 1], 3)
end

function Go.ToggleGameAutoHatch(controller, egg)
    local getIdentity = getthreadidentity or getidentity
    local setIdentity = setthreadidentity or setidentity
    local previous = getIdentity and getIdentity()
    if setIdentity then
        pcall(setIdentity, 2)
    end
    local ok = pcall(controller.ToggleAutoHatch, controller, egg)
    if setIdentity and previous then
        pcall(setIdentity, previous)
    end
    return ok
end

local function stopGameAutoHatch()
    local ok, controller = pcall(require, ReplicatedStorage.Controllers.Pets.EggController)
    local running = ok and controller:GetAutoHatchEgg()
    if running then
        Go.ToggleGameAutoHatch(controller, running)
    end
end

local function returnFromEgg()
    local home = Go.EggTravel.Home
    Go.EggTravel.Home = nil
    if home and Go.CurrentIsland() ~= home then
        Worlds.Travel(home)
        Go.WaitForIsland(home, 8)
        task.wait(0.5)
    end
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root and hatchOrigin then
        safeReturn(hatchOrigin)
    end
    hatchOrigin = nil
end

local Window = Library:CreateWindow({
    Title = "Cryptic x Tap Simulator Reborn",
    Footer = ".gg/XDpsSW7Ybs",
    Icon = 120217226033572,
    NotifySide = "Right",
    Center = true,
    AutoShow = true,
    ToggleKeybind = Enum.KeyCode.RightControl,
    Folder = "TapSimReborn",
})

local Tabs = {
    Main = Window:AddTab("Main", "layout-grid"),
    Hatch = Window:AddTab("Hatch", "egg"),
    Pets = Window:AddTab("Pets", "paw-print"),
    Quests = Window:AddTab("Quests", "scroll"),
    Machines = Window:AddTab("Machines", "cog"),
    Upgrades = Window:AddTab("Upgrades", "trending-up"),
    Event = Window:AddTab("Event", "calendar"),
    Expeditions = Window:AddTab("Expeditions", "ship"),
    Minigames = Window:AddTab("Minigames", "gamepad-2"),
    CrystalMine = Window:AddTab("Crystal Mine", "pickaxe"),
    Fishing = Window:AddTab("Fishing", "fish"),
    Worlds = Window:AddTab("Worlds", "map"),
    Server = Window:AddTab("Server", "server"),
    Performance = Window:AddTab("Performance", "gauge"),
    Character = Window:AddTab("Character", "user"),
    Webhooks = Window:AddTab("Webhooks", "webhook"),
    Misc = Window:AddTab("Misc", "wrench"),
}

local HATCH_RATE_WINDOW = 60

local HatchStats = {
    Pets = 0,
    Hatches = 0,
    Spent = 0,
    LastPrice = 0,
    StartedAt = nil,
    Samples = {},
    Labels = {},
}

function HatchStats.Reset()
    HatchStats.Pets = 0
    HatchStats.Hatches = 0
    HatchStats.Spent = 0
    HatchStats.StartedAt = os.clock()
    table.clear(HatchStats.Samples)
end

function HatchStats.Record(pets, price)
    HatchStats.StartedAt = HatchStats.StartedAt or os.clock()
    HatchStats.Pets += pets
    HatchStats.Hatches += 1
    HatchStats.Spent += price
    HatchStats.LastPrice = price
    table.insert(HatchStats.Samples, { Time = os.clock(), Pets = pets })
end

function HatchStats.Rate()
    local now = os.clock()
    while HatchStats.Samples[1] and HatchStats.Samples[1].Time < now - HATCH_RATE_WINDOW do
        table.remove(HatchStats.Samples, 1)
    end
    local total = 0
    for _, sample in ipairs(HatchStats.Samples) do
        total += sample.Pets
    end
    local span = math.min(HATCH_RATE_WINDOW, now - (HatchStats.StartedAt or now))
    return span >= 2 and total / span or 0
end

function HatchStats.Update(data)
    local labels = HatchStats.Labels
    if not labels.Hatched then
        return
    end

    local rate = HatchStats.Rate()
    local elapsed = HatchStats.StartedAt and os.clock() - HatchStats.StartedAt or 0
    labels.Hatched:SetText(`Hatched: {formatAmount(HatchStats.Pets)} pets in {HatchStats.Hatches} hatches`)
    labels.Speed:SetText(rate > 0 and `Speed: {formatAmount(rate * 60)}/min | {formatAmount(rate * 3600)}/h` or "Speed: -")
    labels.Time:SetText(`Run time: {formatDuration(math.floor(elapsed))} | {HatchStats.Hatches > 0 and string.format("%.2f", elapsed / HatchStats.Hatches) or "-"}s per hatch`)

    local perHour = elapsed > 5 and HatchStats.Spent / elapsed * 3600 or 0
    labels.Cost:SetText(`Cost: {formatAmount(HatchStats.LastPrice)} per hatch | {formatAmount(HatchStats.Spent)} spent | {formatAmount(perHour)}/h`)

    local pets = data and data.Pets
    local owned = pets and countEntries(pets.Owned or {}) or 0
    local limit = pets and pets.StorageLimit or 0
    local free = limit - owned
    local full = "idle"
    if limit > 0 and free <= 0 then
        full = "FULL"
    elseif rate > 0 then
        full = formatDuration(math.ceil(free / rate))
    end
    labels.Storage:SetText(`Storage: {owned}/{limit} | full in: {full}`)

    local world = data and WorldConfig.Get(data) or WorldConfig.Main
    local coins = data and WorldConfig.GetCoins(data, world) or 0
    local affordable = HatchStats.LastPrice > 0 and math.floor(coins / HatchStats.LastPrice) or 0
    labels.Coins:SetText(`{world.CoinName}: {formatAmount(coins)} | {formatAmount(affordable)} hatches affordable`)
end

local MiningFolder = ReplicatedStorage.Shared.Minigames.Mining
local CrystalMine = {
    Remotes = ReplicatedStorage:WaitForChild("RemoteServices"):WaitForChild("MiningService"):WaitForChild("RF"),
    Config = require(MiningFolder.MiningConfig),
    Save = require(MiningFolder.MineSave),
    World = require(MiningFolder.MiningWorld),
    Ores = require(MiningFolder.OreTypes),
    Daily = require(MiningFolder.DailyShop),
    OreNames = {},
    DailyIds = {},
    State = nil,
    Size = nil,
    Removed = {},
    OreMap = {},
    OreSeed = nil,
    OreCache = {},
    CacheSeed = nil,
    Scanning = false,
    Blocked = {},
    DailyDone = {},
    DailyCount = {},
    ShopBlock = {},
    Busy = false,
    Mined = 0,
    Sold = 0,
    Bought = 0,
    LastRefresh = 0,
    LastSell = 0,
    LastShop = 0,
}

for _, ore in ipairs(CrystalMine.Ores.List) do
    table.insert(CrystalMine.OreNames, ore.name)
end
table.sort(CrystalMine.OreNames, function(a, b)
    local first, second = CrystalMine.Ores.ByName[a].value, CrystalMine.Ores.ByName[b].value
    if first ~= second then
        return first > second
    end
    return a < b
end)

for id in pairs(CrystalMine.Daily.ById) do
    table.insert(CrystalMine.DailyIds, id)
end
table.sort(CrystalMine.DailyIds)

function CrystalMine.Invoke(name, ...)
    local remote = CrystalMine.Remotes:FindFirstChild(name)
    if not remote then
        return nil
    end
    local ok, result = pcall(remote.InvokeServer, remote, ...)
    return ok and type(result) == "table" and result or nil
end

function CrystalMine.Apply(state)
    CrystalMine.State = state
    CrystalMine.LastRefresh = os.clock()
    local grid = CrystalMine.World.Marker()
    if not grid then
        return
    end
    local x, y, z = CrystalMine.Config.Dimensions(grid)
    CrystalMine.Size = Vector3.new(x, y, z)
    CrystalMine.Removed = CrystalMine.Save.Decode(state.Removed, x, y, z)
end

function CrystalMine.Refresh()
    local state = CrystalMine.Invoke("State")
    if state then
        CrystalMine.Apply(state)
    end
    return state
end

function CrystalMine.Merge(answer)
    local state = CrystalMine.State
    if not state or type(answer) ~= "table" then
        return
    end
    for key, value in pairs(answer) do
        if key ~= "Removed" then
            state[key] = value
        end
    end
end

function CrystalMine.OreAt(cell)
    local seed = CrystalMine.State.Seed
    if CrystalMine.CacheSeed ~= seed then
        CrystalMine.OreCache = {}
        CrystalMine.CacheSeed = seed
    end
    local key = CrystalMine.Config.Key(cell.X, cell.Y, cell.Z)
    local ore = CrystalMine.OreCache[key]
    if ore == nil then
        local found = CrystalMine.Config.Ore(seed, cell.X, cell.Y, cell.Z)
        ore = found or false
        CrystalMine.OreCache[key] = ore
    end
    return ore or nil
end

function CrystalMine.Scan(seed)
    if CrystalMine.Scanning or CrystalMine.OreSeed == seed or not CrystalMine.Size then
        return
    end
    CrystalMine.Scanning = true
    CrystalMine.OreMap = {}
    CrystalMine.OreSeed = nil
    local size = CrystalMine.Size
    local map = {}
    local ok = pcall(function()
        local steps = 0
        for y = 0, size.Y - 1 do
            for x = 0, size.X - 1 do
                for z = 0, size.Z - 1 do
                    local ore = CrystalMine.Config.Ore(seed, x, y, z)
                    if ore then
                        map[ore.name] = map[ore.name] or {}
                        table.insert(map[ore.name], Vector3.new(x, y, z))
                    end
                    steps += 1
                    if steps % 500 == 0 then
                        task.wait()
                        if Library.Unloaded then
                            error("unloaded")
                        end
                    end
                end
            end
        end
    end)
    if ok then
        CrystalMine.OreMap = map
        CrystalMine.OreSeed = seed
    end
    CrystalMine.Scanning = false
end

function CrystalMine.CountOre(name)
    local total = 0
    for _, cell in ipairs(CrystalMine.OreMap[name] or {}) do
        if not CrystalMine.Removed[CrystalMine.Config.Key(cell.X, cell.Y, cell.Z)] then
            total += 1
        end
    end
    return total
end

function CrystalMine.Frontier()
    local size, removed, config = CrystalMine.Size, CrystalMine.Removed, CrystalMine.Config
    local seen, list = {}, {}
    local now = os.clock()

    local function consider(x, y, z)
        if x < 0 or y < 0 or z < 0 or x >= size.X or y >= size.Y or z >= size.Z then
            return
        end
        local key = config.Key(x, y, z)
        if removed[key] or seen[key] or (CrystalMine.Blocked[key] or 0) > now then
            return
        end
        seen[key] = true
        table.insert(list, Vector3.new(x, y, z))
    end

    for x = 0, size.X - 1 do
        for z = 0, size.Z - 1 do
            consider(x, 0, z)
        end
    end
    for key in pairs(removed) do
        local x, y, z = key:match("^(%d+):(%d+):(%d+)$")
        x, y, z = tonumber(x), tonumber(y), tonumber(z)
        if x then
            for _, offset in ipairs(config.Neighbors) do
                consider(x + offset.X, y + offset.Y, z + offset.Z)
            end
        end
    end
    return list
end

function CrystalMine.StandSpot(grid, cell)
    local config, removed, size = CrystalMine.Config, CrystalMine.Removed, CrystalMine.Size
    local best
    for _, offset in ipairs(config.Neighbors) do
        local x, y, z = cell.X + offset.X, cell.Y + offset.Y, cell.Z + offset.Z
        local inside = x >= 0 and x < size.X and z >= 0 and z < size.Z
        if inside and (y < 0 or removed[config.Key(x, y, z)]) and (not best or y < best.Y) then
            best = Vector3.new(x, y, z)
        end
    end
    return best and config.Position(grid, best.X, best.Y, best.Z) + Vector3.new(0, 1, 0)
end

function CrystalMine.Choose(root, grid, tool)
    local config = CrystalMine.Config
    local frontier = CrystalMine.Frontier()
    if #frontier == 0 then
        return nil, "Mine is cleared"
    end
    local mine = Vector3.new(config.Cell(grid, root.Position))

    if Options.MineMode.Value == "Selected Ores Only" then
        local target, targetOre, targetDistance
        for name, enabled in pairs(Options.MineOres.Value) do
            for _, cell in ipairs(enabled and CrystalMine.OreMap[name] or {}) do
                if not CrystalMine.Removed[config.Key(cell.X, cell.Y, cell.Z)] then
                    local distance = (cell - mine).Magnitude
                    if not targetDistance or distance < targetDistance then
                        target, targetOre, targetDistance = cell, name, distance
                    end
                end
            end
        end
        if not target then
            if CrystalMine.Scanning then
                return nil, "Scanning the mine..."
            end
            return nil, next(Options.MineOres.Value) and "No selected ore left" or "Select ores first"
        end
        local best, bestScore
        for _, cell in ipairs(frontier) do
            local score = (cell - target).Magnitude * 1000 + (cell - mine).Magnitude
            if not bestScore or score < bestScore then
                best, bestScore = cell, score
            end
        end
        return best, `Digging for {targetOre}`
    end

    local reach = math.min(tool.Range - 3, Options.MineRadius.Value * config.BlockSize)
    local preferValuable = Toggles.MinePreferValuable.Value
    local best, bestScore
    for _, cell in ipairs(frontier) do
        local distance = (config.Position(grid, cell.X, cell.Y, cell.Z) - root.Position).Magnitude
        if distance <= reach then
            local score = distance
            if preferValuable then
                local ore = CrystalMine.OreAt(cell)
                score -= (ore and ore.value or 0) * 100
            end
            if not bestScore or score < bestScore then
                best, bestScore = cell, score
            end
        end
    end
    if best then
        return best, "Mining"
    end

    for _, cell in ipairs(frontier) do
        local score = -cell.Y * 1000 + (cell - mine).Magnitude
        if not bestScore or score < bestScore then
            best, bestScore = cell, score
        end
    end
    return best, "Digging deeper"
end

function CrystalMine.Mine(state)
    local root = getRoot()
    local grid = CrystalMine.World.Marker()
    if not root or not grid then
        return "Waiting for your character", 1
    end
    local tool = CrystalMine.Config.Tools[state.Tool or 1] or CrystalMine.Config.Tools[1]
    local cell, text = CrystalMine.Choose(root, grid, tool)
    if not cell then
        return text, 1
    end

    local config = CrystalMine.Config
    if (config.Position(grid, cell.X, cell.Y, cell.Z) - root.Position).Magnitude > tool.Range - 3 then
        local spot = CrystalMine.StandSpot(grid, cell)
        if spot then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CFrame.new(spot)
            task.wait(0.1)
        end
    end

    local key = config.Key(cell.X, cell.Y, cell.Z)
    local result = CrystalMine.Invoke("Hit", state.Id, cell.X, cell.Y, cell.Z)
    if not result then
        return "No answer from the server", 1
    end
    if result.Error then
        local reason = tostring(result.Error)
        if reason:lower():find("full") then
            state.Count = state.Capacity
        else
            CrystalMine.Blocked[key] = os.clock() + 30
        end
        return reason:sub(1, 40), 0.3
    end
    if result.Broken then
        CrystalMine.Removed[key] = true
        CrystalMine.Mined += 1
        state.Count = (state.Count or 0) + (result.Awarded or 0)
    end
    if Toggles.MineVisible.Value and firesignal then
        local event = CrystalMine.Remotes.Parent:FindFirstChild("RE")
        event = event and event:FindFirstChild("PetMine")
        if event then
            local payload = table.clone(result)
            payload.Id = state.Id
            pcall(firesignal, event.OnClientEvent, payload)
        end
    end
    return text, tool.Interval + Options.MineDelay.Value
end

function CrystalMine.Visit(padName, action)
    local root = getRoot()
    local pad = CrystalMine.World.Part(padName)
    if CrystalMine.Busy or not root or not pad then
        return nil
    end
    CrystalMine.Busy = true
    local origin = root.CFrame
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = pad.CFrame * CFrame.new(0, pad.Size.Y / 2 + 3, 0)
    task.wait(0.4)
    local ok, result = pcall(action)
    task.wait(0.2)
    root = getRoot()
    if root then
        root.CFrame = origin
    end
    CrystalMine.Busy = false
    return ok and result or nil
end

function CrystalMine.Sell()
    local state = CrystalMine.State
    if not state or (state.Count or 0) <= 0 then
        return false
    end
    local result = CrystalMine.Visit("Sell", function()
        return CrystalMine.Invoke("Sell")
    end)
    if result and not result.Error then
        CrystalMine.Sold += state.Count or 0
        CrystalMine.Merge(result)
        return true
    end
    return false
end

function CrystalMine.Upgrade()
    local state, config = CrystalMine.State, CrystalMine.Config
    local order = Options.MineBuyFirst.Value == "Pickaxe" and { "Tool", "Bag" } or { "Bag", "Tool" }
    local wanted = {}
    local balance = state.Balance or 0
    for _, kind in ipairs(order) do
        local isTool = kind == "Tool"
        local enabled = isTool and Toggles.MineBuyTool.Value or not isTool and Toggles.MineBuyBag.Value
        local nextItem = isTool and config.Tools[(state.Tool or 1) + 1] or not isTool and config.Bags[(state.Backpack or 1) + 1]
        if enabled and nextItem and balance >= nextItem.Price and (CrystalMine.ShopBlock[nextItem.Name] or 0) < os.clock() then
            table.insert(wanted, { Remote = isTool and "BuyTool" or "BuyStorage", Name = nextItem.Name })
            balance -= nextItem.Price
        end
    end
    if #wanted == 0 then
        return false
    end

    local bought = CrystalMine.Visit("Shop", function()
        local count = 0
        for _, item in ipairs(wanted) do
            local result = CrystalMine.Invoke("Purchase", item.Remote, item.Name)
            if result and not result.Error then
                CrystalMine.Merge(result)
                CrystalMine.Bought += 1
                count += 1
            else
                CrystalMine.ShopBlock[item.Name] = os.clock() + 30
            end
            task.wait(0.2)
        end
        return count
    end)
    return (bought or 0) > 0
end

function CrystalMine.DailyBuy()
    local state = CrystalMine.State
    local day = CrystalMine.Daily.Day(os.time())
    local picks = {}
    for _, offer in ipairs(CrystalMine.Daily.Offers(day)) do
        local doneKey = `{day}:{offer.Id}`
        if Options.MineDailyItems.Value[offer.Id] and not CrystalMine.DailyDone[doneKey] and (state.Balance or 0) >= offer.Price
            and (CrystalMine.ShopBlock[doneKey] or 0) < os.clock() then
            table.insert(picks, { Offer = offer, Key = doneKey })
        end
    end
    if #picks == 0 then
        return false
    end

    local bought = CrystalMine.Visit("Daily", function()
        local count = 0
        for _, pick in ipairs(picks) do
            local stock = pick.Offer.Stock or 1
            while (CrystalMine.DailyCount[pick.Key] or 0) < stock and (CrystalMine.State.Balance or 0) >= pick.Offer.Price do
                local result = CrystalMine.Invoke("DailyBuy", pick.Offer.Id)
                if not result or result.Error then
                    if result and not tostring(result.Error):find("Not enough") then
                        CrystalMine.DailyDone[pick.Key] = true
                    else
                        CrystalMine.ShopBlock[pick.Key] = os.clock() + 30
                    end
                    break
                end
                CrystalMine.Merge(result)
                CrystalMine.DailyCount[pick.Key] = (CrystalMine.DailyCount[pick.Key] or 0) + 1
                CrystalMine.Bought += 1
                count += 1
                task.wait(0.3)
            end
            if (CrystalMine.DailyCount[pick.Key] or 0) >= stock then
                CrystalMine.DailyDone[pick.Key] = true
            end
        end
        return count
    end)
    CrystalMine.Refresh()
    return (bought or 0) > 0
end

function CrystalMine.Enter()
    local session = Go.To("Crystal Cave", CrystalMine.World.Portal)
    if not session then
        return false
    end
    local answer = CrystalMine.Invoke("Enter")
    task.wait(0.5)
    if answer and answer.Active then
        CrystalMine.Refresh()
        local surface = CrystalMine.World.Surface()
        local root = getRoot()
        if surface and root then
            root.CFrame = surface
        end
        return true
    end
    Go.Back(session)
    return false
end

function CrystalMine.Leave()
    CrystalMine.Invoke("Leave")
    task.wait(0.5)
    CrystalMine.Refresh()
end

function CrystalMine.Tick()
    local state = CrystalMine.State
    if not state or os.clock() - CrystalMine.LastRefresh > 4 then
        state = CrystalMine.Refresh() or state
    end
    if not state then
        return "Waiting for mine data", 1
    end
    if not state.Active then
        if Toggles.AutoMine.Value and Toggles.MineAutoEnter.Value and CrystalMine.Enter() then
            return "Entered the mine", 0.5
        end
        return "Not in the mine", 2
    end
    if not CrystalMine.Size then
        CrystalMine.Apply(state)
        return "Loading the mine", 1
    end

    if Options.MineMode.Value == "Selected Ores Only" and CrystalMine.OreSeed ~= state.Seed then
        task.spawn(CrystalMine.Scan, state.Seed)
    end

    local capacity = state.Capacity or 0
    local full = capacity > 0 and (state.Count or 0) >= capacity * Options.MineSellAt.Value / 100
    if full and Toggles.MineAutoSell.Value and os.clock() - CrystalMine.LastSell > 2 then
        CrystalMine.LastSell = os.clock()
        if CrystalMine.Sell() then
            return "Sold the backpack", 0.2
        end
    end

    if os.clock() - CrystalMine.LastShop > 3 then
        CrystalMine.LastShop = os.clock()
        if (Toggles.MineBuyBag.Value or Toggles.MineBuyTool.Value) and CrystalMine.Upgrade() then
            return "Bought an upgrade", 0.3
        end
        if Toggles.MineDaily.Value and CrystalMine.DailyBuy() then
            return "Bought a daily offer", 0.3
        end
    end

    if not Toggles.AutoMine.Value then
        return "Idle", 0.5
    end
    if capacity > 0 and (state.Count or 0) >= capacity and not Toggles.MineAutoSell.Value then
        return "Backpack full", 1
    end
    return CrystalMine.Mine(state)
end

function CrystalMine.OreText()
    local parts = {}
    for _, name in ipairs(CrystalMine.OreNames) do
        if Options.MineOres.Value[name] then
            table.insert(parts, `{name} {CrystalMine.CountOre(name)}`)
        end
    end
    if #parts == 0 then
        return "Left in the mine: select ores above"
    end
    if not CrystalMine.OreSeed then
        return "Left in the mine: press Scan Mine"
    end
    return ("Left in the mine: " .. table.concat(parts, ", ")):sub(1, 160)
end

function CrystalMine.UpdateLabels(status)
    local state = CrystalMine.State
    if not state then
        CrystalMine.StatusLabel:SetText(status)
        return
    end
    CrystalMine.StatusLabel:SetText(`{status} | Bag {state.Count or 0}/{state.Capacity or 0} | Coins {formatAmount(state.Balance or 0)}`)
    CrystalMine.StatsLabel:SetText(`Mined: {CrystalMine.Mined} | Sold: {CrystalMine.Sold} | Bought: {CrystalMine.Bought}`)
    local config = CrystalMine.Config
    local tool, bag = config.Tools[state.Tool or 1], config.Bags[state.Backpack or 1]
    CrystalMine.GearLabel:SetText(`{tool and tool.Name or "?"} | {bag and bag.Name or "?"}`)
end

function CrystalMine.RunAsync(action)
    task.spawn(function()
        if not CrystalMine.State then
            CrystalMine.Refresh()
        end
        if not CrystalMine.State or not CrystalMine.State.Active then
            Library:Notify("Enter the Crystal Mine first", 3)
            return
        end
        local ok, done = pcall(action)
        Library:Notify(ok and done and "Done" or "Nothing to do", 2)
    end)
end

function CrystalMine.BuildUI(Tab)
    local MineBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Auto Mine",
        IconName = "pickaxe",
    })

    MineBox:AddToggle("AutoMine", {
        Text = "Auto Mine",
        Default = false,
        Tooltip = "Breaks blocks yourself. Your pets always mine on their own while you are inside",
    })

    MineBox:AddToggle("MineAutoEnter", {
        Text = "Auto Enter Mine",
        Default = true,
        Tooltip = "Goes to the Crystal Cave portal and enters when you are not inside",
    })

    MineBox:AddToggle("MineVisible", {
        Text = "Show Block Breaking",
        Default = true,
        Tooltip = "Plays the game's own break effect on the blocks the script mines, so you see them break next to you. Turn it off if the mine looks strange",
    })

    MineBox:AddDropdown("MineMode", {
        Text = "Mine Mode",
        Values = { "Everything", "Selected Ores Only" },
        Default = 1,
        Multi = false,
        Tooltip = "Selected Ores Only digs a path straight to the nearest ore you picked",
    })

    MineBox:AddDropdown("MineOres", {
        Text = "Ores To Find",
        Values = CrystalMine.OreNames,
        Default = {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
    })

    MineBox:AddToggle("MinePreferValuable", {
        Text = "Prefer Valuable Ores",
        Default = true,
        Tooltip = "In Everything mode the most valuable block in reach is broken first",
    })

    MineBox:AddSlider("MineRadius", {
        Text = "Mine Radius",
        Default = 3,
        Min = 1,
        Max = 5,
        Rounding = 0,
        Suffix = " blocks",
        Tooltip = "Small = dig deeper faster, big = clear everything around you first",
    })

    MineBox:AddSlider("MineDelay", {
        Text = "Extra Hit Delay",
        Default = 0,
        Min = 0,
        Max = 1,
        Rounding = 2,
        Suffix = "s",
    })

    CrystalMine.StatusLabel = MineBox:AddLabel("Status: waiting")
    CrystalMine.StatsLabel = MineBox:AddLabel("Mined: 0 | Sold: 0 | Bought: 0")
    CrystalMine.OreLabel = MineBox:AddLabel("Left in the mine: select ores above", true)

    MineBox:AddButton({
        Text = "Scan Mine",
        Func = function()
            task.spawn(function()
                if not CrystalMine.State then
                    CrystalMine.Refresh()
                end
                if CrystalMine.State and CrystalMine.Size then
                    CrystalMine.OreSeed = nil
                    CrystalMine.Scan(CrystalMine.State.Seed)
                end
            end)
        end,
    })

    MineBox:AddButton({
        Text = "Enter Mine",
        Func = function()
            task.spawn(CrystalMine.Enter)
        end,
    })

    MineBox:AddButton({
        Text = "Leave Mine",
        Func = function()
            task.spawn(CrystalMine.Leave)
        end,
    })

    local SellBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Backpack And Selling",
        IconName = "backpack",
    })

    SellBox:AddToggle("MineAutoSell", {
        Text = "Auto Sell Ores",
        Default = false,
        Tooltip = "Walks to the sell area when the backpack is full and comes back. Also sells what your pets mined",
    })

    SellBox:AddSlider("MineSellAt", {
        Text = "Sell At",
        Default = 100,
        Min = 10,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })

    SellBox:AddButton({
        Text = "Sell Now",
        Func = function()
            CrystalMine.RunAsync(function()
                CrystalMine.Refresh()
                return CrystalMine.Sell()
            end)
        end,
    })

    local UpgradeBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Upgrades",
        IconName = "trending-up",
    })

    UpgradeBox:AddToggle("MineBuyBag", {
        Text = "Auto Buy Backpack",
        Default = false,
        Tooltip = "Buys the next backpack as soon as you have enough mining coins",
    })

    UpgradeBox:AddToggle("MineBuyTool", {
        Text = "Auto Buy Pickaxe",
        Default = false,
        Tooltip = "Buys the next pickaxe as soon as you have enough mining coins",
    })

    UpgradeBox:AddDropdown("MineBuyFirst", {
        Text = "Buy First",
        Values = { "Backpack", "Pickaxe" },
        Default = 1,
        Multi = false,
        Tooltip = "Which one is bought first when you can afford only one",
    })

    CrystalMine.GearLabel = UpgradeBox:AddLabel("Pickaxe | Backpack")

    UpgradeBox:AddButton({
        Text = "Buy Upgrades Now",
        Func = function()
            CrystalMine.RunAsync(function()
                CrystalMine.Refresh()
                return CrystalMine.Upgrade()
            end)
        end,
    })

    local DailyBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Daily Shop",
        IconName = "shopping-cart",
    })

    DailyBox:AddToggle("MineDaily", {
        Text = "Auto Buy Daily Shop",
        Default = false,
        Tooltip = "Buys the ticked offers with mining coins whenever you can afford them",
    })

    DailyBox:AddDropdown("MineDailyItems", {
        Text = "Offers To Buy",
        Values = CrystalMine.DailyIds,
        Default = CrystalMine.DailyIds,
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
    })

    DailyBox:AddButton({
        Text = "Buy Daily Now",
        Func = function()
            CrystalMine.RunAsync(function()
                CrystalMine.Refresh()
                return CrystalMine.DailyBuy()
            end)
        end,
    })
end

local function buildMainTab(Tab)
    local ClickerBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Auto Clicker",
        IconName = "mouse-pointer-click",
    })

    ClickerBox:AddToggle("AutoClicker", {
        Text = "Auto Clicker",
        Default = false,
    })

    ClickerBox:AddSlider("AutoClickerDelay", {
        Text = "Click Delay",
        Default = 0.11,
        Min = 0.01,
        Max = 5,
        Rounding = 3,
        Suffix = "s",
        Tooltip = "The server accepts about 8.9 clicks per second at most. 0.11s is the best delay: every click counts and none is wasted. Critical hits do not change this",
    })

    ClickerBox:AddToggle("UseBestDelay", {
        Text = "Use Best Delay",
        Default = false,
        Tooltip = "While the Auto Clicker runs, keeps changing the click delay to the lowest value where the server still accepts every click. Does not click by itself",
    })

    ClickerBox:AddToggle("AutoClickDucks", {
        Text = "Auto Click Ducks",
        Default = false,
        Tooltip = "Catches the duck that runs over your screen from time to time, a moment after it shows up",
    })

    local RebirthBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Auto Rebirth",
        IconName = "refresh-cw",
    })

    RebirthBox:AddToggle("AutoRebirth", {
        Text = "Auto Rebirth",
        Default = false,
    })

    RebirthBox:AddDropdown("RebirthButton", {
        Text = "Rebirth Button",
        Values = rebirthValues,
        Default = 1,
        Multi = false,
    })

    RebirthBox:AddSlider("AutoRebirthDelay", {
        Text = "Rebirth Delay",
        Default = 0.25,
        Min = 0.01,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    RebirthBox:AddButton({
        Text = "Rebirth Once",
        Func = function()
            local data = getData()
            local index = data and resolveRebirthIndex(data, Options.RebirthButton.Value)
            if index then
                pcall(RebirthEvent.FireServer, RebirthEvent, { Index = index })
            end
        end,
    })
end

local function buildHatchTab(Tab)
    local HatchBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Auto Hatch",
        IconName = "egg",
    })

    HatchBox:AddToggle("AutoHatch", {
        Text = "Auto Hatch",
        Default = false,
        Callback = function(value)
            if value then
                HatchStats.Reset()
            else
                stopGameAutoHatch()
            end
            local returnToggle = Toggles.HatchReturn
            if not value and returnToggle and returnToggle.Value then
                returnFromEgg()
            end
        end,
    })

    HatchBox:AddDropdown("HatchEgg", {
        Text = "Egg",
        Values = eggValues,
        Default = 1,
        Multi = false,
        Searchable = true,
    })

    local OptionsBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Hatch Options",
        IconName = "settings",
    })

    OptionsBox:AddToggle("HatchTeleport", {
        Text = "Teleport To Egg",
        Default = true,
        Tooltip = "The server only accepts hatches close to the egg",
    })

    OptionsBox:AddToggle("HatchReturn", {
        Text = "Return When Stopped",
        Default = true,
    })

    OptionsBox:AddToggle("HatchNoAnimation", {
        Text = "Remove Hatch Animation",
        Default = false,
    })

    OptionsBox:AddToggle("HatchNoSounds", {
        Text = "Remove Hatch Sounds",
        Default = false,
    })

    OptionsBox:AddToggle("AutoRevealSecret", {
        Text = "Auto Reveal Secrets",
        Default = false,
        Tooltip = "Holds the reveal button for you when a Secret pet is hatched",
    })

    OptionsBox:AddToggle("RemoveSecretCutscene", {
        Text = "Remove Secret Cutscene",
        Default = false,
        Tooltip = "Skips the Secret cutscene right after the reveal. Also holds the button for you",
    })

    local StatsBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Hatch Stats",
        IconName = "chart-column",
    })

    HatchStats.Labels.Hatched = StatsBox:AddLabel("Hatched: 0")
    HatchStats.Labels.Speed = StatsBox:AddLabel("Speed: -")
    HatchStats.Labels.Time = StatsBox:AddLabel("Run time: 0s")
    HatchStats.Labels.Cost = StatsBox:AddLabel("Cost: -")
    HatchStats.Labels.Storage = StatsBox:AddLabel("Storage: -")
    HatchStats.Labels.Coins = StatsBox:AddLabel("Coins: -")
end

local EQUIP_MODES = { "Clicks", "Gems", "Luck" }

local function equipBestPets()
    pcall(PetActionRequested.FireServer, PetActionRequested, {
        Action = "EquipBest",
        Mode = Options.EquipBestMode.Value,
    })
end

local function buildPetsTab(Tab)
    local EquipBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Equip Best Pets",
        IconName = "star",
    })

    EquipBox:AddToggle("AutoEquipBest", {
        Text = "Auto Equip Best Pets",
        Default = false,
        Tooltip = "Keeps the best team equipped for the chosen mode",
    })

    EquipBox:AddDropdown("EquipBestMode", {
        Text = "Best For",
        Values = EQUIP_MODES,
        Default = 1,
        Multi = false,
        Tooltip = "Clicks = more coins from taps, Gems = more gems, Luck = better egg luck",
    })

    EquipBox:AddSlider("EquipBestDelay", {
        Text = "Equip Delay",
        Default = 10,
        Min = 1,
        Max = 120,
        Rounding = 0,
        Suffix = "s",
    })

    EquipBox:AddButton({
        Text = "Equip Best Now",
        Func = equipBestPets,
    })

    local InventoryBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Inventory",
        IconName = "package",
    })

    InventoryBox:AddToggle("NoPetStacking", {
        Text = "Don't Stack Same Pets",
        Default = false,
        Tooltip = "Shows every pet on its own in the inventory. Reopen the inventory to see it",
        Callback = function(value)
            local ok, stacks = pcall(require, ReplicatedStorage.Modules.Client.Pets.PetStacks)
            if not ok or type(stacks) ~= "table" then
                return
            end
            getgenv().TapSimStackKey = getgenv().TapSimStackKey or stacks.Key
            pcall(setreadonly, stacks, false)
            stacks.Key = value and function()
                return nil
            end or getgenv().TapSimStackKey
        end,
    })

    local IndexBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Pet Index",
        IconName = "book-open",
    })

    IndexBox:AddToggle("AutoClaimIndex", {
        Text = "Auto Claim Index",
        Default = false,
        Tooltip = "Claims every finished index reward",
    })

    IndexBox:AddSlider("ClaimIndexDelay", {
        Text = "Claim Delay",
        Default = 15,
        Min = 1,
        Max = 300,
        Rounding = 0,
        Suffix = "s",
    })
end

local function buildUpgradesTab(Tab)
    local SkillTreeBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Skill Tree",
        IconName = "network",
    })

    SkillTreeBox:AddToggle("AutoSkillUpgrade", {
        Text = "Auto Upgrade",
        Default = false,
        Callback = function()
            table.clear(failedSkills)
        end,
    })

    SkillTreeBox:AddSlider("AutoSkillUpgradeDelay", {
        Text = "Upgrade Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })

    local JumpBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Double Jump",
        IconName = "chevrons-up",
    })

    JumpBox:AddToggle("AutoDoubleJump", {
        Text = "Auto Buy Double Jump",
        Default = false,
        Tooltip = "Buys the next +1 Jump step when you have enough Gems",
    })

    JumpBox:AddSlider("AutoDoubleJumpDelay", {
        Text = "Buy Delay",
        Default = 2,
        Min = 0.5,
        Max = 30,
        Rounding = 1,
        Suffix = "s",
    })
end

local function buildEventTab(Tab)
    local EventBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Events",
        IconName = "calendar",
    })

    EventBox:AddLabel("No event is active right now")
end

do
local Ducks = {}

function Ducks.FindButton()
    local gui = LocalPlayer.PlayerGui:FindFirstChild("LuckyDucky")
    for _, descendant in ipairs(gui and gui:GetDescendants() or {}) do
        if descendant.Name == "Hit" and descendant:IsA("ImageButton") and descendant.Active then
            return descendant
        end
    end
    return nil
end

function Ducks.Press()
    local loaded, controller = pcall(require, ReplicatedStorage.Controllers.Game.LuckyDuckyController)
    if loaded and type(controller) == "table" and type(controller.CatchShown) == "function" then
        local called, caught = pcall(controller.CatchShown, controller)
        if called and caught then
            return true
        end
    end
    local button = Ducks.FindButton()
    if not button then
        return false
    end
    if firesignal then
        return pcall(firesignal, button.Activated)
    end
    if getconnections then
        for _, connection in ipairs(getconnections(button.Activated)) do
            pcall(connection.Fire, connection)
        end
        return true
    end
    return false
end

function Ducks.Catch(id)
    for _ = 1, 8 do
        if Ducks.Press() then
            return
        end
        task.wait(0.2)
    end
    pcall(Ducks.Claim.InvokeServer, Ducks.Claim, id)
end

pcall(function()
    local service = ReplicatedStorage.RemoteServices.LuckyDuckyService
    Ducks.Claim = service.RF.Claim
    Ducks.Connection = service.RE.Spawn.OnClientEvent:Connect(function(info)
        if Toggles.AutoClickDucks.Value and type(info) == "table" and info.Id then
            local lifetime = tonumber(info.Lifetime) or 10
            task.delay(math.min(1.5 + math.random() * 1.5, lifetime * 0.45), Ducks.Catch, info.Id)
        end
    end)
end)

local Balloons = {
    Range = 20,
    Cooldown = 0.25,
    Configured = false,
}

pcall(function()
    Balloons.Module = require(ReplicatedStorage.Modules.Client.Game.BalloonPartyEffects)
    Balloons.Remote = ReplicatedStorage.RemoteServices.BalloonPartyService.RE.Hit
end)

function Balloons.ReadConfig()
    if not getgc then
        return
    end
    for _, value in ipairs(getgc(true)) do
        if type(value) == "table" and type(rawget(value, "HitRange")) == "number" and type(rawget(value, "HitCooldown")) == "number" then
            Balloons.Range = value.HitRange
            Balloons.Cooldown = value.HitCooldown
            return
        end
    end
end

function Balloons.Tick()
    if not Balloons.Module or not Balloons.Remote then
        return
    end
    local ok, active = pcall(debug.getupvalue, Balloons.Module.GetDebugState, 1)
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not ok or type(active) ~= "table" or not root then
        return
    end
    if not Balloons.Configured then
        Balloons.Configured = true
        pcall(Balloons.ReadConfig)
    end
    local now = os.clock()
    for uid, balloon in pairs(active) do
        local body = type(balloon) == "table" and balloon.Body
        if body and type(balloon.Fade) == "number" and balloon.Fade <= 0.85 and now - (balloon.LastHit or 0) >= Balloons.Cooldown
            and (root.Position - body.Position).Magnitude <= Balloons.Range then
            balloon.LastHit = now
            balloon.HitByMe = true
            Balloons.Remote:FireServer(balloon.Uid or uid)
        end
    end
end

local Fishing = {
    Casts = 0,
    Reels = 0,
    Bought = 0,
    Backoff = {},
    ShopRetry = {},
    BaitNames = { "Worm" },
    ZoneKeys = {},
    ZoneNames = {},
    GiftAt = 0,
    ShopAt = 0,
    SpotRange = 80,
    StandRange = 40,
    SpotId = nil,
    Origin = nil,
    Label = nil,
    ShopLabel = nil,
    Text = "idle",
}

pcall(function()
    Fishing.Config = require(ReplicatedStorage.Shared.Minigames.Fishing.FishingConfig)
    Fishing.Sim = require(ReplicatedStorage.Shared.Minigames.Fishing.FishingSim)
    Fishing.Remotes = ReplicatedStorage.RemoteServices.FishingService.RF
    Fishing.BaitNames = Fishing.Config.BaitOrder or Fishing.BaitNames
    for key, zone in pairs(Fishing.Config.Zones) do
        Fishing.ZoneKeys[zone.Name] = key
        table.insert(Fishing.ZoneNames, zone.Name)
    end
    table.sort(Fishing.ZoneNames, function(a, b)
        return Fishing.Config.Zones[Fishing.ZoneKeys[a]].Luck > Fishing.Config.Zones[Fishing.ZoneKeys[b]].Luck
    end)
end)

getgenv().TapSimFishStand = getgenv().TapSimFishStand or {}

function Fishing.SetText(text)
    Fishing.Text = text
    if Fishing.Label then
        Fishing.Label:SetText(`Casts: {Fishing.Casts} | Reels: {Fishing.Reels} | {text}`)
    end
end

function Fishing.FailText(prefix, result)
    local reason = type(result) == "table" and result.Reason or result
    Fishing.SetText(`{prefix}: {tostring(reason):sub(1, 30)}`)
end

function Fishing.SpotParts(id)
    local folder = workspace:FindFirstChild("FishingLocal")
    local models = workspace:FindFirstChild("Fishing")
    local zones = folder and folder:FindFirstChild("PondZones_" .. id)
    local model = models and models:FindFirstChild(id)
    return Fishing.Config.Spots[id], zones, model
end

function Fishing.NearestSpot(root)
    local bestSpot, bestZones, bestModel, bestDistance
    for id in pairs(Fishing.Config.Spots) do
        local spot, zones, model = Fishing.SpotParts(id)
        if zones and model then
            local distance = (model:GetPivot().Position - root.Position).Magnitude
            if not bestDistance or distance < bestDistance then
                bestSpot, bestZones, bestModel, bestDistance = spot, zones, model, distance
            end
        end
    end
    return bestSpot, bestZones, bestModel, bestDistance
end

function Fishing.PickedKeys()
    local set = {}
    for display, ticked in pairs(Options.FishingZones.Value) do
        local key = ticked and Fishing.ZoneKeys[display]
        if key then
            set[key] = true
        end
    end
    return set
end

function Fishing.PickedShown(spot)
    local picked = Fishing.PickedKeys()
    local serverTime = math.floor(workspace:GetServerTimeNow())
    for index, key in ipairs(spot.Zones) do
        if picked[key] then
            local ok, shown = pcall(Fishing.Sim.ZoneShown, spot, index, serverTime)
            if ok and type(shown) == "number" and shown > 0 then
                return true
            end
        end
    end
    return false
end

function Fishing.Target(spot, zones, root)
    local cast = Fishing.Config.Cast
    local serverTime = math.floor(workspace:GetServerTimeNow())
    local best
    local index = 0
    local picked = Fishing.PickedKeys()
    local onlyPicked = Toggles.FishingOnlyPicked.Value
    for _, part in ipairs(zones:GetChildren()) do
        if part:IsA("BasePart") and part.Name ~= "Area" and part.Name ~= "Fish" then
            index += 1
            local zone = Fishing.Config.Zones[part.Name]
            local ok, shown = pcall(Fishing.Sim.ZoneShown, spot, index, serverTime)
            local offset = part.Position - root.Position
            local flat = Vector3.new(offset.X, 0, offset.Z).Magnitude
            local inReach = flat >= cast.MinDistance + 0.5 and flat <= cast.MaxDistance - 0.5
            local score = (picked[part.Name] and 100 or 0) + (zone and zone.Luck or 0)
            local allowed = picked[part.Name] or not onlyPicked
            if zone and ok and type(shown) == "number" and shown > 0 and inReach and allowed and (not best or score > best.Score) then
                best = { Score = score, Luck = zone.Luck, X = part.Position.X, Z = part.Position.Z }
            end
        end
    end
    return best
end

function Fishing.PickBait(fishing, used)
    local selected = Options.FishingBait.Value
    local owned = type(fishing.Bait) == "table" and fishing.Bait or {}
    for _, name in ipairs(Fishing.BaitNames) do
        local free = (owned[name] or 0) - (used[name] or 0)
        if selected[name] and free > 0 then
            return name, math.min(free, Fishing.Config.Cast.Load)
        end
    end
    return nil
end

function Fishing.RodAction(fishing, rodId, now)
    local rod = fishing.Rods and fishing.Rods[rodId]
    local left = type(rod) == "table" and rod.Left or 0
    local hooked = type(rod) == "table" and type(rod.Hooked) == "table" and #rod.Hooked > 0
    local ready = type(rod) == "table" and type(rod.Next) == "number" and now >= rod.Next and left > 0
    if hooked or ready then
        return "reel"
    end
    if left <= 0 or type(rod.Next) ~= "number" then
        return "cast"
    end
    return nil
end

function Fishing.Cast(spot, zones, root, rodId, fishing, used)
    local bait, load = Fishing.PickBait(fishing, used)
    if not bait then
        Fishing.Backoff[rodId] = os.clock() + 10
        Fishing.SetText("no bait left")
        return false
    end
    local target = Fishing.Target(spot, zones, root)
    if not target then
        Fishing.Backoff[rodId] = os.clock() + 2
        Fishing.SetText("no fishing zone in reach")
        return false
    end
    local remote = Fishing.Remotes.Cast
    local ok, result = pcall(remote.InvokeServer, remote, rodId, bait, load, {
        X = target.X,
        Z = target.Z,
        T = workspace:GetServerTimeNow(),
    })
    if not ok or result == nil or (type(result) == "table" and result.Success == false) then
        Fishing.Backoff[rodId] = os.clock() + 3
        Fishing.FailText("cast failed", ok and result or "no answer")
        return false
    end
    used[bait] = (used[bait] or 0) + load
    Fishing.Casts += 1
    Fishing.SetText(`cast {rodId} with {bait} into a {target.Luck}x zone`)
    return true
end

function Fishing.Reel(rodId)
    local remote = Fishing.Remotes.Reel
    local caught = 0
    local lastResult
    for _ = 1, Fishing.Config.MaxHooked + 1 do
        local ok, result = pcall(remote.InvokeServer, remote, rodId)
        lastResult = ok and result or "no answer"
        if not (ok and type(result) == "table" and result.Success) then
            break
        end
        caught += 1
        if type(result.Ring) == "table" then
            Library:Notify("Fishing Ring found, choose it in the game", 6)
            break
        end
        task.wait(0.3)
    end
    if caught > 0 then
        Fishing.Reels += caught
        Fishing.SetText(`reeled in {caught} fish on {rodId}`)
        return true
    end
    Fishing.Backoff[rodId] = os.clock() + 5
    Fishing.FailText("reel failed", lastResult)
    return false
end

function Fishing.GoHome()
    local origin = Fishing.Origin
    if not origin then
        return
    end
    Fishing.Origin = nil
    for _ = 1, 3 do
        pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, origin.Position, 8)
        safeReturn(origin)
        local root = getRoot()
        if root and (root.Position - origin.Position).Magnitude < 40 then
            return
        end
        task.wait(1)
    end
    Library:Notify("Could not get back to your spot", 5)
end

function Fishing.GoToPond(spot, model, root)
    local stored = getgenv().TapSimFishStand[spot.Id]
    local position = stored or model:GetPivot().Position
    Fishing.Origin = Fishing.Origin or Machines.Origin or root.CFrame
    if not Go.Place(position, 3.5) then
        Fishing.Origin = nil
        return false
    end
    task.wait(0.6)
    return true
end

function Fishing.Tick()
    local data = getData()
    local fishing = data and data.Fishing
    local root = getRoot()
    if type(fishing) ~= "table" or not root or not Fishing.Remotes then
        return
    end

    if Toggles.AutoClaimFishingGift.Value and os.clock() >= Fishing.GiftAt then
        Fishing.GiftAt = os.clock() + 120
        local remote = Fishing.Remotes.ClaimGift
        pcall(remote.InvokeServer, remote)
    end

    if (Toggles.AutoCollectBowl.Value or Toggles.AutoFishing.Value) and type(fishing.Bowl) == "table" and next(fishing.Bowl) ~= nil then
        local remote = Fishing.Remotes.Collect
        pcall(remote.InvokeServer, remote)
    end

    if not Toggles.AutoFishing.Value then
        return
    end
    if type(fishing.PendingRing) == "table" then
        Fishing.SetText("choose your ring in the game first")
        return
    end

    local spot, zones, model, distance = Fishing.NearestSpot(root)
    if spot and distance <= Fishing.SpotRange then
        Fishing.SpotId = spot.Id
        if distance <= Fishing.StandRange and not Fishing.Origin then
            getgenv().TapSimFishStand[spot.Id] = root.Position
        end
    elseif Fishing.SpotId then
        spot, zones, model = Fishing.SpotParts(Fishing.SpotId)
        distance = model and (model:GetPivot().Position - root.Position).Magnitude
    end
    if not spot or not zones or not model then
        Fishing.SetText("stand at a fishing spot once so I know where it is")
        return
    end

    local now = workspace:GetServerTimeNow()
    local used = {}
    local pending = {}
    local nextIn
    local waitZone = Toggles.FishingOnlyPicked.Value and not Fishing.PickedShown(spot)
    for slot = 1, spot.Slots do
        local rodId = Fishing.Config.RodId(spot.Id, slot)
        local action = Fishing.RodAction(fishing, rodId, now)
        if action and (Fishing.Backoff[rodId] or 0) <= os.clock() then
            if action == "cast" and waitZone then
                Fishing.SetText("waiting for a picked zone")
            elseif action == "reel" or Fishing.PickBait(fishing, used) then
                table.insert(pending, { RodId = rodId, Action = action })
            else
                Fishing.SetText("no bait left")
            end
        elseif not action then
            local rod = fishing.Rods[rodId]
            nextIn = math.min(nextIn or math.huge, rod.Next - now)
        end
    end

    if #pending == 0 then
        Fishing.GoHome()
        if nextIn then
            Fishing.SetText(`waiting, next fish in {formatDuration(math.max(0, math.floor(nextIn)))}`)
        end
        return
    end

    if distance > Fishing.StandRange then
        if not Fishing.GoToPond(spot, model, root) then
            Fishing.SetText("could not teleport to the pond")
            return
        end
        root = getRoot()
        if not root then
            return
        end
    end

    for _, job in ipairs(pending) do
        if job.Action == "reel" then
            Fishing.Reel(job.RodId)
        else
            Fishing.Cast(spot, zones, root, job.RodId, fishing, used)
        end
    end
end

function Fishing.ShopTick()
    local data = getData()
    local fishing = data and data.Fishing
    if type(fishing) ~= "table" or not Fishing.Remotes then
        return
    end
    local window = Fishing.Sim.ShopWindow(math.floor(workspace:GetServerTimeNow()))
    local ok, offers = pcall(Fishing.Sim.ShopOffers, window)
    if not ok or type(offers) ~= "table" then
        return
    end
    local picked = Options.FishingBuyBaits.Value
    for _, offer in ipairs(offers) do
        if picked[offer.Bait] and (Fishing.ShopRetry[offer.Id] or 0) <= os.clock() then
            local okLeft, left = pcall(Fishing.Sim.ShopLeft, fishing.Shop, window, offer)
            for _ = 1, okLeft and type(left) == "number" and left or 0 do
                local remote = Fishing.Remotes.Buy
                local okBuy, result = pcall(remote.InvokeServer, remote, offer.Id)
                if not okBuy or type(result) ~= "table" or not result.Success then
                    Fishing.ShopRetry[offer.Id] = os.clock() + 60
                    break
                end
                Fishing.Bought += 1
            end
        end
    end
    if Fishing.ShopLabel then
        Fishing.ShopLabel:SetText(`Bought: {Fishing.Bought} offers`)
    end
end

function Fishing.BuildUI(Tab)
    local Box = Tab:AddGroupbox({
        Side = "Left",
        Name = "Auto Fishing",
        IconName = "fish",
    })

    Box:AddToggle("AutoFishing", {
        Text = "Auto Fishing",
        Default = false,
        Callback = function(value)
            if not value then
                task.spawn(Fishing.GoHome)
            end
        end,
        Tooltip = "Casts all rods into the best zone and reels the fish in when they bite. You can stand anywhere: it teleports to the pond when a rod is ready, does everything and teleports back. Stand at the pond once so it knows the spot",
    })

    Box:AddDropdown("FishingBait", {
        Text = "Bait To Use",
        Values = Fishing.BaitNames,
        Default = { "Worm" },
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "Every cast uses the first of these baits you still own, up to 10 of it. When none is left it goes back and waits",
    })

    Box:AddDropdown("FishingZones", {
        Text = "Preferred Zones",
        Values = Fishing.ZoneNames,
        Default = Fishing.ZoneNames[1] and { Fishing.ZoneNames[1] } or {},
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "The circles in the pond. Casts go exactly onto these when they are there. Rare Fish circles only show up now and then",
    })

    Box:AddToggle("FishingOnlyPicked", {
        Text = "Only Cast Into Preferred Zones",
        Default = false,
        Tooltip = "Off: casts into the best circle that is there, preferred ones first. On: waits at home until a preferred circle shows up, then goes and casts",
    })

    Box:AddToggle("AutoCollectBowl", {
        Text = "Auto Collect Bowl",
        Default = false,
        Tooltip = "Empties the fish bowl as soon as it holds fish. The fish are fed to your pets",
    })

    Box:AddToggle("AutoClaimFishingGift", {
        Text = "Auto Claim Fisherman Gift",
        Default = false,
        Tooltip = "Tries to claim the Lucky Worm gift of the Fisherman every 2 minutes",
    })

    Fishing.Label = Box:AddLabel("Casts: 0 | Reels: 0 | idle")

    local ShopBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Bait Shop",
        IconName = "shopping-cart",
    })

    ShopBox:AddToggle("AutoBuyBait", {
        Text = "Auto Buy Bait",
        Default = false,
        Tooltip = "Buys every offer of the bait shop for the baits you pick below, as soon as it is in stock. The shop changes every 3 hours",
    })

    ShopBox:AddDropdown("FishingBuyBaits", {
        Text = "Baits To Buy",
        Values = Fishing.BaitNames,
        Default = { "Worm" },
        Multi = true,
        AllowNull = true,
        Searchable = true,
        SelectAllButtons = true,
    })

    ShopBox:AddButton({
        Text = "Buy Now",
        Func = function()
            task.spawn(Fishing.ShopTick)
        end,
        Tooltip = "Buys the current offers of the picked baits right now",
    })

    Fishing.ShopLabel = ShopBox:AddLabel("Bought: 0 offers")
end

function Worlds.StartFishing()
    task.spawn(function()
        while not Library.Unloaded do
            local active = Toggles.AutoFishing.Value or Toggles.AutoCollectBowl.Value or Toggles.AutoClaimFishingGift.Value
            if active then
                local ok, err = Machines.Run(Fishing.Tick)
                if not ok then
                    Fishing.SetText(`error: {tostring(err):sub(1, 60)}`)
                end
                task.wait(2)
            else
                task.wait(0.5)
            end
        end
    end)

    task.spawn(function()
        while not Library.Unloaded do
            if Toggles.AutoBuyBait.Value then
                pcall(Fishing.ShopTick)
                task.wait(20)
            else
                task.wait(1)
            end
        end
    end)
end

Worlds.BuildFishingUI = Fishing.BuildUI
Worlds.BalloonTick = Balloons.Tick
Worlds.DuckConnection = Ducks.Connection
end

local function buildWorldsTab(Tab)
    local ChestBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Chests",
        IconName = "package",
    })

    ChestBox:AddToggle("AutoMiniChests", {
        Text = "Auto Claim Mini Chests",
        Default = false,
        Tooltip = "Teleports to each chest, breaks it and returns",
    })

    ChestBox:AddToggle("AutoBigChests", {
        Text = "Auto Claim Big Chests",
        Default = false,
        Tooltip = "Teleports to the island chest, claims it and returns",
    })

    Worlds.MiniLabel = ChestBox:AddLabel("Mini chests: -")
    Worlds.BigLabel = ChestBox:AddLabel("Big chests: -")

    local BreakBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Breakables",
        IconName = "gem",
    })

    BreakBox:AddToggle("AutoIslandBreakables", {
        Text = "Auto Break World Targets",
        Default = false,
        Tooltip = "Finds the spawn spot of every unlocked world (pumpkins, crystal clusters, mushrooms...), goes there when its cooldown is over, breaks the target and returns",
    })

    BreakBox:AddToggle("AutoLooseBreakables", {
        Text = "Auto Break Meteors / Crates / Coins",
        Default = false,
        Tooltip = "Goes to meteors, crates, coin piles and mystery eggs as soon as they spawn near you",
    })

    BreakBox:AddToggle("AutoClickBalloons", {
        Text = "Auto Click Balloons",
        Default = false,
        Tooltip = "Clicks every balloon near you again and again for clicks, gems and more. You have to be close enough to the balloons",
    })

    Breakables.Label = BreakBox:AddLabel(`Breakables: 0 broken | {Breakables.Text}`)

    local UnlockBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Unlock Worlds",
        IconName = "lock-open",
    })

    UnlockBox:AddToggle("AutoBuyWorlds", {
        Text = "Auto Buy Worlds",
        Default = false,
        Tooltip = "Always buys the next island of the world you are in as soon as you can afford it (World 1 with Coins, World 2 with Rift Coins)",
    })

    UnlockBox:AddToggle("AutoUnlockIslands", {
        Text = "Auto Unlock Islands",
        Default = false,
        Tooltip = "Walks to the real portal of every locked world once (no normal teleport), so the game unlocks it. Buys it too if you can afford it",
    })

    Worlds.StatusLabel = UnlockBox:AddLabel("Next: -")

    UnlockBox:AddButton({
        Text = "Buy Next Now",
        Func = function()
            local data = getData()
            if data then
                task.spawn(Worlds.BuyNext, data)
            end
        end,
    })

    local TeleportBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "World Teleport",
        IconName = "globe",
    })

    for _, target in ipairs(Worlds.Targets) do
        TeleportBox:AddButton({
            Text = target.Label,
            Func = function()
                task.spawn(Worlds.Teleport, target)
            end,
        })
    end
end

local function buildShrineBox(ShrineBox)
    ShrineBox:AddToggle("AutoShrine", {
        Text = "Auto Choose Blessing",
        Default = false,
        Tooltip = "Teleports to the shrine, chooses a blessing and returns",
    })

    ShrineBox:AddDropdown("ShrineMode", {
        Text = "Mode",
        Values = Event.ShrineModes,
        Default = 1,
        Multi = false,
        Tooltip = "The blessing gets stronger the longer you keep it (tier I, II at 10 min, III at 25 min) and resets when you switch. Hold Selected = keep a ticked blessing for ever. Rotate After Max Tier = switch to the next ticked one after the time below at max tier. Only If None Active = choose only when you have none",
    })

    ShrineBox:AddDropdown("ShrineBlessings", {
        Text = "Blessings",
        Values = Event.BlessingNames,
        Default = { Event.BlessingNames[1] },
        Multi = true,
        AllowNull = true,
        SelectAllButtons = true,
        Tooltip = "The first ticked blessing in the game order is chosen first",
    })

    ShrineBox:AddSlider("ShrineCycleMinutes", {
        Text = "Hold At Max Tier",
        Default = 30,
        Min = 1,
        Max = 240,
        Rounding = 0,
        Suffix = "min",
        Tooltip = "Only used by Rotate After Max Tier",
    })

    ShrineBox:AddSlider("ShrineCheckDelay", {
        Text = "Check Delay",
        Default = 30,
        Min = 5,
        Max = 300,
        Rounding = 0,
        Suffix = "s",
    })

    ShrineBox:AddToggle("ShrineReturn", {
        Text = "Return After Choosing",
        Default = true,
    })

    ShrineBox:AddToggle("ShrineNotify", {
        Text = "Notify On Change",
        Default = false,
    })

    Event.ShrineLabel = ShrineBox:AddLabel("Shrine: idle")

    ShrineBox:AddButton({
        Text = "Choose Now",
        Func = function()
            local keys = Event.SelectedBlessings()
            if #keys == 0 then
                return
            end
            task.spawn(function()
                local success, reason = Event.ChooseBlessing(keys[1])
                Event.ShrineLabel:SetText(success and `Chose {keys[1]}` or `Failed: {tostring(reason)}`)
            end)
        end,
    })
end

local function buildMachinesTab(Tab)
    local MachineOptionsBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Machine Options",
        IconName = "settings",
    })

    MachineOptionsBox:AddToggle("HideMachineUI", {
        Text = "Hide Machine UI",
        Default = false,
        Tooltip = "Hides the crafting menus of the machines while the auto crafts run",
        Callback = function(value)
            Machines.SetHidden(value)
        end,
    })

    MachineOptionsBox:AddToggle("CraftOnlyWhenFull", {
        Text = "Only When Inventory Full",
        Default = false,
        Tooltip = "Gold, Diamond and Rainbow Crafting start only while your pet storage is full. Claiming still works any time",
    })

    MachineOptionsBox:AddLabel("While this is on, Gold, Diamond and Rainbow Crafting use ALL pets and ignore the Pets dropdowns. Only Skip Equipped / Locked / Mutated still applies", true)

    local CraftTabbox = Tab:AddTabbox({
        Side = "Left",
        Name = "Pet Crafting",
    })
    for _, crafter in ipairs(CraftersList) do
        crafter:BuildUI(CraftTabbox:AddTab(crafter.Prefix, "sparkles"))
    end

    local ToolsTabbox = Tab:AddTabbox({
        Side = "Right",
        Name = "Tools",
    })
    buildShrineBox(ToolsTabbox:AddTab("Shrine", "landmark"))
    Honey.BuildUI(ToolsTabbox:AddTab("Honey Pot", "flask-conical"))
    Enchanting.BuildUI(ToolsTabbox:AddTab("Enchant", "wand-sparkles"))
    LuckyEggs.BuildUI(ToolsTabbox:AddTab("Lucky Eggs", "clover"))
end

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local CharacterTools = {
    FlyBody = nil,
    Controls = nil,
    Connections = {},
}

function CharacterTools.GetHumanoid()
    local character = LocalPlayer.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

function CharacterTools.StopFly()
    if CharacterTools.FlyBody then
        CharacterTools.FlyBody:Destroy()
        CharacterTools.FlyBody = nil
    end
end

function CharacterTools.MoveVector(camera, humanoid)
    if not CharacterTools.Controls then
        local ok, controls = pcall(function()
            return require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 1)):GetControls()
        end)
        CharacterTools.Controls = ok and controls or false
    end
    if CharacterTools.Controls then
        local ok, move = pcall(CharacterTools.Controls.GetMoveVector, CharacterTools.Controls)
        if ok then
            return camera.CFrame.RightVector * move.X + camera.CFrame.LookVector * -move.Z
        end
    end
    return humanoid.MoveDirection
end

function CharacterTools.Step()
    if not (Toggles.CharSpeed.Value or Toggles.CharJump.Value or Toggles.CharFly.Value or CharacterTools.FlyBody) then
        return
    end
    local humanoid = CharacterTools.GetHumanoid()
    local root = getRoot()
    if not humanoid or not root then
        return
    end

    if Toggles.CharSpeed.Value then
        humanoid.WalkSpeed = Options.CharSpeedValue.Value
    end
    if Toggles.CharJump.Value then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Options.CharJumpValue.Value
    end

    if not Toggles.CharFly.Value then
        CharacterTools.StopFly()
        return
    end
    if not CharacterTools.FlyBody or CharacterTools.FlyBody.Parent ~= root then
        CharacterTools.StopFly()
        local body = Instance.new("BodyVelocity")
        body.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        body.Velocity = Vector3.zero
        body.Parent = root
        CharacterTools.FlyBody = body
    end

    local vertical = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        vertical += 1
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        vertical -= 1
    end
    local direction = CharacterTools.MoveVector(workspace.CurrentCamera, humanoid) + Vector3.new(0, vertical, 0)
    CharacterTools.FlyBody.Velocity = direction * Options.CharFlySpeed.Value
end

table.insert(CharacterTools.Connections, RunService.Heartbeat:Connect(function()
    pcall(CharacterTools.Step)
end))

table.insert(CharacterTools.Connections, UserInputService.JumpRequest:Connect(function()
    if Toggles.CharInfJump.Value then
        local humanoid = CharacterTools.GetHumanoid()
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

local function buildCharacterTab(Tab)
    local MoveBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Movement",
        IconName = "footprints",
    })

    MoveBox:AddToggle("CharInfJump", {
        Text = "Infinite Jump",
        Default = false,
    })

    MoveBox:AddToggle("CharSpeed", {
        Text = "Custom WalkSpeed",
        Default = false,
        Callback = function(enabled)
            local humanoid = CharacterTools.GetHumanoid()
            if humanoid and not enabled then
                humanoid.WalkSpeed = 16
            end
        end,
    })

    MoveBox:AddSlider("CharSpeedValue", {
        Text = "WalkSpeed",
        Default = 50,
        Min = 16,
        Max = 500,
        Rounding = 0,
    })

    MoveBox:AddToggle("CharJump", {
        Text = "Custom JumpPower",
        Default = false,
        Callback = function(enabled)
            local humanoid = CharacterTools.GetHumanoid()
            if humanoid and not enabled then
                humanoid.JumpPower = 50
            end
        end,
    })

    MoveBox:AddSlider("CharJumpValue", {
        Text = "JumpPower",
        Default = 100,
        Min = 50,
        Max = 500,
        Rounding = 0,
    })

    local FlyBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Fly",
        IconName = "plane",
    })

    FlyBox:AddToggle("CharFly", {
        Text = "Fly",
        Default = false,
        Tooltip = "Move with your normal keys, Space = up, Left Ctrl = down",
    })

    FlyBox:AddSlider("CharFlySpeed", {
        Text = "Fly Speed",
        Default = 60,
        Min = 10,
        Max = 300,
        Rounding = 0,
    })
end

local function buildServerTab(Tab)
    local RejoinBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Rejoin",
        IconName = "refresh-cw",
    })

    RejoinBox:AddLabel(`Players: {#Players:GetPlayers()}/{Players.MaxPlayers}`)

    RejoinBox:AddButton({
        Text = "Rejoin Same Server",
        Func = function()
            Server.Join(game.PlaceId, game.JobId)
        end,
    })

    RejoinBox:AddButton({
        Text = "Rejoin New Server",
        Func = function()
            pcall(TeleportService.Teleport, TeleportService, game.PlaceId, LocalPlayer)
        end,
    })

    local JoinBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Job ID Joiner",
        IconName = "link",
    })

    JoinBox:AddInput("ServerJobId", {
        Text = "Job ID",
        Default = "",
        Placeholder = "Paste a Job ID",
    })

    JoinBox:AddInput("ServerPlaceId", {
        Text = "Place ID",
        Default = tostring(game.PlaceId),
        Numeric = true,
    })

    JoinBox:AddButton({
        Text = "Join Job ID",
        Func = Server.JoinJobId,
    })

    JoinBox:AddButton({
        Text = "Copy Current Job ID",
        Func = function()
            if setclipboard then
                setclipboard(game.JobId)
                Library:Notify("Job ID copied", 2)
            end
        end,
    })

    local HopBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Server Hop",
        IconName = "shuffle",
    })

    HopBox:AddDropdown("ServerMode", {
        Text = "Mode",
        Values = Server.Modes,
        Default = 1,
        Multi = false,
        Tooltip = "Best Ping = lowest ping to you. Lowest Players = emptiest server. Best FPS = smoothest server",
    })

    HopBox:AddSlider("ServerMinPlayers", {
        Text = "Min Players",
        Default = 0,
        Min = 0,
        Max = Players.MaxPlayers,
        Rounding = 0,
    })

    HopBox:AddSlider("ServerMaxPlayers", {
        Text = "Max Players",
        Default = Players.MaxPlayers,
        Min = 1,
        Max = Players.MaxPlayers,
        Rounding = 0,
    })

    HopBox:AddSlider("ServerPages", {
        Text = "Pages To Scan",
        Default = 3,
        Min = 1,
        Max = 10,
        Rounding = 0,
        Tooltip = "Each page is up to 100 servers. More pages = better match but slower",
    })

    HopBox:AddButton({
        Text = "Server Hop",
        Func = function()
            task.spawn(Server.Hop)
        end,
    })

    HopBox:AddToggle("AutoServerHop", {
        Text = "Auto Server Hop",
        Default = false,
        Tooltip = "Hops by itself after the delay, using the settings above",
    })

    HopBox:AddSlider("AutoServerHopDelay", {
        Text = "Hop Delay",
        Default = 10,
        Min = 1,
        Max = 60,
        Rounding = 0,
        Suffix = "min",
    })
end

local function buildMinigamesTab(Tab)
    local DigBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Digsite",
        IconName = "shovel",
    })

    DigBox:AddToggle("AutoDig", {
        Text = "Auto Dig",
        Default = false,
        Tooltip = "Plays the dig minigame and hits when the cursor is in the zone",
    })

    DigBox:AddToggle("DigPerfect", {
        Text = "Perfect Hits Only",
        Default = false,
        Tooltip = "Waits until the cursor is in the middle of the zone",
    })

    DigBox:AddSlider("DigExtraDelay", {
        Text = "Extra Hit Delay",
        Default = 0,
        Min = 0,
        Max = 0.5,
        Rounding = 2,
        Suffix = "s",
    })

    DigBox:AddSlider("DigGameDelay", {
        Text = "Delay Between Games",
        Default = 0.3,
        Min = 0.1,
        Max = 60,
        Rounding = 1,
        Suffix = "s",
    })

    DigBox:AddSlider("DigMaxGames", {
        Text = "Stop After Games",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Tooltip = "0 = never stop",
    })

    DigBox:AddSlider("DigErrorWait", {
        Text = "Wait After Error",
        Default = 10,
        Min = 2,
        Max = 600,
        Rounding = 0,
        Suffix = "s",
        Tooltip = "Used when the game says no. Digs left are checked first and the script waits for the hourly reset by itself",
    })

    DigBox:AddToggle("DigTeleport", {
        Text = "Teleport To Digsite",
        Default = true,
        Tooltip = "The server only accepts digs while you stand on the digsite",
    })

    DigBox:AddToggle("DigReturn", {
        Text = "Return When Done",
        Default = true,
    })

    DigBox:AddToggle("DigNotify", {
        Text = "Notify On Reward",
        Default = false,
    })

    Event.DigLabel = DigBox:AddLabel("Digs: 0")

    DigBox:AddButton({
        Text = "Teleport To Digsite",
        Func = function()
            task.spawn(Event.MoveToDig)
        end,
    })

    local DefenseBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Pet Defense",
        IconName = "shield",
    })

    DefenseBox:AddToggle("AutoDefense", {
        Text = "Auto Pet Defense",
        Default = false,
        Tooltip = "Starts the wave defense, goes to the arena and attacks every pet that walks in. Waits for the cooldown",
    })

    DefenseBox:AddDropdown("DefenseRelic", {
        Text = "New Relic",
        Values = { "Keep Current", "Take New" },
        Default = 1,
        Multi = false,
        Tooltip = "What to do with a new relic from a run when you already own one. With no relic the new one is always taken",
    })

    DefenseBox:AddToggle("DefenseTeleport", {
        Text = "Teleport To Arena",
        Default = true,
        Tooltip = "Goes to the arena for the fight and back afterwards",
    })

    Defense.Label = DefenseBox:AddLabel("Runs: 0 | idle")
end

local function installExtras(PerformanceTab, WebhooksTab, MiscTab)
    local Lighting = game:GetService("Lighting")
    local SoundService = game:GetService("SoundService")
    local StatsService = game:GetService("Stats")
    local VirtualUser = game:GetService("VirtualUser")
    local CoreGui = game:GetService("CoreGui")
    local httpRequest = request or http_request or (syn and syn.request)

    local Performance = { Saved = {}, Tokens = {}, Active = {} }
    local roots = { workspace, Lighting, SoundService }
    local originalFps = (getfpscap and tonumber(select(2, pcall(getfpscap)))) or 60
    local hideRunning = false

    local function override(group, instance, property, value)
        local groupSaved = Performance.Saved[group]
        if not groupSaved then
            groupSaved = setmetatable({}, { __mode = "k" })
            Performance.Saved[group] = groupSaved
        end
        local props = groupSaved[instance]
        if not props then
            props = {}
            groupSaved[instance] = props
        end
        local readable, current = pcall(function()
            return instance[property]
        end)
        if not readable then
            return
        end
        if props[property] == nil then
            props[property] = current
        end
        pcall(function()
            instance[property] = value
        end)
    end

    local function restore(group)
        local groupSaved = Performance.Saved[group]
        if not groupSaved then
            return
        end
        Performance.Saved[group] = nil
        for instance, props in pairs(groupSaved) do
            for property, value in pairs(props) do
                pcall(function()
                    instance[property] = value
                end)
            end
        end
    end

    local rules = {
        PerfParticles = function(instance)
            if instance:IsA("ParticleEmitter") or instance:IsA("Trail") or instance:IsA("Beam") or instance:IsA("Fire") or instance:IsA("Smoke") or instance:IsA("Sparkles") then
                override("PerfParticles", instance, "Enabled", false)
            end
        end,
        PerfShadows = function(instance)
            if instance:IsA("BasePart") and not instance:IsA("Terrain") then
                override("PerfShadows", instance, "CastShadow", false)
            end
        end,
        PerfMaterials = function(instance)
            if instance:IsA("BasePart") and not instance:IsA("Terrain") then
                override("PerfMaterials", instance, "Material", Enum.Material.Plastic)
                override("PerfMaterials", instance, "Reflectance", 0)
                if instance:IsA("TriangleMeshPart") then
                    override("PerfMaterials", instance, "RenderFidelity", Enum.RenderFidelity.Performance)
                end
            end
        end,
        PerfDecals = function(instance)
            if instance:IsA("Decal") or instance:IsA("Texture") then
                override("PerfDecals", instance, "Transparency", 1)
            end
        end,
        PerfEffects = function(instance)
            if instance:IsA("PostEffect") then
                override("PerfEffects", instance, "Enabled", false)
            end
        end,
        PerfFog = function(instance)
            if instance:IsA("Atmosphere") then
                override("PerfFog", instance, "Density", 0)
                override("PerfFog", instance, "Haze", 0)
            elseif instance:IsA("Clouds") then
                override("PerfFog", instance, "Enabled", false)
            end
        end,
        PerfWater = function(instance)
            if instance:IsA("Terrain") then
                override("PerfWater", instance, "WaterWaveSize", 0)
                override("PerfWater", instance, "WaterWaveSpeed", 0)
                override("PerfWater", instance, "WaterReflectance", 0)
                override("PerfWater", instance, "Decoration", false)
            end
        end,
        PerfMute = function(instance)
            if instance:IsA("Sound") then
                override("PerfMute", instance, "Volume", 0)
            end
        end,
    }

    local direct = {
        PerfShadows = function()
            override("PerfShadows", Lighting, "GlobalShadows", false)
        end,
        PerfFog = function()
            override("PerfFog", Lighting, "FogEnd", 1e9)
        end,
        PerfQuality = function()
            local rendering = settings().Rendering
            override("PerfQuality", rendering, "QualityLevel", Enum.QualityLevel.Level01)
            override("PerfQuality", rendering, "MeshPartDetailLevel", Enum.MeshPartDetailLevel.Level04)
        end,
    }

    local function scan(group)
        local rule = rules[group]
        Performance.Tokens[group] = (Performance.Tokens[group] or 0) + 1
        local token = Performance.Tokens[group]
        task.spawn(function()
            local count = 0
            for _, root in ipairs(roots) do
                for _, instance in ipairs(root:GetDescendants()) do
                    if Performance.Tokens[group] ~= token or Library.Unloaded then
                        return
                    end
                    pcall(rule, instance)
                    count += 1
                    if count % 300 == 0 then
                        task.wait()
                    end
                end
            end
        end)
    end

    local function hidePlayersLoop()
        if hideRunning then
            return
        end
        hideRunning = true
        while Performance.Active.PerfHidePlayers and not Library.Unloaded do
            for _, player in ipairs(Players:GetPlayers()) do
                local character = player ~= LocalPlayer and player.Character
                if character then
                    for _, part in ipairs(character:GetDescendants()) do
                        if part:IsA("BasePart") or part:IsA("Decal") then
                            override("PerfHidePlayers", part, "Transparency", 1)
                        end
                    end
                end
            end
            task.wait(1.5)
        end
        hideRunning = false
    end

    local function setGroup(group, enabled)
        Performance.Active[group] = enabled or nil
        if enabled then
            if direct[group] then
                pcall(direct[group])
            end
            if rules[group] then
                scan(group)
            end
            if group == "PerfHidePlayers" then
                task.spawn(hidePlayersLoop)
            end
        else
            Performance.Tokens[group] = (Performance.Tokens[group] or 0) + 1
            restore(group)
        end
    end

    local function onAdded(instance)
        for group, rule in pairs(rules) do
            if Performance.Active[group] then
                pcall(rule, instance)
            end
        end
    end

    for _, root in ipairs(roots) do
        local connection = root.DescendantAdded:Connect(onAdded)
        Library:OnUnload(function()
            connection:Disconnect()
        end)
    end

    local function applyFpsCap()
        if not setfpscap or not Toggles.PerfFpsCap or not Options.PerfFpsLimit then
            return
        end
        pcall(setfpscap, Toggles.PerfFpsCap.Value and Options.PerfFpsLimit.Value or originalFps)
    end

    Library:OnUnload(function()
        table.clear(Performance.Active)
        for group in pairs(Performance.Saved) do
            restore(group)
        end
        pcall(RunService.Set3dRenderingEnabled, RunService, true)
        if setfpscap then
            pcall(setfpscap, originalFps)
        end
    end)

    local function addGroupToggle(box, group, text, tooltip)
        box:AddToggle(group, {
            Text = text,
            Default = false,
            Tooltip = tooltip,
            Callback = function(value)
                setGroup(group, value)
            end,
        })
    end

    local presetGroups = { "PerfQuality", "PerfShadows", "PerfEffects", "PerfFog", "PerfParticles", "PerfWater", "PerfMaterials", "PerfDecals" }

    local PresetBox = PerformanceTab:AddGroupbox({
        Side = "Left",
        Name = "Presets",
        IconName = "zap",
    })

    PresetBox:AddButton({
        Text = "Apply Boost Preset",
        Func = function()
            for _, group in ipairs(presetGroups) do
                Toggles[group]:SetValue(true)
            end
            Library:Notify("Boost preset on", 2)
        end,
    })

    PresetBox:AddButton({
        Text = "Turn Everything Off",
        Func = function()
            for _, group in ipairs({ "PerfQuality", "PerfShadows", "PerfEffects", "PerfFog", "PerfParticles", "PerfWater", "PerfMaterials", "PerfDecals", "PerfHidePlayers", "PerfMute", "PerfRender3D", "PerfFpsCap" }) do
                Toggles[group]:SetValue(false)
            end
        end,
    })

    local statsLabel = PresetBox:AddLabel("FPS: - | Ping: - | Memory: -")

    local GraphicsBox = PerformanceTab:AddGroupbox({
        Side = "Left",
        Name = "Graphics",
        IconName = "monitor",
    })

    addGroupToggle(GraphicsBox, "PerfQuality", "Lowest Graphics Quality", "Quality level 1 and lowest mesh detail")
    addGroupToggle(GraphicsBox, "PerfShadows", "No Shadows", "Turns off all shadows")
    addGroupToggle(GraphicsBox, "PerfEffects", "No Post Effects", "Bloom, blur, color correction, depth of field, sun rays off")
    addGroupToggle(GraphicsBox, "PerfFog", "No Fog And Clouds", "Removes atmosphere, fog and clouds")
    addGroupToggle(GraphicsBox, "PerfWater", "Simple Water And Grass", "Flat water and no terrain grass")

    local ObjectBox = PerformanceTab:AddGroupbox({
        Side = "Right",
        Name = "Objects",
        IconName = "box",
    })

    addGroupToggle(ObjectBox, "PerfParticles", "No Particles And Trails", "Turns off particles, trails, beams, fire, smoke and sparkles")
    addGroupToggle(ObjectBox, "PerfMaterials", "Simple Materials", "Plastic material, no reflections, low mesh detail")
    addGroupToggle(ObjectBox, "PerfDecals", "Hide Decals And Textures")
    addGroupToggle(ObjectBox, "PerfHidePlayers", "Hide Other Players", "Makes all other players invisible")
    addGroupToggle(ObjectBox, "PerfMute", "Mute All Sounds")

    local RenderBox = PerformanceTab:AddGroupbox({
        Side = "Right",
        Name = "Rendering",
        IconName = "cpu",
    })

    RenderBox:AddToggle("PerfRender3D", {
        Text = "Disable 3D Rendering",
        Default = false,
        Tooltip = "Screen goes blank but the game keeps running. Biggest boost for AFK farming",
        Callback = function(value)
            pcall(RunService.Set3dRenderingEnabled, RunService, not value)
        end,
    })

    RenderBox:AddToggle("PerfFpsCap", {
        Text = "Limit FPS",
        Default = false,
        Tooltip = "Lower FPS = less CPU and GPU use",
        Callback = applyFpsCap,
    })

    RenderBox:AddSlider("PerfFpsLimit", {
        Text = "FPS Limit",
        Default = 30,
        Min = 5,
        Max = 240,
        Rounding = 0,
        Callback = function()
            if Toggles.PerfFpsCap and Toggles.PerfFpsCap.Value then
                applyFpsCap()
            end
        end,
    })

    local MemoryBox = PerformanceTab:AddGroupbox({
        Side = "Left",
        Name = "Memory",
        IconName = "hard-drive",
    })

    MemoryBox:AddToggle("PerfAutoGc", {
        Text = "Auto Clean Memory",
        Default = false,
        Tooltip = "Runs garbage collection every minute",
    })

    MemoryBox:AddButton({
        Text = "Clean Memory Now",
        Func = function()
            local before = collectgarbage("count") / 1024
            collectgarbage("collect")
            Library:Notify(string.format("Freed %.1f MB", math.max(0, before - collectgarbage("count") / 1024)), 3)
        end,
    })

    task.spawn(function()
        local frames, last = 0, os.clock()
        local connection = RunService.RenderStepped:Connect(function()
            frames += 1
        end)
        Library:OnUnload(function()
            connection:Disconnect()
        end)
        local sinceGc = 0
        while not Library.Unloaded do
            task.wait(1)
            local now = os.clock()
            local fps = frames / math.max(now - last, 0.001)
            frames, last = 0, now
            local pingOk, ping = pcall(function()
                return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
            end)
            local memory = StatsService:GetTotalMemoryUsageMb()
            statsLabel:SetText(string.format("FPS: %d | Ping: %s | Memory: %d MB", fps, pingOk and string.format("%dms", ping) or "-", memory))
            sinceGc += 1
            if sinceGc >= 60 then
                sinceGc = 0
                if Toggles.PerfAutoGc.Value then
                    collectgarbage("collect")
                end
            end
        end
    end)

    local function loadModule(name)
        local ok, module = pcall(function()
            return require(ReplicatedStorage.Shared.Pets[name])
        end)
        return ok and type(module) == "table" and module or {}
    end

    local PetConfig = loadModule("LaunchPetConfig")
    local PetVisual = loadModule("PetVisualConfig")
    local PetOdds = loadModule("PetOdds")
    local EggLuck = loadModule("EggLuckFormula")
    local PetCatalog = loadModule("OriginalPetCatalog")

    local rarityList = { "Common", "Rare", "Epic", "Legendary", "Mythical", "Godly", "Secret I", "Secret II", "Secret III", "Secret X", "Release", "Leaderboard" }
    local rarityColors = {
        Common = 0xB0B0B0,
        Rare = 0x3B82F6,
        Epic = 0xA855F7,
        Legendary = 0xF59E0B,
        Mythical = 0xEF4444,
        Godly = 0xFACC15,
        ["Secret I"] = 0xEC4899,
        ["Secret II"] = 0xEC4899,
        ["Secret III"] = 0xEC4899,
        ["Secret X"] = 0xEC4899,
        Release = 0x22C55E,
        Leaderboard = 0x14B8A6,
    }

    local Webhook = {
        Queue = {},
        Running = false,
        Thumbnails = {},
        Names = {},
        NameSet = {},
        Canonical = {},
        LegacyFile = "TapSimReborn/webhook_pets.json",
    }

    for name in pairs(PetConfig) do
        Webhook.Canonical[tostring(name):lower()] = name
    end
    for name in pairs(PetCatalog) do
        Webhook.Canonical[tostring(name):lower()] = name
    end

    function Webhook.GameFolder()
        local root = "CrypticHub"
        if not isfolder(root) then makefolder(root) end
        local id = tostring(game.GameId)
        for _, path in listfiles(root) do
            local entry = path:match("([^/\\]+)$")
            if entry and (entry == id or entry:sub(1, #id + 3) == id .. " - ") then
                return root .. "/" .. entry
            end
        end
        local ok, info = pcall(function()
            return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        end)
        local title = ""
        if ok and type(info) == "table" and type(info.Name) == "string" then
            title = info.Name:gsub("[^%w %-_]", ""):gsub("%s+", " "):sub(1, 50):match("^%s*(.-)%s*$")
        end
        local folder = root .. "/" .. (title == "" and id or id .. " - " .. title)
        makefolder(folder)
        return folder
    end

    do
        local ok, folder = pcall(Webhook.GameFolder)
        Webhook.File = ok and folder .. "/webhook_pets.json" or Webhook.LegacyFile
        if ok and isfile and readfile and writefile and isfile(Webhook.LegacyFile) and not isfile(Webhook.File) then
            pcall(function()
                writefile(Webhook.File, readfile(Webhook.LegacyFile))
                if delfile then delfile(Webhook.LegacyFile) end
            end)
        end
    end

    function Webhook.SaveNames()
        if not writefile then
            return
        end
        pcall(writefile, Webhook.File, HttpService:JSONEncode(Webhook.Names))
    end

    function Webhook.RebuildSet()
        table.clear(Webhook.NameSet)
        for _, name in ipairs(Webhook.Names) do
            Webhook.NameSet[name:lower()] = true
        end
    end

    if isfile and readfile and isfile(Webhook.File) then
        local ok, decoded = pcall(function()
            return HttpService:JSONDecode(readfile(Webhook.File))
        end)
        if ok and type(decoded) == "table" then
            for _, name in ipairs(decoded) do
                if type(name) == "string" then
                    table.insert(Webhook.Names, name)
                end
            end
        end
    end
    Webhook.RebuildSet()

    local function rarityOf(petName)
        local config = PetConfig[petName] or PetCatalog[petName]
        return type(config) == "table" and config.Rarity or nil
    end

    local function resolvePet(entry)
        if type(entry) == "string" then
            return entry
        end
        if type(entry) ~= "table" then
            return nil
        end
        for _, field in ipairs({ "Name", "Pet", "PetName", "Id", "PetId", "Type" }) do
            local value = entry[field]
            if type(value) == "string" and (PetConfig[value] or PetCatalog[value]) then
                return value
            end
        end
        for _, value in pairs(entry) do
            if type(value) == "string" and (PetConfig[value] or PetCatalog[value]) then
                return value
            end
        end
        return nil
    end

    local function resolveVariant(entry, petName)
        if type(entry) ~= "table" then
            return nil
        end
        for _, field in ipairs({ "Tier", "Variant", "Mutation" }) do
            local value = entry[field]
            if type(value) == "string" and value ~= "" and value ~= petName and value ~= "Normal" then
                return value
            end
        end
        return nil
    end

    function Webhook.GetThumbnail(petName)
        local cached = Webhook.Thumbnails[petName]
        if cached ~= nil then
            return cached or nil
        end
        local visual = PetVisual[petName]
        local image = type(visual) == "table" and visual.Image
        local assetId = type(image) == "string" and image:match("%d+")
        if not assetId or not httpRequest then
            Webhook.Thumbnails[petName] = false
            return nil
        end
        for _ = 1, 3 do
            local ok, response = pcall(httpRequest, {
                Url = `https://thumbnails.roblox.com/v1/assets?assetIds={assetId}&size=150x150&format=Png&isCircular=false`,
                Method = "GET",
            })
            if ok and type(response) == "table" and response.Body then
                local decodedOk, decoded = pcall(HttpService.JSONDecode, HttpService, response.Body)
                local entry = decodedOk and type(decoded) == "table" and decoded.data and decoded.data[1]
                if entry and entry.state == "Completed" and entry.imageUrl then
                    Webhook.Thumbnails[petName] = entry.imageUrl
                    return entry.imageUrl
                end
            end
            task.wait(1)
        end
        Webhook.Thumbnails[petName] = false
        return nil
    end

    local function field(name, value, inline)
        return { name = name, value = tostring(value), inline = inline ~= false }
    end

    function Webhook.BuildEmbed(petName, egg, variant)
        local data = getData()
        local rarity = rarityOf(petName) or "Unknown"
        local okOdds, odds = pcall(PetOdds.OneIn, petName, egg)
        odds = okOdds and tonumber(odds) or nil
        local userName = Toggles.WebhookHideName.Value and `||{LocalPlayer.Name}||` or LocalPlayer.Name

        local fields = {
            field("Pet", petName),
            field("Rarity", rarity),
            field("Chance", odds and `1 in {formatAmount(odds)}` or "Unknown"),
        }
        if egg then
            table.insert(fields, field("Egg", egg))
        end
        if variant then
            table.insert(fields, field("Variant", variant))
        end
        if data then
            local stats = type(data.Statistics) == "table" and data.Statistics or {}
            local currencies = type(data.Currencies) == "table" and data.Currencies or {}
            local luckOk, luck = pcall(EggLuck.Total, data)
            if luckOk and tonumber(luck) then
                table.insert(fields, field("Luck", string.format("%.2fx", luck)))
            end
            if tonumber(stats.EggsOpened) then
                table.insert(fields, field("Eggs Opened", formatAmount(stats.EggsOpened)))
            end
            if tonumber(stats.Rebirths) then
                table.insert(fields, field("Rebirths", formatAmount(stats.Rebirths)))
            end
            if tonumber(currencies.Coins) then
                table.insert(fields, field("Coins", formatAmount(currencies.Coins)))
            end
            if tonumber(currencies.Gems) then
                table.insert(fields, field("Gems", formatAmount(currencies.Gems)))
            end
            local pets = type(data.Pets) == "table" and data.Pets or nil
            if pets and pets.Owned then
                local owned = type(pets.Owned) == "table" and countEntries(pets.Owned) or tonumber(pets.Owned)
                if owned then
                    table.insert(fields, field("Pets", `{owned}/{pets.StorageLimit or "?"}`))
                end
            end
        end

        return {
            title = `{petName} hatched!`,
            description = `Player: {userName}`,
            color = rarityColors[rarity] or 0x5865F2,
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
            fields = fields,
            footer = { text = "Cryptic Hub | Tap Simulator Reborn" },
        }
    end

    function Webhook.Post(url, embed, petName)
        if not httpRequest then
            return false, "no request function"
        end
        embed.thumbnail = nil
        local thumbnail = Webhook.GetThumbnail(petName)
        if thumbnail then
            embed.thumbnail = { url = thumbnail }
        end
        local payload = { username = "Cryptic Hub", embeds = { embed } }
        if Toggles.WebhookPingEveryone and Toggles.WebhookPingEveryone.Value then
            payload.content = "@everyone"
            payload.allowed_mentions = { parse = { "everyone" } }
        end
        local body = HttpService:JSONEncode(payload)
        local status = "no response"
        for _ = 1, 3 do
            local ok, response = pcall(httpRequest, {
                Url = url,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = body,
            })
            if not ok or type(response) ~= "table" then
                return false, "request failed"
            end
            status = response.StatusCode
            if status == 200 or status == 204 then
                return true, status
            end
            if status ~= 429 then
                break
            end
            task.wait(2)
        end
        return false, status
    end

    function Webhook.IsValidUrl(url)
        return type(url) == "string" and (url:match("^https://discord%.com/api/webhooks/") ~= nil
            or url:match("^https://discordapp%.com/api/webhooks/") ~= nil
            or url:match("^https://canary%.discord%.com/api/webhooks/") ~= nil
            or url:match("^https://ptb%.discord%.com/api/webhooks/") ~= nil)
    end

    function Webhook.Enqueue(job)
        table.insert(Webhook.Queue, job)
        if Webhook.Running then
            return
        end
        Webhook.Running = true
        task.spawn(function()
            while #Webhook.Queue > 0 and not Library.Unloaded do
                local current = table.remove(Webhook.Queue, 1)
                pcall(Webhook.Post, current.Url, current.Embed, current.Pet)
                task.wait(0.6)
            end
            Webhook.Running = false
        end)
    end

    function Webhook.Matches(petName)
        local rarity = rarityOf(petName)
        local selected = Options.WebhookRarities.Value
        if rarity and type(selected) == "table" and selected[rarity] then
            return true
        end
        return Webhook.NameSet[petName:lower()] == true
    end

    local WebhookBox = WebhooksTab:AddGroupbox({
        Side = "Left",
        Name = "Hatch Webhook",
        IconName = "webhook",
    })

    WebhookBox:AddToggle("WebhookEnabled", {
        Text = "Send Hatch Webhooks",
        Default = false,
        Tooltip = "Sends a Discord embed for every hatched pet that matches your rarities or names",
        Callback = function(value)
            if value and Options.WebhookUrl and not Webhook.IsValidUrl(Options.WebhookUrl.Value) then
                Library:Notify("Webhook URL is missing or invalid", 4)
            end
        end,
    })

    WebhookBox:AddInput("WebhookUrl", {
        Text = "Webhook URL",
        Default = "",
        Placeholder = "https://discord.com/api/webhooks/...",
    })

    WebhookBox:AddToggle("WebhookHideName", {
        Text = "Hide Username",
        Default = false,
        Tooltip = "Hides your name behind a spoiler in the embed",
    })

    WebhookBox:AddToggle("WebhookPingEveryone", {
        Text = "Ping @everyone",
        Default = false,
        Tooltip = "Adds @everyone to every webhook message",
    })

    WebhookBox:AddButton({
        Text = "Send Test Webhook",
        Func = function()
            local url = Options.WebhookUrl.Value
            if not Webhook.IsValidUrl(url) then
                Library:Notify("Webhook URL is missing or invalid", 4)
                return
            end
            task.spawn(function()
                local petName = next(PetConfig)
                if not petName then
                    Library:Notify("No pet data found", 3)
                    return
                end
                local ok, status = Webhook.Post(url, Webhook.BuildEmbed(petName, nil, nil), petName)
                Library:Notify(ok and "Test webhook sent" or `Test failed ({status})`, 4)
            end)
        end,
    })

    local RarityBox = WebhooksTab:AddGroupbox({
        Side = "Right",
        Name = "Rarities",
        IconName = "gem",
    })

    RarityBox:AddDropdown("WebhookRarities", {
        Text = "Send For Rarities",
        Values = rarityList,
        Default = { "Mythical", "Godly", "Secret I", "Secret II", "Secret III", "Secret X" },
        Multi = true,
        AllowNull = true,
        SelectAllButtons = true,
    })

    local CustomBox = WebhooksTab:AddGroupbox({
        Side = "Right",
        Name = "Custom Pets",
        IconName = "paw-print",
    })

    CustomBox:AddInput("WebhookPetName", {
        Text = "Pet Name",
        Default = "",
        Placeholder = "e.g. Cerberus",
    })

    CustomBox:AddDropdown("WebhookPetList", {
        Text = "Custom Pet List",
        Values = Webhook.Names,
        Default = {},
        Multi = true,
        AllowNull = true,
    })

    local function refreshPetList()
        Options.WebhookPetList:SetValues(Webhook.Names)
        Options.WebhookPetList:SetValue({})
    end

    CustomBox:AddButton({
        Text = "Add Pet",
        Func = function()
            local typed = (Options.WebhookPetName.Value or ""):match("^%s*(.-)%s*$")
            if typed == "" then
                return
            end
            local name = Webhook.Canonical[typed:lower()]
            if not name then
                Library:Notify("Unknown pet name, added anyway", 3)
                name = typed
            end
            if Webhook.NameSet[name:lower()] then
                Library:Notify("Already in the list", 2)
                return
            end
            table.insert(Webhook.Names, name)
            Webhook.RebuildSet()
            Webhook.SaveNames()
            refreshPetList()
            Options.WebhookPetName:SetValue("")
        end,
    })

    CustomBox:AddButton({
        Text = "Remove Selected",
        Func = function()
            local selected = Options.WebhookPetList.Value
            if type(selected) ~= "table" then
                return
            end
            for index = #Webhook.Names, 1, -1 do
                if selected[Webhook.Names[index]] then
                    table.remove(Webhook.Names, index)
                end
            end
            Webhook.RebuildSet()
            Webhook.SaveNames()
            refreshPetList()
        end,
    })

    CustomBox:AddButton({
        Text = "Clear List",
        Func = function()
            table.clear(Webhook.Names)
            Webhook.RebuildSet()
            Webhook.SaveNames()
            refreshPetList()
        end,
    })

    local webhookConnection = HatchResult.OnClientEvent:Connect(function(result)
        if not Toggles.WebhookEnabled.Value then
            return
        end
        if type(result) ~= "table" or result.Success == false or type(result.Pets) ~= "table" then
            return
        end
        local url = Options.WebhookUrl.Value
        if not Webhook.IsValidUrl(url) then
            return
        end
        local egg = result.Egg
        if not egg then
            local ok, controller = pcall(require, ReplicatedStorage.Controllers.Pets.EggController)
            egg = ok and controller:GetAutoHatchEgg() or nil
        end
        for _, entry in ipairs(result.Pets) do
            local petName = resolvePet(entry)
            if petName and Webhook.Matches(petName) then
                Webhook.Enqueue({
                    Url = url,
                    Pet = petName,
                    Embed = Webhook.BuildEmbed(petName, egg, resolveVariant(entry, petName)),
                })
            end
        end
    end)
    Library:OnUnload(function()
        webhookConnection:Disconnect()
    end)

    local AntiAfk = { Blocked = 0 }

    local function pulseInput()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end

    local function disableGameIdleHandlers()
        if not getconnections then
            return
        end
        local ok, connections = pcall(getconnections, LocalPlayer.Idled)
        if not ok then
            return
        end
        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disable()
            end)
        end
    end

    local AfkBox = MiscTab:AddGroupbox({
        Side = "Left",
        Name = "Anti AFK",
        IconName = "shield-check",
    })

    AfkBox:AddToggle("AntiAfk", {
        Text = "Anti AFK",
        Default = true,
        Tooltip = "Answers the Roblox idle check with a fake click so you never get kicked for being idle",
        Callback = function(value)
            if value then
                disableGameIdleHandlers()
            end
        end,
    })

    AfkBox:AddToggle("AntiAfkPulse", {
        Text = "Periodic Input",
        Default = true,
        Tooltip = "Sends a fake click on a timer, also covers games with their own idle check",
    })

    AfkBox:AddSlider("AntiAfkInterval", {
        Text = "Input Interval",
        Default = 120,
        Min = 30,
        Max = 600,
        Rounding = 0,
        Suffix = "s",
    })

    AfkBox:AddToggle("AntiAfkJump", {
        Text = "Jump With Input",
        Default = false,
        Tooltip = "Also jumps on the timer, for games that only count real movement",
    })

    AfkBox:AddToggle("AntiAfkRejoin", {
        Text = "Auto Rejoin On Kick",
        Default = false,
        Tooltip = "Joins the game again if you get disconnected or kicked",
    })

    local afkLabel = AfkBox:AddLabel("Idle checks answered: 0")

    local idledConnection = LocalPlayer.Idled:Connect(function()
        if Toggles.AntiAfk and Toggles.AntiAfk.Value then
            pulseInput()
            AntiAfk.Blocked += 1
            afkLabel:SetText(`Idle checks answered: {AntiAfk.Blocked}`)
        end
    end)
    Library:OnUnload(function()
        idledConnection:Disconnect()
    end)

    task.spawn(function()
        local waited = 0
        while not Library.Unloaded do
            task.wait(1)
            waited += 1
            if Toggles.AntiAfk and Toggles.AntiAfk.Value and waited >= Options.AntiAfkInterval.Value then
                waited = 0
                if Toggles.AntiAfkPulse.Value then
                    pulseInput()
                end
                if Toggles.AntiAfkJump.Value then
                    local character = LocalPlayer.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        pcall(humanoid.ChangeState, humanoid, Enum.HumanoidStateType.Jumping)
                    end
                end
            end
        end
    end)

    task.spawn(function()
        local gui = CoreGui:WaitForChild("RobloxPromptGui", 15)
        local overlay = gui and gui:WaitForChild("promptOverlay", 15)
        if not overlay then
            return
        end
        local connection = overlay.ChildAdded:Connect(function(child)
            if child.Name == "ErrorPrompt" and Toggles.AntiAfkRejoin.Value then
                task.wait(2)
                pcall(TeleportService.Teleport, TeleportService, game.PlaceId, LocalPlayer)
            end
        end)
        Library:OnUnload(function()
            connection:Disconnect()
        end)
    end)

    if Toggles.AntiAfk.Value then
        disableGameIdleHandlers()
    end

    for _, option in pairs(Options) do
        if type(option) == "table" and option.Type == "Input" and option.Holder then
            local box = option.Holder:FindFirstChildOfClass("TextBox")
            if box then
                box.TextScaled = false
                box.TextSize = 14
                box.ClipsDescendants = true
            end
        end
    end
end

buildMainTab(Tabs.Main)
buildHatchTab(Tabs.Hatch)
buildPetsTab(Tabs.Pets)
Quests.BuildUI(Tabs.Quests)
buildWorldsTab(Tabs.Worlds)
buildMachinesTab(Tabs.Machines)
buildEventTab(Tabs.Event)
Expeditions.BuildUI(Tabs.Expeditions)
buildMinigamesTab(Tabs.Minigames)
CrystalMine.BuildUI(Tabs.CrystalMine)
Worlds.BuildFishingUI(Tabs.Fishing)
Worlds.StartFishing()
buildServerTab(Tabs.Server)
buildCharacterTab(Tabs.Character)
buildUpgradesTab(Tabs.Upgrades)
installExtras(Tabs.Performance, Tabs.Webhooks, Tabs.Misc)

local hatchConnection = HatchResult.OnClientEvent:Connect(function(result)
    if type(result) ~= "table" then
        return
    end
    if result.Success == true and type(result.Pets) == "table" and Toggles.AutoHatch.Value then
        local data = getData()
        local ok, controller = pcall(require, ReplicatedStorage.Controllers.Pets.EggController)
        local egg = result.Egg or (ok and controller:GetAutoHatchEgg())
        local config = egg and LaunchEggConfig[egg]
        local price = data and config and EggPricing.GetTotal(data, egg, config.Price, #result.Pets) or 0
        HatchStats.Record(#result.Pets, price)
        HatchStats.Update(data)
    end
end)

local goldResultConnection = MachineCraftResult.OnClientEvent:Connect(function(result)
    for _, crafter in ipairs(CraftersList) do
        if type(result) ~= "table" or result.Machine == nil or result.Machine == crafter.Machine then
            crafter.Result = result
        end
    end
end)

local defenseConnections = {
    ColosseumEvents.WaveDefenseOpponentSpawned.OnClientEvent:Connect(function(opponent)
        if type(opponent) == "table" and opponent.Id then
            table.insert(Defense.Opponents, opponent.Id)
        end
    end),
    ColosseumEvents.WaveDefenseOpponentDefeated.OnClientEvent:Connect(function(opponent)
        Defense.Remove(type(opponent) == "table" and (opponent.OpponentId or opponent.Id) or opponent)
    end),
    ColosseumEvents.WaveDefenseHeartLost.OnClientEvent:Connect(function(opponent)
        Defense.Remove(type(opponent) == "table" and opponent.OpponentId or opponent)
    end),
    ColosseumEvents.WaveDefenseGameOver.OnClientEvent:Connect(function(result)
        Defense.Over = result or true
    end),
}

for _, crafter in ipairs(CraftersList) do
    crafter:Refresh()
end

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.HideMachineUI.Value then
            Machines.SetHidden(true)
            task.wait(1)
        else
            task.wait(0.5)
        end
    end
end)

task.spawn(function()
    local startedAt
    while not Library.Unloaded do
        if Toggles.AutoServerHop.Value then
            startedAt = startedAt or os.clock()
            if os.clock() - startedAt >= Options.AutoServerHopDelay.Value * 60 then
                startedAt = nil
                Server.Hop()
            end
        else
            startedAt = nil
        end
        task.wait(1)
    end
end)

Library:OnUnload(function()
    pcall(Machines.SetHidden, false)
    getgenv().TapSimEnchantMachineSpeed = nil
    if Worlds.DuckConnection then
        Worlds.DuckConnection:Disconnect()
    end
    Enchanting.InputConnection:Disconnect()
    if Enchanting.AutoConnection then
        Enchanting.AutoConnection:Disconnect()
    end
    if Enchanting.GuiConnection then
        Enchanting.GuiConnection:Disconnect()
    end
    for _, connection in pairs(Enchanting.Bound) do
        connection:Disconnect()
    end
    for _, card in ipairs(Enchanting.FindCards()) do
        for _, name in ipairs({ "CrypticCopyPetId", "CrypticUsePetEnchant" }) do
            local button = card:FindFirstChild(name)
            if button then
                button:Destroy()
            end
        end
    end
    if Enchanting.MenuUseFrame then
        Enchanting.MenuUseFrame:Destroy()
    end
    if Enchanting.MenuFrame then
        Enchanting.MenuFrame:Destroy()
    end
    if getgenv().TapSimStackKey then
        local ok, stacks = pcall(require, ReplicatedStorage.Modules.Client.Pets.PetStacks)
        if ok and type(stacks) == "table" then
            pcall(setreadonly, stacks, false)
            stacks.Key = getgenv().TapSimStackKey
        end
    end
    Machines.SetHidden(false)
    for _, connection in ipairs(Quests.Pigs.Connections) do
        connection:Disconnect()
    end
    Event.ReturnFromDig()
    goldResultConnection:Disconnect()
    for _, connection in ipairs(defenseConnections) do
        connection:Disconnect()
    end
    HatchRenderer.Play = originalHatchPlay
    SoundController.Play = originalSoundPlay
    hatchConnection:Disconnect()
    stopGameAutoHatch()
    for _, connection in ipairs(CharacterTools.Connections) do
        connection:Disconnect()
    end
    CharacterTools.StopFly()
    if Toggles.HatchReturn.Value then
        returnFromEgg()
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if not Toggles.AutoHatch.Value then
            task.wait(0.1)
            continue
        end
        if Machines.Away() then
            task.wait(0.25)
            continue
        end

        local data = getData()
        local egg = data and resolveHatchEgg(data, Options.HatchEgg.Value)
        local guard = Go.HatchGuard

        local position
        local aborted = false
        if egg then
            local knownRoot = getRoot()
            local known = Toggles.HatchTeleport.Value and Go.ReachPosition(egg)
            if known and knownRoot and guard.Failures == 0 and (knownRoot.Position - known).Magnitude <= HATCH_NEAR_DISTANCE then
                position = known
            else
                Machines.Run(function()
                    if Machines.HasWork() then
                        aborted = true
                        return
                    end
                    if Toggles.HatchTeleport.Value then
                        Go.EggTravel.Enter(egg)
                        position = Go.FindEgg(egg)
                        position = position and (Go.ReachPosition(egg) or position)
                        if position then
                            moveNearEgg(position, guard.Attempt)
                        end
                    else
                        position = getEggPosition(egg)
                    end
                end)
            end
        end

        if aborted or not position then
            task.wait(0.5)
            continue
        end

        local ok, controller = pcall(require, ReplicatedStorage.Controllers.Pets.EggController)
        if not ok then
            task.wait(0.5)
            continue
        end
        local running = controller:GetAutoHatchEgg()
        if running == egg then
            if guard.StartedAt and os.clock() - guard.StartedAt > 15 then
                guard.StartedAt = nil
                guard.Failures = 0
                guard.Attempt = 0
            end
            task.wait(0.5)
            continue
        end

        if guard.StartedAt and guard.StartedEgg == egg and os.clock() - guard.StartedAt < 15 then
            guard.Failures += 1
            guard.Attempt += 1
            guard.WaitUntil = os.clock() + math.min(guard.Failures * 2, 10)
            if guard.Failures >= 5 then
                guard.Failures = 0
                guard.Attempt = 0
                guard.WaitUntil = os.clock() + 30
                Library:Notify("Game Auto Hatch keeps stopping, trying again in 30 seconds", 6)
            end
        end
        guard.StartedAt = nil

        if os.clock() < guard.WaitUntil then
            task.wait(0.25)
            continue
        end
        if not resolveHatchAmount(data, egg) then
            task.wait(1)
            continue
        end

        if guard.Failures > 0 and Toggles.HatchTeleport.Value then
            Machines.Run(function()
                if not Machines.HasWork() then
                    moveNearEgg(position, guard.Attempt, true)
                end
            end)
        end
        if running then
            Go.ToggleGameAutoHatch(controller, running)
            task.wait(0.3)
        end
        Go.ToggleGameAutoHatch(controller, egg)
        task.wait(0.5)
        if controller:GetAutoHatchEgg() == egg then
            guard.StartedAt = os.clock()
            guard.StartedEgg = egg
        else
            guard.Failures = math.min(guard.Failures + 1, 4)
            guard.WaitUntil = os.clock() + math.min(guard.Failures * 2, 10)
            task.wait(1)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoClaimQuests.Value then
            local data = getData()
            if data then
                claimCompletedQuests(data)
            end
            task.wait(1)
        else
            task.wait(0.1)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoMiniChests.Value then
            claimMiniChests(function()
                return Toggles.AutoMiniChests.Value
            end)
            task.wait(1)
        else
            task.wait(0.1)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoEquipBest.Value then
            equipBestPets()
            Event.WaitWhile(Toggles.AutoEquipBest, Options.EquipBestDelay.Value)
        else
            task.wait(0.2)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoClaimIndex.Value then
            pcall(PetIndexClaimAll.FireServer, PetIndexClaimAll)
            Event.WaitWhile(Toggles.AutoClaimIndex, Options.ClaimIndexDelay.Value)
        else
            task.wait(0.2)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoIslandBreakables.Value then
            breakIslandBreakables(function()
                return Toggles.AutoIslandBreakables.Value
            end)
            task.wait(1)
        else
            task.wait(0.1)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoLooseBreakables.Value then
            breakLooseBreakables(function()
                return Toggles.AutoLooseBreakables.Value
            end)
            task.wait(1)
        else
            task.wait(0.1)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoBigChests.Value then
            claimBigChests()
            task.wait(1)
        else
            task.wait(0.1)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoEnchant.Value then
            local ok, err = Machines.Run(Enchanting.Tick)
            if not ok then
                Enchanting.SetText(`error: {tostring(err):sub(1, 60)}`)
                Enchanting.Log(`Error: {tostring(err):sub(1, 90)}`)
            end
            task.wait(0.3)
        else
            task.wait(0.2)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoClickBalloons.Value then
            pcall(Worlds.BalloonTick)
            task.wait(0.1)
        else
            task.wait(0.5)
        end
    end
end)

task.spawn(function()
    local ok, renderer = pcall(require, ReplicatedStorage.Modules.Client.Pets.SecretHatchRenderer)
    if not ok or type(renderer) ~= "table" then
        return
    end
    while not Library.Unloaded do
        local skip = Toggles.RemoveSecretCutscene.Value
        if (skip or Toggles.AutoRevealSecret.Value) and renderer:IsPlaying() then
            if renderer:IsAwaitingHold() then
                pcall(renderer.BeginHold, renderer)
            elseif skip then
                pcall(renderer.Cancel, renderer)
            end
            task.wait(0.05)
        else
            task.wait(0.1)
        end
    end
end)

Enchanting.InputConnection = game:GetService("UserInputService").InputBegan:Connect(function(input)
    local kind = input.UserInputType
    if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
        local _, id = Enchanting.PetUnderMouse()
        if id then
            Enchanting.Clicked = id
        end
    elseif kind == Enum.UserInputType.MouseButton2 then
        local _, id = Enchanting.PetUnderMouse()
        if id then
            Enchanting.Clicked = id
            Enchanting.MenuPet = id
        end
    end
end)

Enchanting.HookGui()

pcall(function()
    Enchanting.AutoConnection = ReplicatedStorage.RemoteServices.EnchantService.RE.AutoEvent.OnClientEvent:Connect(Enchanting.OnAutoEvent)
end)

task.spawn(function()
    while not Library.Unloaded do
        Enchanting.ScanTick += 1
        Enchanting.Safe("copy button", Enchanting.SyncCopyButton)
        Enchanting.Safe("copy menu button", Enchanting.SyncMenuButton)
        if Enchanting.ScanTick % 4 == 0 then
            local ok, grew = pcall(Enchanting.RefreshNames)
            if ok and (grew or Enchanting.ScanTick == 4) then
                Enchanting.Safe("pet labels", Enchanting.Scan)
            end
        end
        if Enchanting.ScanTick % 5 == 0 then
            for _, apply in pairs(Enchanting.Appliers) do
                Enchanting.Safe("pet label update", apply)
            end
        end
        task.wait(0.1)
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        pcall(Enchanting.Refresh)
        task.wait(3)
    end
end)

for _, crafter in ipairs(CraftersList) do
    table.insert(Machines.Probes, function(data)
        return crafter:HasWork(data)
    end)
end
table.insert(Machines.Probes, Enchanting.HasWork)
table.insert(Machines.Probes, Honey.HasWork)
table.insert(Machines.Probes, LuckyEggs.HasWork)
table.insert(Machines.Probes, Expeditions.HasWork)
table.insert(Machines.Probes, function()
    return Event.ShrineHasWork()
end)

task.spawn(function()
    while not Library.Unloaded do
        Machines.HasWork()
        Machines.Guard()
        task.wait(0.4)
    end
end)

for _, crafter in ipairs(CraftersList) do
    task.spawn(function()
        while not Library.Unloaded do
            local claim = crafter.Timed and crafter:Toggle("AutoClaim")
            if crafter:Toggle("Auto").Value or (claim and claim.Value) then
                Machines.Run(crafter.Craft, crafter)
                task.wait(crafter:Option("Delay").Value)
            else
                task.wait(0.1)
            end
        end
    end)

    task.spawn(function()
        while not Library.Unloaded do
            pcall(crafter.Refresh, crafter)
            task.wait(3)
        end
    end)
end

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.HoneyCraft.Value or Toggles.HoneyClaim.Value then
            Machines.Run(Honey.Tick)
            task.wait(Options.HoneyDelay.Value)
        else
            task.wait(0.2)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        local data = getData()
        if data then
            pcall(LuckyEggs.UpdateStatus, data)
        end
        if data and LuckyEggs.HasWork(data) then
            Machines.Run(function()
                if Toggles.LuckyEggsAuto.Value then
                    LuckyEggs.Tick()
                end
            end)
        end
        task.wait(1)
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        local data = getData()
        if data then
            pcall(Expeditions.UpdateStatus, data)
            local ok, hasWork = pcall(Expeditions.HasWork, data)
            if ok and hasWork then
                Machines.Run(Expeditions.Tick)
            end
        end
        task.wait(1)
    end
end)

task.spawn(function()
    local lastOreText = 0
    while not Library.Unloaded do
        local active = Toggles.AutoMine.Value or Toggles.MineAutoSell.Value or Toggles.MineBuyBag.Value
            or Toggles.MineBuyTool.Value or Toggles.MineDaily.Value
        if not active then
            task.wait(0.5)
            continue
        end
        local ok, status, delay = pcall(CrystalMine.Tick)
        if not ok then
            status, delay = tostring(status):sub(1, 40), 2
        end
        pcall(CrystalMine.UpdateLabels, status)
        if os.clock() - lastOreText > 3 then
            lastOreText = os.clock()
            pcall(function()
                CrystalMine.OreLabel:SetText(CrystalMine.OreText())
            end)
        end
        task.wait(delay or 0.5)
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoDoubleJump.Value then
            local data = getData()
            if data then
                pcall(buyDoubleJump, data)
            end
            task.wait(Options.AutoDoubleJumpDelay.Value)
        else
            task.wait(0.1)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoShrine.Value then
            Machines.Run(Event.ShrineTick)
            Event.WaitWhile(Toggles.AutoShrine, Options.ShrineCheckDelay.Value)
        else
            task.wait(0.2)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if not Toggles.AutoDig.Value then
            if Event.DigOrigin then
                Event.ReturnFromDig()
            end
            task.wait(0.2)
            continue
        end

        local ok, outcome, detail = pcall(Event.PlayDig)
        if not ok then
            outcome, detail = "Error", outcome
        end

        if outcome == "Wait" then
            Event.ReturnFromDig()
            Event.DigLabel:SetText(`Digs: {Event.DigGames} | next digs in {math.ceil(detail / 60)} min`)
            Event.WaitWhile(Toggles.AutoDig, math.clamp(detail + 1, 2, 60))
        elseif outcome == "Complete" then
            Event.DigGames += 1
            Event.DigLabel:SetText(`Digs: {Event.DigGames} | Last: {detail}`)
            if Toggles.DigNotify.Value then
                Library:Notify(`Dig reward: {detail}`, 3)
            end
            local limit = Options.DigMaxGames.Value
            if limit > 0 and Event.DigGames >= limit then
                Toggles.AutoDig:SetValue(false)
            else
                Event.WaitWhile(Toggles.AutoDig, Options.DigGameDelay.Value)
            end
        else
            Event.DigLabel:SetText(`Digs: {Event.DigGames} | {tostring(detail):sub(1, 40)}`)
            if detail == "TooSoon" then
                Event.WaitWhile(Toggles.AutoDig, math.max(3, Options.DigGameDelay.Value))
            else
                Event.ReturnFromDig()
                Event.WaitWhile(Toggles.AutoDig, Options.DigErrorWait.Value)
            end
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        local data = getData()
        if data then
            pcall(function()
                Worlds.StatusLabel:SetText(Worlds.NextText(data))
                Worlds.UpdateChestStatus()
                HatchStats.Update(data)
                local busy = Toggles.AutoDig.Value or Toggles.AutoDefense.Value or Toggles.CollectShinyStars.Value
                local visitOnly = Toggles.AutoUnlockIslands.Value
                if (Toggles.AutoBuyWorlds.Value or visitOnly) and not busy then
                    Worlds.BuyNext(data, visitOnly)
                end
            end)
        end
        task.wait(1)
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoCatchPigs.Value then
            pcall(Quests.Pigs.Tick)
            task.wait(0.15)
        else
            task.wait(0.3)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.CollectShinyStars.Value then
            local ok, acted = pcall(Quests.Tick)
            if not ok then
                Quests.Home = nil
                Quests.Origin = nil
                if Go.Owner == "Stars" then
                    Go.Owner = nil
                end
                Quests.UpdateStatus(tostring(acted):sub(1, 40))
            end
            task.wait(ok and acted and 0.3 or 3)
        else
            task.wait(0.2)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if not Toggles.AutoDefense.Value then
            task.wait(0.2)
            continue
        end

        local ok, outcome, detail = pcall(Defense.Run)
        if not ok then
            outcome, detail = "Error", outcome
        end

        if outcome == "Cooldown" then
            local deadline = os.clock() + detail
            while os.clock() < deadline and Toggles.AutoDefense.Value and not Library.Unloaded do
                Defense.UpdateStatus(`cooldown {math.ceil(deadline - os.clock())}s`)
                Defense.Dismiss()
                task.wait(1)
            end
        elseif outcome == "Complete" then
            Defense.Waves = detail
            Defense.UpdateStatus(`done | waves: {detail}`)
            task.wait(2)
        else
            Defense.UpdateStatus(tostring(detail):sub(1, 40))
            task.wait(5)
        end
    end
end)

task.spawn(function()
    local TapResult = ReplicatedStorage.RemoteServices.TapService.RE.TapResult
    local CLICK_WARMUP_SECONDS = 2.5
    local CLICK_WINDOW_SECONDS = 5
    local CLICK_MIN_DELAY = 0.09
    local CLICK_MAX_DELAY = 0.25
    local CLICK_FAST_LIMIT = 0.13
    local CLICK_FAST_FACTOR = 0.75
    local CLICK_SLOWER_STEP = 0.003
    local CLICK_FASTER_STEP = 0.002
    local CLICK_LOSS_RATIO = 0.03
    local CLICK_LOSS_MIN_CLICKS = 3
    local CLICK_CLEAN_MAX_MISSING = 1

    local sent, accepted = 0, 0
    local windowStart = os.clock()
    local lastSet = Options.AutoClickerDelay.Value
    local connection = TapResult.OnClientEvent:Connect(function(result)
        if type(result) == "table" and result.Amount and os.clock() - windowStart >= CLICK_WARMUP_SECONDS then
            accepted += 1
        end
    end)
    Library:OnUnload(function()
        connection:Disconnect()
    end)

    local function resetWindow()
        sent, accepted = 0, 0
        windowStart = os.clock()
    end

    local function setDelay(value)
        lastSet = math.clamp(value, CLICK_MIN_DELAY, CLICK_MAX_DELAY)
        Options.AutoClickerDelay:SetValue(lastSet)
        lastSet = Options.AutoClickerDelay.Value
        resetWindow()
    end

    while not Library.Unloaded do
        if Toggles.AutoClicker.Value then
            local delay = Options.AutoClickerDelay.Value
            if math.abs(delay - lastSet) > 0.0005 then
                lastSet = delay
                resetWindow()
            end

            if os.clock() - windowStart >= CLICK_WARMUP_SECONDS then
                sent += 1
            end
            pcall(TapEvent.FireServer, TapEvent, {
                Auto = false,
                ClientSequence = nextTapSequence(),
            })
            task.wait(delay)

            local measured = os.clock() - windowStart - CLICK_WARMUP_SECONDS
            if Toggles.UseBestDelay.Value and measured >= CLICK_WINDOW_SECONDS then
                local missing = sent - accepted
                if missing >= CLICK_LOSS_MIN_CLICKS and missing / sent >= CLICK_LOSS_RATIO then
                    local serverInterval = accepted > 0 and measured / accepted or delay
                    setDelay(math.max(delay + CLICK_SLOWER_STEP, serverInterval * 1.01))
                elseif missing <= CLICK_CLEAN_MAX_MISSING then
                    local faster = delay > CLICK_FAST_LIMIT and math.max(CLICK_FAST_LIMIT, delay * CLICK_FAST_FACTOR)
                        or delay - CLICK_FASTER_STEP
                    setDelay(faster)
                else
                    resetWindow()
                end
            end
        else
            resetWindow()
            task.wait(0.1)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoRebirth.Value then
            local data = getData()
            if data then
                local resolved, index = pcall(resolveRebirthIndex, data, Options.RebirthButton.Value)
                if resolved and index then
                    pcall(RebirthEvent.FireServer, RebirthEvent, { Index = index })
                end
            end
            task.wait(Options.AutoRebirthDelay.Value)
        else
            task.wait(0.1)
        end
    end
end)

task.spawn(function()
    while not Library.Unloaded do
        if Toggles.AutoSkillUpgrade.Value then
            local data = getData()
            local found, name = false, nil
            if data then
                found, name = pcall(findCheapestSkill, data)
            end
            if found and name then
                local ok, result = pcall(UnlockSkill.InvokeServer, UnlockSkill, { Name = name })
                if ok and type(result) == "table" and result.Success == true then
                    table.clear(failedSkills)
                else
                    failedSkills[name] = true
                end
            end
            task.wait(Options.AutoSkillUpgradeDelay.Value)
        else
            task.wait(0.1)
        end
    end
end)
