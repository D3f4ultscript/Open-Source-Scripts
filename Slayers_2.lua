if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local PathfindingService = game:GetService("PathfindingService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local ENV = (getgenv and getgenv()) or _G
if ENV.CRYPTIC_SLAYERS_2 and ENV.CRYPTIC_SLAYERS_2.Destroy then
    pcall(ENV.CRYPTIC_SLAYERS_2.Destroy)
end

local State = {
    Connections = {},
    Threads = {},
    Flags = {
        AutoAttack = true,
        AutoEquip = true,
        AutoFarmQuest = false,
        StrictFarmQuest = false,
        AutoQuestProgression = true,
        FarmNoclip = true,

        FarmableOnly = true,
        QuestMobsOnly = true,

        ExactFarmTarget = false,
        PauseLowHP = true,
        RespawnLowHP = false,
        AutoHealPotion = false,
        AutoPushups = false,
        AutoMeditation = false,
        AutoSquat = false,
        AutoCupGame = false,
        AutoAimTraining = false,
        AntiAFK = true,
        AutoTurnInFarmQuest = true,

        QuestWatchdog = true,
        LockQuestTarget = true,

        AutoChestLoot = false,
        AutoLootDrops = false,
        ChestInterruptFarm = false,
        IncludeLockedChests = false,
        AutoClanSpin = false,
        AutoFishing = false,
        AutoBecomeSlayer = ENV.CRYPTIC_AUTO_SLAYER_RESUME == true,
        AutoBecomeDemon = ENV.CRYPTIC_AUTO_DEMON_RESUME == true,
        AutoBoss = false,
        BringFreeze = false,
        AutoSkillTree = false,
        AutoBuyBlackMarket = false,
        WinterImmunity = false,
        AutoSchematics = false,
    },
    BlackMarketSelected = {},
    BlackMarketAttempted = {},
    BlackMarketCycle = nil,
    BlackMarketStatus = "Idle",
    LastBlackMarketBuy = 0,
    WinterImmunityStatus = "Idle",
    WinterGuardHooked = false,
    WinterGuardOriginal = nil,
    LastWinterImmunityCheck = 0,
    SchematicsStatus = "Idle",
    LastSchematicScan = 0,
    CurrentTarget = nil,
    CurrentBoss = nil,
    CombatReady = false,
    LastAttack = 0,
    NextAttackAt = 0,
    LastSkill = 0,
    LastPrompt = 0,
    LastQuestAction = 0,
    LastNoclipRefresh = 0,
    RegionIndex = 1,
    FarmStyle = "Behind",
    Status = "Booting",
    Destroyed = false,
    NoclipCache = {},
    Highlights = {},
    EspTags = {},
    FlyBV = nil,
    FlyBG = nil,
    FlyConn = nil,
    LastBossRefresh = 0,
    SelectedRegion = "",
    QuestNameInput = "",
    FarmFilter = "",
    FarmBlacklist = "",
    FarmPriority = "Nearest",
    BossFilter = "",
    NPCFilter = "",
    LastFarmQuestCheck = 0,
    LastFarmQuestAccept = 0,
    FarmQuestName = "",
    FarmQuestGiver = "",
    FarmQuestTarget = "",
    FarmQuestStatus = "Idle",
    FarmQuestBusyUntil = 0,
    FarmQuestPhase = "Idle",
    FarmQuestPendingName = "",
    FarmQuestPendingSince = 0,
    FarmQuestRetryCount = 0,
    ProgressionQuestName = "",
    ProgressionQuestLevel = 0,
    ProgressionQuestTarget = "",
    FarmQuestResolvedTargetName = "",
    FarmQuestTargetWaitSince = 0,
    LastQuestMobTravel = 0,
    LastProgressionScan = 0,
    FarmabilityCache = setmetatable({}, { __mode = "k" }),
    FarmQuestMatchCache = setmetatable({}, { __mode = "k" }),
    TargetDeathConn = nil,
    TargetDeathModel = nil,
    SessionKills = 0,
    SessionStart = os.clock(),
    LowHPPaused = false,

    LockedQuestTarget = nil,
    LockedQuestTask = "",
    QuestWatchdogSignature = "",
    QuestWatchdogSince = os.clock(),
    QuestWatchdogLastRecovery = 0,
    QuestRecoveries = 0,

    CurrentChest = nil,
    ChestStatus = "Idle",
    ChestOpened = 0,
    LootCollected = 0,
    LastChestScan = 0,
    LastChestAction = 0,
    LastLootAction = 0,
    ChestBlacklist = "",
    LootWhitelist = "",
    LootBlacklist = "",
    ChestAttempts = setmetatable({}, { __mode = "k" }),
    ChestCounted = setmetatable({}, { __mode = "k" }),
    LootAttempts = setmetatable({}, { __mode = "k" }),
    LootTries = setmetatable({}, { __mode = "k" }),
    LootCounted = setmetatable({}, { __mode = "k" }),
    ChestRouteUntil = 0,
    ChestRoutePhase = "Idle",

    NPCRegistry = setmetatable({}, { __mode = "k" }),
    NPCRegistryCount = 0,
    NPCRegistryReady = false,
    NPCRegistryScanning = false,
    NPCRegistryStarted = false,
    NPCRegistryLastFullScan = 0,
    NPCRegistryLastRefresh = 0,
    NPCRegistryLastEmptyScan = 0,
    NPCPositionMemory = {},

    SmartFarmTarget = nil,
    SmartFarmTargetSince = 0,
    SmartFarmHealthTarget = nil,
    SmartFarmLastHealth = nil,
    SmartFarmLastDamageAt = 0,
    SmartFarmLastReposition = 0,
    SmartFarmLastFallbackAttack = 0,
    SmartFarmLastDiscoveryTravel = 0,
    SmartFarmDiscoveryIndex = 1,
    SmartFarmStuckRecoveries = 0,
    SmartFarmSkip = setmetatable({}, { __mode = "k" }),

    FarmPlanTarget = nil,
    FarmPlanSource = nil,
    FarmPlannerLastTick = 0,
    FarmCombatLastTick = 0,
    FarmPlannerForce = true,
    FarmQuestAttackCheckAt = 0,
    FarmQuestAttackCheckName = "",
    FarmQuestAttackConfirmed = false,
    QuestUnavailableUntil = {},
    QuestUnavailableReason = {},

    SpinTargetClans = "",
    SpinStopRarity = "Legendary",
    SpinStatus = "Idle",
    SpinSessionCount = 0,
    SpinLastAction = 0,
    FishingStatus = "Idle",
    FishingHooked = setmetatable({}, { __mode = "k" }),
    FishingSkippedCatches = setmetatable({}, { __mode = "k" }),
    FishingCastAt = 0,
    FishingBiteToken = nil,
    FishingCatchWaitUntil = 0,
    FishingCollecting = false,
    LastFishingEquip = 0,
    LastFishingAction = 0,
    LastFishingCheck = 0,
    MasteryStatus = "Idle",
    HorseStatus = "Idle",
    MuzanStatus = "Unknown",
    InventoryToolName = "",

    RaceStatus = "Idle",
    LastRaceAction = 0,
    DemonTransformTriggeredAt = 0,
    DemonToolbarRestore = nil,
    RaceStage = "Idle",
    RaceFarmSnapshot = nil,
    RaceTeleportQueued = false,
    RaceLastTeleportAt = 0,
    RaceLastObjectiveAt = 0,
    RaceLastCompletionAt = 0,
    RaceLastBellAt = 0,
    RaceLastQuestAssignAt = 0,
    RaceLastToolUseAt = 0,


    MobLockStatus = "Idle",
    MobLockCache = setmetatable({}, { __mode = "k" }),
    MobLockAnchors = setmetatable({}, { __mode = "k" }),
    MobLockCandidates = {},
    LastMobLockTick = 0,
    LastMobLockScan = 0,
    LastMobLockNetworkPrep = 0,
    MobLockNetworkCount = 0,
    MobLockGroupKey = "",
    MobLockNextSlot = 1,

    LastFarmMove = 0,
    FarmMoveTarget = nil,
    FarmMoveOffsetTarget = nil,
    FarmMoveOffsetDir = nil,


    BossStatus = "Idle",
    LastBossScan = 0,
    BossLock = nil,
    BossChoices = {},
    BossChoiceIndex = 1,
    BossSelectedName = "",
}

local Config = {
    FarmDistance = 4,
    FarmHeight = 7,
    AttackExtraDelay = 0.03,
    SkillDelay = 1.10,
    PromptRadius = 15,
    WalkSpeed = 25,
    FlySpeed = 38,
    MaxTeleportStep = 0,
    TweenSpeed = 38,
    FarmQuestCheckDelay = 0.85,
    FarmQuestAcceptRetry = 2.25,
    FarmQuestInteractDistance = 9,
    FarmQuestConfirmTimeout = 6.0,
    FarmQuestPromptDelay = 0.45,
    DialogueStuckTimeout = 6,
    QuestConfirmFailCooldown = 10,
    QuestNoChoiceCooldown = 90,
    QuestAbandonAfterRecoveries = 2,
    QuestAbandonCooldown = 600,
    QuestMobTravelDelay = 0.65,
    QuestMobTravelDistance = 16,
    FarmabilityCacheDuration = 1.25,
    FarmQuestMatchCacheDuration = 2.5,
    ProgressionScanDelay = 0.85,
    MaxFarmDistance = 0,
    LowHPPercent = 35,
    LowHPRetreatDistance = 90,
    RespawnHPPercent = 20,
    AutoAttackRange = 12,
    AutoAttackScanInterval = 1.5,
    RespawnCooldown = 6,
    BossMarkCacheDuration = 2,
    HealBelowPercent = 40,
    HealCooldown = 6,
    ResumeHPPercent = 65,
    LowHPPauseMax = 45,
    FarmReturnDistance = 30,
    FarmReturnLostDelay = 2,
    FarmReturnCooldown = 3,
    FarmReturnAnchorMaxAge = 300,
    QuestStuckTimeout = 12,
    QuestRecoveryCooldown = 4,
    QuestUnavailableCooldown = 45,
    QuestGiverMissingCooldown = 60,
    SpinActionDelay = 1.15,
    FishingCheckDelay = 0.10,
    FishingCastCooldown = 0.8,
    FishingMaxWait = 35,
    FishingCatchWait = 3,
    FishingCollectTries = 4,
    FishingEquipCooldown = 1.5,
    CameraStuckFarmTime = 3,
    CameraStuckIdleTime = 6,
    BlackMarketBuyDelay = 1.5,
    WinterImmunityCheckDelay = 1.0,
    WinterImmunityWarmRadius = 20,
    SchematicScanDelay = 1.0,

    RaceAutomationDelay = 0.35,
    SlayerCompletionRetry = 5.0,
    SlayerTeleportRetry = 15.0,
    RaceResumeDelay = 8,
    FarTeleportDistance = 250,
    GuideClearDistance = 20,
    TeleportStreamTimeout = 6,
    TeleportGroundWait = 4,
    DemonTransformRetry = 11.0,
    DemonBellRetry = 3.0,
    DemonQuestRetry = 1.5,
    RaceObjectiveRetry = 0.30,
    WalkTimeout = 120,
    WalkArriveRadius = 5,
    WalkDashInterval = 1.0,
    WalkStuckCheck = 0.7,
    WalkVoidDrop = 60,
    VoidPlatformDrop = 35,


    BringRadius = 220,
    BringMaxMobs = 8,
    BringDistance = 4,
    BringSpread = 1.20,
    MobLockInterval = 0.120,
    MobLockScanInterval = 1.50,
    MobLockNetworkPrepInterval = 2.00,
    MobLockSimulationRadius = 1000000,
    MobLockPositionTolerance = 0.55,

    FarmMoveInterval = 0.120,
    FarmMoveTolerance = 1.75,


    RuntimeMainInterval = 0.100,
    RuntimeMiscInterval = 0.300,

    BossScanDelay = 1.0,

    ChestScanDelay = 0.35,
    ChestInteractDistance = 8,
    ChestMaxDistance = 0,
    NearbyLootRadius = 35,
    ChestRetryDelay = 3.0,
    ChestOpenWait = 1.5,
    ChestRouteHold = 2.5,
    LootRetryDelay = 0.75,

    NPCRegistryRefreshDelay = 1.5,
    NPCRegistryFullRescanDelay = 300,
    NPCPositionMergeDistance = 10,
    NPCPositionBucketLimit = 10,
    QuestTargetMarkerRadius = 220,

    FarmTargetHold = 12.0,
    FarmNoDamageTimeout = 3.0,
    FarmHardStuckTimeout = 7.0,
    ProgressionLevelWindow = 25,
    FarmLockStuckTimeout = 30.0,
    BossHardStuckTimeout = 45.0,
    FarmWatchdogTimeout = 20.0,
    BossScoutCooldown = 15,
    BossScoutWait = 2.5,
    BossLootWait = 6,
    MainPlaceId = 136406881576517,
    OuwigaharaPadFallback = Vector3.new(-1605.6, 1014.2, 1142.8),
    AutoSellInterval = 120,
    AutoSellMinItems = 10,
    BossScoutNearDistance = 120,
    FarmSkipDuration = 4.0,
    FarmRepositionDelay = 0.55,
    FarmFallbackAttackDelay = 0.18,
    FarmDiscoveryTravelDelay = 3.0,

    FarmPlannerInterval = 0.22,
    FarmCombatInterval = 0.10,
    NoclipRefreshInterval = 0.25,
    FarmQuestAttackRecheck = 0.35,
    FarmDamageProbeDelay = 1.0,
}

local function track(conn)
    if conn then
        table.insert(State.Connections, conn)
    end
    return conn
end

local function safeDisconnect(conn)
    if conn then
        pcall(function()
            conn:Disconnect()
        end)
    end
end

local function notify(title, text, duration)
    task.spawn(function()
        local library = State.Library
        if library and not library.Unloaded then
            local ok = pcall(function()
                library:Notify({
                    Title = title or "Cryptic Hub",
                    Description = text or "",
                    Time = duration or 4,
                })
            end)
            if ok then return end
        end
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = title or "Cryptic Hub",
                Text = text or "",
                Duration = duration or 4
            })
        end)
    end)
end

local function setStatus(text)
    local nextStatus = tostring(text or "")
    if State.Status == nextStatus then return end
    State.Status = nextStatus
end

local function trim(s)
    return tostring(s or ""):match("^%s*(.-)%s*$")
end

local function lower(s)
    return string.lower(tostring(s or ""))
end

local function contains(haystack, needle)
    needle = lower(trim(needle))
    if needle == "" then
        return true
    end
    return string.find(lower(haystack), needle, 1, true) ~= nil
end

local function splitCSV(text)
    local out = {}
    for token in string.gmatch(tostring(text or ""), "[^,]+") do
        token = lower(trim(token))
        if token ~= "" then
            table.insert(out, token)
        end
    end
    return out
end

local function farmNameBlocked(model)
    local blacklist = splitCSV(State.FarmBlacklist)
    if #blacklist == 0 or not model then
        return false
    end
    local name = lower(model.Name)
    local title = lower(model:GetAttribute("Title"))
    for _, token in ipairs(blacklist) do
        if string.find(name, token, 1, true) or string.find(title, token, 1, true) then
            return true
        end
    end
    return false
end

State.FarmSelected = {}
State.FarmSelectActive = false
State.FarmSelectHasMobs = false

local function farmSelectionMatches(model)
    if not State.FarmSelectHasMobs then
        return State.FarmSelectActive ~= true
    end
    if not model then
        return false
    end
    local selected = State.FarmSelected
    return selected[lower(trim(model.Name))] == true
        or selected[lower(trim(model:GetAttribute("Title")))] == true
end

local function farmFilterMatches(model, filter)
    filter = trim(filter)
    if filter == "" then
        return true
    end
    if not model then
        return false
    end
    local title = tostring(model:GetAttribute("Title") or "")
    if State.Flags.ExactFarmTarget then
        return lower(trim(model.Name)) == lower(filter) or lower(trim(title)) == lower(filter)
    end
    return contains(model.Name, filter) or contains(title, filter)
end

local function getCharacter()
    local ch = LocalPlayer.Character
    if not ch then
        return nil, nil, nil
    end
    return ch, ch:FindFirstChildOfClass("Humanoid"), ch:FindFirstChild("HumanoidRootPart")
end

local function aliveModel(model)
    if not model or not model:IsA("Model") then
        return false
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart")
        or model.PrimaryPart
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Torso")
        or model:FindFirstChildWhichIsA("BasePart", true)
    return hum ~= nil and root ~= nil and hum.Health > 0
end

local function modelRoot(model)
    if not model then
        return nil
    end
    return model:FindFirstChild("HumanoidRootPart")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart", true)
end

local function distanceTo(inst)
    local _, _, myRoot = getCharacter()
    if not myRoot then
        return math.huge
    end
    local pos
    if typeof(inst) == "Vector3" then
        pos = inst
    elseif typeof(inst) == "CFrame" then
        pos = inst.Position
    elseif typeof(inst) == "Instance" then
        if inst:IsA("BasePart") then
            pos = inst.Position
        elseif inst:IsA("Model") then
            local r = modelRoot(inst)
            pos = r and r.Position
        end
    end
    return pos and (myRoot.Position - pos).Magnitude or math.huge
end

local Native = {}

local function req(path)
    local ok, result = pcall(require, path)
    if ok then
        return result
    end
    return nil
end

local function initNative()
    local ok, err = pcall(function()
        local CAM = ReplicatedStorage:WaitForChild("CAM", 15)
        local Global = CAM and CAM:WaitForChild("Global", 10)
        local Client = CAM and CAM:WaitForChild("Client", 10)
        local Communication = ReplicatedStorage:WaitForChild("Communication", 10)
        local Signals = Communication and Communication:WaitForChild("ServerAndClient", 10)
        Signals = Signals and Signals:WaitForChild("Signals", 10)

        local function requireChild(parent, names, waitTime)
            if not parent then return nil end
            local module
            for _, name in ipairs(names) do
                module = parent:FindFirstChild(name)
                if module then break end
            end
            if not module and names[1] then
                module = parent:WaitForChild(names[1], waitTime or 5)
            end
            if module then
                return req(module)
            end
            return nil
        end

        Native.SignalEvent = requireChild(Signals, {"SignalEvent"}, 5)
        Native.SignalFunction = requireChild(Signals, {"SignalFunction"}, 5)
        Native.Utility = requireChild(Global, {"Utility"}, 5)
        Native.Portal = requireChild(Global, {"ServerClientPortal"}, 5)

        local subsets = Global and Global:FindFirstChild("Subsets")
        local gameplay = subsets and subsets:FindFirstChild("Gameplay")
        Native.Quests = requireChild(gameplay, {"Quests"}, 5)

        local collectibles = Global and Global:FindFirstChild("Collectibles")
        Native.Items = requireChild(collectibles, {"Items"}, 5)

        Native.CharacterInfo = requireChild(Global, {
            "Character_info_provider",
            "CharacterInfoProvider",
        }, 5)

        Native.CombatPresets = requireChild(Global, {
            "Combat_presets",
            "CombatPresets",
        }, 5)

        Native.Checker = requireChild(Global, {"Checker"}, 5)
        Native.Allegiance = requireChild(Global, {"Allegiance"}, 5)
        Native.SkillsModule = requireChild(Global, {"Skills_Module"}, 5)
        Native.PlayerProfile = requireChild(Global, {"PlayerProfile"}, 5)

        local controllers = Client and Client:FindFirstChild("Controllers")
        Native.SkillController = requireChild(controllers, {"Skill_Controller"}, 5)
        Native.CameraTraffic = requireChild(controllers, {"Camera_Traffic_Handler"}, 3)

        local modules = Client and Client:FindFirstChild("Modules")
        local gameplayModules = modules and modules:FindFirstChild("GamePlay")
        Native.Dialogue = requireChild(gameplayModules, {"Dialogue"}, 3)

        local typesFolder = CAM and CAM:FindFirstChild("Types")
        Native.Crafting = requireChild(typesFolder, {"Crafting"}, 3)

        Native.Clans = requireChild(CAM, {"Clans"}, 3)
        Native.Clan = Native.Clans
        Native.SpinBalance = requireChild(Global, {"SpinBalance"}, 3)
        Native.Spinners = requireChild(Global, {"Spinners"}, 3)

        local regionsModule = ReplicatedStorage:FindFirstChild("Regions")
        Native.Regions = regionsModule and req(regionsModule) or nil

        local skillsProvider = controllers and controllers:FindFirstChild("Skills_Provider")
        Native.CurPower = skillsProvider and skillsProvider:FindFirstChild("CurPower")
        Native.SkillsProvider = skillsProvider and skillsProvider:IsA("ModuleScript") and req(skillsProvider) or nil

        local scripts = LocalPlayer:WaitForChild("PlayerScripts", 15)
        local cu = scripts and (scripts:FindFirstChild("CU") or scripts:WaitForChild("CU", 5))
        local combatLocal = cu and (cu:FindFirstChild("Combat") or cu:WaitForChild("Combat", 4))
        Native.CombatLocal = combatLocal

        local function findMainCombatModule()
            local roots = {
                combatLocal,
                scripts,
                ReplicatedStorage,
                game:GetService("StarterPlayer"),
                game:GetService("StarterGui"),
            }

            for _, root in ipairs(roots) do
                if root then
                    local found = root:FindFirstChild("Main_Combat_Script_Client", true)
                    if found and found:IsA("ModuleScript") then
                        return found
                    end
                end
            end

            local okScan, descendants = pcall(game.GetDescendants, game)
            if okScan and type(descendants) == "table" then
                for _, inst in ipairs(descendants) do
                    if inst.Name == "Main_Combat_Script_Client" and inst:IsA("ModuleScript") then
                        return inst
                    end
                end
            end
            return nil
        end

        local mainModule = findMainCombatModule()
        Native.MainCombatModule = mainModule
        Native.MainCombat = mainModule and req(mainModule) or nil

        local ps = ReplicatedStorage:FindFirstChild("Player_Service")
        local valuesFolder = ps and ps:FindFirstChild("Values")
        Native.Values = valuesFolder and valuesFolder:FindFirstChild(LocalPlayer.Name)

        if not Native.ComboValue then
            Native.ComboValue = Instance.new("IntValue")
            Native.ComboValue.Name = "Cryptic_ComboValue"
            Native.ComboValue.Value = 1
        end
    end)

    local missingCombat = {}
    if Native.MainCombat == nil then table.insert(missingCombat, "MainCombat") end
    if Native.CombatPresets == nil then table.insert(missingCombat, "CombatPresets") end
    if Native.CharacterInfo == nil then table.insert(missingCombat, "CharacterInfo") end

    local missingOptional = {}
    if Native.SignalEvent == nil then table.insert(missingOptional, "SignalEvent") end
    if Native.Quests == nil then table.insert(missingOptional, "Quests") end
    if Native.SkillController == nil then table.insert(missingOptional, "SkillController") end
    if Native.Utility == nil then table.insert(missingOptional, "Utility") end

    State.CombatReady = ok and #missingCombat == 0
    State.NativeMissingCombat = table.concat(missingCombat, ",")
    State.NativeMissingOptional = table.concat(missingOptional, ",")

    if not ok then
        setStatus("Native adapter error: " .. tostring(err))
    elseif not State.CombatReady then
        local missing = #missingCombat > 0 and table.concat(missingCombat, ", ") or "unknown"
        setStatus("Native combat waiting: " .. missing)

        State.NativeInitRetries = (State.NativeInitRetries or 0) + 1
        if State.NativeInitRetries <= 4 and not State.Destroyed then
            task.delay(2.0, function()
                if not State.Destroyed and not State.CombatReady then
                    initNative()
                end
            end)
        end
    else
        State.NativeInitRetries = 0
        setStatus("Native combat ready")
    end
end

local function signalToServer(...)
    if Native.SignalEvent and type(Native.SignalEvent.ToServer) == "function" then
        local ok = pcall(Native.SignalEvent.ToServer, ...)
        return ok
    end
    return false
end

local function requestQuestAccept(questName)
    if Native.Dialogue
        and type(Native.Dialogue) == "table"
        and type(Native.Dialogue.Functions) == "table"
        and type(Native.Dialogue.Functions.AddQuest) == "function" then
        local ok, result = pcall(Native.Dialogue.Functions.AddQuest, questName)
        if ok then
            if type(result) == "string" and result ~= "" then
                return false, result, "Dialogue"
            end
            return true, nil, "Dialogue"
        end
    end

    if signalToServer("AddQuest", questName) then
        return true, nil, "SignalEvent"
    end
    return false, "SignalEvent failed", "SignalEvent"
end

State.SpinOps = State.SpinOps or {}
do
    local SpinOps = State.SpinOps
function SpinOps.spinGetData()
    if Native.Utility and type(Native.Utility.GetData) == "function" then
        local ok, data = pcall(Native.Utility.GetData, LocalPlayer, true)
        if ok then
            return data
        end
    end
    return nil
end

function SpinOps.currentClan()
    local data = SpinOps.spinGetData()
    local clan = data and data:FindFirstChild("Clan")
    if clan and clan:IsA("ValueBase") then
        local value = trim(clan.Value)
        if value ~= "" then return value end
    end

    local character = LocalPlayer.Character
    if character then
        local ok, attr = pcall(character.GetAttribute, character, "Clan")
        if ok and type(attr) == "string" and trim(attr) ~= "" then
            return trim(attr)
        end
    end
    return "None"
end

function SpinOps.currentClanRarity(clanName)
    clanName = trim(clanName or SpinOps.currentClan())
    if clanName == "" or clanName == "None" then return "None" end

    if Native.Clans and type(Native.Clans.TierOf) == "function" then
        local ok, tier = pcall(Native.Clans.TierOf, clanName)
        if ok and tier ~= nil then
            if type(tier) == "table" then
                return tostring(tier.name or tier.Name or tier.tier or tier.Tier or "Unknown")
            end
            return tostring(tier)
        end
    end
    return "Unknown"
end

function SpinOps.spinBalance()
    local data = SpinOps.spinGetData()
    if not data then
        State.SpinBalanceSource = "data unavailable"
        return nil
    end

    if Native.SpinBalance and type(Native.SpinBalance.Total) == "function" then
        local ok, total = pcall(Native.SpinBalance.Total, data, true)
        if ok and tonumber(total) then
            State.SpinBalanceSource = "CAM.Global.SpinBalance.Total(data,true)"
            return math.max(0, math.floor(tonumber(total)))
        end
    end

    local total = 0
    local found = false
    local spinning = data:FindFirstChild("Spinning")
    if spinning then
        for _, name in ipairs({"FreeClanSpins", "Spins"}) do
            local obj = spinning:FindFirstChild(name)
            if obj and obj:IsA("ValueBase") then
                total = total + (tonumber(obj.Value) or 0)
                found = true
            end
        end
    end

    local roots = {data, data.Parent}
    for _, root in ipairs(roots) do
        if root then
            local obj = root:FindFirstChild("AccountSpins", true)
            if obj and obj:IsA("ValueBase") then
                total = total + (tonumber(obj.Value) or 0)
                found = true
                break
            end
        end
    end

    if found then
        State.SpinBalanceSource = "replicated Spinning values"
        return math.max(0, math.floor(total))
    end

    State.SpinBalanceSource = "unavailable"
    return nil
end

function SpinOps.clanSpinCost()
    if Native.Spinners
        and type(Native.Spinners) == "table"
        and type(Native.Spinners.Clan) == "table" then
        return math.max(1, tonumber(Native.Spinners.Clan.Cost) or 1)
    end
    return 1
end

function SpinOps.spinTargetClanReached(clan)
    clan = lower(trim(clan))
    if clan == "" or clan == "none" then return false end
    for _, wanted in ipairs(splitCSV(State.SpinTargetClans)) do
        if clan == wanted then
            return true
        end
    end
    return false
end

function SpinOps.spinLegendaryOrBetter(rarity)
    rarity = lower(trim(rarity))
    local rank = {
        common = 1,
        uncommon = 2,
        rare = 3,
        legendary = 4,
        mythic = 5,
        supreme = 6,
    }
    local currentRank = rank[rarity]
    return currentRank ~= nil and currentRank >= rank.legendary
end

function SpinOps.spinTargetRarityReached(rarity)
    local wanted = lower(trim(State.SpinStopRarity))
    rarity = lower(trim(rarity))
    if wanted == "" or rarity == "" or rarity == "unknown" then return false end

    local rank = {
        common = 1,
        uncommon = 2,
        rare = 3,
        legendary = 4,
        mythic = 5,
        supreme = 6,
    }

    local currentRank = rank[rarity]
    local wantedRank = rank[wanted]
    if currentRank and wantedRank then
        return currentRank >= wantedRank
    end
    return rarity == wanted
end

function SpinOps.completeClanSpin(previousClan, serverResult)
    task.spawn(function()
        local pendingDeadline = os.clock() + 1.5
        while os.clock() < pendingDeadline
            and LocalPlayer:GetAttribute("PendingClanSpin") == nil do
            task.wait(0.05)
        end

        task.wait(0.10)

        if Native.SignalEvent and type(Native.SignalEvent.ToServer) == "function" then
            local okComplete = pcall(Native.SignalEvent.ToServer, "ClanSpinComplete")
            if not okComplete then
                State.SpinStatus = "ClanSpin returned " .. tostring(serverResult)
                    .. " | completion signal failed"
                return
            end
        else
            State.SpinStatus = "ClanSpin returned " .. tostring(serverResult)
                .. " | SignalEvent unavailable"
            return
        end

        local finishDeadline = os.clock() + 2.5
        while os.clock() < finishDeadline do
            local clanNow = SpinOps.currentClan()
            if clanNow ~= previousClan
                or LocalPlayer:GetAttribute("PendingClanSpin") == nil then
                break
            end
            task.wait(0.05)
        end

        local clanNow = SpinOps.currentClan()
        local rarityNow = SpinOps.currentClanRarity(clanNow)
        State.SpinLastResult = tostring(serverResult)

        if SpinOps.spinLegendaryOrBetter(rarityNow) then
            State.Flags.AutoClanSpin = false
            State.SpinStatus = "STOP | " .. tostring(rarityNow)
                .. " clan: " .. tostring(clanNow)
        elseif State.Flags.AutoClanSpin ~= true and SpinOps.spinLegendaryOrBetter(SpinOps.currentClanRarity(serverResult)) then
            State.SpinStatus = "STOP | Legendary+ result: " .. tostring(serverResult)
        else
            State.SpinStatus = "Result: " .. tostring(serverResult)
                .. " | Clan: " .. tostring(clanNow)
        end
    end)
end

function SpinOps.spinClanOnce()
    if LocalPlayer:GetAttribute("PendingClanSpin") ~= nil then
        State.SpinStatus = "Clan spin already pending"
        return false
    end

    if not Native.SignalFunction
        or type(Native.SignalFunction.ToServer) ~= "function" then
        State.SpinStatus = "SignalFunction unavailable"
        return false
    end

    local balance = SpinOps.spinBalance()
    local cost = SpinOps.clanSpinCost()
    if balance ~= nil and balance < cost then
        State.SpinStatus = string.format("Not enough spins: %d/%d", balance, cost)
        return false
    end

    local previousClan = SpinOps.currentClan()
    State.SpinLastAction = os.clock()
    State.SpinStatus = "Requesting ClanSpin..."

    local ok, result = pcall(Native.SignalFunction.ToServer, "ClanSpin")
    if not ok then
        State.SpinStatus = "ClanSpin server error: " .. tostring(result)
        return false
    end

    if typeof(result) ~= "string" or result == "" then
        State.SpinStatus = "ClanSpin refused / invalid server result"
        return false
    end

    State.SpinSessionCount = (State.SpinSessionCount or 0) + 1
    State.SpinLastResult = result

    local rolledRarity = SpinOps.currentClanRarity(result)
    if SpinOps.spinLegendaryOrBetter(rolledRarity) then
        State.Flags.AutoClanSpin = false
        State.SpinStatus = "STOP | " .. tostring(rolledRarity) .. " clan rolled: " .. tostring(result)
        setStatus(State.SpinStatus)
    else
        State.SpinStatus = "Server rolled: " .. tostring(result)
    end

    SpinOps.completeClanSpin(previousClan, result)
    return true, result
end

function SpinOps.autoClanSpinTick()
    if State.Flags.AutoClanSpin ~= true then return end

    local now = os.clock()
    if now - (State.SpinLastAction or 0) < Config.SpinActionDelay then
        return
    end

    if LocalPlayer:GetAttribute("PendingClanSpin") ~= nil then
        return
    end

    local clan = SpinOps.currentClan()
    local rarity = SpinOps.currentClanRarity(clan)

    if SpinOps.spinLegendaryOrBetter(rarity) then
        State.Flags.AutoClanSpin = false
        State.SpinStatus = "STOP | Legendary+ clan: " .. clan .. " (" .. tostring(rarity) .. ")"
        setStatus(State.SpinStatus)
        return
    end

    if SpinOps.spinTargetClanReached(clan) then
        State.Flags.AutoClanSpin = false
        State.SpinStatus = "STOP | target clan: " .. clan
        setStatus(State.SpinStatus)
        return
    end

    if SpinOps.spinTargetRarityReached(rarity) then
        State.Flags.AutoClanSpin = false
        State.SpinStatus = "STOP | " .. tostring(rarity) .. ": " .. clan
        setStatus(State.SpinStatus)
        return
    end

    local balance = SpinOps.spinBalance()
    local cost = SpinOps.clanSpinCost()
    if balance ~= nil and balance < cost then
        State.Flags.AutoClanSpin = false
        State.SpinStatus = "STOP | not enough spins"
        setStatus(State.SpinStatus)
        return
    end

    SpinOps.spinClanOnce()
end
end

State.WeaponOps = {
    Auto = "Auto (Current)",
    Fists = "Fists",
    Farm = "",
    Boss = "",
    PvP = "",
}

State.WeaponOps.Hidden = {["Combat"] = true, ["Clan Skills"] = true, ["Fighting Style"] = true}

function State.WeaponOps.ownedSet()
    local owned = {}
    local character = LocalPlayer.Character
    local held = character and character:FindFirstChildOfClass("Tool")
    if held then owned[held.Name] = true end
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do owned[tool.Name] = true end
    end
    local data
    if Native.Utility and type(Native.Utility.GetData) == "function" then
        local ok, result = pcall(Native.Utility.GetData, LocalPlayer)
        if ok then data = result end
    end
    local inventory = data and data:FindFirstChild("Inventory")
    local items = inventory and inventory:FindFirstChild("Inventory")
    if items then
        for _, item in ipairs(items:GetChildren()) do owned[item.Name] = true end
    end
    return owned
end

function State.WeaponOps.choices()
    local owned = State.WeaponOps.ownedSet()
    local names = {}
    if Native.Items then
        for name, item in pairs(Native.Items) do
            if type(name) == "string" and type(item) == "table"
                and not State.WeaponOps.Hidden[name]
                and owned[name]
                and (item.HasCombat or item.CombatPreset or item.Breathing) then
                table.insert(names, name)
            end
        end
    end
    table.sort(names, function(a, b) return lower(a) < lower(b) end)
    table.insert(names, 1, State.WeaponOps.Auto)
    table.insert(names, State.WeaponOps.Fists)
    return names
end

function State.WeaponOps.equippedName()
    local equipped
    pcall(function()
        equipped = Native.CharacterInfo.Get_equipped_tool(LocalPlayer)
    end)
    return equipped and equipped.Name or nil
end

function State.WeaponOps.wanted()
    local bossActive = State.Flags.AutoBoss == true and State.FarmPlanSource == "Boss"
    local name = bossActive and State.WeaponOps.Boss or State.WeaponOps.Farm
    if not bossActive and State.Flags.PlayerFarm == true and State.WeaponOps.PvP ~= "" then
        name = State.WeaponOps.PvP
    end
    if name == "" then
        return ""
    end
    if name == State.WeaponOps.Fists then
        return "Combat"
    end
    return name
end

State.DistanceOps = {
    Enabled = true,
    Learned = {},
    Min = 1.5,
}

State.DistanceOps.weaponKey = function()
    return State.WeaponOps.equippedName() or "Fists"
end

State.DistanceOps.effective = function()
    local ops = State.DistanceOps
    local base = Config.FarmDistance
    if not ops.Enabled then return base end
    local key = ops.weaponKey()
    if ops.Learned[key] == nil then ops.Learned[key] = base end
    return math.clamp(ops.Learned[key], ops.Min, math.max(ops.Min, base))
end

State.DistanceOps.summary = function()
    local parts = {}
    for key, value in pairs(State.DistanceOps.Learned) do
        table.insert(parts, string.format("%s %.1f", key, value))
    end
    table.sort(parts)
    return #parts > 0 and table.concat(parts, " | ") or "nothing learned yet"
end

State.DistanceOps.tick = function(target, now)
    local ops = State.DistanceOps
    if not ops.Enabled then return end
    local hum = target and target:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if ops.Target ~= target then
        ops.Target = target
        ops.LastHealth = hum.Health
        ops.LastDamageAt = now
        ops.SteadySince = nil
        return
    end

    local key = ops.weaponKey()
    local current = ops.effective()
    local damaged = hum.Health < ops.LastHealth - 0.01
    ops.LastHealth = hum.Health
    if damaged then
        ops.LastDamageAt = now
        ops.SteadySince = ops.SteadySince or now
    elseif now - ops.LastDamageAt > 2.5 then
        ops.SteadySince = nil
    end

    local swinging = now - (State.LastAttack or 0) < 0.8
    if not damaged and swinging and now - ops.LastDamageAt >= 1.4 then
        ops.SteadySince = nil
        if current > ops.Min then
            ops.Learned[key] = math.max(ops.Min, current - 0.75)
            ops.ProbeBlockedUntil = now + 25
            ops.LastDamageAt = now
            State.LastFarmMove = 0
            setStatus(string.format("Smart distance: %s moved closer (%.1f)", key, ops.Learned[key]))
        end
        return
    end

    if damaged and ops.SteadySince and now - ops.SteadySince >= 8
        and now >= (ops.ProbeBlockedUntil or 0) and current < Config.FarmDistance then
        ops.Learned[key] = math.min(Config.FarmDistance, current + 0.5)
        ops.SteadySince = now
        State.LastFarmMove = 0
    end
end

local function resolveCombat()
    if not State.CombatReady then
        return nil
    end

    local ch = LocalPlayer.Character
    if not ch then
        return nil
    end

    local wanted = State.WeaponOps.wanted()
    if wanted ~= "" then
        if State.WeaponOps.equippedName() ~= wanted then
            return nil
        end
    end

    local equipped
    pcall(function()
        equipped = Native.CharacterInfo.Get_equipped_tool(LocalPlayer)
    end)

    local animations = ReplicatedStorage:FindFirstChild("Assets")
    animations = animations and animations:FindFirstChild("Animations")

    if Native.CurPower and animations then
        for val in string.gmatch(tostring(Native.CurPower.Value or ""), "[^,]+") do
            val = trim(val)
            if val ~= "" and animations:FindFirstChild(val .. "_Combat_Anims") then
                return val, nil
            end
        end
    end

    if equipped then
        local item = Native.Items and Native.Items[equipped.Name]
        if item then
            if item.HasCombat then
                return equipped.Name, nil
            end
            if animations and animations:FindFirstChild(equipped.Name .. "_Combat_Anims") then
                return equipped.Name, nil
            end
        elseif animations and animations:FindFirstChild(equipped.Name .. "_Combat_Anims") then
            return equipped.Name, nil
        end
    end

    return nil
end

local function isCombatItemName(name, animations)
    local item = Native.Items and Native.Items[name]
    if item and (item.HasCombat or item.CombatPreset or item.Breathing) then
        return true
    end
    if animations and animations:FindFirstChild(name .. "_Combat_Anims") then
        return true
    end
    return false
end

local function equipInventoryItemById(itemId)
    if not Native.SignalEvent or type(Native.SignalEvent.ToServer) ~= "function" then
        return false
    end

    local data
    if Native.Utility and type(Native.Utility.GetData) == "function" then
        local ok, result = pcall(Native.Utility.GetData, LocalPlayer)
        if ok then
            data = result
        end
    end

    local inventory = data and data:FindFirstChild("Inventory")
    local toolbar = inventory and inventory:FindFirstChild("Toolbar")
    if not toolbar then
        return false
    end

    local toolbarKeys = {"One", "Two", "Three", "Four", "Five"}
    local slotIndex, slotKey, slotObj

    for index, key in ipairs(toolbarKeys) do
        local slot = toolbar:FindFirstChild(key)
        if slot and tonumber(slot.Value) == itemId then
            slotIndex, slotKey, slotObj = index, key, slot
            break
        end
    end

    if not slotIndex then
        for index, key in ipairs(toolbarKeys) do
            local slot = toolbar:FindFirstChild(key)
            if slot and (tonumber(slot.Value) or 0) == 0 then
                slotIndex, slotKey, slotObj = index, key, slot
                break
            end
        end
    end

    if not slotIndex then
        local lastIndex = #toolbarKeys
        local lastKey = toolbarKeys[lastIndex]
        local lastSlot = toolbar:FindFirstChild(lastKey)
        if lastSlot then
            slotIndex, slotKey, slotObj = lastIndex, lastKey, lastSlot
        end
    end

    if not slotIndex then
        return false
    end

    if tonumber(slotObj.Value) ~= itemId then
        pcall(Native.SignalEvent.ToServer, "Toolbar_Equip", slotKey, itemId)
        pcall(function()
            slotObj.Value = itemId
        end)
        task.wait(0.1)
    end

    local itemsConfig = LocalPlayer:FindFirstChild("Items_Config")
    local equipped = itemsConfig and itemsConfig:FindFirstChild("Equipped")
    if equipped and equipped:IsA("IntValue") then
        pcall(function()
            equipped.Value = slotIndex
        end)
    end

    pcall(Native.SignalEvent.ToServer, "Item_Equip", slotIndex)
    return true
end

function State.WeaponOps.equip(wanted)
    if State.WeaponOps.equippedName() == wanted then
        return true
    end
    local now = os.clock()
    if now - (State.WeaponOps.LastEquip or 0) < 1.5 then
        return false
    end
    State.WeaponOps.LastEquip = now
    local data
    if Native.Utility and type(Native.Utility.GetData) == "function" then
        local ok, result = pcall(Native.Utility.GetData, LocalPlayer)
        if ok then data = result end
    end
    local inventory = data and data:FindFirstChild("Inventory")
    local items = inventory and inventory:FindFirstChild("Inventory")
    local toolbar = inventory and inventory:FindFirstChild("Toolbar")
    if not items then
        return false
    end
    local onToolbar = {}
    if toolbar then
        for _, slot in ipairs(toolbar:GetChildren()) do
            onToolbar[tonumber(slot.Value) or 0] = true
        end
    end
    local chosen
    for _, item in ipairs(items:GetChildren()) do
        if item.Name == wanted then
            local idObj = item:FindFirstChild("Id") or item:FindFirstChild("ID") or item:FindFirstChild("ItemId")
            local itemId = idObj and idObj:IsA("ValueBase") and tonumber(idObj.Value) or nil
            if itemId and (chosen == nil or onToolbar[itemId]) then
                chosen = itemId
                if onToolbar[itemId] then break end
            end
        end
    end
    return chosen ~= nil and equipInventoryItemById(chosen)
end

local function ensureCombatTool()
    if os.clock() < (State.UnequipUntil or 0) then
        return false
    end
    local combatName = resolveCombat()
    if combatName then
        return true
    end

    local wanted = State.WeaponOps.wanted()
    if wanted ~= "" then
        State.WeaponOps.equip(wanted)
        return false
    end

    local animations = ReplicatedStorage:FindFirstChild("Assets")
    animations = animations and animations:FindFirstChild("Animations")

    local ch, hum = getCharacter()
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if ch and hum and backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and isCombatItemName(tool.Name, animations) then
                pcall(function()
                    hum:EquipTool(tool)
                end)
                task.wait(0.05)
                return true
            end
        end
    end

    local data
    if Native.Utility and type(Native.Utility.GetData) == "function" then
        local ok, result = pcall(Native.Utility.GetData, LocalPlayer)
        if ok then
            data = result
        end
    end

    local inventory = data and data:FindFirstChild("Inventory")
    local items = inventory and inventory:FindFirstChild("Inventory")
    if items then
        for _, item in ipairs(items:GetChildren()) do
            if isCombatItemName(item.Name, animations) then
                local idObj = item:FindFirstChild("Id")
                    or item:FindFirstChild("ID")
                    or item:FindFirstChild("ItemId")
                local itemId = idObj and idObj:IsA("ValueBase") and tonumber(idObj.Value) or nil
                if itemId and equipInventoryItemById(itemId) then
                    task.wait(0.1)
                    return true
                end
            end
        end
    end

    return false
end

local function nativeAttack()
    if not State.CombatReady then
        State.AttackBlockReason = "combat modules not found"
        return false
    end

    local now = os.clock()
    if now < State.NextAttackAt then
        return false
    end

    if State.Flags.AutoEquip ~= false then
        ensureCombatTool()
    end

    if State.LastAttack > 0 and Native.CombatPresets then
        local comboDuration = tonumber(Native.CombatPresets.combo_duration) or 1.25
        if now - State.LastAttack > comboDuration then
            Native.ComboValue.Value = 1
        end
    end

    local combatName, altName = resolveCombat()
    if not combatName then
        State.AttackBlockReason = "no combat weapon equipped - put a weapon in your hotbar"
        return false
    end

    local preset = Native.CombatPresets.Presets and Native.CombatPresets.Presets[combatName]
    if not preset and Native.Items and Native.Items[combatName] then
        local item = Native.Items[combatName]
        if item.Breathing or item.HasCombat or item.CombatPreset then
            altName = combatName
            combatName = item.CombatPreset or "Regular Katana"
            preset = Native.CombatPresets.Presets and Native.CombatPresets.Presets[combatName]
        end
    end
    if not preset then
        State.AttackBlockReason = "weapon has no combat preset"
        return false
    end

    if Native.Checker and type(Native.Checker.check) == "function" then
        local ok, can = pcall(Native.Checker.check, LocalPlayer, "combat")
        if ok and can ~= true then
            State.AttackBlockReason = "stunned or busy - the game blocks attacks"
            return false
        end
    end

    local combo = Native.ComboValue.Value
    local maxCombo = tonumber(preset.Max) or 5

    local ok, result = pcall(Native.MainCombat.Do, Native.ComboValue, preset, combatName, altName)
    if not ok then
        State.AttackBlockReason = "attack call failed"
        return false
    end
    State.AttackBlockReason = ""

    if Native.Values then
        pcall(function()
            local tracker = Native.Values:FindFirstChild("ComboTrackerClient")
            if not tracker then
                tracker = Instance.new("IntValue")
                tracker.Name = "ComboTrackerClient"
                tracker.Parent = Native.Values
                local t = Instance.new("NumberValue")
                t.Name = "Time"
                t.Parent = tracker
            end
            tracker.Value = combo
            local timeValue = tracker:FindFirstChild("Time")
            if timeValue then
                timeValue.Value = os.clock()
            end
        end)
    end

    pcall(function()
        Native.CombatPresets.Last_Combo = combo
    end)

    if combo == maxCombo or combo == 7 then
        Native.ComboValue.Value = 1
    else
        Native.ComboValue.Value = combo + 1
    end

    local delay = tonumber(preset.default) or 0.25
    if combo >= maxCombo then
        delay = tonumber(preset.final) or math.max(delay, 0.65)
    end
    State.LastAttack = now
    State.NextAttackAt = now + math.max(0.08, delay + Config.AttackExtraDelay)
    return true, result
end

local function isPlayerCharacter(model)
    return model ~= nil and Players:GetPlayerFromCharacter(model) ~= nil
end

local function insideNamedAncestor(inst, name)
    local p = inst
    while p and p ~= workspace do
        if p.Name == name then
            return true
        end
        p = p.Parent
    end
    return false
end

local FarmQuestModelValidator = nil

local NON_FARM_ROLE_HINTS = {
    "stationary", "questgiver", "quest giver", "questnpc", "quest npc",
    "trainer", "merchant", "vendor", "shop", "tailor", "blacksmith",
    "dialog", "dialogue", "craft", "banker", "horse",
}

local function textHasAnyHint(value, hints)
    local s = lower(value)
    for _, hint in ipairs(hints) do
        if string.find(s, hint, 1, true) then
            return true
        end
    end
    return false
end

local function computeNonFarmRole(inst)
    local p = inst
    while p and p ~= workspace do
        if textHasAnyHint(p.Name, NON_FARM_ROLE_HINTS) then
            return true
        end
        p = p.Parent
    end
    return false
end

local nonFarmRoleCache = setmetatable({}, { __mode = "k" })

local function ancestryHasNonFarmRole(inst)
    if not inst then return false end
    local now = os.clock()
    local cached = nonFarmRoleCache[inst]
    if cached and now - cached.t < 10 then return cached.v end
    local value = computeNonFarmRole(inst)
    nonFarmRoleCache[inst] = { v = value, t = now }
    return value
end

local function computeCivilianNPC(model)
    if not model or not model:IsA("Model") then
        return false
    end

    local p = model
    while p and p ~= workspace do
        local pn = lower(p.Name)
        if pn == "civilians" or pn == "civilian" then
            return true
        end
        p = p.Parent
    end

    local modelName = lower(model.Name)
    if modelName:gsub("[^%a]", "") == "civilian" or string.match(modelName, "^civilian[%-%_%d]") then
        return true
    end

    for _, attrName in ipairs({
        "NpcType", "NPCType", "Role", "Type", "Category",
        "CharacterType", "Civilian", "IsCivilian"
    }) do
        local ok, value = pcall(model.GetAttribute, model, attrName)
        if ok and value ~= nil then
            if value == true and (attrName == "Civilian" or attrName == "IsCivilian") then
                return true
            end
            if type(value) == "string" and lower(value) == "civilian" then
                return true
            end
        end
    end

    for _, tagName in ipairs({"Civilian", "Civilians", "FriendlyNPC", "Friendly"}) do
        local ok, tagged = pcall(CollectionService.HasTag, CollectionService, model, tagName)
        if ok and tagged then
            return true
        end
    end

    return false
end

local civilianCache = setmetatable({}, { __mode = "k" })

local function isCivilianNPC(model)
    if not model then return false end
    local now = os.clock()
    local cached = civilianCache[model]
    if cached and now - cached.t < 5 then return cached.v end
    local value = computeCivilianNPC(model)
    civilianCache[model] = { v = value, t = now }
    return value
end

local function hasBossMarker(model)
    if not model then
        return false
    end

    local p = model
    for _ = 1, 5 do
        if not p then
            break
        end
        local ok, tagged = pcall(CollectionService.HasTag, CollectionService, p, "BossTag")
        if ok and tagged then
            return true
        end
        p = p.Parent
    end

    return model:GetAttribute("Boss") == true
        or model:GetAttribute("BossTag") == true
        or model:GetAttribute("SpawnCountdown") ~= nil
end

local function modelRoleLooksNonCombat(model)
    for _, attrName in ipairs({"NpcType", "NPCType", "Role", "Type", "Category"}) do
        local ok, value = pcall(model.GetAttribute, model, attrName)
        if ok and value ~= nil and textHasAnyHint(value, NON_FARM_ROLE_HINTS) then
            return true
        end
    end

    for _, attrName in ipairs({
        "Friendly", "IsFriendly", "NonCombat", "NoCombat", "Invulnerable",
        "Invincible", "Immortal", "NoDamage", "CannotDamage"
    }) do
        local ok, value = pcall(model.GetAttribute, model, attrName)
        if ok and value == true then
            return true
        end
    end

    for _, attrName in ipairs({"CanBeDamaged", "Damageable", "Attackable"}) do
        local ok, value = pcall(model.GetAttribute, model, attrName)
        if ok and value == false then
            return true
        end
    end

    return false
end

local function isFarmableNPC(model)
    if not model or not model:IsA("Model") or isPlayerCharacter(model) then
        return false, "invalid"
    end

    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = modelRoot(model)
    if not hum or not root or hum.Health <= 0 or hum.MaxHealth <= 0 then
        return false, "no-health"
    end

    local now = os.clock()
    local cached = State.FarmabilityCache[model]
    if cached and now - cached.t <= Config.FarmabilityCacheDuration then
        return cached.ok, cached.reason
    end

    local function finish(ok, reason)
        State.FarmabilityCache[model] = {
            ok = ok == true,
            reason = reason,
            t = now,
        }
        return ok == true, reason
    end

    local boss = hasBossMarker(model)

    if not boss and isCivilianNPC(model) then
        return finish(false, "civilian")
    end

    if not boss and ancestryHasNonFarmRole(model) then
        return finish(false, "service-npc")
    end
    if not boss and modelRoleLooksNonCombat(model) then
        return finish(false, "non-combat-role")
    end

    local character = LocalPlayer.Character
    if not boss and character and Native.Allegiance and type(Native.Allegiance.AreFriendly) == "function" then
        local ok, friendly = pcall(Native.Allegiance.AreFriendly, character, model)
        if ok and friendly == true then
            return finish(false, "friendly")
        end
    end

    local inActiveNpcs = false
    local p = model
    while p and p ~= workspace do
        if lower(p.Name) == "activenpcs" then
            inActiveNpcs = true
            break
        end
        p = p.Parent
    end

    if not boss and not inActiveNpcs then
        local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
        local dialogueLike = model:FindFirstChild("Dialogue", true)
            or model:FindFirstChild("Dialog", true)
            or model:FindFirstChild("Shop", true)
            or model:FindFirstChild("Quest", true)
        if prompt and dialogueLike then
            return finish(false, "interaction-only")
        end
    end

    return finish(true, boss and "boss" or "hostile")
end

local function npcKey(v)
    local x=lower(trim(v))
    x=x:gsub("%-addedbyarealocator$",""):gsub("[^%w]","")
    return x
end
local function npcAliases(m)
    local out,seen={},{}
    local function add(v)
        local k=npcKey(v)
        if k~="" and not seen[k] then seen[k]=true table.insert(out,k) end
    end
    if not m then return out end
    add(m.Name)
    for _,a in ipairs({"Title","NpcCode","NPCCode","Code","DisplayName","EnemyType","MobType","CharacterName","NpcName","NPCName"}) do
        local ok,v=pcall(m.GetAttribute,m,a)
        if ok and v~=nil then add(v) end
    end
    for _,n in ipairs({"NpcCode","NPCCode","Code","DisplayName","EnemyType","MobType","NpcName","NPCName"}) do
        local v=m:FindFirstChild(n,true)
        if v and v:IsA("ValueBase") then add(v.Value) end
    end
    return out
end
local function rememberNPCPosition(m,r)
    if not m or not r then return end
    local p=r.Position
    local e=State.NPCRegistry[m]
    for _,k in ipairs(e and e.Aliases or npcAliases(m)) do
        local b=State.NPCPositionMemory[k]
        if type(b)~="table" then b={} State.NPCPositionMemory[k]=b end
        local merged=false
        for i,q in ipairs(b) do
            if (q-p).Magnitude<=Config.NPCPositionMergeDistance then b[i]=p merged=true break end
        end
        if not merged then
            table.insert(b,p)
            while #b>Config.NPCPositionBucketLimit do table.remove(b,1) end
        end
    end
end
local function rememberedNPCPosition(name)
    local k=npcKey(name)
    if k=="" then return nil end
    local _,_,root=getCharacter()
    local ref=root and root.Position
    local best,bd
    local function check(b)
        if type(b)~="table" then return end
        for _,p in ipairs(b) do
            local d=ref and (ref-p).Magnitude or 0
            if not bd or d<bd then best,bd=p,d end
        end
    end
    check(State.NPCPositionMemory[k])
    if best then return best end
    for a,b in pairs(State.NPCPositionMemory) do
        if #a>=4 and #k>=4 and (string.find(a,k,1,true) or string.find(k,a,1,true)) then check(b) end
    end
    return best
end
local function registerNPC(m)
    if not m or not m:IsA("Model") or isPlayerCharacter(m) then return false end
    local h=m:FindFirstChildOfClass("Humanoid")
    local r=modelRoot(m)
    if not h or not r then return false end
    local e=State.NPCRegistry[m]
    if not e then e={SpawnPosition=r.Position} State.NPCRegistry[m]=e end
    e.Humanoid=h e.Root=r e.LastPosition=r.Position e.Aliases=npcAliases(m)
    rememberNPCPosition(m,r)
    return true
end
local function npcModelFrom(inst)
    if not inst then return nil end
    if inst:IsA("Model") then return inst end
    local p=inst.Parent
    while p and p~=workspace do
        if p:IsA("Model") and (p:FindFirstChildOfClass("Humanoid") or p:FindFirstChild("HumanoidRootPart")) then return p end
        p=p.Parent
    end
end
local function seedNPCRegistry(full)
    if State.NPCRegistryScanning then return end
    State.NPCRegistryScanning=true

    local function scan(root)
        if not root then return end
        if root:IsA("Model") then registerNPC(root) end
        local visited=0
        for _,x in ipairs(root:GetDescendants()) do
            if x:IsA("Model") then
                registerNPC(x)
                visited=visited+8
            end
            visited=visited+1
            if visited>=60 then
                visited=0
                task.wait()
            end
        end
    end

    scan(workspace:FindFirstChild("Humanoids"))

    if full then
        local d=workspace:FindFirstChild("Debree")
        local regions=d and d:FindFirstChild("Regions")
        if regions then
            for _,x in ipairs(regions:GetDescendants()) do
                if x.Name=="ActiveNpcs" or x.Name=="StationaryNpcs" then scan(x) end
            end
        end
    end

    local steps=0
    for _,tag in ipairs({"BossTag","NPC","Npc","Enemy","EnemyNPC","Mob","Hostile"}) do
        local ok,list=pcall(CollectionService.GetTagged,CollectionService,tag)
        if ok and list then
            for _,x in ipairs(list) do
                local m=npcModelFrom(x)
                if m then registerNPC(m) end
                steps=steps+1
                if steps%20==0 then task.wait() end
            end
        end
    end

    local n=0
    for m,_ in pairs(State.NPCRegistry) do
        if m and m.Parent then n=n+1 else State.NPCRegistry[m]=nil end
    end
    State.NPCRegistryCount=n
    State.NPCRegistryReady=true
    State.NPCRegistryLastFullScan=os.clock()
    State.NPCRegistryLastRefresh=os.clock()
    State.NPCRegistryScanning=false
end

local function requestNPCRegistryScan(full)
    if State.NPCRegistryScanning then return end
    local doFull = full==true and State.NPCRegistryReady~=true
    if State.NPCRegistryReady and os.clock()-(State.NPCRegistryLastRequest or 0)<45 then return end
    State.NPCRegistryLastRequest=os.clock()
    task.spawn(function()
        pcall(seedNPCRegistry,doFull)
        State.NPCRegistryScanning=false
    end)
end

local function refreshNPCRegistry()
    local now=os.clock()
    if not State.NPCRegistryReady then
        requestNPCRegistryScan(true)
    elseif now-(State.NPCRegistryLastFullScan or 0)>=Config.NPCRegistryFullRescanDelay then
        requestNPCRegistryScan(false)
    end
    if now-(State.NPCRegistryLastRefresh or 0)<Config.NPCRegistryRefreshDelay then return end
    State.NPCRegistryLastRefresh=now

    local n=0
    for m,e in pairs(State.NPCRegistry) do
        if not m or not m.Parent then
            State.NPCRegistry[m]=nil
        else
            local h=m:FindFirstChildOfClass("Humanoid")
            local r=modelRoot(m)
            if h and r then
                e.Humanoid=h
                e.Root=r
                e.LastPosition=r.Position
                rememberNPCPosition(m,r)
                n=n+1
            end
        end
    end
    State.NPCRegistryCount=n
end

local function startNPCRegistry()
    if State.NPCRegistryStarted then return end
    State.NPCRegistryStarted=true

    local humanoids=workspace:FindFirstChild("Humanoids")
    if humanoids then
        track(humanoids.DescendantAdded:Connect(function(x)
            if x:IsA("Model") then
                task.defer(function()
                    if x.Parent then registerNPC(x) end
                end)
            end
        end))
        track(humanoids.DescendantRemoving:Connect(function(x)
            if x:IsA("Model") and State.NPCRegistry[x] then
                State.NPCRegistry[x]=nil
            end
        end))
    end

    local debris=workspace:FindFirstChild("Debree")
    local regions=debris and debris:FindFirstChild("Regions")
    if regions then
        track(regions.DescendantAdded:Connect(function(x)
            if not x:IsA("Model") then return end
            task.defer(function()
                if x.Parent and insideNamedAncestor(x,"ActiveNpcs") then
                    registerNPC(x)
                end
            end)
        end))
        track(regions.DescendantRemoving:Connect(function(x)
            if x:IsA("Model") and State.NPCRegistry[x] then
                State.NPCRegistry[x]=nil
            end
        end))
    end

    for _,tag in ipairs({"BossTag","NPC","Npc","Enemy","EnemyNPC","Mob","Hostile"}) do
        pcall(function()
            track(CollectionService:GetInstanceAddedSignal(tag):Connect(function(x)
                local m=npcModelFrom(x)
                if m then registerNPC(m) end
            end))
        end)
    end

    requestNPCRegistryScan(true)
end

local function registeredNPCByName(name,includeStationary)
    refreshNPCRegistry()
    local want=npcKey(name)
    if want=="" then return nil end
    local exact,ed,best,bs,bd
    for m,e in pairs(State.NPCRegistry) do
        if m and m.Parent and (includeStationary or not insideNamedAncestor(m,"StationaryNpcs")) then
            local d=distanceTo(m)
            for _,a in ipairs(e.Aliases or npcAliases(m)) do
                if a==want then if not ed or d<ed then exact,ed=m,d end
                elseif #a>=4 and #want>=4 and (string.find(a,want,1,true) or string.find(want,a,1,true)) then
                    local sc=math.min(#a,#want)
                    if not bs or sc>bs or (sc==bs and d<bd) then best,bs,bd=m,sc,d end
                end
            end
        end
    end
    return exact or best
end

local function questFarmableModel(model)
    if not model then
        return false
    end

    if State.Flags.AutoFarm ~= true
        or State.Flags.AutoFarmQuest ~= true
        or State.Flags.QuestMobsOnly == false
        or not FarmQuestModelValidator then
        return true
    end

    local now = os.clock()
    local cached = State.FarmQuestMatchCache[model]
    if cached and now - cached.t <= Config.FarmQuestMatchCacheDuration then
        return cached.ok
    end

    local ok, result = pcall(FarmQuestModelValidator, model)
    local allowed = ok and result == true
    State.FarmQuestMatchCache[model] = { ok = allowed, t = now }
    return allowed
end

State.KnownBossKeys = State.KnownBossKeys or {}
State.BossMarkCache = State.BossMarkCache or setmetatable({}, {__mode="k"})

local function isBossModel(model)
    if not model then return false end
    local now = os.clock()
    local cached = State.BossMarkCache[model]
    if cached and now - cached.t <= Config.BossMarkCacheDuration then
        return cached.v
    end
    local name = npcKey(model.Name)
    local v = hasBossMarker(model)
    if v and name ~= "" then
        State.KnownBossKeys[name] = true
    elseif not v and State.KnownBossKeys[name] then
        v = true
    end
    State.BossMarkCache[model] = {v = v, t = now}
    return v
end

local function collectHostiles(filter,skipQuestGate,includeBosses,maxRange)
    local out,seen={},{}
    refreshNPCRegistry()
    local myPos
    if maxRange then
        local _,_,myRoot=getCharacter()
        if not myRoot then return out end
        myPos=myRoot.Position
    end
    local function add(m)
        if not m or seen[m] or not aliveModel(m) or isPlayerCharacter(m) then return end
        if not includeBosses and isBossModel(m) then return end
        if isCivilianNPC(m) then return end
        if insideNamedAncestor(m,"StationaryNpcs") or ancestryHasNonFarmRole(m) then return end
        if State.Flags.FarmableOnly~=false then local ok,v=pcall(isFarmableNPC,m) if not ok or v~=true then return end end
        if not skipQuestGate and not questFarmableModel(m) then return end
        if farmNameBlocked(m) then return end
        if Config.MaxFarmDistance>0 and distanceTo(m)>Config.MaxFarmDistance then return end
        if filter and filter~="" and not farmFilterMatches(m,filter) then return end
        local r=modelRoot(m) if r then rememberNPCPosition(m,r) end
        seen[m]=true table.insert(out,m)
    end
    for m,e in pairs(State.NPCRegistry) do
        if not myPos then
            add(m)
        else
            local r=e.Root
            if r and r.Parent and (r.Position-myPos).Magnitude<=maxRange then add(m) end
        end
    end

    if #out==0 and not myPos and not State.NPCRegistryScanning then
        local now=os.clock()
        if now-(State.NPCRegistryLastEmptyScan or 0)>=30 then
            State.NPCRegistryLastEmptyScan=now
            requestNPCRegistryScan(false)
        end
    end
    return out
end

local function resolveBossFromTag(tag)
    if not tag then
        return nil
    end

    if tag:IsA("Model") and aliveModel(tag) then
        return tag
    end

    local parent = tag.Parent
    if parent then
        local direct = parent:FindFirstChildOfClass("Model")
        if direct and aliveModel(direct) then
            return direct
        end
    end

    local p = tag
    for _ = 1, 6 do
        p = p and p.Parent
        if not p then
            break
        end
        if p:IsA("Model") and aliveModel(p) then
            return p
        end
    end

    return nil
end

local function collectBosses(filter)
    local results, seen = {}, {}

    local ok, tags = pcall(CollectionService.GetTagged, CollectionService, "BossTag")
    if ok and tags then
        for _, tag in ipairs(tags) do
            local model = resolveBossFromTag(tag)
            if model and not seen[model] then
                State.KnownBossKeys[npcKey(model.Name)] = true
                State.BossMarkCache[model] = nil
                local title = tag:GetAttribute("Title") or model:GetAttribute("Title") or model.Name
                if not filter or filter == "" or contains(model.Name, filter) or contains(title, filter) then
                    seen[model] = true
                    table.insert(results, model)
                end
            end
        end
    end

    for _, model in ipairs(collectHostiles(filter, true, true)) do
        if not seen[model] and isBossModel(model) then
            seen[model] = true
            table.insert(results, model)
        end
    end

    return results
end

local function chooseNearest(list)
    local best, bestDist
    for _, model in ipairs(list or {}) do
        local d = distanceTo(model)
        if not bestDist or d < bestDist then
            best = model
            bestDist = d
        end
    end
    return best, bestDist
end

local function chooseFarmTarget(list)
    list = list or {}
    if State.FarmPriority == "Nearest" then
        return chooseNearest(list)
    end

    local best, bestMetric, bestDist
    for _, model in ipairs(list) do
        local hum = model and model:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            local metric = hum.Health
            local d = distanceTo(model)
            local better = false
            if bestMetric == nil then
                better = true
            elseif State.FarmPriority == "LowestHP" then
                better = metric < bestMetric or (metric == bestMetric and d < bestDist)
            elseif State.FarmPriority == "HighestHP" then
                better = metric > bestMetric or (metric == bestMetric and d < bestDist)
            end
            if better then
                best, bestMetric, bestDist = model, metric, d
            end
        end
    end

    if best then
        return best, bestDist
    end
    return chooseNearest(list)
end

State.StationaryNPCCache = State.StationaryNPCCache or {}

local function findStationaryNPCByName(name)
    local want=npcKey(name)
    if want=="" then return nil end

    local cached=State.StationaryNPCCache[want]
    if cached and cached.Parent then return cached end

    local debris=workspace:FindFirstChild("Debree")
    local regions=debris and debris:FindFirstChild("Regions")
    if not regions then return nil end

    local best,bestDist
    for _,folder in ipairs(regions:GetDescendants()) do
        if folder.Name=="StationaryNpcs" then
            for _,m in ipairs(folder:GetChildren()) do
                if m:IsA("Model") and npcKey(m.Name)==want then
                    local d=distanceTo(m)
                    if not bestDist or d<bestDist then best,bestDist=m,d end
                end
            end
        end
    end

    State.StationaryNPCCache[want]=best
    return best
end

local function findNPCByName(name,includeStationary)
    name=trim(name)
    if name=="" then return nil end

    local m=registeredNPCByName(name,includeStationary)
    if m then return m end

    if includeStationary then
        local stationary=findStationaryNPCByName(name)
        if stationary then return stationary end
    end

    if not State.NPCRegistryScanning then
        requestNPCRegistryScan(false)
    end
    return nil
end

local function getData()
    if Native.Utility and type(Native.Utility.GetData) == "function" then
        local ok, data = pcall(Native.Utility.GetData, LocalPlayer)
        if ok then
            return data
        end
    end
    return nil
end

local function activeQuestObjective()
    if not Native.Quests then
        return nil
    end

    local data = State.SpinOps.spinGetData()
    local quests = data and data:FindFirstChild("Quests")
    local holder = quests and quests:FindFirstChild("Holder")
    if not holder then
        return nil
    end

    for _, quest in ipairs(holder:GetChildren()) do
        local qString = quest:FindFirstChild("QuestString")
        local qName = (qString and qString.Value ~= "" and qString.Value) or quest.Name
        local info
        pcall(function()
            info = Native.Quests.GetQuestInfo(qName)
        end)

        local tasks = quest:FindFirstChild("Tasks")
        if tasks then
            for _, taskObj in ipairs(tasks:GetChildren()) do
                local value = taskObj:FindFirstChild("Value")
                local max = taskObj:FindFirstChild("Max")
                if value and max and value.Value < max.Value then
                    local needMet = true
                    if type(Native.Quests.TaskNeedMet) == "function" then
                        pcall(function()
                            needMet = Native.Quests.TaskNeedMet(taskObj)
                        end)
                    end
                    if needMet then
                        local marker
                        if info and type(Native.Quests.GetTaskMarker) == "function" then
                            pcall(function()
                                marker = Native.Quests.GetTaskMarker(info, taskObj)
                            end)
                        end
                        return {
                            Quest = quest,
                            QuestName = qName,
                            Task = taskObj,
                            TaskName = taskObj.Name,
                            Value = value.Value,
                            Max = max.Value,
                            Marker = marker,
                            Info = info,
                        }
                    end
                end
            end
        end
    end

    return nil
end

local function objectivePosition(marker)
    if not marker then
        return nil
    end
    local p = marker.Position or marker.position
    if typeof(p) == "Vector3" then
        return p
    elseif typeof(p) == "CFrame" then
        return p.Position
    elseif typeof(p) == "Instance" then
        if p:IsA("BasePart") then
            return p.Position
        elseif p:IsA("Model") then
            local r = modelRoot(p)
            return r and r.Position
        end
    end
    return nil
end

local function findQuestTarget()
    local objective = activeQuestObjective()
    if not objective then
        return nil, nil
    end

    local marker = objective.Marker
    local npcName = marker and (marker.Npc or marker.npc or marker.useName)

    if npcName then
        npcName = tostring(npcName):gsub("%-AddedByAreaLocator$", "")
        local hostile = chooseNearest(collectHostiles(npcName, false, true))
        if hostile then
            return hostile, objective
        end

    end

    return nil, objective
end

local function currentQuestText()
    local o = activeQuestObjective()
    if not o then
        return "No active objective"
    end
    return string.format("%s  >  %s  [%s/%s]", o.QuestName, o.TaskName, tostring(o.Value), tostring(o.Max))
end

local function acceptQuest(name)
    name = trim(name)
    if name == "" then
        return false, "Enter quest name"
    end

    if Native.Quests and type(Native.Quests.CanAddQuest) == "function" then
        local ok, can = pcall(Native.Quests.CanAddQuest, LocalPlayer, name)
        if ok and can ~= true then
            return false, "Quest requirements/cooldown not met"
        end
    end

    local ok = signalToServer("AddQuest", name)
    return ok, ok and "Quest request sent" or "AddQuest failed"
end

local function restoreNoclip()
    for part, old in pairs(State.NoclipCache) do
        if part and part.Parent then
            pcall(function()
                part.CanCollide = old
            end)
        end
    end
    State.NoclipCache = {}
end

local noclipParts = { character = nil, list = {}, at = 0 }

local function applyNoclip()
    local ch = LocalPlayer.Character
    if not ch then
        return
    end
    local now = os.clock()
    if noclipParts.character ~= ch or now - noclipParts.at > 1.5 then
        noclipParts.character = ch
        noclipParts.at = now
        table.clear(noclipParts.list)
        for _, part in ipairs(ch:GetDescendants()) do
            if part:IsA("BasePart") then
                table.insert(noclipParts.list, part)
            end
        end
    end
    for _, part in ipairs(noclipParts.list) do
        if part.Parent then
            if State.NoclipCache[part] == nil then
                State.NoclipCache[part] = part.CanCollide
            end
            if part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end

State.GuideOps = {}

function State.GuideOps.clear()
    local guide = State.GuideOps
    safeDisconnect(guide.Connection)
    guide.Connection = nil
    guide.Target = nil
    for _, drawing in pairs(guide.Drawings or {}) do
        pcall(function()
            if typeof(drawing) == "Instance" then
                drawing:Destroy()
            else
                drawing:Remove()
            end
        end)
    end
    guide.Drawings = nil
end

function State.GuideOps.render()
    local guide = State.GuideOps
    local _, _, root = getCharacter()
    local camera = workspace.CurrentCamera
    local drawings = guide.Drawings
    if not guide.Target or not root or not camera or not drawings then
        return
    end
    local distance = (root.Position - guide.Target).Magnitude
    if distance <= Config.GuideClearDistance then
        local label = guide.Label
        guide.clear()
        notify("Guide", "Arrived at " .. tostring(label))
        return
    end
    if drawings.Label then
        drawings.Label.Text = string.format("%s [%dm]", tostring(guide.Label), math.floor(distance))
        return
    end
    local viewport = camera.ViewportSize
    local center = viewport / 2
    local point = camera:WorldToViewportPoint(guide.Target)
    local screen = Vector2.new(point.X, point.Y)
    if point.Z < 0 then
        screen = center * 2 - screen
    end
    screen = Vector2.new(math.clamp(screen.X, 30, viewport.X - 30), math.clamp(screen.Y, 30, viewport.Y - 30))
    drawings.Line.From = Vector2.new(center.X, viewport.Y)
    drawings.Line.To = screen
    drawings.Line.Visible = true
    drawings.Dot.Position = screen
    drawings.Dot.Visible = true
    drawings.Text.Position = screen - Vector2.new(0, 24)
    drawings.Text.Text = string.format("%s [%dm]", tostring(guide.Label), math.floor(distance))
    drawings.Text.Visible = true
end

function State.GuideOps.set(position, label)
    local guide = State.GuideOps
    if guide.Target and (guide.Target - position).Magnitude < 5 then
        return
    end
    guide.clear()
    guide.Target = position
    guide.Label = label or "Target"
    notify("Guide", "No horse, go to: " .. tostring(guide.Label), 6)
    if type(Drawing) ~= "table" and type(Drawing) ~= "userdata" then
        local ok, marker = pcall(function()
            local part = Instance.new("Part")
            part.Name = "Cryptic_GuideMarker"
            part.Anchored = true
            part.CanCollide = false
            part.CanQuery = false
            part.Transparency = 1
            part.Size = Vector3.one
            part.Position = position + Vector3.new(0, 4, 0)
            local gui = Instance.new("BillboardGui")
            gui.AlwaysOnTop = true
            gui.Size = UDim2.fromOffset(200, 40)
            gui.Adornee = part
            gui.Parent = part
            local text = Instance.new("TextLabel")
            text.Size = UDim2.fromScale(1, 1)
            text.BackgroundTransparency = 1
            text.TextColor3 = Color3.fromRGB(255, 80, 80)
            text.TextStrokeTransparency = 0
            text.TextScaled = true
            text.Parent = gui
            part.Parent = workspace
            return { Part = part, Label = text }
        end)
        if ok then
            guide.Drawings = marker
            guide.Connection = track(RunService.RenderStepped:Connect(guide.render))
        end
        return
    end
    local color = Color3.fromRGB(255, 80, 80)
    local ok, drawings = pcall(function()
        local line = Drawing.new("Line")
        line.Color = color
        line.Thickness = 2
        local dot = Drawing.new("Circle")
        dot.Color = color
        dot.Radius = 6
        dot.Filled = true
        dot.NumSides = 24
        local text = Drawing.new("Text")
        text.Color = color
        text.Size = 16
        text.Center = true
        text.Outline = true
        return { Line = line, Dot = dot, Text = text }
    end)
    if not ok then
        return
    end
    guide.Drawings = drawings
    guide.Connection = track(RunService.RenderStepped:Connect(guide.render))
end

State.SprintOps = {}

function State.SprintOps.sprint(on)
    local walk = State.SprintOps
    if walk.Sprinting == on then
        return
    end
    walk.Sprinting = on
    local _, hum = getCharacter()
    if hum then
        if on then
            walk.NormalSpeed = walk.NormalSpeed or hum.WalkSpeed
            hum.WalkSpeed = walk.runSpeed()
        elseif walk.NormalSpeed then
            hum.WalkSpeed = walk.NormalSpeed
            walk.NormalSpeed = nil
        end
    end
    local ok = pcall(function()
        local handler = require(ReplicatedStorage.CAM.Client.Components.Client.InputHandler)
        if on then
            handler.VirtualPress("Run")
        else
            handler.VirtualRelease("Run")
        end
    end)
    if ok then
        return
    end
    pcall(function()
        game:GetService("VirtualInputManager"):SendKeyEvent(on, Enum.KeyCode.LeftShift, false, game)
    end)
end

function State.SprintOps.runSpeed()
    local ops = State.SprintOps
    local now = os.clock()
    if ops.RunSpeedValue and now - (ops.RunSpeedAt or 0) < 1 then
        return ops.RunSpeedValue
    end
    local ok, settings = pcall(function()
        return require(ReplicatedStorage.CAM.Client.Modules.GamePlay.Run_Handler.RunHandlerSettings)
    end)
    local speed = ok and type(settings) == "table" and tonumber(settings.run_speed) or nil
    ops.RunSpeedValue = speed or 25
    ops.RunSpeedAt = now
    return ops.RunSpeedValue
end

local FarmSideCoefficients = {
    ["Behind enemy"] = { right = 0, look = -1 },
    ["In front of enemy"] = { right = 0, look = 1 },
    ["Left of enemy"] = { right = -1, look = 0 },
    ["Right of enemy"] = { right = 1, look = 0 },
}

State.AutoHeightOps = State.AutoHeightOps or { Known = {} }

State.AutoHeightOps.height = function(model)
    local ops = State.AutoHeightOps
    if State.Flags.AutoHeight ~= true then
        return Config.FarmHeight
    end
    local now = os.clock()
    local key = lower(model.Name)
    if ops.Target ~= model then
        ops.Target = model
        ops.Current = ops.Known[key] or 16
        ops.ChangedAt = now
        ops.HitSince = nil
    end
    local hitRecently = State.SmartFarmHealthTarget == model and now - (State.SmartFarmHitAt or 0) < 1
    if hitRecently then
        ops.Known[key] = ops.Current
        ops.HitSince = ops.HitSince or now
        if now - ops.HitSince > 12 and ops.Current < 20 then
            ops.Current = ops.Current + 1
            ops.ChangedAt = now
            ops.HitSince = nil
        end
    else
        ops.HitSince = nil
        if now - ops.ChangedAt > 1.6 and ops.Current > 3 then
            ops.Current = math.max(3, ops.Current - 2)
            ops.ChangedAt = now
        end
    end
    return ops.Current
end

local function moveToTarget(model)
    if not model or not model.Parent then
        return false
    end
    local _, hum, root = getCharacter()
    local targetRoot = modelRoot(model)
    if not root or not hum or hum.Health <= 0 or not targetRoot then
        return false
    end

    local farmDistance = State.DistanceOps.effective()
    local offset
    if State.FarmStyle == "Above" then
        offset = Vector3.new(0, State.AutoHeightOps.height(model), 0)
    elseif State.FarmStyle == "Under" then
        offset = Vector3.new(0, -math.abs(State.AutoHeightOps.height(model)), 0)
    elseif FarmSideCoefficients[State.FarmStyle] then
        local look = targetRoot.CFrame.LookVector * Vector3.new(1, 0, 1)
        look = look.Magnitude > 0.05 and look.Unit or Vector3.new(0, 0, -1)
        local right = Vector3.new(-look.Z, 0, look.X)
        local side = FarmSideCoefficients[State.FarmStyle]
        offset = (right * side.right + look * side.look) * farmDistance
    else
        if State.FarmMoveOffsetTarget ~= model or typeof(State.FarmMoveOffsetDir) ~= "Vector3" then
            local flat = (root.Position - targetRoot.Position) * Vector3.new(1, 0, 1)
            if flat.Magnitude < 0.1 then
                flat = targetRoot.CFrame.LookVector * Vector3.new(-1, 0, -1)
            end
            if flat.Magnitude < 0.1 then
                flat = Vector3.new(0, 0, 1)
            end
            State.FarmMoveOffsetTarget = model
            State.FarmMoveOffsetDir = flat.Unit
        end
        offset = State.FarmMoveOffsetDir * farmDistance
    end

    local pos = targetRoot.Position + offset
    local lookAt = targetRoot.Position
    if (pos - lookAt).Magnitude < 0.5 then
        pos = pos + Vector3.new(0, 0, farmDistance)
    end

    local delta = (root.Position - pos).Magnitude
    if delta <= Config.FarmMoveTolerance then
        return true
    end

    local now = os.clock()
    if delta < 40 and now - (State.LastFarmMove or 0) < Config.FarmMoveInterval then
        return true
    end
    State.LastFarmMove = now

    local faceAt = Vector3.new(lookAt.X, pos.Y, lookAt.Z)
    local newCFrame
    if (faceAt - pos).Magnitude > 0.1 then
        newCFrame = CFrame.lookAt(pos, faceAt)
    else
        local _, yaw = root.CFrame:ToEulerAnglesYXZ()
        newCFrame = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
    end

    return State.HorseOps.goTo(newCFrame)
end

local function teleportToPosition(pos, yOffset)
    local _, _, root = getCharacter()
    if not root or not pos then
        return false
    end
    if typeof(pos) == "CFrame" then
        pos = pos.Position
    elseif typeof(pos) == "Instance" then
        if pos:IsA("BasePart") then
            pos = pos.Position
        elseif pos:IsA("Model") then
            local rr = modelRoot(pos)
            pos = rr and rr.Position
        end
    end
    if typeof(pos) ~= "Vector3" then
        return false
    end
    yOffset = tonumber(yOffset) or 4
    if (root.Position - pos).Magnitude <= 4 then
        return true
    end
    return State.HorseOps.goTo(CFrame.new(pos + Vector3.new(0, yOffset, 0)), pos, "Target")
end

local function manualTeleportNormalize(target, yOffset)
    local pos
    local cf

    if typeof(target) == "Vector3" then
        pos = target
    elseif typeof(target) == "CFrame" then
        pos = target.Position
        cf = target
    elseif typeof(target) == "Instance" then
        if target:IsA("BasePart") then
            pos = target.Position
            cf = target.CFrame
        elseif target:IsA("Model") then
            local ok, pivot = pcall(target.GetPivot, target)
            if ok and pivot then
                pos = pivot.Position
                cf = pivot
            else
                local rr = modelRoot(target)
                if rr then
                    pos = rr.Position
                    cf = rr.CFrame
                end
            end
        else
            local part = target:FindFirstChildWhichIsA("BasePart", true)
            if part then
                pos = part.Position
                cf = part.CFrame
            end
        end
    end

    if typeof(pos) ~= "Vector3" then
        return nil, nil
    end

    local offset = tonumber(yOffset) or 4
    if cf then
        cf = CFrame.new(pos + Vector3.new(0, offset, 0)) * (cf - cf.Position)
    else
        cf = CFrame.new(pos + Vector3.new(0, offset, 0))
    end
    return pos + Vector3.new(0, offset, 0), cf
end

local function manualTeleportRun(target, yOffset, label)
    local character, hum, root = getCharacter()
    if not character or not hum or not root then
        return false, "Character not ready"
    end

    local targetPos, targetCF = manualTeleportNormalize(target, yOffset)
    if not targetPos or not targetCF then
        return false, "Invalid go-to target"
    end

    State.ManualTeleportStatus = "Going to: " .. tostring(label or "target")

    if State.Flags.WalkTravel == false and State.HorseOps.horseId() then
        local _, _, startRoot = getCharacter()
        if startRoot and (startRoot.Position - targetPos).Magnitude > 60 then
            pcall(State.ShrineOps.shortcut, targetPos)
            local okRide = State.RideOps.ride(targetPos, label)
            if not okRide then
                State.ManualTeleportStatus = "Ride failed, walking the rest"
            end
        end
    end

    local okShrine = State.ShrineOps.shortcut(targetPos)
    if okShrine then
        State.ManualTeleportStatus = "Shrine shortcut, walking to " .. tostring(label or "target")
        task.wait(0.5)
    end

    if not State.HorseOps.goTo(targetCF, targetPos, tostring(label or "Target")) then
        State.ManualTeleportStatus = tostring(State.HorseStatus)
        return false, tostring(State.HorseStatus)
    end

    RunService.Heartbeat:Wait()
    local walking = State.WalkOps.Active == true
    local deadline = os.clock() + Config.WalkTimeout
    while (State.WalkOps.Active or State.TweenOps.Connection) and os.clock() < deadline and not State.Destroyed do
        if State.WalkOps.Active then State.WalkOps.UpdatedAt = os.clock() end
        task.wait(0.05)
    end
    local _, _, finalRoot = getCharacter()
    if finalRoot and (finalRoot.Position - targetPos).Magnitude <= 22 then
        State.ManualTeleportStatus = "Went to " .. tostring(label or "target")
        return true, walking and "walked" or "horse"
    end

    State.ManualTeleportStatus = "Corrected by the game"
    return false, "Movement was corrected by the game"
end

local function manualTeleportToPosition(target, yOffset, label)
    if State.ManualTravelBusy then
        return false, "Already travelling"
    end
    State.ManualTravelBusy = true
    local ok, success, message = pcall(manualTeleportRun, target, yOffset, label)
    State.ManualTravelBusy = false
    if not ok then
        return false, tostring(success)
    end
    return success, message
end

local function teleportNameNorm(value)
    local text = lower(trim(value))
    text = text:gsub("[^%w]", "")
    return text
end

local function manualWorldAnchorByName(name)
    local wanted = teleportNameNorm(name)
    if wanted == "" then return nil, nil end

    local best, bestPos, bestScore

    local function consider(inst)
        local instNorm = teleportNameNorm(inst.Name)
        if instNorm == "" then return end

        local score = 0
        if instNorm == wanted then
            score = score + 220
        elseif string.find(instNorm, wanted, 1, true) then
            score = score + 150
        elseif string.find(wanted, instNorm, 1, true) and #instNorm >= 4 then
            score = score + 80
        else
            return
        end

        local lname = lower(inst.Name)
        if string.find(lname, "spawncrystal", 1, true) then score = score + 130 end
        if string.find(lname, "spawn", 1, true) then score = score + 50 end

        local p = inst.Parent
        for _ = 1, 5 do
            if not p then break end
            local pn = lower(p.Name)
            if pn == "regions" or string.find(pn, "region", 1, true) then
                score = score + 35
                break
            end
            p = p.Parent
        end

        local pos
        if inst:IsA("BasePart") then
            pos = inst.Position
            score = score + 20
        elseif inst:IsA("Model") then
            local ok, pivot = pcall(inst.GetPivot, inst)
            if ok and pivot then pos = pivot.Position end
            if not pos then
                local rr = modelRoot(inst)
                if rr then pos = rr.Position end
            end
            score = score + 10
        elseif inst:IsA("Folder") then
            local part = inst:FindFirstChildWhichIsA("BasePart", true)
            if part then pos = part.Position end
        end

        if pos and (not bestScore or score > bestScore) then
            best, bestPos, bestScore = inst, pos, score
        end
    end

    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("BasePart") or inst:IsA("Model") or inst:IsA("Folder") then
            consider(inst)
        end
    end

    return best, bestPos
end

local function regionFolders()
    local list = {}
    local debree = workspace:FindFirstChild("Debree")
    local regions = debree and debree:FindFirstChild("Regions")
    if regions then
        for _, child in ipairs(regions:GetChildren()) do
            if child:IsA("Folder") or child:IsA("Model") then
                table.insert(list, child)
            end
        end
    end
    table.sort(list, function(a, b)
        return a.Name < b.Name
    end)
    return list
end

local function regionAnchor(region)
    if not region then
        return nil
    end
    local spawn = region:FindFirstChild("SpawnCrystal", true)
    if spawn then
        return spawn:FindFirstChild("Root", true)
            or spawn:FindFirstChildWhichIsA("BasePart", true)
    end

    local stationary = region:FindFirstChild("StationaryNpcs", true)
    if stationary then
        local prompt = stationary:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            local p = prompt.Parent
            while p and not p:IsA("BasePart") and p ~= stationary do
                p = p.Parent
            end
            if p and p:IsA("BasePart") then
                return p
            end
        end
    end

    return region:FindFirstChildWhichIsA("BasePart", true)
end

local function regionNames()
    local names, seen = {}, {}
    local function add(name)
        local key = lower(tostring(name))
        if key ~= "" and key ~= "misc" and not seen[key] then
            seen[key] = true
            table.insert(names, tostring(name))
        end
    end
    local data = Native.Regions and Native.Regions.Regions
    if type(data) == "table" then
        for name in pairs(data) do add(name) end
    end
    for _, folder in ipairs(regionFolders()) do add(folder.Name) end
    table.sort(names)
    return names
end

local function regionDataPosition(name)
    local data = Native.Regions and Native.Regions.Regions
    local wanted = lower(trim(name))
    if type(data) ~= "table" or wanted == "" then return nil end

    local regionName, region
    for key, value in pairs(data) do
        if lower(tostring(key)) == wanted then
            regionName, region = tostring(key), value
            break
        end
    end
    if not region then
        for key, value in pairs(data) do
            if contains(tostring(key), wanted) then
                regionName, region = tostring(key), value
                break
            end
        end
    end
    if type(region) ~= "table" then return nil end

    for _, shrine in pairs(region.Shrines or {}) do
        if type(shrine) == "table" and typeof(shrine.At) == "CFrame" then
            return shrine.At.Position, regionName
        end
    end
    for _, npcData in pairs(region.Npcs or {}) do
        if type(npcData) == "table" and type(npcData.Spawns) == "table" then
            for _, spawn in pairs(npcData.Spawns) do
                if typeof(spawn) == "CFrame" then
                    return spawn.Position, regionName
                end
            end
        end
    end

    return nil
end

local function teleportRegionByName(name)
    local regions = regionFolders()
    local target
    local requested = trim(name)
    local wanted = lower(requested)

    if wanted ~= "" then
        for _, r in ipairs(regions) do
            if lower(r.Name) == wanted then
                target = r
                break
            end
        end
        if not target then
            for _, r in ipairs(regions) do
                if contains(r.Name, wanted) then
                    target = r
                    break
                end
            end
        end
    elseif #regions > 0 then
        target = regions[math.clamp(State.RegionIndex, 1, #regions)]
    end

    if target then
        local anchor = regionAnchor(target)
        if anchor then
            local okTp, method = manualTeleportToPosition(anchor, 5, target.Name)
            if okTp then
                State.SelectedRegion = target.Name
                return true, target.Name .. " | " .. tostring(method)
            end
        end
    end

    if requested ~= "" then
        local anchorObj, anchorPos = manualWorldAnchorByName(requested)
        if anchorObj and anchorPos then
            local okTp, method = manualTeleportToPosition(anchorObj, 5, requested)
            if okTp then
                State.SelectedRegion = requested
                return true, requested .. " | " .. tostring(method)
            end
        end
    end

    local dataName = requested ~= "" and requested or (target and target.Name) or ""
    local dataPos, dataRegion = regionDataPosition(dataName)
    if dataPos then
        local okTp, method = manualTeleportToPosition(dataPos, 5, dataRegion)
        if okTp then
            State.SelectedRegion = dataRegion
            return true, dataRegion .. " | game data, " .. tostring(method)
        end
        return false, dataRegion .. " go-to failed: " .. tostring(method)
    end

    if #regions == 0 then
        return false, "Region/SpawnCrystal not streamed: " .. tostring(requested)
    end
    return false, "No usable go-to anchor for " .. tostring(requested ~= "" and requested or "region")
end

local function firePrompt(prompt)
    if not prompt or not prompt.Parent then
        return false
    end

    if fireproximityprompt then
        local ok = pcall(fireproximityprompt, prompt, 1, true)
        if ok then
            return true
        end
    end

    local ok = pcall(function()
        prompt:InputHoldBegin()
        task.wait(prompt.HoldDuration + 0.05)
        prompt:InputHoldEnd()
    end)
    return ok
end

local promptCache = { List = {}, At = 0, Busy = false }

local function refreshPromptCache()
    if promptCache.Busy then return end
    promptCache.Busy = true
    task.spawn(function()
        local list, visited = {}, 0
        for _, inst in ipairs(workspace:GetDescendants()) do
            if inst:IsA("ProximityPrompt") then
                list[#list + 1] = inst
            end
            visited = visited + 1
            if visited % 300 == 0 then task.wait() end
        end
        promptCache.List = list
        promptCache.At = os.clock()
        promptCache.Busy = false
    end)
end

local function nearestPrompt(radius, skipLilies)
    local _, _, root = getCharacter()
    if not root then
        return nil
    end
    if os.clock() - promptCache.At >= 8 then
        refreshPromptCache()
    end
    local best, bestDist
    for _, p in ipairs(promptCache.List) do
        if p.Parent and p.Enabled and not (skipLilies and p:FindFirstAncestor("Spider Lily")) then
            local parent = p.Parent
            local part = parent and (parent:IsA("BasePart") and parent or parent:FindFirstChildWhichIsA("BasePart"))
            if not part and parent and parent:IsA("Model") then
                part = modelRoot(parent)
            end
            if part then
                local d = (root.Position - part.Position).Magnitude
                if d <= radius and (not bestDist or d < bestDist) then
                    best, bestDist = p, d
                end
            end
        end
    end
    return best
end

State.HorseOps = {}

function State.HorseOps.model()
    local humanoids = workspace:FindFirstChild("Humanoids")
    local mine = humanoids and humanoids:FindFirstChild(LocalPlayer.Name)
    local horse = mine and mine:FindFirstChild("HorseModel")
    return horse and horse:FindFirstChild("HumanoidRootPart") and horse or nil
end

function State.HorseOps.ridingRoot()
    local horse = State.HorseOps.model()
    if not horse or not State.GameOps.verifiedOnHorse() then
        return nil
    end
    return horse:FindFirstChild("HumanoidRootPart")
end

State.HorseOps.ShortRange = 12

State.HorseOps.ToolbarKeys = {
    One = Enum.KeyCode.One,
    Two = Enum.KeyCode.Two,
    Three = Enum.KeyCode.Three,
    Four = Enum.KeyCode.Four,
    Five = Enum.KeyCode.Five,
}

function State.HorseOps.toolbarKey()
    local playerService = ReplicatedStorage:FindFirstChild("Player_Service")
    local data = playerService and playerService:FindFirstChild("Data")
    local mine = data and data:FindFirstChild(LocalPlayer.Name)
    local slots = mine and mine:FindFirstChild("slots")
    if not slots then
        return nil
    end
    for _, slot in ipairs(slots:GetChildren()) do
        local items = slot:FindFirstChild("Inventory")
        items = items and items:FindFirstChild("Inventory")
        local horseItem = items and items:FindFirstChild("Horse")
        local horseId = horseItem and horseItem:FindFirstChild("Id")
        local toolbar = slot:FindFirstChild("Inventory")
        toolbar = toolbar and toolbar:FindFirstChild("Toolbar")
        if horseId and toolbar then
            for name, keyCode in pairs(State.HorseOps.ToolbarKeys) do
                local value = toolbar:FindFirstChild(name)
                if value and value.Value == horseId.Value then
                    return keyCode
                end
            end
        end
        local loadouts = slot:FindFirstChild("ItemLoadouts")
        if horseId and loadouts then
            for _, loadout in ipairs(loadouts:GetChildren()) do
                local tools = loadout:FindFirstChild("Tools")
                if tools then
                    for name, keyCode in pairs(State.HorseOps.ToolbarKeys) do
                        local value = tools:FindFirstChild(name)
                        if value and value.Value == horseId.Value then
                            return keyCode
                        end
                    end
                end
            end
        end
    end
    return nil
end

function State.HorseOps.mySlot()
    local playerService = ReplicatedStorage:FindFirstChild("Player_Service")
    local data = playerService and playerService:FindFirstChild("Data")
    local mine = data and data:FindFirstChild(LocalPlayer.Name)
    local slots = mine and mine:FindFirstChild("slots")
    return slots and (slots:FindFirstChild("Slot1") or slots:GetChildren()[1]) or nil
end

function State.HorseOps.horseId()
    local slot = State.HorseOps.mySlot()
    local items = slot and slot:FindFirstChild("Inventory")
    items = items and items:FindFirstChild("Inventory")
    local horseItem = items and items:FindFirstChild("Horse")
    local id = horseItem and horseItem:FindFirstChild("Id")
    return id and id.Value or nil
end

function State.HorseOps.buyAndEquip()
    local ops = State.HorseOps
    if not ops.horseId() then
        local slot = ops.mySlot()
        local wen = slot and slot:FindFirstChild("Wen")
        if not wen or wen.Value < 15000 then
            return ops.tameUntilOwned() and ops.buyAndEquip()
        end
        local okSignal, signalFunction = pcall(function()
            return require(ReplicatedStorage.Communication.ServerAndClient.Signals.SignalFunction)
        end)
        if not okSignal then
            State.HorseStatus = "Horse shop unavailable"
            return false
        end
        pcall(signalFunction.ToServer, "PurchaseFromShop", "Horse", 1)
        local deadline = os.clock() + 6
        while os.clock() < deadline and not ops.horseId() do
            task.wait(0.2)
        end
    end
    local id = ops.horseId()
    if not id then
        State.HorseStatus = "Could not buy a horse"
        return false
    end
    if ops.toolbarKey() then
        return true
    end
    local okSignal, signalEvent = pcall(function()
        return require(ReplicatedStorage.Communication.ServerAndClient.Signals.SignalEvent)
    end)
    if not okSignal then
        return false
    end
    pcall(signalEvent.ToServer, "Toolbar_Equip", "Five", id)
    ops.ForcedKey = Enum.KeyCode.Five
    task.wait(0.6)
    return true
end

function State.HorseOps.summon()
    local ops = State.HorseOps
    local keyCode = ops.toolbarKey() or ops.ForcedKey
    if not keyCode then
        if not ops.buyAndEquip() then
            return false
        end
        keyCode = ops.toolbarKey() or ops.ForcedKey
        if not keyCode then
            return false
        end
    end
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("Horse") then
        return true
    end
    local vim = game:GetService("VirtualInputManager")
    local pressed = pcall(function()
        vim:SendKeyEvent(true, keyCode, false, game)
        task.wait(0.05)
        vim:SendKeyEvent(false, keyCode, false, game)
    end)
    return pressed
end

function State.HorseOps.mount()
    local ops = State.HorseOps
    if ops.ridingRoot() then
        return true
    end
    local now = os.clock()
    if ops.Mounting or now < (ops.MountRetryAt or 0) then
        return false
    end
    ops.Mounting = true
    local mounted = false
    if ops.summon() then
        local summonDeadline = os.clock() + 4
        while os.clock() < summonDeadline and not mounted do
            mounted = ops.ridingRoot() ~= nil
            task.wait(0.1)
        end
    end
    if mounted then
        ops.Mounting = false
        return true
    end
    local _, _, root = getCharacter()
    local horse = State.GameOps.verifiedNearestHorse()
    local horseRoot = horse and modelRoot(horse)
    local prompt = horse and horse:FindFirstChildWhichIsA("ProximityPrompt", true)
    if root and horseRoot and prompt then
        pcall(function()
            horseRoot.AssemblyLinearVelocity = Vector3.zero
            horseRoot.CFrame = root.CFrame * CFrame.new(0, 0, -4)
        end)
        task.wait(0.2)
        firePrompt(prompt)
        local deadline = os.clock() + 3
        while os.clock() < deadline and not mounted do
            mounted = ops.ridingRoot() ~= nil
            task.wait(0.1)
        end
    end
    ops.Mounting = false
    if not mounted then
        ops.MountRetryAt = os.clock() + 2
        if horse then
            State.HorseStatus = "Could not mount the horse"
        elseif State.HorseStatus == "Idle" then
            State.HorseStatus = "Could not get a horse"
        end
    end
    return mounted
end

State.RideOps = State.RideOps or { Active = false, Token = 0, Gait = {}, Status = "Idle" }

State.RideOps.gaitFunctions = function()
    local ops = State.RideOps
    if #ops.Gait > 0 and os.clock() - (ops.GaitAt or 0) < 30 then return ops.Gait end
    ops.GaitAt = os.clock()
    ops.Gait = {}
    if type(getgc) ~= "function" or type(debug.setupvalue) ~= "function" then return ops.Gait end
    local ok, objects = pcall(getgc, false)
    if not ok then return ops.Gait end
    for _, value in ipairs(objects) do
        if type(value) == "function" and (not islclosure or islclosure(value)) then
            local okName, name = pcall(debug.info, value, "n")
            if okName and name == "cycleSpeedMode" then
                table.insert(ops.Gait, value)
            end
        end
    end
    return ops.Gait
end

State.RideOps.boost = function()
    for _, fn in ipairs(State.RideOps.gaitFunctions()) do
        pcall(debug.setupvalue, fn, 2, 3)
        pcall(debug.setupvalue, fn, 4, State.TravelOps.safe() and 38 or 45)
    end
end

State.RideOps.key = function(keyCode, down)
    pcall(function()
        game:GetService("VirtualInputManager"):SendKeyEvent(down, keyCode, false, game)
    end)
end

State.RideOps.stop = function()
    local ops = State.RideOps
    ops.Token = ops.Token + 1
    if ops.Active then
        ops.key(Enum.KeyCode.W, false)
    end
    ops.Active = false
end

State.RideOps.ride = function(targetPos, label)
    local ops = State.RideOps
    ops.stop()
    local token = ops.Token
    ops.Active = true
    label = tostring(label or "target")
    local deadline = os.clock() + 180
    local remounts = 0
    local slowSince
    local dodgeUntil, dodgeSide = 0, 1
    local result, message = false, "Stopped"
    while ops.Token == token and not State.Destroyed do
        local _, hum, root = getCharacter()
        if not hum or not root or hum.Health <= 0 then
            message = "Character died"
            break
        end
        local offset = targetPos - root.Position
        local flat = Vector3.new(offset.X, 0, offset.Z)
        if flat.Magnitude <= 18 then
            result, message = true, "rode"
            break
        end
        if os.clock() > deadline then
            message = "Ride timed out"
            break
        end
        if not State.HorseOps.ridingRoot() then
            ops.key(Enum.KeyCode.W, false)
            if remounts >= 6 then
                message = "Could not stay on the horse"
                break
            end
            remounts = remounts + 1
            ops.Status = "Mounting the horse (" .. remounts .. ")"
            State.HorseOps.MountRetryAt = 0
            if not State.HorseOps.mount() then task.wait(1) end
        else
            ops.boost()
            local direction = flat.Unit
            local now = os.clock()
            if now < dodgeUntil then
                direction = (direction + Vector3.new(-direction.Z, 0, direction.X) * dodgeSide * 1.4).Unit
            end
            local camera = workspace.CurrentCamera
            if camera then
                camera.CFrame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + direction)
            end
            ops.key(Enum.KeyCode.W, true)
            local horseRoot = State.HorseOps.ridingRoot()
            local speed = horseRoot and Vector3.new(horseRoot.AssemblyLinearVelocity.X, 0, horseRoot.AssemblyLinearVelocity.Z).Magnitude or 0
            if speed < 8 then
                slowSince = slowSince or now
                if now - slowSince > 1.2 then
                    ops.key(Enum.KeyCode.Space, true)
                    task.delay(0.1, ops.key, Enum.KeyCode.Space, false)
                    dodgeSide = -dodgeSide
                    dodgeUntil = now + 1.2
                    slowSince = nil
                end
            else
                slowSince = nil
            end
            ops.Status = string.format("Riding to %s | %.0f studs | %.0f speed", label, flat.Magnitude, speed)
        end
        task.wait(0.1)
    end
    if ops.Token == token then
        ops.key(Enum.KeyCode.W, false)
        ops.Active = false
    end
    ops.Status = result and ("Arrived at " .. label) or ("Ride: " .. message)
    return result, message
end

State.VoidOps = State.VoidOps or { SafeAt = 0, LastTick = 0, Rising = false }

State.VoidOps.params = function()
    local ops = State.VoidOps
    local character = LocalPlayer.Character
    local platform = ops.Platform
    if ops.ParamsCache and ops.ParamsCharacter == character and ops.ParamsPlatform == platform then
        return ops.ParamsCache
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignore = { character }
    if platform then table.insert(ignore, platform) end
    params.FilterDescendantsInstances = ignore
    ops.ParamsCache = params
    ops.ParamsCharacter = character
    ops.ParamsPlatform = platform
    return params
end

State.VoidOps.surfaceAt = function(position)
    local hit = workspace:Raycast(position + Vector3.new(0, 600, 0), Vector3.new(0, -1200, 0), State.VoidOps.params())
    return hit and hit.Position or nil
end

State.VoidOps.groundBelow = function(position, distance)
    return workspace:Raycast(position, Vector3.new(0, -distance, 0), State.VoidOps.params()) ~= nil
end

State.VoidOps.rise = function(anchor)
    local ops = State.VoidOps
    if ops.Rising or os.clock() < (ops.RiseBlockedUntil or 0) then return false end
    local _, hum, root = getCharacter()
    if not hum or not root then return false end
    local column = anchor or root.Position
    local surface = ops.surfaceAt(column)
    if not surface or surface.Y <= root.Position.Y + 2 then return false end
    if os.clock() < (ops.RiseBlockedUntil or 0) then return false end
    ops.Rising = true
    local riseDt = 1 / 60
    local deadline = os.clock() + 12
    local progressY, progressAt = root.Position.Y, os.clock()
    while ops.Rising and not State.Destroyed and os.clock() < deadline do
        local _, h, r = getCharacter()
        if not h or not r or h.Health <= 0 then break end
        if r.Position.Y >= surface.Y + 3 then break end
        if r.Position.Y > progressY + 3 then
            progressY, progressAt = r.Position.Y, os.clock()
        elseif os.clock() - progressAt > 2 then
            ops.RiseBlockedUntil = os.clock() + 20
            break
        end
        pcall(h.ChangeState, h, Enum.HumanoidStateType.Jumping)
        r.AssemblyLinearVelocity = Vector3.new(0, 30, 0)
        local flat = Vector3.new(column.X - r.Position.X, 0, column.Z - r.Position.Z)
        if flat.Magnitude > 2 then
            r.CFrame = r.CFrame + flat.Unit * math.min(flat.Magnitude, 20 * riseDt)
        end
        riseDt = math.min(RunService.Heartbeat:Wait(), 0.1)
    end
    local _, _, finalRoot = getCharacter()
    if finalRoot and ops.Rising then
        finalRoot.AssemblyLinearVelocity = Vector3.zero
        local landing = surface + Vector3.new(0, 3.5, 0)
        if not State.TravelOps.safe() or (finalRoot.Position - landing).Magnitude <= 6 then
            finalRoot.CFrame = CFrame.new(landing) * finalRoot.CFrame.Rotation
        end
    end
    ops.Rising = false
    ops.SafeCF = finalRoot and finalRoot.CFrame or ops.SafeCF
    return true
end

State.VoidOps.platform = function(position)
    local ops = State.VoidOps
    local part = ops.Platform
    if not part or not part.Parent then
        part = Instance.new("Part")
        part.Name = "Cryptic_VoidFloor"
        part.Anchored = true
        part.CanCollide = true
        part.CanQuery = false
        part.Transparency = 0.7
        part.Material = Enum.Material.ForceField
        part.Color = Color3.fromRGB(120, 180, 255)
        part.Size = Vector3.new(40, 2, 40)
        part.Parent = workspace
        ops.Platform = part
    end
    part.CFrame = CFrame.new(position)
    ops.PlatformAt = os.clock()
end

State.VoidOps.tick = function()
    local ops = State.VoidOps
    if ops.Platform and ops.Platform.Parent and os.clock() - (ops.PlatformAt or 0) > 20 then
        ops.Platform:Destroy()
        ops.Platform = nil
    end
    if not State.Flags.AntiVoid or ops.Rising then return end
    local _, hum, root = getCharacter()
    if not hum or not root or hum.Health <= 0 then return end
    local now = os.clock()
    local position = root.Position
    local grounded = hum.FloorMaterial ~= Enum.Material.Air
    if grounded and now - ops.SafeAt < 0.5 then return end
    local surface = ops.surfaceAt(position)
    local underMap = surface and surface.Y > position.Y + 20
    if grounded and not underMap and ops.groundBelow(position, 12) then
        ops.SafeCF = root.CFrame
        ops.SafeAt = now
        return
    end
    if State.TweenOps.Connection then return end
    if grounded and not State.StuckOps.inGround(position + Vector3.new(0, 2, 0)) then return end
    local safe = ops.SafeCF
    local deep = (safe and position.Y < safe.Position.Y - Config.VoidPlatformDrop)
        or position.Y < workspace.FallenPartsDestroyHeight + 80
    if not deep then return end
    if surface and surface.Y > position.Y + 20 and now >= (ops.RiseBlockedUntil or 0) then
        task.spawn(ops.rise, position)
        return
    end
    if ops.groundBelow(position, 1500) then return end
    root.AssemblyLinearVelocity = Vector3.zero
    if safe and position.Y < workspace.FallenPartsDestroyHeight + 80 and not State.TravelOps.safe() then
        root.CFrame = safe + Vector3.new(0, 3, 0)
        return
    end
    ops.platform(position - Vector3.new(0, 4, 0))
end

State.WorldOps = State.WorldOps or { ClimbTables = {}, ClimbScans = 0 }

State.WorldOps.minigame = function()
    local cam = ReplicatedStorage:FindFirstChild("CAM")
    local global = cam and cam:FindFirstChild("Global")
    local module = global and global:FindFirstChild("MinigameSettings")
    if not module then return nil end
    local ok, settings = pcall(require, module)
    return ok and type(settings) == "table" and settings or nil
end

State.WorldOps.syncMinigame = function()
    local ops = State.WorldOps
    local settings = ops.minigame()
    if not settings then return end
    local wanted = not State.Destroyed and (State.Flags.InfiniteBreath or State.Flags.AntiSunDamage)
    if wanted and not ops.OriginalGet then
        local original = settings.Get
        ops.OriginalGet = original
        settings.Get = function(key, ...)
            if key == "NoDrowning" and State.Flags.InfiniteBreath then return true end
            if key == "NoSunDamage" and State.Flags.AntiSunDamage then return true end
            return original(key, ...)
        end
    elseif not wanted and ops.OriginalGet then
        settings.Get = ops.OriginalGet
        ops.OriginalGet = nil
    end
end

State.WorldOps.findClimbTables = function()
    local ops = State.WorldOps
    ops.ClimbTables = {}
    if type(getgc) ~= "function" then return end
    local ok, objects = pcall(getgc, true)
    if not ok or type(objects) ~= "table" then return end
    for _, value in ipairs(objects) do
        if type(value) == "table" and rawget(value, "MaxClimbTime") ~= nil and rawget(value, "CurrentStamina") ~= nil then
            table.insert(ops.ClimbTables, value)
        end
    end
end

State.WorldOps.tick = function()
    local ops = State.WorldOps
    local character = LocalPlayer.Character
    if State.Flags.InfiniteClimb and character then
        if ops.ClimbCharacter ~= character then
            ops.ClimbCharacter = character
            ops.ClimbScans = 0
            ops.ClimbTables = {}
        end
        if #ops.ClimbTables == 0 and ops.ClimbScans < 3 and os.clock() - (ops.ClimbScanAt or 0) > 4 then
            ops.ClimbScans = ops.ClimbScans + 1
            ops.ClimbScanAt = os.clock()
            ops.findClimbTables()
        end
        for _, climb in ipairs(ops.ClimbTables) do
            local max = rawget(climb, "MaxClimbTime")
            if type(max) == "number" then rawset(climb, "CurrentStamina", max) end
        end
    end
    if State.Flags.InfiniteHorseStamina and State.HorseOps.ridingRoot() then
        for _, fn in ipairs(State.RideOps.gaitFunctions()) do
            pcall(debug.setupvalue, fn, 4, State.TravelOps.safe() and 38 or 45)
        end
    end
    if State.Flags.AntiFling and character then
        local root = character:FindFirstChild("HumanoidRootPart")
        if root then
            if root.AssemblyLinearVelocity.Magnitude > 250 then
                root.AssemblyLinearVelocity = Vector3.zero
            end
            if root.AssemblyAngularVelocity.Magnitude > 40 then
                root.AssemblyAngularVelocity = Vector3.zero
            end
        end
    end
end

State.ShrineOps = State.ShrineOps or {}

State.ShrineOps.require = function(path)
    local ok, module = pcall(require, path)
    return ok and module or nil
end

State.ShrineOps.list = function()
    local regions = State.ShrineOps.require(ReplicatedStorage:FindFirstChild("Regions"))
    local list = {}
    if type(regions) ~= "table" or type(regions.Regions) ~= "table" then return list end
    for regionName, region in pairs(regions.Regions) do
        for _, shrine in ipairs(type(region) == "table" and region.Shrines or {}) do
            if type(shrine) == "table" and shrine.Name and typeof(shrine.At) == "CFrame" then
                table.insert(list, {
                    Name = tostring(shrine.Name),
                    Region = tostring(regionName),
                    Position = shrine.At.Position,
                    Price = type(shrine.Price) == "table" and shrine.Price.Wen or nil,
                })
            end
        end
    end
    table.sort(list, function(a, b) return a.Name < b.Name end)
    return list
end

State.ShrineOps.unlocked = function(name)
    local cam = ReplicatedStorage:FindFirstChild("CAM")
    local client = cam and cam:FindFirstChild("Client")
    local modules = client and client:FindFirstChild("Modules")
    local archives = modules and State.ShrineOps.require(modules:FindFirstChild("Archives"))
    if type(archives) ~= "table" or type(archives.IsUnlocked) ~= "function" then return false end
    local ok, result = pcall(archives.IsUnlocked, "Shrines", name)
    return ok and result == true
end

State.ShrineOps.signal = function(kind)
    local communication = ReplicatedStorage:FindFirstChild("Communication")
    local shared = communication and communication:FindFirstChild("ServerAndClient")
    local signals = shared and shared:FindFirstChild("Signals")
    return signals and State.ShrineOps.require(signals:FindFirstChild(kind))
end

State.ShrineOps.travel = function(name)
    local shrine
    for _, entry in ipairs(State.ShrineOps.list()) do
        if entry.Name == name then shrine = entry break end
    end
    if not shrine then return false, "Unknown shrine" end
    if not State.ShrineOps.unlocked(name) then return false, name .. " is not unlocked" end
    local signalEvent = State.ShrineOps.signal("SignalEvent")
    if type(signalEvent) ~= "table" then return false, "Shrine signal not found" end
    State.KickGuard.allowJump(7)
    local okSend = pcall(signalEvent.ToServer, "TravelShrine", name)
    if not okSend then return false, "Shrine request failed" end
    local deadline = os.clock() + 5
    while os.clock() < deadline do
        local _, _, root = getCharacter()
        if root and (root.Position - shrine.Position).Magnitude <= 40 then
            State.KickGuard.allowJump(1.5)
            return true, "Travelled to " .. name
        end
        task.wait(0.2)
    end
    return false, "Shrine travel blocked (in combat?)"
end

State.ShrineOps.unlock = function(name)
    local signalFunction = State.ShrineOps.signal("SignalFunction")
    if type(signalFunction) ~= "table" then return false, "Shrine signal not found" end
    local ok, result = pcall(signalFunction.ToServer, "UnlockShrine", name)
    if ok and result == true then return true, "Unlocked " .. name end
    return false, "Could not unlock " .. name .. " (not enough Wen?)"
end

State.ShrineOps.shortcut = function(targetPos)
    if State.Flags.ShrineTravel == false then return false end
    local _, _, root = getCharacter()
    if not root then return false end
    local direct = (root.Position - targetPos).Magnitude
    if direct < 500 then return false end
    local best, bestDistance, closest, closestDistance
    for _, entry in ipairs(State.ShrineOps.list()) do
        local distance = (entry.Position - targetPos).Magnitude
        if (not bestDistance or distance < bestDistance) and State.ShrineOps.unlocked(entry.Name) then
            best, bestDistance = entry, distance
        end
        if not closestDistance or distance < closestDistance then
            closest, closestDistance = entry, distance
        end
    end
    if State.Flags.AutoUnlockShrines ~= false and closest and closest ~= best
        and closestDistance + 300 < direct and (not bestDistance or closestDistance + 150 < bestDistance)
        and not State.ShrineOps.unlocked(closest.Name) and State.ShrineOps.wen() >= (closest.Price or math.huge) then
        local okUnlock = State.ShrineOps.unlock(closest.Name)
        if okUnlock and State.ShrineOps.unlocked(closest.Name) then
            best, bestDistance = closest, closestDistance
        end
    end
    if not best or bestDistance + 300 >= direct then return false end
    return State.ShrineOps.travel(best.Name)
end

State.ShrineOps.wen = function()
    local data = getData()
    local wen = data and data:FindFirstChild("Wen")
    return wen and tonumber(wen.Value) or 0
end

State.ShrineOps.names = function()
    local names = {}
    for _, entry in ipairs(State.ShrineOps.list()) do
        local state = State.ShrineOps.unlocked(entry.Name) and "unlocked" or (entry.Price and (tostring(entry.Price) .. " Wen") or "locked")
        table.insert(names, entry.Name .. " | " .. state)
    end
    return names
end

State.LilyOps = State.LilyOps or { Collected = 0, Tried = setmetatable({}, { __mode = "k" }), Status = "Idle" }

State.LilyOps.nearest = function()
    local _, _, root = getCharacter()
    if not root then return nil end
    local debree = workspace:FindFirstChild("Debree")
    local best, bestDistance
    for _, child in ipairs(debree and debree:GetChildren() or {}) do
        if child:IsA("Model") and child.Name == "Spider Lily" and os.clock() - (State.LilyOps.Tried[child] or 0) > 8 then
            local distance = (child:GetPivot().Position - root.Position).Magnitude
            if not bestDistance or distance < bestDistance then best, bestDistance = child, distance end
        end
    end
    return best, bestDistance
end

State.LilyOps.tick = function()
    local ops = State.LilyOps
    if not State.Flags.AutoLily then
        ops.Status = "Off"
        return
    end
    local lily = ops.nearest()
    if not lily then
        ops.Status = "No Spider Lily found | collected " .. ops.Collected
        return
    end
    ops.Tried[lily] = os.clock()
    local position = lily:GetPivot().Position
    local _, _, startRoot = getCharacter()
    if startRoot and (startRoot.Position - position).Magnitude > (State.TravelOps.safe() and 5 or 60) then
        ops.Status = "Travelling to a Spider Lily"
        local okTravel = manualTeleportToPosition(position, 3, "Spider Lily")
        if not okTravel then
            ops.Status = "Could not reach the Spider Lily"
            return
        end
    end
    ops.Tried[lily] = os.clock()
    pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, position, 3)
    local deadline = os.clock() + 2.5
    while os.clock() < deadline and lily.Parent do
        local _, _, root = getCharacter()
        if not root then break end
        local lilyStand = position + Vector3.new(0, 3, 0)
        if not State.TravelOps.safe() or (root.Position - lilyStand).Magnitude <= 6 then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CFrame.new(lilyStand)
        end
        local prompt = lily:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            prompt.HoldDuration = 0
            prompt.RequiresLineOfSight = false
            prompt.MaxActivationDistance = 30
            firePrompt(prompt)
        end
        task.wait(0.15)
    end
    if not lily.Parent then
        ops.Collected = ops.Collected + 1
    end
    ops.Status = "Collected " .. ops.Collected .. " Spider Lilies"
end

State.JoinOps = State.JoinOps or { Status = "Idle" }

State.JoinOps.teleporter = function()
    local cam = ReplicatedStorage:FindFirstChild("CAM")
    local client = cam and cam:FindFirstChild("Client")
    local modules = client and client:FindFirstChild("Modules")
    local ok, teleporter = pcall(require, modules and modules:FindFirstChild("Teleporter"))
    return ok and type(teleporter) == "table" and teleporter or nil
end

State.JoinOps.request = function(settings)
    local teleporter = State.JoinOps.teleporter()
    if not teleporter or type(teleporter.Request) ~= "function" then return false, "Teleporter not found" end
    local ok, success, message = pcall(teleporter.Request, settings)
    if not ok then return false, tostring(success) end
    return success == true, tostring(message or "")
end

State.JoinOps.privateServer = function(owner)
    owner = trim(owner or "")
    if owner == "" then return false, "Enter the owner's username" end
    local ok, message = State.JoinOps.request({ placeId = game.PlaceId, privateOwner = owner })
    if ok then return true, "Joining " .. owner .. "'s private server" end
    local okId, userId = pcall(Players.GetUserIdFromNameAsync, Players, owner)
    if okId and userId then
        local okSecond, secondMessage = State.JoinOps.request({ placeId = game.PlaceId, privateOwner = userId })
        if okSecond then return true, "Joining " .. owner .. "'s private server" end
        message = secondMessage
    end
    return false, "Private server: " .. tostring(message)
end

State.JoinOps.follow = function(name)
    name = trim(name or "")
    if name == "" then return false, "Enter a username" end
    local ok, message = State.JoinOps.request({ followName = name })
    return ok, ok and ("Following " .. name) or ("Follow: " .. tostring(message))
end

State.StuckOps = State.StuckOps or { Tries = 0, MovedAt = 0, LastTick = 0, Status = "Idle" }

State.StuckOps.inGround = function(position)
    local region = Region3.new(position - Vector3.new(1, 1, 1), position + Vector3.new(1, 1, 1)):ExpandToGrid(4)
    local ok, materials, occupancies = pcall(workspace.Terrain.ReadVoxels, workspace.Terrain, region, 4)
    if not ok or not materials or not materials[1] or not materials[1][1] then return false end
    local material = materials[1][1][1]
    local occupancy = occupancies[1][1][1]
    if not occupancy or occupancy < 0.95 or material == Enum.Material.Water or material == Enum.Material.Air then
        return false
    end
    local surface = State.VoidOps.surfaceAt(position)
    return surface ~= nil and surface.Y > position.Y + 2
end

State.StuckOps.tick = function()
    local ops = State.StuckOps
    local now = os.clock()
    if now - ops.LastTick < 1 then return end
    ops.LastTick = now
    local flags = State.Flags
    local farmFlags = flags.AutoFarm or flags.AutoBoss or flags.AutoQuest or flags.PlayerFarm
    local farming = farmFlags and (State.FarmPlanTarget ~= nil or State.TweenOps.Connection ~= nil)
    local active = farming or State.WalkOps.Active
    local _, hum, root = getCharacter()
    if (farmFlags or active) and hum and root and hum.Health > 0 and not State.VoidOps.Rising
        and State.StuckOps.inGround(root.Position + Vector3.new(0, 2, 0)) then
        ops.Status = "Stuck in the ground - climbing out"
        task.spawn(State.VoidOps.rise, root.Position)
        ops.Last = nil
        return
    end
    if not active or not hum or not root or hum.Health <= 0 or State.VoidOps.Rising or State.KickGuard.paused() then
        ops.Last = nil
        ops.Tries = 0
        ops.Status = active and "Waiting" or "Idle"
        return
    end
    local position = root.Position
    if State.StuckOps.inGround(position + Vector3.new(0, 2, 0)) then
        ops.Status = "Stuck in the ground - climbing out"
        task.spawn(State.VoidOps.rise, position)
        ops.Last = nil
        return
    end
    if not ops.Last or (position - ops.Last).Magnitude > 4 then
        ops.Last = position
        ops.MovedAt = now
        ops.Tries = 0
        ops.Status = "Moving"
        return
    end
    if now - (State.SmartFarmHitAt or 0) < 4 then
        ops.MovedAt = now
        ops.Tries = 0
        ops.Status = "Fighting"
        return
    end
    if now - ops.MovedAt < 6 then return end
    ops.MovedAt = now
    ops.Tries = ops.Tries + 1
    ops.Status = "Stuck - recovery step " .. ops.Tries
    local side = root.CFrame.RightVector * (ops.Tries % 2 == 0 and -1 or 1)
    if ops.Tries == 1 then
        pcall(hum.ChangeState, hum, Enum.HumanoidStateType.Jumping)
        hum:MoveTo(position + side * 14 + root.CFrame.LookVector * 6)
    elseif ops.Tries == 2 then
        State.FarmPlannerForce = true
        if State.WalkOps.Active and State.WalkOps.Target then
            local target = State.WalkOps.Target
            State.WalkOps.finish()
            State.WalkOps.start(target)
        end
        pcall(hum.ChangeState, hum, Enum.HumanoidStateType.Jumping)
        hum:MoveTo(position - side * 18)
    elseif ops.Tries == 3 then
        local surface = State.VoidOps.surfaceAt(position)
        if surface and surface.Y > position.Y + 4 then
            task.spawn(State.VoidOps.rise, position)
        else
            if State.TravelOps.safe() then
                State.WalkOps.finish()
                State.TweenOps.glide(root.CFrame + Vector3.new(0, 8, 0) + side * 8)
            else
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = root.CFrame + Vector3.new(0, 8, 0) + side * 8
            end
        end
    else
        ops.Tries = 0
        State.FarmPlanTarget = nil
        State.FarmPlannerForce = true
        State.FarmPlannerLastTick = 0
        if State.WalkOps.Active then State.WalkOps.finish() end
        ops.Status = "Stuck - re-planning the route"
    end
end

State.SpawnOps = State.SpawnOps or {}

State.SpawnOps.crystals = function()
    local list = {}
    local debree = workspace:FindFirstChild("Debree")
    local regions = debree and debree:FindFirstChild("Regions")
    for _, region in ipairs(regions and regions:GetChildren() or {}) do
        for _, child in ipairs(region:GetChildren()) do
            if child:IsA("Model") and string.find(child.Name, "SpawnCrystal", 1, true) then
                table.insert(list, { Name = tostring(child:GetAttribute("SpawnArea") or region.Name), Model = child })
            end
        end
    end
    table.sort(list, function(a, b) return a.Name < b.Name end)
    return list
end

State.SpawnOps.names = function()
    local names = {}
    for _, entry in ipairs(State.SpawnOps.crystals()) do
        table.insert(names, entry.Name)
    end
    return names
end

State.SpawnOps.current = function()
    local playerService = ReplicatedStorage:FindFirstChild("Player_Service")
    local data = playerService and playerService:FindFirstChild("Data")
    local mine = data and data:FindFirstChild(LocalPlayer.Name)
    local slots = mine and mine:FindFirstChild("slots")
    local equipped = mine and mine:FindFirstChild("slotEquipped")
    local slot = slots and slots:FindFirstChild("Slot" .. tostring(equipped and equipped.Value or 1))
    local spawn = slot and slot:FindFirstChild("Spawn")
    local value = spawn and spawn:FindFirstChild("Equipped")
    return value and tostring(value.Value) or "?"
end

State.SpawnOps.set = function(name)
    local entry
    for _, crystal in ipairs(State.SpawnOps.crystals()) do
        if crystal.Name == name then entry = crystal break end
    end
    if not entry then return false, "Unknown spawn crystal" end
    local _, hum, root = getCharacter()
    if not hum or not root then return false, "Character not ready" end
    local pivot = entry.Model:GetPivot()
    pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, pivot.Position, 5)
    local prompt = entry.Model:FindFirstChildWhichIsA("ProximityPrompt", true)
    local wanted = prompt and prompt.Name or name
    if State.SpawnOps.current() == wanted then return true, "Spawn already set to " .. wanted end

    local back = root.CFrame
    local stand = CFrame.new(pivot.Position + Vector3.new(0, 4, 0))
    if State.TravelOps.safe() and (root.Position - stand.Position).Magnitude > 4 then
        manualTeleportToPosition(stand.Position, 0, name)
    end
    local deadline = os.clock() + 3
    local fired = 0
    while os.clock() < deadline do
        local _, _, r = getCharacter()
        if not r then break end
        if not State.TravelOps.safe() or (r.Position - stand.Position).Magnitude <= 6 then
            r.AssemblyLinearVelocity = Vector3.zero
            r.CFrame = stand
        end
        prompt = prompt and prompt.Parent and prompt or entry.Model:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            wanted = prompt.Name
            prompt.HoldDuration = 0
            prompt.MaxActivationDistance = 50
            prompt.RequiresLineOfSight = false
            if fireproximityprompt then
                pcall(fireproximityprompt, prompt, 1, true)
            else
                pcall(prompt.InputHoldBegin, prompt)
                pcall(prompt.InputHoldEnd, prompt)
            end
            fired = fired + 1
        end
        if State.SpawnOps.current() == wanted then break end
        task.wait(0.1)
    end
    if State.SpawnOps.ReturnBack then
        local _, _, r = getCharacter()
        if r and State.TravelOps.safe() then
            manualTeleportToPosition(back.Position, 0, "previous spot")
        elseif r then
            r.CFrame = back
        end
    end
    if State.SpawnOps.current() == wanted then
        return true, "Spawn set to " .. wanted
    end
    if fired == 0 then return false, "Crystal prompt did not load" end
    return false, "Game did not accept the crystal (spawn is " .. State.SpawnOps.current() .. ")"
end

State.WalkOps = State.WalkOps or {}

State.WalkOps.giveUp = function()
    local walk = State.WalkOps
    if walk.Target then
        walk.Blocked = walk.Blocked or {}
        table.insert(walk.Blocked, { Position = walk.Target.Position, Until = os.clock() + 60 })
        State.ManualTeleportStatus = "Route blocked - skipping it for 60s"
    end
    walk.finish()
end

State.WalkOps.finish = function()
    local walk = State.WalkOps
    if not walk.Active then return end
    walk.Active = false
    walk.Target = nil
    walk.Path = nil
    walk.PhaseUntil = nil
    walk.GlideLast = nil
    local _, hum, root = getCharacter()
    if hum and root then
        pcall(hum.MoveTo, hum, root.Position)
    end
    if walk.SprintedByUs and not State.Flags.SpeedLock then
        State.SprintOps.sprint(false)
    end
    walk.SprintedByUs = false
    if walk.JumpEnabledByUs then
        walk.JumpEnabledByUs = false
        walk.setToggle("InfiniteJump", false)
    end
end

State.WalkOps.setToggle = function(idx, value)
    State.Flags[idx] = value
end

State.WalkOps.start = function(targetCF)
    local walk = State.WalkOps
    local now = os.clock()
    if State.KickGuard.paused() then return false end
    walk.Blocked = walk.Blocked or {}
    for index = #walk.Blocked, 1, -1 do
        local entry = walk.Blocked[index]
        if now >= entry.Until then
            table.remove(walk.Blocked, index)
        elseif (entry.Position - targetCF.Position).Magnitude < 15 then
            return false
        end
    end
    State.HoverOps.release()
    walk.Target = targetCF
    walk.UpdatedAt = now
    local _, _, startRoot = getCharacter()
    local startDistance = startRoot and (startRoot.Position - targetCF.Position).Magnitude or 0
    walk.Window = math.max(3, startDistance / 20 + 2)
    if walk.Active then return true end
    walk.Session = (walk.Session or 0) + 1
    walk.PhaseCount = 0
    walk.Active = true
    walk.StartedAt = now
    walk.StuckCount = 0
    walk.LastCheckAt = now
    walk.LastCheckPos = nil
    walk.SafePos = nil
    walk.SafeAt = 0
    walk.LastDashAt = 0
    walk.LastJumpAt = 0
    walk.LastMoveAt = 0
    walk.SprintedByUs = State.SprintOps.Sprinting ~= true
    State.SprintOps.sprint(true)
    walk.JumpEnabledByUs = State.Flags.InfiniteJump ~= true
    if walk.JumpEnabledByUs then walk.setToggle("InfiniteJump", true) end
    if State.Flags.AntiVoid ~= true then walk.setToggle("AntiVoid", true) end
    return true
end

State.WalkOps.dash = function(direction)
    local camera = workspace.CurrentCamera
    if not camera or direction.Magnitude < 0.1 then return end
    local origin = camera.CFrame.Position
    camera.CFrame = CFrame.lookAt(origin, origin + direction.Unit)
    local ok, handler = pcall(require, ReplicatedStorage.CAM.Client.Modules.GamePlay.Dash_Handler)
    if ok and type(handler) == "table" and type(handler.Perform) == "function" then
        pcall(handler.Perform, "W")
    end
end

State.WalkOps.steer = function(root, direction, remaining)
    local walk = State.WalkOps
    if remaining <= 12 then
        return direction
    end
    local now = os.clock()
    if walk.SteerAt and now - walk.SteerAt < 0.1 and walk.SteerFrom == direction then
        return walk.SteerResult
    end
    walk.SteerAt = now
    walk.SteerFrom = direction
    walk.SteerResult = walk.computeSteer(root, direction)
    return walk.SteerResult
end

State.WalkOps.computeSteer = function(root, direction)
    local walk = State.WalkOps
    local params = State.VoidOps.params()
    local origin = root.Position
    if not workspace:Raycast(origin, direction * 8, params) then
        return direction
    end
    if not workspace:Raycast(origin + Vector3.new(0, 4, 0), direction * 8, params) then
        return direction
    end
    local side = walk.SteerSide or 1
    for _, degrees in ipairs({ 40, 80, 120 }) do
        for _, sign in ipairs({ side, -side }) do
            local candidate = CFrame.Angles(0, math.rad(degrees * sign), 0):VectorToWorldSpace(direction)
            if not workspace:Raycast(origin + Vector3.new(0, 4, 0), candidate * 8, params) then
                walk.SteerSide = sign
                return candidate
            end
        end
    end
    return direction
end

State.WalkOps.requestPath = function(goal)
    local walk = State.WalkOps
    if walk.PathBusy then return end
    walk.PathBusy = true
    local session = walk.Session
    task.spawn(function()
        pcall(function()
            local _, _, root = getCharacter()
            if not root or not walk.Active then return end
            local path = PathfindingService:CreatePath({
                AgentRadius = 2.5,
                AgentHeight = 5,
                AgentCanJump = true,
                WaypointSpacing = 8,
            })
            path:ComputeAsync(root.Position, goal)
            if walk.Active and walk.Session == session and path.Status == Enum.PathStatus.Success then
                walk.Path = path:GetWaypoints()
                walk.PathIndex = 2
                walk.PathAt = os.clock()
            end
        end)
        walk.PathBusy = false
    end)
end

State.WalkOps.step = function()
    local walk = State.WalkOps
    if not walk.Active then return end
    local now = os.clock()
    local target = walk.Target
    local _, hum, root = getCharacter()
    if State.Destroyed or not target or not hum or not root or hum.Health <= 0
        or now - walk.UpdatedAt > (walk.Window or 3) or now - walk.StartedAt > Config.WalkTimeout then
        walk.finish()
        return
    end

    if State.VoidOps.Rising then return end

    local goal = target.Position
    local offset = goal - root.Position
    local flat = Vector3.new(offset.X, 0, offset.Z)

    if flat.Magnitude <= Config.WalkArriveRadius and math.abs(offset.Y) <= 10 then
        if offset.Magnitude <= 2.5 then
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = target
            end)
            walk.finish()
            return
        end
        local stepDt = math.min(now - (walk.LastStepAt or now), 0.1)
        walk.LastStepAt = now
        State.TweenOps.stepToward(walk, root, goal, 36, stepDt, target.Rotation)
        return
    end

    if hum.FloorMaterial ~= Enum.Material.Air and now - walk.SafeAt >= 0.5 then
        walk.SafePos = root.Position
        walk.SafeAt = now
    end
    if flat.Magnitude <= Config.WalkArriveRadius + 4 and offset.Y > 30 then
        task.spawn(State.VoidOps.rise, goal)
        walk.finish()
        return
    end

    if walk.SafePos and root.Position.Y < math.min(walk.SafePos.Y, goal.Y) - Config.WalkVoidDrop then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            if State.TravelOps.safe() then
                State.VoidOps.platform(root.Position - Vector3.new(0, 4, 0))
            else
                root.CFrame = CFrame.new(walk.SafePos + Vector3.new(0, 5, 0))
            end
        end)
        if State.TravelOps.safe() then
            walk.SafePos = root.Position
            walk.SafeAt = now
        else
            walk.StuckCount = walk.StuckCount + 1
        end
        return
    end

    local dt = math.min(now - (walk.LastStepAt or now), 0.1)
    walk.LastStepAt = now

    if walk.PhaseUntil and now < walk.PhaseUntil then
        local phaseOffset = goal - root.Position
        if phaseOffset.Magnitude > 1 then
            pcall(applyNoclip)
            State.TweenOps.stepToward(walk, root, goal, 36, dt, root.CFrame.Rotation)
        end
        return
    end

    if walk.PhaseUntil then
        walk.PhaseUntil = nil
        pcall(function() root.AssemblyLinearVelocity = Vector3.zero end)
    end

    local aim = goal
    if walk.Path then
        if now - walk.PathAt > 25 then
            walk.Path = nil
        else
            local waypoint = walk.Path[walk.PathIndex]
            while waypoint and Vector3.new(waypoint.Position.X - root.Position.X, 0, waypoint.Position.Z - root.Position.Z).Magnitude < 4 do
                if waypoint.Action == Enum.PathWaypointAction.Jump then
                    pcall(hum.ChangeState, hum, Enum.HumanoidStateType.Jumping)
                end
                walk.PathIndex = walk.PathIndex + 1
                waypoint = walk.Path[walk.PathIndex]
            end
            if waypoint then aim = waypoint.Position else walk.Path = nil end
        end
    end

    local aimFlat = Vector3.new(aim.X - root.Position.X, 0, aim.Z - root.Position.Z)
    if aimFlat.Magnitude > 0.1 then
        local steered = walk.steer(root, aimFlat.Unit, aimFlat.Magnitude)
        if steered ~= aimFlat.Unit then
            aim = root.Position + steered * 20
        end
    end

    if now - walk.LastMoveAt >= 0.15 then
        walk.LastMoveAt = now
        hum:MoveTo(aim)
    end

    if flat.Magnitude > 2 and now - walk.LastJumpAt >= 0.2 then
        local blocked = workspace:Raycast(root.Position, flat.Unit * 7, State.VoidOps.params())
        if blocked and blocked.Distance < flat.Magnitude - 3 then
            walk.LastJumpAt = now
            pcall(hum.ChangeState, hum, Enum.HumanoidStateType.Jumping)
            local velocity = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(velocity.X, 38, velocity.Z)
        end
    end

    local needsHeight = offset.Y > 4 or walk.StuckCount > 0
    if needsHeight and now - walk.LastJumpAt >= 0.35 then
        walk.LastJumpAt = now
        pcall(hum.ChangeState, hum, Enum.HumanoidStateType.Jumping)
    end

    if flat.Magnitude > 25 and now - walk.LastDashAt >= Config.WalkDashInterval then
        walk.LastDashAt = now
        walk.dash(flat)
    end

    if now - walk.LastCheckAt >= Config.WalkStuckCheck then
        local moved = walk.LastCheckPos and (root.Position - walk.LastCheckPos).Magnitude or math.huge
        walk.LastCheckAt = now
        walk.LastCheckPos = root.Position
        if moved < 4 then
            walk.StuckCount = walk.StuckCount + 1
            if walk.StuckCount >= 16 then
                walk.giveUp()
                return
            end
            if walk.StuckCount == 3 and not walk.Path then
                walk.requestPath(goal)
            elseif walk.StuckCount >= 5 then
                walk.PhaseCount = (walk.PhaseCount or 0) + 1
                if walk.PhaseCount > 5 then
                    walk.giveUp()
                    return
                end
                walk.StuckCount = 3
                walk.PhaseUntil = now + 1.5
                walk.Path = nil
                walk.LastCheckPos = nil
                walk.LastCheckAt = now + 1.5
                return
            end
            walk.dash(flat)
        elseif walk.StuckCount > 0 then
            walk.StuckCount = math.max(0, walk.StuckCount - 1)
        end
    end
end

State.VisualOps = State.VisualOps or {
    Saved = {},
    LightSaved = nil,
    EffectSaved = {},
    QualitySaved = nil,
    LastTick = 0,
}

State.VisualOps.ManagedSettings = {
    "ScreenShake", "Particles", "ParticlesMine", "ParticlesOthers", "ParticlesAllies", "Shadows", "Materials",
}

State.VisualOps.settingsFolder = function()
    local playerService = ReplicatedStorage:FindFirstChild("Player_Service")
    local data = playerService and playerService:FindFirstChild("Data")
    local mine = data and data:FindFirstChild(LocalPlayer.Name)
    local settings = mine and mine:FindFirstChild("Settings")
    return settings and settings:FindFirstChild("Performance")
end

State.VisualOps.applySettings = function()
    local ops = State.VisualOps
    local flags = State.Flags
    local folder = ops.settingsFolder()
    if not folder then return end
    local desired = {}
    if flags.NoCameraShake then
        desired.ScreenShake = 0
    end
    if flags.NoBreathingVfx or flags.UltraFpsBoost then
        desired.ParticlesMine = 0
        desired.ParticlesOthers = 0
        desired.ParticlesAllies = 0
    end
    if flags.UltraFpsBoost then
        desired.Particles = 0
        desired.Shadows = false
        desired.Materials = false
    end
    for _, name in ipairs(ops.ManagedSettings) do
        local entry = folder:FindFirstChild(name)
        if entry then
            local want = desired[name]
            if want ~= nil then
                if ops.Saved[name] == nil then ops.Saved[name] = entry.Value end
                if entry.Value ~= want then entry.Value = want end
            elseif ops.Saved[name] ~= nil then
                entry.Value = ops.Saved[name]
                ops.Saved[name] = nil
            end
        end
    end
end

State.VisualOps.applyLighting = function()
    local ops = State.VisualOps
    local lighting = game:GetService("Lighting")
    local wantBright = State.Flags.FullBright == true
    local wantBoost = State.Flags.UltraFpsBoost == true

    if wantBright then
        if not ops.LightSaved then
            ops.LightSaved = {
                Brightness = lighting.Brightness,
                Ambient = lighting.Ambient,
                OutdoorAmbient = lighting.OutdoorAmbient,
                FogEnd = lighting.FogEnd,
                FogStart = lighting.FogStart,
            }
        end
        lighting.Brightness = 3
        lighting.Ambient = Color3.fromRGB(190, 190, 190)
        lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
        lighting.FogStart = 0
        lighting.FogEnd = 1000000
    elseif ops.LightSaved then
        for property, value in pairs(ops.LightSaved) do
            pcall(function() lighting[property] = value end)
        end
        ops.LightSaved = nil
    end

    for _, effect in ipairs(lighting:GetChildren()) do
        local isAtmosphere = effect:IsA("Atmosphere")
        if isAtmosphere or effect:IsA("BloomEffect") or effect:IsA("SunRaysEffect")
            or effect:IsA("DepthOfFieldEffect") or effect:IsA("BlurEffect") then
            if wantBoost then
                if ops.EffectSaved[effect] == nil then
                    ops.EffectSaved[effect] = isAtmosphere and effect.Density or effect.Enabled
                end
                if isAtmosphere then
                    effect.Density = 0
                else
                    effect.Enabled = false
                end
            elseif ops.EffectSaved[effect] ~= nil then
                if isAtmosphere then
                    effect.Density = ops.EffectSaved[effect]
                else
                    effect.Enabled = ops.EffectSaved[effect]
                end
                ops.EffectSaved[effect] = nil
            end
        end
    end

    if wantBoost then
        if ops.QualitySaved == nil then
            ops.QualitySaved = settings().Rendering.QualityLevel
        end
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    elseif ops.QualitySaved ~= nil then
        pcall(function() settings().Rendering.QualityLevel = ops.QualitySaved end)
        ops.QualitySaved = nil
    end
end

State.VisualOps.apply = function()
    pcall(State.VisualOps.applySettings)
    pcall(State.VisualOps.applyLighting)
end

State.VisualOps.tick = function()
    local ops = State.VisualOps
    local now = os.clock()
    if now - ops.LastTick < 1 then return end
    ops.LastTick = now
    if State.Flags.NoCameraShake or State.Flags.NoBreathingVfx or State.Flags.UltraFpsBoost then
        pcall(ops.applySettings)
    end
    if State.Flags.FullBright or State.Flags.UltraFpsBoost then
        pcall(ops.applyLighting)
    end
end

State.AnimOps = State.AnimOps or { Muted = setmetatable({}, { __mode = "k" }) }

State.AnimOps.mute = function(animator)
    local ops = State.AnimOps
    if ops.Muted[animator] then return end
    ops.Muted[animator] = animator.AnimationPlayed:Connect(function(animTrack)
        if not State.Flags.DisableAnimations then return end
        local character = LocalPlayer.Character
        if character and animator:IsDescendantOf(character) then return end
        animTrack:Stop()
    end)
end

State.AnimOps.scan = function()
    for _, descendant in ipairs(workspace:GetDescendants()) do
        if descendant:IsA("Animator") then
            State.AnimOps.mute(descendant)
        end
    end
end

State.AnimOps.clear = function()
    for animator, connection in pairs(State.AnimOps.Muted) do
        safeDisconnect(connection)
        State.AnimOps.Muted[animator] = nil
    end
end

State.DefenseOps = State.DefenseOps or { LastPresetAt = 0 }

State.DefenseOps.tick = function()
    local ops = State.DefenseOps
    local flags = State.Flags
    local now = os.clock()

    if flags.AntiKnockback then
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local mover = root and root:FindFirstChild("combat_knockback")
        while mover do
            mover:Destroy()
            mover = root:FindFirstChild("combat_knockback")
        end
    end

    if now - ops.LastPresetAt < 0.5 then return end
    ops.LastPresetAt = now

    local playerService = ReplicatedStorage:FindFirstChild("Player_Service")
    local values = playerService and playerService:FindFirstChild("Values")
    local mine = values and values:FindFirstChild(LocalPlayer.Name)
    if mine then
        local guard = ops.RagdollGuard
        if flags.AntiRagdoll then
            if not guard or guard.Parent ~= mine then
                guard = Instance.new("BoolValue")
                guard.Name = "noragdoll"
                guard.Parent = mine
                ops.RagdollGuard = guard
            end
        elseif guard then
            guard:Destroy()
            ops.RagdollGuard = nil
        end
    end

    if flags.NoAttackSlowdown or ops.SlowSaved ~= nil then
        local okPresets, presets = pcall(require, ReplicatedStorage.CAM.Global.Combat_presets)
        if okPresets and type(presets) == "table" then
            if flags.NoAttackSlowdown then
                if ops.SlowSaved == nil then ops.SlowSaved = presets.slow_walk_duration end
                presets.slow_walk_duration = 0
            else
                presets.slow_walk_duration = ops.SlowSaved
                ops.SlowSaved = nil
            end
        end
    end
end

State.StaffOps = State.StaffOps or {
    GroupId = 12851171,
    Cache = {},
    Words = {
        "mod", "admin", "dev", "owner", "staff", "manager", "helper", "founder", "lead", "head",
        "builder", "scripter", "content", "support", "tester", "community", "trial", "director",
    },
    Status = "Idle",
}

State.StaffOps.check = function(player)
    local ops = State.StaffOps
    local cached = ops.Cache[player.UserId]
    if cached and os.clock() - cached.At < 120 then
        return cached.Staff, cached.Role
    end
    local okRole, role = pcall(player.GetRoleInGroup, player, ops.GroupId)
    local okRank, rank = pcall(player.GetRankInGroup, player, ops.GroupId)
    local staff = false
    if okRole and okRank and rank > 0 then
        local low = lower(tostring(role))
        for _, word in ipairs(ops.Words) do
            if string.find(low, word, 1, true) then
                staff = true
                break
            end
        end
        if rank >= 200 then staff = true end
    end
    ops.Cache[player.UserId] = { At = os.clock(), Staff = staff, Role = okRole and tostring(role) or "?" }
    return staff, okRole and tostring(role) or "?"
end

State.StaffOps.scan = function()
    local ops = State.StaffOps
    if not State.Flags.StaffDetector then
        ops.Status = "Off"
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local staff, role = ops.check(player)
            if staff then
                ops.Status = "Staff here: " .. player.Name .. " (" .. tostring(role) .. ")"
                notify("Staff detected", player.Name .. " - " .. tostring(role), 8)
                if not State.ServerBusy and State.ServerOps and State.ServerOps.hop then
                    State.ServerOps.hop(State.ServerHopMode)
                end
                return
            end
        end
    end
    ops.Status = "No staff in this server"
end

State.TweenOps = State.TweenOps or {}
State.TweenOps.Window = 2

State.TweenOps.stop = function()
    local ops = State.TweenOps
    local wasRunning = ops.Connection ~= nil
    safeDisconnect(ops.Connection)
    ops.Connection = nil
    ops.Target = nil
    ops.LastSet = nil
    if wasRunning then
        local _, _, root = getCharacter()
        if root then
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end
end

State.TweenOps.Scale = 1
State.TweenOps.ScaleAt = 0
State.TweenOps.BlockedUntil = 0

State.TweenOps.speed = function()
    return math.clamp(tonumber(Config.TweenSpeed) or 38, 10, 40) * State.TweenOps.Scale
end

State.TweenOps.groundParams = function()
    local ops = State.TweenOps
    local character = LocalPlayer.Character
    if ops.GroundParams and ops.GroundParamsCharacter == character then
        return ops.GroundParams
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.RespectCanCollide = true
    local ignore = { character }
    local humanoids = workspace:FindFirstChild("Humanoids")
    if humanoids then table.insert(ignore, humanoids) end
    params.FilterDescendantsInstances = ignore
    ops.GroundParams = params
    ops.GroundParamsCharacter = character
    return params
end

State.TweenOps.indoors = function(position)
    return workspace:Raycast(position, Vector3.new(0, 15, 0), State.TweenOps.groundParams()) ~= nil
end

State.TweenOps.groundY = function(position, ceiling)
    local ops = State.TweenOps
    local key = math.floor(position.X / 4) .. ":" .. math.floor(position.Z / 4)
    local now = os.clock()
    if ops.GroundKey == key and now - (ops.GroundAt or 0) < 0.5 then
        return ops.GroundValue
    end
    local params = ops.groundParams()
    local value
    local localHit = workspace:Raycast(Vector3.new(position.X, position.Y + 4, position.Z), Vector3.new(0, -60, 0), params)
    if localHit and localHit.Position.Y > position.Y - 25 then
        value = localHit.Position.Y
    else
        local topHit = workspace:Raycast(Vector3.new(position.X, ceiling, position.Z), Vector3.new(0, -500, 0), params)
        value = topHit and topHit.Position.Y or nil
    end
    ops.GroundKey, ops.GroundAt, ops.GroundValue = key, now, value
    return value
end

State.TweenOps.carrot = function(base, goal, start)
    local offset = goal - base
    local flat = Vector3.new(offset.X, 0, offset.Z)
    if flat.Magnitude <= 25 then
        return goal
    end
    local ahead = base + flat.Unit * math.min(10, flat.Magnitude)
    if State.TweenOps.indoors(base) then
        return goal
    end
    start = start or base
    local total = Vector3.new(goal.X - start.X, 0, goal.Z - start.Z).Magnitude
    local left = Vector3.new(goal.X - ahead.X, 0, goal.Z - ahead.Z).Magnitude
    local progress = total > 0.1 and math.clamp(1 - left / total, 0, 1) or 1
    local lineY = start.Y + (goal.Y - start.Y) * progress
    local ground = State.TweenOps.groundY(ahead, math.max(base.Y, goal.Y) + 80)
    if not ground then
        return Vector3.new(ahead.X, lineY, ahead.Z)
    end
    return Vector3.new(ahead.X, math.max(ground + 3.5, lineY - 20), ahead.Z)
end

State.TweenOps.stepToward = function(holder, root, goal, speed, dt, rotation)
    local base = root.Position
    if holder.GlideLast and (root.Position - holder.GlideLast).Magnitude < 6 then
        base = holder.GlideLast
    end
    local offset = goal - base
    if offset.Magnitude <= 0.05 then
        holder.GlideLast = nil
        return
    end
    local direction = offset.Unit
    local nextPosition = base + direction * math.min(speed * dt, offset.Magnitude)
    pcall(State.TweenOps.apply, root, CFrame.new(nextPosition) * rotation, direction * speed)
    holder.GlideLast = nextPosition
end

State.TweenOps.apply = function(root, cf, velocity)
    root.CFrame = cf
    root.AssemblyLinearVelocity = velocity
    root.AssemblyAngularVelocity = Vector3.zero
end

State.TweenOps.step = function(dt)
    local ops = State.TweenOps
    local target = ops.Target
    local _, hum, root = getCharacter()
    if State.Destroyed or not target or not hum or not root or hum.Health <= 0
        or not State.TravelOps.safe() or State.Flags.Fly or State.WalkOps.Active
        or State.VoidOps.Rising then
        ops.stop()
        return
    end
    local now = os.clock()
    dt = math.min(dt, 0.1)
    if ops.LastRoot ~= root then
        ops.RouteStart = root.Position
        ops.LastRoot = root
        ops.LastSet = nil
        ops.ProgressAt = now
        ops.ProgressDistance = nil
    end
    if ops.LastSet and ops.LastDir and (root.Position - ops.LastSet):Dot(ops.LastDir) < -8 then
        ops.Scale = math.max(ops.Scale * 0.75, 0.4)
        ops.ScaleAt = now
        if ops.Scale <= 0.6 then
            ops.Scale = 1
            ops.BlockedUntil = now + 20
            ops.stop()
            State.WalkOps.start(target)
            return
        end
    elseif ops.Scale < 1 and now - ops.ScaleAt > 4 then
        ops.Scale = math.min(1, ops.Scale + dt * 0.1)
    end
    local base = root.Position
    if ops.LastSet and (root.Position - ops.LastSet).Magnitude < 6 then
        base = ops.LastSet
    end
    local offset = target.Position - base
    local distance = offset.Magnitude
    local speed = ops.speed()
    if now - ops.UpdatedAt > math.max(ops.Window, distance / speed + 1.5) then
        ops.stop()
        return
    end
    if not ops.ProgressDistance or distance < ops.ProgressDistance - speed * 0.4 then
        ops.ProgressDistance = distance
        ops.ProgressAt = now
    elseif now - ops.ProgressAt > 2 then
        local blockedTarget = target
        ops.BlockedUntil = now + 5
        ops.stop()
        State.WalkOps.start(blockedTarget)
        return
    end
    local stepLength = speed * dt
    if distance <= stepLength then
        pcall(ops.apply, root, target, Vector3.zero)
        ops.stop()
        return
    end
    if ops.RouteStart then
        local fromStart = Vector3.new(base.X - ops.RouteStart.X, 0, base.Z - ops.RouteStart.Z).Magnitude
        local routeLength = Vector3.new(target.Position.X - ops.RouteStart.X, 0, target.Position.Z - ops.RouteStart.Z).Magnitude
        if fromStart > routeLength + 20 or math.abs(base.Y - ops.RouteStart.Y) > math.max(60, routeLength) then
            ops.RouteStart = base
        end
    end
    local carrot = ops.carrot(base, target.Position, ops.RouteStart)
    local carrotOffset = carrot - base
    local direction = carrotOffset.Magnitude > 0.05 and carrotOffset.Unit or offset.Unit
    local nextPosition = base + direction * math.min(stepLength, math.max(carrotOffset.Magnitude, 0.05))
    pcall(ops.apply, root, CFrame.new(nextPosition) * target.Rotation, direction * speed)
    ops.LastSet = nextPosition
    ops.LastDir = direction
end

State.TweenOps.glide = function(targetCF)
    local ops = State.TweenOps
    if State.KickGuard.paused() then return false end
    State.HoverOps.release()
    local _, _, startRoot = getCharacter()
    if startRoot and (not ops.Target or not ops.Connection or (ops.Target.Position - targetCF.Position).Magnitude > 30) then
        ops.RouteStart = startRoot.Position
    end
    ops.Target = targetCF
    ops.UpdatedAt = os.clock()
    local _, _, root = getCharacter()
    local distance = root and (root.Position - targetCF.Position).Magnitude or 0
    ops.Window = math.max(2, distance / ops.speed() + 1.5)
    if not (ops.Connection and ops.Connection.Connected) then
        ops.LastSet = nil
        ops.ProgressDistance = nil
        ops.ProgressAt = os.clock()
        ops.Connection = RunService.Heartbeat:Connect(ops.step)
    end
    return true
end

State.TravelOps = State.TravelOps or {}
State.TravelOps.Mode = State.TravelOps.Mode or "Safe"

State.TravelOps.safe = function()
    return State.TravelOps.Mode ~= "Blink"
end

State.TravelOps.groundAt = function(position)
    local params = State.VoidOps.params()
    local hit = workspace:Raycast(position + Vector3.new(0, 5, 0), Vector3.new(0, -300, 0), params)
        or workspace:Raycast(position + Vector3.new(0, 40, 0), Vector3.new(0, -300, 0), params)
    return hit and hit.Position or nil
end

State.TravelOps.waitArrive = function(timeout)
    local deadline = os.clock() + (timeout or 8)
    while (State.TweenOps.Connection or State.WalkOps.Active) and os.clock() < deadline and not State.Destroyed do
        task.wait(0.1)
    end
end

State.HoverOps = State.HoverOps or {}

State.HoverOps.release = function()
    local ops = State.HoverOps
    if ops.Mover then
        pcall(function() ops.Mover:Destroy() end)
        ops.Mover = nil
    end
end

State.HoverOps.hold = function()
    local ops = State.HoverOps
    local _, _, root = getCharacter()
    if not root then
        ops.release()
        return
    end
    if ops.Mover and ops.Mover.Parent == root then return end
    ops.release()
    local mover = Instance.new("BodyVelocity")
    mover.Name = "Cryptic_Hover"
    mover.MaxForce = Vector3.new(0, math.huge, 0)
    mover.Velocity = Vector3.zero
    mover.Parent = root
    ops.Mover = mover
end

State.KickGuard = State.KickGuard or {}
State.KickGuard.Events = {}
State.KickGuard.PausedUntil = 0
State.KickGuard.IgnoreUntil = 0

State.KickGuard.paused = function()
    return os.clock() < State.KickGuard.PausedUntil
end

State.KickGuard.allowJump = function(seconds)
    State.KickGuard.IgnoreUntil = os.clock() + (seconds or 1)
end

State.KickGuard.report = function()
    local guard = State.KickGuard
    local now = os.clock()
    table.insert(guard.Events, now)
    while guard.Events[1] and now - guard.Events[1] > 60 do
        table.remove(guard.Events, 1)
    end
    if #guard.Events >= 3 and not guard.paused() then
        guard.PausedUntil = now + 20
        table.clear(guard.Events)
        State.TweenOps.stop()
        State.WalkOps.finish()
        notify("Kick guard", "The game pulled you back several times - pausing movement for 20s", 6)
    end
end

State.KickGuard.watch = function(dt)
    local guard = State.KickGuard
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        guard.LastPos = nil
        return
    end
    local position = root.Position
    if guard.LastCharacter ~= character or not guard.LastPos then
        guard.LastCharacter = character
        guard.LastPos = position
        return
    end
    local jump = (position - guard.LastPos).Magnitude - root.AssemblyLinearVelocity.Magnitude * math.min(dt or 0, 0.5)
    guard.LastPos = position
    local now = os.clock()
    local hum = character:FindFirstChildOfClass("Humanoid")
    local health = hum and hum.Health or 0
    if guard.LastHealth and health < guard.LastHealth - 0.5 then
        guard.HitAt = now
    end
    guard.LastHealth = health
    if root:FindFirstChild("combat_knockback") then
        guard.HitAt = now
    end
    local moving = State.TweenOps.Connection ~= nil or State.WalkOps.Active
    if moving and jump > 20 and State.TravelOps.safe() and now >= guard.IgnoreUntil
        and now - (guard.HitAt or 0) > 0.8 then
        guard.report()
    end
end

State.FlagOps = State.FlagOps or {}

State.FlagOps.status = function()
    local parts = {}
    local restricted = LocalPlayer:GetAttribute("Restricted")
    if type(restricted) == "string" and restricted ~= "" then
        table.insert(parts, "restricted from " .. restricted:gsub(",", ", "))
    end
    if LocalPlayer:GetAttribute("RankedVerified") == "Banned" then
        table.insert(parts, "ranked banned")
    end
    return #parts > 0, #parts > 0 and table.concat(parts, " | ") or "clean"
end

State.FlagOps.watch = function()
    local flagged, text = State.FlagOps.status()
    State.FlagOps.Flagged = flagged
    if flagged then
        notify("Account already flagged", "This account is " .. text .. ". Use Safe travel and avoid long AFK sessions.", 12)
    end
    local function changed()
        local nowFlagged, nowText = State.FlagOps.status()
        if nowFlagged and not State.FlagOps.Flagged then
            State.KickGuard.PausedUntil = os.clock() + 30
            State.TweenOps.stop()
            State.WalkOps.finish()
            notify("Account just got flagged", nowText .. " - movement paused for 30s", 12)
        end
        State.FlagOps.Flagged = nowFlagged
    end
    track(LocalPlayer:GetAttributeChangedSignal("Restricted"):Connect(changed))
    track(LocalPlayer:GetAttributeChangedSignal("RankedVerified"):Connect(changed))
end

function State.HorseOps.goTo(targetCF, markerPosition, label)
    local ops = State.HorseOps
    local _, _, root = getCharacter()
    if not root then
        return false
    end
    if State.KickGuard.paused() then
        State.HorseStatus = "Kick guard pause - waiting"
        return false
    end
    local safe = State.TravelOps.safe()
    if State.TravelOps.ShortcutBusy then
        return true
    end
    local now = os.clock()
    if safe and State.Flags.ShrineTravel ~= false and now >= (State.TravelOps.ShortcutRetryAt or 0)
        and (root.Position - targetCF.Position).Magnitude > 500 then
        State.TravelOps.ShortcutRetryAt = now + 30
        State.TravelOps.ShortcutBusy = true
        State.TweenOps.stop()
        State.WalkOps.finish()
        task.spawn(function()
            pcall(State.ShrineOps.shortcut, targetCF.Position)
            State.TravelOps.ShortcutBusy = false
        end)
        return true
    end
    if safe and not State.Flags.Fly and os.clock() >= State.TweenOps.BlockedUntil then
        State.WalkOps.finish()
        return State.TweenOps.glide(targetCF)
    end
    State.TweenOps.stop()
    if safe or State.Flags.WalkTravel ~= false or not State.Flags.HorseTeleport then
        local snapRange = safe and 2.5 or ops.ShortRange
        if (root.Position - targetCF.Position).Magnitude <= snapRange then
            State.WalkOps.finish()
            return pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                root.CFrame = targetCF
            end)
        end
        local started = State.WalkOps.start(targetCF)
        if not started then State.HorseStatus = "Route blocked - skipping it for now" end
        return started
    end
    if not ops.ridingRoot() then
        if (root.Position - targetCF.Position).Magnitude <= ops.ShortRange then
            return pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                root.CFrame = targetCF
            end)
        end
        if not ops.mount() then
            return false
        end
    end
    local horseRoot = ops.ridingRoot()
    if not horseRoot then
        return false
    end
    local seatOffset = root.Position - horseRoot.Position
    local horseCF = targetCF - seatOffset
    return pcall(function()
        horseRoot.AssemblyLinearVelocity = Vector3.zero
        horseRoot.AssemblyAngularVelocity = Vector3.zero
        horseRoot.CFrame = horseCF
    end)
end

State.GameOps = State.GameOps or {}
do
    local GameOps = State.GameOps
function GameOps.verifiedWorldPosition(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local root = modelRoot(inst)
        if root then return root.Position end
        local ok, pivot = pcall(inst.GetPivot, inst)
        if ok and pivot then return pivot.Position end
    end
    local part = inst:FindFirstChildWhichIsA("BasePart", true)
    return part and part.Position or nil
end

function GameOps.verifiedExactWorldObject(name)
    return workspace:FindFirstChild(name, true)
end

function GameOps.verifiedTeleportActivity(name)
    local ok, msg = teleportRegionByName(name)
    if ok then return true, msg end

    local obj = GameOps.verifiedExactWorldObject(name)
    local pos = GameOps.verifiedWorldPosition(obj)
    if not pos then
        obj, pos = manualWorldAnchorByName(name)
    end
    if pos then
        local okTp, method = manualTeleportToPosition(obj or pos, 5, name)
        if okTp then
            return true, name .. " | " .. tostring(method)
        end
    end
    return false, name .. " has no known go-to point"
end

function GameOps.verifiedNpcAction(name)
    local npc = findNPCByName(name, true)
    local pos = npc and GameOps.verifiedWorldPosition(npc) or nil

    if not pos and Native.Regions and type(Native.Regions.GetNpcSpawn) == "function" then
        local ok, result = pcall(Native.Regions.GetNpcSpawn, name)
        if ok then
            if typeof(result) == "Vector3" then pos = result end
            if typeof(result) == "CFrame" then pos = result.Position end
        end
    end

    if not pos then
        local exact = GameOps.verifiedExactWorldObject(name)
        pos = GameOps.verifiedWorldPosition(exact)
    end
    if not pos then
        local _, remembered = manualWorldAnchorByName(name)
        pos = remembered
    end
    if not pos then return false, name .. " not found/streamed" end

    local okTp, tpMethod = manualTeleportToPosition(pos, 4, name)
    if not okTp then
        return false, name .. " go-to failed: " .. tostring(tpMethod)
    end
    task.wait(0.30)

    npc = findNPCByName(name, true) or GameOps.verifiedExactWorldObject(name)
    if npc then
        local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt and prompt.Enabled then
            firePrompt(prompt)
            return true, name .. " interacted"
        end
    end
    return true, name .. " reached"
end

function GameOps.blackMarketInfo()
    local ok, result = pcall(function()
        local content = ReplicatedStorage:FindFirstChild("Ouwland")
        content = content and content:FindFirstChild("Content")
        local misc = content and content:FindFirstChild("Misc")
        local npcs = misc and misc:FindFirstChild("Npcs")
        local npcModule = npcs and npcs:FindFirstChild("Black Marketer")
        local cam = ReplicatedStorage:FindFirstChild("CAM")
        local global = cam and cam:FindFirstChild("Global")
        local subsets = global and global:FindFirstChild("Subsets")
        local gameplay = subsets and subsets:FindFirstChild("Gameplay")
        local timedModule = gameplay and gameplay:FindFirstChild("TimedVendor")
        if not npcModule or not timedModule then return nil end

        local npcData = require(npcModule)
        local timed = require(timedModule)
        local vendor = npcData.TimedVendor
        local state = timed.GetState(vendor)
        local spawnCount = #npcData.Spawns
        local index = timed.GetSpotIndex(vendor, state.Cycle, spawnCount)
        local nextIndex = timed.GetSpotIndex(vendor, state.Cycle + 1, spawnCount)

        local stockNames = {}
        local okStock, stock = pcall(timed.GetStock, vendor, state.Cycle)
        if okStock and type(stock) == "table" then
            for _, entry in ipairs(stock) do
                local entryName = type(entry) == "table" and entry.Name or entry
                if type(entryName) == "string" and entryName ~= "" then
                    table.insert(stockNames, entryName)
                end
            end
        end

        return {
            Active = state.Active,
            Cycle = state.Cycle,
            NextEdgeIn = state.NextEdgeIn,
            Index = index,
            Position = npcData.Spawns[index].Position,
            NextIndex = nextIndex,
            NextPosition = npcData.Spawns[nextIndex].Position,
            Stock = stockNames,
        }
    end)
    if ok then return result end
    return nil
end

function GameOps.blackMarketAllNames()
    local ok, result = pcall(function()
        local content = ReplicatedStorage:FindFirstChild("Ouwland")
        content = content and content:FindFirstChild("Content")
        local misc = content and content:FindFirstChild("Misc")
        local npcs = misc and misc:FindFirstChild("Npcs")
        local npcModule = npcs and npcs:FindFirstChild("Black Marketer")
        if not npcModule then return {} end

        local npcData = require(npcModule)
        local vendor = npcData.TimedVendor
        local names, seen = {}, {}
        local function add(entry)
            local entryName = type(entry) == "table" and entry.Name or entry
            if type(entryName) == "string" and entryName ~= "" and not seen[entryName] then
                seen[entryName] = true
                table.insert(names, entryName)
            end
        end
        for _, entry in ipairs(vendor.Stock or {}) do add(entry) end
        for _, entry in ipairs(vendor.Always or {}) do add(entry) end
        table.sort(names, function(a, b) return lower(a) < lower(b) end)
        return names
    end)
    if ok then return result end
    return {}
end

function GameOps.blackMarketText()
    local info = GameOps.blackMarketInfo()
    if not info then return "Black Market: data unavailable" end
    local minutes = math.max(1, math.ceil(info.NextEdgeIn / 60))
    if info.Active then
        return string.format("Black Market: IN TOWN for %d min (spot %d)", minutes, info.Index)
    end
    return string.format("Black Market: not in town, arrives in %d min (spot %d)", minutes, info.NextIndex)
end

function GameOps.teleportBlackMarket()
    local info = GameOps.blackMarketInfo()
    if not info then return false, "Black Market data unavailable" end
    if not info.Active then
        return false, string.format("Black Marketer is not in town - arrives in %d min", math.ceil(info.NextEdgeIn / 60))
    end

    local okTp, method = manualTeleportToPosition(info.Position, 4, "Black Marketer")
    if not okTp then
        return false, "Black Marketer go-to failed: " .. tostring(method)
    end
    task.wait(0.4)

    local npc = findNPCByName("Black Marketer", true) or GameOps.verifiedExactWorldObject("BlackMarketer")
    local prompt = npc and npc:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt and prompt.Enabled then
        firePrompt(prompt)
        return true, "Black Marketer interacted (spot " .. info.Index .. ")"
    end
    return true, string.format("Black Marketer spot %d reached, %d min left", info.Index, math.ceil(info.NextEdgeIn / 60))
end

function GameOps.blackMarketAutoBuyTick()
    if State.Flags.AutoBuyBlackMarket ~= true then return end

    local now = os.clock()
    if now - (State.LastBlackMarketBuy or 0) < Config.BlackMarketBuyDelay then return end

    local info = GameOps.blackMarketInfo()
    if not info then
        State.BlackMarketStatus = "Black Market data unavailable"
        return
    end
    if not info.Active then
        State.BlackMarketStatus = string.format("Not in town, arrives in %d min", math.ceil(info.NextEdgeIn / 60))
        return
    end

    if State.BlackMarketCycle ~= info.Cycle then
        State.BlackMarketCycle = info.Cycle
        State.BlackMarketAttempted = {}
    end

    if not next(State.BlackMarketSelected) then
        State.BlackMarketStatus = "No items selected"
        return
    end

    local target
    for _, name in ipairs(info.Stock or {}) do
        if State.BlackMarketSelected[name] and not State.BlackMarketAttempted[name] then
            target = name
            break
        end
    end
    if not target then
        State.BlackMarketStatus = "Nothing new to buy this visit"
        return
    end

    State.LastBlackMarketBuy = now
    State.BlackMarketAttempted[target] = true
    State.BlackMarketStatus = "Buying: " .. target
    setStatus(State.BlackMarketStatus)

    task.spawn(function()
        local ok, message = GameOps.teleportBlackMarket()
        if not ok then
            State.BlackMarketStatus = "Buy failed: " .. tostring(message)
            return
        end
        task.wait(0.35)
        signalToServer("PurchaseFromShop", target, 1)
        State.BlackMarketStatus = "Bought: " .. target
        setStatus(State.BlackMarketStatus)
    end)
end

function GameOps.winterZoneInfo()
    local _, _, root = getCharacter()
    if not root then return nil end
    local best, bestDist
    for _, region in ipairs(regionFolders()) do
        local anchor = regionAnchor(region)
        if anchor then
            local d = (root.Position - anchor.Position).Magnitude
            if not bestDist or d < bestDist then best, bestDist = region, d end
        end
    end
    if not best then return nil end
    return best.Name, bestDist
end

function GameOps.nearestCampfire()
    local _, _, root = getCharacter()
    if not root then return nil end
    local ok, tagged = pcall(CollectionService.GetTagged, CollectionService, "IceveilCampfire")
    if not ok or type(tagged) ~= "table" then return nil end
    local best, bestPos, bestDist
    for _, inst in ipairs(tagged) do
        local pos = GameOps.verifiedWorldPosition(inst)
        if pos then
            local d = (root.Position - pos).Magnitude
            if not bestDist or d < bestDist then best, bestPos, bestDist = inst, pos, d end
        end
    end
    return best, bestPos, bestDist
end

function GameOps.ensureWinterGuard()
    if State.WinterGuardHooked then return true end
    if type(hookmetamethod) ~= "function" or type(checkcaller) ~= "function"
        or type(getnamecallmethod) ~= "function" then
        return false
    end
    local ok, remote = pcall(function()
        local comm = ReplicatedStorage:FindFirstChild("Communication")
        local sac = comm and comm:FindFirstChild("ServerAndClient")
        local signals = sac and sac:FindFirstChild("Signals")
        local signalEvent = signals and signals:FindFirstChild("SignalEvent")
        return signalEvent and signalEvent:FindFirstChild("Event")
    end)
    if not ok or not remote then return false end

    local original
    local ranHook, hooked = pcall(hookmetamethod, remote, "__namecall", function(self, ...)
        if State.Flags.WinterImmunity == true and not checkcaller() and getnamecallmethod() == "FireServer" then
            local action = (...)
            if type(action) == "string" then
                local low = lower(action)
                if string.find(low, "freeze", 1, true) or string.find(low, "frostbite", 1, true)
                    or string.find(low, "hypothermia", 1, true) then
                    return nil
                end
            end
        end
        return original(self, ...)
    end)
    if not ranHook or type(hooked) ~= "function" then return false end
    original = hooked
    State.WinterGuardOriginal = { Object = remote, Original = hooked }
    State.WinterGuardHooked = true
    return true
end

function GameOps.winterImmunityTick()
    if State.Flags.WinterImmunity ~= true then return end
    GameOps.ensureWinterGuard()

    local now = os.clock()
    if now - (State.LastWinterImmunityCheck or 0) < Config.WinterImmunityCheckDelay then return end
    State.LastWinterImmunityCheck = now

    local regionName = GameOps.winterZoneInfo()
    if not regionName or not contains(regionName, "iceveil") then
        State.WinterImmunityStatus = "Not in a winter zone"
        return
    end

    local busy = State.Flags.AutoFarm == true or State.Flags.AutoBoss == true
        or State.Flags.AutoQuest == true or State.Flags.AutoFishing == true
    if busy then
        State.WinterImmunityStatus = "In " .. regionName .. " (other automation active)"
        return
    end

    local fire, firePos, dist = GameOps.nearestCampfire()
    if not fire or not firePos then
        State.WinterImmunityStatus = "In " .. regionName .. ", no campfire streamed nearby"
        return
    end

    if dist <= Config.WinterImmunityWarmRadius then
        State.WinterImmunityStatus = string.format("Warm near campfire (%.0f studs)", dist)
        return
    end

    local okTp, method = manualTeleportToPosition(firePos, 6, "IceveilCampfire")
    State.WinterImmunityStatus = okTp
        and ("Moved to campfire | " .. tostring(method))
        or ("Campfire go-to failed: " .. tostring(method))
end

function GameOps.autoSchematicsTick()
    if State.Flags.AutoSchematics ~= true then return end
    local now = os.clock()
    if now - (State.LastSchematicScan or 0) < Config.SchematicScanDelay then return end
    State.LastSchematicScan = now

    local _, _, root = getCharacter()
    if not root then return end

    local function schematicMatch(drop)
        if contains(drop.Name, "schematic") then return true end
        for _, attr in ipairs({ "DropItemId", "ItemId", "ItemName", "DropName", "LootId", "LootName" }) do
            local v = drop:GetAttribute(attr)
            if v ~= nil and contains(tostring(v), "schematic") then return true end
        end
        return false
    end

    local best, bestPrompt, bestPos, bestDist

    local okMounds, mounds = pcall(CollectionService.GetTagged, CollectionService, "ChestMound")
    if okMounds and type(mounds) == "table" then
        for _, inst in ipairs(mounds) do
            if inst and inst.Parent then
                local prompt = inst:FindFirstChildWhichIsA("ProximityPrompt", true)
                local pos = GameOps.verifiedWorldPosition(inst)
                if prompt and prompt.Enabled and pos then
                    local d = (root.Position - pos).Magnitude
                    if not bestDist or d < bestDist then
                        best, bestPrompt, bestPos, bestDist = inst, prompt, pos, d
                    end
                end
            end
        end
    end

    local okDrops, drops = pcall(CollectionService.GetTagged, CollectionService, "LootDrop")
    if okDrops and type(drops) == "table" then
        for _, drop in ipairs(drops) do
            if drop and drop.Parent and schematicMatch(drop) then
                local prompt = drop:FindFirstChildWhichIsA("ProximityPrompt", true)
                local pos = GameOps.verifiedWorldPosition(drop)
                if prompt and prompt.Enabled and pos then
                    local d = (root.Position - pos).Magnitude
                    if not bestDist or d < bestDist then
                        best, bestPrompt, bestPos, bestDist = drop, prompt, pos, d
                    end
                end
            end
        end
    end

    if not best then
        State.SchematicsStatus = "No schematic source nearby"
        return
    end

    if bestDist > 6 then
        manualTeleportToPosition(bestPos, 4, "Schematic")
        State.SchematicsStatus = "Moving to schematic source: " .. best.Name
        return
    end

    firePrompt(bestPrompt)
    State.SchematicsStatus = "Interacting: " .. best.Name
end

function GameOps.verifiedPlayerTools()
    local out, seen = {}, {}
    local function add(container)
        if not container then return end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and not seen[item] then
                seen[item]=true
                table.insert(out,item)
            end
        end
    end
    add(LocalPlayer.Character)
    add(LocalPlayer:FindFirstChildOfClass("Backpack"))
    return out
end

function GameOps.verifiedFindTool(query)
    query=lower(trim(query))
    if query=="" then return nil end
    local partial
    for _,tool in ipairs(GameOps.verifiedPlayerTools()) do
        local n=lower(tool.Name)
        if n==query then return tool end
        if not partial and string.find(n,query,1,true) then partial=tool end
    end
    return partial
end

function GameOps.verifiedEquipTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local character,hum=getCharacter()
    if not character or not hum then return false end
    if tool.Parent==character then return true end
    return pcall(function() hum:EquipTool(tool) end)
end

function GameOps.verifiedBestFishingRod()
    local best,bestScore
    for _,tool in ipairs(GameOps.verifiedPlayerTools()) do
        local n=lower(tool.Name)
        local score
        if n=="legendary fishing rod" then score=400
        elseif n=="rare fishing rod" then score=300
        elseif n=="fishing rod" then score=200
        elseif string.find(n,"fishing rod",1,true) then score=100 end
        if score and (not bestScore or score>bestScore) then
            best,bestScore=tool,score
        end
    end
    return best
end

function GameOps.verifiedFishingBite()
    return State.FishingBiteToken ~= nil or LocalPlayer:GetAttribute("FishingBite") == true
end

function GameOps.fishingLink()
    local listeners=Native.Portal and Native.Portal.CurrentListeners
    local link=type(listeners)=="table" and listeners.FishingRod or nil
    if type(link)=="table" and link.__Active then return link end
    return nil
end

function GameOps.fishingStopSolver()
    local solver=State.FishingSolver
    State.FishingSolver=nil
    if solver then
        pcall(function() solver.Connection:Disconnect() end)
        if solver.Pressed then solver.Press(false) end
    end
end

function GameOps.fishingFindMinigame()
    local misc=LocalPlayer:FindFirstChild("PlayerGui")
    misc=misc and misc:FindFirstChild("Misc")
    if not misc then return nil end
    for _,object in ipairs(misc:GetDescendants()) do
        if object.Name=="tracker" and object:IsA("Frame") then
            local canvas=object:FindFirstAncestorOfClass("CanvasGroup")
            local bar=canvas and canvas:FindFirstChild("Bar",true)
            if canvas and bar and bar:IsA("Frame") then return canvas,object,bar end
        end
    end
    return nil
end

function GameOps.fishingPlayMinigame(token)
    GameOps.fishingStopSolver()
    task.spawn(function()
        local deadline=os.clock()+4
        local canvas,tracker,bar
        while os.clock()<deadline and State.FishingBiteToken==token and not State.Destroyed do
            canvas,tracker,bar=GameOps.fishingFindMinigame()
            if canvas then break end
            task.wait(0.03)
        end
        if not canvas or State.FishingBiteToken~=token then return end
        local solver={Pressed=false}
        solver.Press=function(down)
            solver.Pressed=down
            local input={
                UserInputType=Enum.UserInputType.MouseButton1,
                UserInputState=down and Enum.UserInputState.Begin or Enum.UserInputState.End,
            }
            pcall(firesignal,down and canvas.InputBegan or canvas.InputEnded,input)
        end
        State.FishingSolver=solver
        State.FishingStatus="Playing fishing minigame"
        solver.Connection=RunService.RenderStepped:Connect(function()
            if State.Destroyed or State.Flags.AutoFishing~=true or not tracker.Parent or not bar.Parent then
                if State.FishingSolver==solver then State.FishingSolver=nil end
                solver.Connection:Disconnect()
                if solver.Pressed then solver.Press(false) end
                if State.FishingBiteToken==token then
                    State.FishingBiteToken=nil
                    State.FishingCatchWaitUntil=os.clock()+Config.FishingCatchWait
                    State.FishingStatus="Minigame done -> waiting for catch"
                end
                return
            end
            local trackerCenter=tracker.AbsolutePosition.Y+tracker.AbsoluteSize.Y/2
            local barCenter=bar.AbsolutePosition.Y+bar.AbsoluteSize.Y/2
            local wantDown=barCenter>trackerCenter
            if wantDown~=solver.Pressed then solver.Press(wantDown) end
        end)
    end)
end

function GameOps.fishingHookLink(link)
    if State.FishingHooked[link] then return end
    local original=link.Callback
    if type(original)~="function" then return end
    State.FishingHooked[link]=original
    link.Callback=function(kind,token,...)
        if kind=="Bite" and State.Flags.AutoFishing==true and not State.Destroyed then
            State.FishingBiteToken=token
            State.FishingStatus="Bite -> starting minigame"
            local results=table.pack(original(kind,token,...))
            GameOps.fishingPlayMinigame(token)
            return table.unpack(results,1,results.n)
        end
        if kind=="BiteCancel" or kind=="BiteMissed" then
            State.FishingBiteToken=nil
            GameOps.fishingStopSolver()
            if kind=="BiteMissed" then State.FishingStatus="Fish slipped away" end
        end
        return original(kind,token,...)
    end
end

function GameOps.fishingUnhookLinks()
    for link,original in pairs(State.FishingHooked) do
        if type(original)=="function" then link.Callback=original end
    end
    table.clear(State.FishingHooked)
    State.FishingBiteToken=nil
    GameOps.fishingStopSolver()
end

GameOps.FishingCastRadii={22,18,15,12,9,6,26}

function GameOps.fishingOpenWater(x,y,z,root,includeParams,excludeParams)
    local top=math.max(y,root.Position.Y)+50
    local origin=Vector3.new(x,top,z)
    local direction=Vector3.new(0,-(top-y+25),0)
    local hit=workspace:Raycast(origin,direction,includeParams)
    if not hit then return nil end
    local instance=hit.Instance
    local touchPart
    if instance.Name=="TouchPart" then
        touchPart=instance
    elseif instance.Name=="Texture" and instance.Parent then
        touchPart=instance.Parent:FindFirstChild("TouchPart")
    end
    if not touchPart or not CollectionService:HasTag(touchPart,"SwimParts") then return nil end
    local cover=workspace:Raycast(origin,direction,excludeParams)
    if cover and cover.Position.Y>hit.Position.Y then return nil end
    return hit.Position
end

function GameOps.fishingCastTarget()
    local character,_,root=getCharacter()
    if not character or not root then return nil end
    local parents={}
    for _,part in ipairs(CollectionService:GetTagged("SwimParts")) do
        table.insert(parents,part.Parent or part)
    end
    if #parents==0 then return nil end
    local includeParams=RaycastParams.new()
    includeParams.FilterType=Enum.RaycastFilterType.Include
    includeParams.FilterDescendantsInstances=parents
    includeParams.BruteForceAllSlow=true
    local excludeParams=RaycastParams.new()
    excludeParams.FilterType=Enum.RaycastFilterType.Exclude
    local excluded={character}
    local debree=workspace:FindFirstChild("Debree")
    if debree then table.insert(excluded,debree) end
    excludeParams.FilterDescendantsInstances=excluded

    local look=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
    look=look.Magnitude>0 and look.Unit or Vector3.new(0,0,1)
    for _,radius in ipairs(GameOps.FishingCastRadii) do
        local bestPoint,bestDot
        for step=0,15 do
            local angle=step/16*math.pi*2
            local direction=Vector3.new(math.cos(angle),0,math.sin(angle))
            local point=GameOps.fishingOpenWater(
                root.Position.X+direction.X*radius,
                root.Position.Y-5,
                root.Position.Z+direction.Z*radius,
                root,includeParams,excludeParams
            )
            local dot=direction:Dot(look)
            if point and (not bestDot or dot>bestDot) then bestPoint,bestDot=point,dot end
        end
        if bestPoint then return bestPoint end
    end
    return nil
end

function GameOps.fishingClick()
    local target=GameOps.fishingCastTarget()
    State.FishingNoWater=target==nil
    if not target then return false end
    if not signalToServer("Tool_Mouse","Down",target) then return false end
    task.wait(0.05)
    signalToServer("Tool_Mouse","Up",target)
    State.LastFishingAction=os.clock()
    return true
end

function GameOps.fishingLineOwned(model,character)
    local rope=model:FindFirstChild("FishingLine",true)
    local attachment=rope and rope:IsA("RopeConstraint") and rope.Attachment0 or nil
    return attachment~=nil and attachment:IsDescendantOf(character)
end

function GameOps.fishingBobber(character)
    local debree=workspace:FindFirstChild("Debree")
    if not debree then return nil end
    for _,child in ipairs(debree:GetChildren()) do
        if string.match(child.Name,"^FishingLine_%d+$") and GameOps.fishingLineOwned(child,character) then
            return child
        end
    end
    return nil
end

function GameOps.fishingNearestCatch(root)
    local debree=workspace:FindFirstChild("Debree")
    if not debree then return nil end
    local best,bestPrompt,bestDist
    for _,child in ipairs(debree:GetChildren()) do
        if string.match(child.Name,"^FishingCatch_%d+$") and (State.FishingSkippedCatches[child] or 0)<Config.FishingCollectTries then
            local prompt=child:FindFirstChildWhichIsA("ProximityPrompt",true)
            local part=prompt and prompt.Parent
            if prompt and prompt.Enabled and part and part:IsA("BasePart") then
                local dist=(part.Position-root.Position).Magnitude
                if dist<=25 and (not bestDist or dist<bestDist) then
                    best,bestPrompt,bestDist=child,prompt,dist
                end
            end
        end
    end
    return best,bestPrompt,bestDist
end

function GameOps.fishingCollect(catch,prompt)
    if State.FishingCollecting then return end
    State.FishingCollecting=true
    State.FishingStatus="Collecting "..tostring(prompt.ObjectText)
    task.spawn(function()
        pcall(function()
            prompt:InputHoldBegin()
            task.wait(prompt.HoldDuration+0.25)
            prompt:InputHoldEnd()
        end)
        local deadline=os.clock()+3
        while catch.Parent and os.clock()<deadline do task.wait(0.1) end
        if catch.Parent then
            State.FishingSkippedCatches[catch]=(State.FishingSkippedCatches[catch] or 0)+1
            State.FishingStatus="Collect failed - retrying"
        else
            State.FishingStatus="Collected "..tostring(prompt.ObjectText)
        end
        State.FishingCatchWaitUntil=0
        State.FishingCollecting=false
    end)
end

State.FishingToolbarKeys={"One","Two","Three","Four","Five"}

function GameOps.fishingRodScore(name)
    local n=lower(tostring(name))
    if n=="legendary fishing rod" then return 400 end
    if n=="rare fishing rod" then return 300 end
    if n=="fishing rod" then return 200 end
    if string.find(n,"fishing rod",1,true) then return 100 end
    return nil
end

function GameOps.fishingToolbar()
    local data=getData()
    local inventory=data and data:FindFirstChild("Inventory")
    if not inventory then return nil,nil end
    return inventory:FindFirstChild("Toolbar"),inventory:FindFirstChild("Inventory")
end

function GameOps.fishingBestRod()
    local _,items=GameOps.fishingToolbar()
    if not items then return nil end
    local best
    for _,item in ipairs(items:GetChildren()) do
        local idObject=item:FindFirstChild("Id")
        local score=idObject and GameOps.fishingRodScore(item.Name)
        if score and (not best or score>best.Score) then
            best={Score=score,Name=item.Name,Id=tonumber(idObject.Value)}
        end
    end
    return best
end

function GameOps.fishingSlotOf(id)
    local toolbar=GameOps.fishingToolbar()
    if not toolbar or not id then return nil end
    for index,key in ipairs(State.FishingToolbarKeys) do
        local slot=toolbar:FindFirstChild(key)
        if slot and tonumber(slot.Value)==id then return index,key end
    end
    return nil
end

function GameOps.fishingRodSlot()
    local rod=GameOps.fishingBestRod()
    if not rod then return nil,nil,nil end
    local index=GameOps.fishingSlotOf(rod.Id)
    return index,rod.Name,rod
end

function GameOps.fishingPlaceRod(rod)
    local toolbar,items=GameOps.fishingToolbar()
    if not toolbar or not items then return false,"Inventory not loaded" end
    if os.clock()-(State.FishingPlacedAt or 0)<6 then return false,"Waiting for hotbar update" end

    local otherRodIds={}
    for _,item in ipairs(items:GetChildren()) do
        local idObject=item:FindFirstChild("Id")
        if idObject and GameOps.fishingRodScore(item.Name) then otherRodIds[tonumber(idObject.Value)]=true end
    end

    local targetKey
    for _,key in ipairs(State.FishingToolbarKeys) do
        local slot=toolbar:FindFirstChild(key)
        if slot and otherRodIds[tonumber(slot.Value)] then targetKey=key break end
    end
    if not targetKey then
        for _,key in ipairs(State.FishingToolbarKeys) do
            local slot=toolbar:FindFirstChild(key)
            if slot and (tonumber(slot.Value) or 0)==0 then targetKey=key break end
        end
    end
    if not targetKey then
        local keys=State.FishingToolbarKeys
        local lastKey=keys[#keys]
        local lastSlot=toolbar:FindFirstChild(lastKey)
        if not lastSlot then return false,"Hotbar is full - free one hotbar slot" end
        targetKey=lastKey
        State.FishingReplacedSlot={Key=lastKey,Id=tonumber(lastSlot.Value)}
    end

    State.FishingPlacedAt=os.clock()
    signalToServer("Toolbar_Equip",targetKey,rod.Id)
    local deadline=os.clock()+3
    while os.clock()<deadline do
        if GameOps.fishingSlotOf(rod.Id) then return true,"Rod placed in hotbar slot "..targetKey end
        task.wait(0.1)
    end
    return false,"Server did not accept the hotbar change"
end

function GameOps.fishingRestoreSlot()
    local replaced=State.FishingReplacedSlot
    State.FishingReplacedSlot=nil
    if not replaced or not replaced.Id or replaced.Id==0 then return end
    signalToServer("Toolbar_Equip",replaced.Key,replaced.Id)
end

function GameOps.fishingRodHeld()
    local index=GameOps.fishingRodSlot()
    local config=LocalPlayer:FindFirstChild("Items_Config")
    local equipped=config and config:FindFirstChild("Equipped")
    return index~=nil and equipped~=nil and equipped.Value==index
end

function GameOps.fishingEquipRod()
    local index,name,rod=GameOps.fishingRodSlot()
    if not rod then return false,"No Fishing Rod in your inventory" end
    if not index then
        local placed,message=GameOps.fishingPlaceRod(rod)
        if not placed then return false,message end
        index=GameOps.fishingSlotOf(rod.Id)
        if not index then return false,"Hotbar update not confirmed" end
    end
    local config=LocalPlayer:FindFirstChild("Items_Config")
    local equipped=config and config:FindFirstChild("Equipped")
    if not equipped then return false,"Items_Config missing" end
    if equipped.Value~=index then
        equipped.Value=index
        local deadline=os.clock()+1.2
        while os.clock()<deadline and equipped.Value==index do task.wait(0.1) end
        if equipped.Value~=index then return false,"The game refused to equip the rod" end
    end
    return true,name
end

GameOps.PermitQuest = "Ill find the permit stamp(Lv 45)"
GameOps.PermitQuestInstance = "Earn a Fishing Permit"
GameOps.PermitPickupTask = "Permit Stamp found"
GameOps.PermitReturnTask = "Return to Sofen"
GameOps.PermitNpc = "Dock Master Sofen"
GameOps.PermitStampPosition = Vector3.new(-449.76, 800.36, 750.01)

function GameOps.permitHasItem()
    local data = getData()
    local inventory = data and data:FindFirstChild("Inventory")
    local items = inventory and inventory:FindFirstChild("Inventory")
    return items ~= nil and items:FindFirstChild("Fishing Permit") ~= nil
end

function GameOps.permitState()
    if not Native.Quests or type(Native.Quests.GetPlayerQuestState) ~= "function" then return nil end
    local ok, state = pcall(Native.Quests.GetPlayerQuestState, LocalPlayer, GameOps.PermitQuest)
    return ok and state or nil
end

function GameOps.permitTaskDone(taskName)
    local data = getData()
    local quests = data and data:FindFirstChild("Quests")
    local holder = quests and quests:FindFirstChild("Holder")
    local quest = holder and holder:FindFirstChild(GameOps.PermitQuestInstance)
    local tasks = quest and quest:FindFirstChild("Tasks")
    local taskObject = tasks and tasks:FindFirstChild(taskName)
    local value = taskObject and taskObject:FindFirstChild("Value")
    local max = taskObject and taskObject:FindFirstChild("Max")
    if not value or not max then return false end
    return value.Value >= max.Value
end

function GameOps.permitFinished()
    return GameOps.permitHasItem() or GameOps.permitState() == "Done"
end

function GameOps.permitWaitFor(check, seconds)
    local deadline = os.clock() + seconds
    while os.clock() < deadline do
        if check() then return true end
        task.wait(0.2)
    end
    return check()
end

function GameOps.permitStampPrompt()
    for _, descendant in ipairs(workspace:GetDescendants()) do
        if descendant:IsA("ProximityPrompt") and descendant.Name == "Permit Stamp" and descendant.Enabled then
            return descendant
        end
    end
    return nil
end

function GameOps.permitAccept()
    local ok, message = GameOps.verifiedNpcAction(GameOps.PermitNpc)
    if not ok then return false, message end
    task.wait(0.5)
    local canAdd = true
    if Native.Quests and type(Native.Quests.CanAddQuest) == "function" then
        local okCan, result = pcall(Native.Quests.CanAddQuest, LocalPlayer, GameOps.PermitQuest)
        canAdd = okCan and result == true
    end
    if not canAdd then
        return false, "Cannot accept quest - need level 45 and 5000 Wen"
    end
    acceptQuest(GameOps.PermitQuest)
    if not GameOps.permitWaitFor(function() return GameOps.permitState() == "Doing" end, 5) then
        return false, "Quest was not accepted - need 5000 Wen?"
    end
    return true, "Quest accepted"
end

function GameOps.permitPickStamp()
    local info = Native.Quests and Native.Quests.Holder and Native.Quests.Holder[GameOps.PermitQuest]
    local spec = info and info.TaskSpecs and info.TaskSpecs[GameOps.PermitPickupTask]
    local position = spec and spec.Positions and spec.Positions[1] or GameOps.PermitStampPosition
    for _ = 1, 4 do
        if GameOps.permitTaskDone(GameOps.PermitPickupTask) then return true end
        local okTp = manualTeleportToPosition(position, 3, "Permit Stamp")
        if not okTp then task.wait(0.5) end
        task.wait(0.6)
        local prompt = GameOps.permitStampPrompt()
        if prompt then
            firePrompt(prompt)
        else
            signalToServer("QuestProgress", GameOps.PermitQuest, GameOps.PermitPickupTask, 1)
        end
        if GameOps.permitWaitFor(function() return GameOps.permitTaskDone(GameOps.PermitPickupTask) end, 2.5) then
            return true
        end
    end
    return false
end

function GameOps.permitDeliver()
    for _ = 1, 3 do
        local ok, message = GameOps.verifiedNpcAction(GameOps.PermitNpc)
        if not ok then
            State.FishingStatus = "Permit: " .. tostring(message)
            task.wait(1)
        else
            task.wait(0.5)
            signalToServer("QuestProgress", GameOps.PermitQuest, GameOps.PermitReturnTask)
            if GameOps.permitWaitFor(GameOps.permitFinished, 4) then return true end
        end
    end
    return false
end

function GameOps.permitRun()
    if GameOps.permitFinished() then
        State.FishingStatus = "Permit: you already have the Fishing Permit"
        return
    end
    if not getCharacter() then
        State.FishingStatus = "Permit: character not ready"
        return
    end

    if GameOps.permitState() ~= "Doing" then
        State.FishingStatus = "Permit: accepting quest at " .. GameOps.PermitNpc
        local ok, message = GameOps.permitAccept()
        if not ok then
            State.FishingStatus = "Permit: " .. tostring(message)
            return
        end
    end

    if not GameOps.permitTaskDone(GameOps.PermitPickupTask) then
        State.FishingStatus = "Permit: picking up the Permit Stamp"
        if not GameOps.permitPickStamp() then
            State.FishingStatus = "Permit: could not pick up the Permit Stamp"
            return
        end
    end

    State.FishingStatus = "Permit: returning to " .. GameOps.PermitNpc
    if GameOps.permitDeliver() then
        State.FishingStatus = "Permit: Fishing Permit received"
    else
        State.FishingStatus = "Permit: hand-in failed - talk to " .. GameOps.PermitNpc .. " manually"
    end
end

function GameOps.permitStart()
    if State.PermitBusy then return false end
    State.PermitBusy = true
    task.spawn(function()
        local ran, err = pcall(GameOps.permitRun)
        State.PermitBusy = false
        if not ran then State.FishingStatus = "Permit error: " .. tostring(err) end
        setStatus(State.FishingStatus)
    end)
    return true
end

GameOps.RodNames = { "Basic Fishing Rod", "Rare Fishing Rod", "Legendary Fishing Rod" }
GameOps.RodShop = {
    ["Basic Fishing Rod"] = { Npc = "Fisherman Jeso", Buyable = true },
    ["Rare Fishing Rod"] = { Npc = "Fisherman Jeso", Buyable = true },
    ["Legendary Fishing Rod"] = {
        Npc = "Isao",
        Buyable = false,
        Note = "quest reward from Isao (Drowned Lure + 2 Crustadon + 2 Krathulon), not sold in a shop",
    },
}

function GameOps.rodOwned(name)
    local data = getData()
    local inventory = data and data:FindFirstChild("Inventory")
    local items = inventory and inventory:FindFirstChild("Inventory")
    return items ~= nil and items:FindFirstChild(name) ~= nil
end

function GameOps.rodPriceText(name)
    local entry = GameOps.RodShop[name]
    if not entry then return "" end
    if not entry.Buyable then return "Quest reward - " .. entry.Note end
    local item = Native.Items and Native.Items[name]
    local price = type(item) == "table" and item.Price or nil
    if type(price) ~= "table" then return "Sold by " .. entry.Npc end
    local parts = {}
    for currency, amount in pairs(price) do
        table.insert(parts, tostring(amount) .. " " .. tostring(currency))
    end
    table.sort(parts)
    return "Sold by " .. entry.Npc .. " for " .. table.concat(parts, " + ")
end

function GameOps.rodMissingPayment(name)
    local item = Native.Items and Native.Items[name]
    local price = type(item) == "table" and item.Price or nil
    if type(price) ~= "table" then return nil end
    local data = getData()
    local inventory = data and data:FindFirstChild("Inventory")
    local items = inventory and inventory:FindFirstChild("Inventory")
    for currency, amount in pairs(price) do
        local have = 0
        local direct = data and data:FindFirstChild(currency)
        if direct and direct:IsA("ValueBase") then
            have = tonumber(direct.Value) or 0
        else
            local owned = items and items:FindFirstChild(currency)
            local amountValue = owned and owned:FindFirstChild("Amount")
            have = owned and (amountValue and tonumber(amountValue.Value) or 1) or 0
        end
        if have < amount then
            return string.format("not enough %s (%d/%d)", currency, have, amount)
        end
    end
    return nil
end

function GameOps.rodGoToSeller(name)
    local entry = GameOps.RodShop[name]
    if not entry then return false, "Unknown rod" end
    return GameOps.verifiedNpcAction(entry.Npc)
end

function GameOps.rodBuy(name)
    local entry = GameOps.RodShop[name]
    if not entry then return false, "Unknown rod" end
    if GameOps.rodOwned(name) then return false, "You already own the " .. name end
    if not entry.Buyable then return false, name .. " cannot be bought - " .. entry.Note end

    local missing = GameOps.rodMissingPayment(name)
    if missing then return false, "Cannot buy " .. name .. ": " .. missing end

    local ok, message = GameOps.verifiedNpcAction(entry.Npc)
    if not ok then return false, message end
    task.wait(0.6)

    signalToServer("PurchaseFromShop", name, 1)
    if GameOps.permitWaitFor(function() return GameOps.rodOwned(name) end, 4) then
        return true, "Bought " .. name
    end
    return false, "Purchase not confirmed - is the Fishing Permit quest done?"
end

function GameOps.rodBuyAsync(name)
    if State.RodBusy then return false end
    State.RodBusy = true
    task.spawn(function()
        local ran, success, message = pcall(GameOps.rodBuy, name)
        State.RodBusy = false
        State.FishingStatus = ran and tostring(message) or ("Rod shop error: " .. tostring(success))
        setStatus(State.FishingStatus)
    end)
    return true
end

function GameOps.verifiedActivateFishingRod()
    if not GameOps.fishingRodHeld() then
        local ok,message=GameOps.fishingEquipRod()
        State.FishingStatus=ok and ("Equipped: "..tostring(message)) or message
        return false
    end
    if GameOps.fishingClick() then
        State.FishingStatus="Clicked rod"
        return true
    end
    State.FishingStatus=State.FishingNoWater
        and "No open water within casting range - stand next to the water"
        or "Fishing click failed (SignalEvent missing)"
    return false
end

function GameOps.verifiedAutoFishingTick()
    if State.Flags.AutoFishing~=true then return end
    if State.Flags.AutoFarm or State.Flags.AutoBoss or State.Flags.AutoClanSpin then return end
    local now=os.clock()
    if now-(State.LastFishingCheck or 0)<Config.FishingCheckDelay then return end
    State.LastFishingCheck=now

    local character,_,root=getCharacter()
    if not character or not root then return end

    if not GameOps.fishingRodHeld() then
        if not State.FishingBusy and now-(State.LastFishingEquip or 0)>=Config.FishingEquipCooldown then
            State.LastFishingEquip=now
            State.FishingBusy=true
            task.spawn(function()
                local ran,success,detail=pcall(GameOps.fishingEquipRod)
                State.FishingBusy=false
                if not ran then
                    State.FishingStatus="Equip error: "..tostring(success)
                    return
                end
                State.FishingStatus=success and ("Equipped "..tostring(detail)) or tostring(detail)
            end)
        end
        return
    end

    local link=GameOps.fishingLink()
    if not link then
        State.FishingStatus="Waiting for rod link"
        return
    end
    GameOps.fishingHookLink(link)

    if State.FishingCollecting or GameOps.verifiedFishingBite() then return end

    local catch,prompt,dist=GameOps.fishingNearestCatch(root)
    if catch and dist<=prompt.MaxActivationDistance-0.5 then
        GameOps.fishingCollect(catch,prompt)
        return
    end
    if catch and now<(State.FishingCatchWaitUntil or 0)+6 then
        State.FishingStatus="Reeling in catch"
        return
    end

    if now<(State.FishingCatchWaitUntil or 0) then return end

    if GameOps.fishingBobber(character) then
        if now-(State.FishingCastAt or 0)>Config.FishingMaxWait then
            State.FishingCastAt=now
            GameOps.fishingClick()
            State.FishingStatus="No bite -> pulling line in"
        else
            State.FishingStatus="Waiting for bite"
        end
        return
    end

    if now-(State.FishingCastAt or 0)<Config.FishingCastCooldown then return end
    State.FishingCastAt=now
    if GameOps.fishingClick() then
        State.FishingStatus="Casting"
    elseif State.FishingNoWater then
        State.FishingStatus="No open water within casting range - stand next to the water"
    else
        State.FishingStatus="Fishing click failed (SignalEvent missing)"
    end
end

function GameOps.verifiedMasteryText()
    local data=getData()
    if not data then return "Player data unavailable" end
    local holder=data:FindFirstChild("MasteryProgressionList",true)
    if not holder then return "MasteryProgressionList not replicated" end

    local entries={}
    for _,obj in ipairs(holder:GetDescendants()) do
        if obj:IsA("ValueBase") then
            table.insert(entries,obj.Name.."="..tostring(obj.Value))
            if #entries>=16 then break end
        end
    end
    if #entries==0 then
        for name,value in pairs(holder:GetAttributes()) do
            table.insert(entries,tostring(name).."="..tostring(value))
            if #entries>=16 then break end
        end
    end
    if #entries==0 then return "MasteryProgressionList present" end
    table.sort(entries)
    return table.concat(entries," | ")
end

function GameOps.verifiedOnHorse()
    local character=LocalPlayer.Character
    if not character then return false end
    local ok,attr=pcall(character.GetAttribute,character,"OnHorse")
    if ok and attr~=nil then return attr==true or tostring(attr)=="true" end
    local value=character:FindFirstChild("OnHorse",true)
    return value and value:IsA("BoolValue") and value.Value==true or false
end

function GameOps.verifiedNearestHorse()
    local _,_,root=getCharacter()
    if not root then return nil end
    local best,bestDist
    for _,obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and (obj.Name=="RidingHorse" or string.find(lower(obj.Name),"horse",1,true)) then
            local pos=GameOps.verifiedWorldPosition(obj)
            if pos then
                local d=(root.Position-pos).Magnitude
                if not bestDist or d<bestDist then best,bestDist=obj,d end
            end
        end
    end
    return best,bestDist
end

function GameOps.verifiedHorseAction(interact)
    local horse,dist=GameOps.verifiedNearestHorse()
    if not horse then
        State.HorseStatus="No RidingHorse streamed"
        return false
    end
    local pos=GameOps.verifiedWorldPosition(horse)
    if not pos then
        State.HorseStatus="Horse position unavailable"
        return false
    end
    local okTp, tpMethod = manualTeleportToPosition(pos, 4, horse.Name)
    if not okTp then
        State.HorseStatus = "Horse TP failed: " .. tostring(tpMethod)
        return false
    end
    State.HorseStatus=string.format("%s | %.0f studs | %s",horse.Name,dist or 0,tostring(tpMethod))
    if interact then
        task.wait(0.25)
        local prompt=horse:FindFirstChildWhichIsA("ProximityPrompt",true)
        if prompt and prompt.Enabled then
            firePrompt(prompt)
            State.HorseStatus="Horse prompt fired"
        else
            State.HorseStatus="Reached horse | no native prompt"
        end
    end
    return true
end

function GameOps.verifiedMuzanFlag()
    local cached=GameOps.MuzanFlagObject
    if cached and cached.Parent then return cached.Value end
    for _,root in ipairs({workspace,ReplicatedStorage,LocalPlayer}) do
        local obj=root:FindFirstChild("MuzanIsHere123",true)
        if obj and obj:IsA("ValueBase") then
            GameOps.MuzanFlagObject=obj
            return obj.Value
        end
    end
    return nil
end

function GameOps.verifiedMuzanStatus()
    local flag=GameOps.verifiedMuzanFlag()
    local npc=findNPCByName("Muzan",true)
    local bosses=collectBosses("Muzan")
    return string.format(
        "MuzanIsHere123=%s | NPC=%s | Boss=%s",
        flag==nil and "?" or tostring(flag),
        npc and "YES" or "NO",
        #bosses>0 and "YES" or "NO"
    )
end

function GameOps.verifiedCraftingRecipes()
    if type(Native.Crafting)~="table" then return {} end
    local source=Native.Crafting.Recipes or Native.Crafting.recipes
    if type(source)~="table" then source=Native.Crafting end
    local names={}
    for key,value in pairs(source) do
        if type(key)=="string" and type(value)=="table" then
            table.insert(names,key)
            if #names>=80 then break end
        end
    end
    table.sort(names)
    return names
end
end

local QuestFarm = {
    Givers = {
        ["Ill take 3 bandits"] = "Krue",
        ["Ill take the bandit boss(Lv 7)"] = "Krue",
        ["Ill help clear them out"] = "Kazu",
        ["Ill drive the bears back(Lv 10)"] = "Tom",
        ["Ill fell the Mother Bear(Lv 18)"] = "Tom",
        ["Ill clear out his subordinates(Lv 26)"] = "Chaka",
        ["Ill deal with Kaiden(Lv 34)"] = "Chaka",
        ["I will clear out his guards(Lv 40)"] = "Wagwan",
        ["I will take care of Hoyuzo(Lv 50)"] = "Wagwan",
        ["Ill drive them off(Lv 47)"] = "Rin",
        ["Ill eliminate the Mizunoto(Lv 62)"] = "Shady Individual Rooyi",
        ["Ill clear the cave(Lv 62)"] = "Jugg",
        ["Ill thin them out(Lv 75)"] = "Demon Slayer Goro",
        ["Ill go up after the greater ones(Lv 83)"] = "Demon Slayer Goro",
        ["Ill break their watch(Lv 75)"] = "Demon Mokuro",
        ["Ill help you defeat them(Lv 90)"] = "Wounded Slayer Tomoi",
        ["Theyre not welcome here(Lv 90)"] = "Demon Delroy",
        ["Ill drive back the frost(Lv 105)"] = "Demon Slayer Mitsu",
        ["Ill put out the blaze(Lv 115)"] = "Demon Slayer Mitsu",
    },
}

function QuestFarm.norm(value)
    local text = lower(trim(value))
    text = text:gsub("%-addedbyarealocator$", "")
    text = text:gsub("[^%w]", "")
    return text
end

function QuestFarm.modelAliases(model)
    local aliases = {}
    local seen = {}

    local function add(value)
        local normalized = QuestFarm.norm(value)
        if normalized ~= "" and not seen[normalized] then
            seen[normalized] = true
            table.insert(aliases, normalized)
        end
    end

    if model then
        add(model.Name)
        for _, attr in ipairs({"Title", "NpcCode", "NPCCode", "Code", "DisplayName", "NpcType", "NPCType"}) do
            local ok, value = pcall(model.GetAttribute, model, attr)
            if ok and value ~= nil then
                add(value)
            end
        end
        for _, name in ipairs({"NpcCode", "NPCCode", "Code"}) do
            local obj = model:FindFirstChild(name, true)
            if obj and obj:IsA("StringValue") then
                add(obj.Value)
            end
        end
    end

    return aliases
end

function QuestFarm.textScore(text, aliases)
    local candidate = QuestFarm.norm(text)
    if candidate == "" then
        return 0
    end

    local best = 0
    for _, alias in ipairs(aliases or {}) do
        if candidate == alias then
            best = math.max(best, 120)
        elseif #alias >= 4 and #candidate >= 4 then
            if string.find(candidate, alias, 1, true) or string.find(alias, candidate, 1, true) then
                best = math.max(best, 72)
            end
        end
    end
    return best
end

function QuestFarm.getTaskSpec(info, taskObj)
    if type(info) ~= "table" then
        return nil
    end

    local taskName = typeof(taskObj) == "Instance" and taskObj.Name or tostring(taskObj or "")
    for _, holder in ipairs({ info.TaskSpec, info.TaskSpecs, info.Tasks }) do
        if type(holder) == "table" then
            local byName = taskName ~= "" and holder[taskName] or nil
            if type(byName) == "table" then
                return byName
            end

            if holder.Target ~= nil or holder.TargetNpc ~= nil or holder.Npc ~= nil
                or holder.Enemy ~= nil or holder.Mob ~= nil or holder.Item ~= nil
                or holder.Collectible ~= nil or holder.Action ~= nil or holder.Type ~= nil then
                return holder
            end
        end
    end
    return nil
end

function QuestFarm.valueText(value)
    if value == nil then return nil end
    if typeof(value) == "Instance" then
        if value:IsA("ValueBase") then
            return trim(value.Value)
        end
        return trim(value.Name)
    end
    local text = trim(value)
    return text ~= "" and text or nil
end

function QuestFarm.specTarget(spec)
    if type(spec) ~= "table" then
        return nil
    end
    for _, key in ipairs({
        "TargetNpc", "TargetNPC", "EnemyNpc", "EnemyNPC", "Enemy",
        "Mob", "TargetMob", "Npc", "NPC", "Target",
    }) do
        local value = QuestFarm.valueText(spec[key])
        if value then
            return value
        end
    end
    return nil
end

function QuestFarm.isKillTask(info, taskObj)
    if not taskObj then return false end

    local rejectHints = {
        "plant", "flower", "herb", "mushroom", "ingredient", "collect",
        "gather", "harvest", "pickup", "pick up", "find", "search",
        "deliver", "delivery", "bring", "obtain", "item", "resource",
        "ore", "mineral", "wood", "log", "fish", "fruit", "water",
        "chest", "crate", "package", "talk", "speak", "dialogue", "dialog",
        "explore", "visit", "location", "escort", "reach", "round",
        "train", "training", "meditate", "push up", "pushup", "squat",
        "boulder", "aim training", "cup game", "damage", "scroll",
    }
    local killHints = {
        "kill", "slay", "defeat", "eliminate", "exterminate", "destroy",
        "hunt", "take down", "takedown", "clear", "fell", "thin",
        "drive back", "driveback",
    }
    local function hasHint(value, hints)
        if value == nil then return false end
        local text = lower(tostring(value))
        for _, hint in ipairs(hints) do
            if string.find(text, hint, 1, true) then return true end
        end
        return false
    end

    local codeObj = taskObj:FindFirstChild("Code")
    local code = codeObj and codeObj:IsA("ValueBase") and codeObj.Value or nil
    local spec = QuestFarm.getTaskSpec(info, taskObj)
    local action = type(spec) == "table" and (spec.Action or spec.Type or spec.TaskType or spec.ObjectiveType or spec.Kind) or nil

    if hasHint(taskObj.Name, rejectHints) or hasHint(code, rejectHints) or hasHint(action, rejectHints) then
        return false
    end
    if type(spec)=="table" then
        for _,key in ipairs({"Item","ItemName","Collectible","CollectibleName","Plant","PlantName","Resource","ResourceName","Pickup","Object","RequiredItem"}) do
            if QuestFarm.valueText(spec[key]) then return false end
        end
        if QuestFarm.specTarget(spec) then return true end
    end
    if hasHint(taskObj.Name,killHints) or hasHint(code,killHints) or hasHint(action,killHints) then return true end
    local ct=QuestFarm.valueText(code)
    if ct and QuestFarm.norm(ct)~=QuestFarm.norm(taskObj.Name) then
        if registeredNPCByName(ct,false) then return true end
        if #QuestFarm.norm(ct)>=3 then return true end
    end
    return false
end

function QuestFarm.infoScore(questName, info, model)
    if type(info) ~= "table" or not model then
        return 0
    end
    if (info.Category or "Combat") ~= "Combat" then
        return 0
    end
    if QuestFarm.isMobKillQuest and not QuestFarm.isMobKillQuest(questName, info) then
        return 0
    end

    local aliases = QuestFarm.modelAliases(model)
    if #aliases == 0 then
        return 0
    end

    local score = QuestFarm.textScore(questName, aliases)
    if info.QuestInstance then
        score = math.max(score, QuestFarm.textScore(info.QuestInstance.Name, aliases))
        local tasks = info.QuestInstance:FindFirstChild("Tasks")
        if tasks then
            for _, taskObj in ipairs(tasks:GetChildren()) do
                score = math.max(score, QuestFarm.textScore(taskObj.Name, aliases))
                local code = taskObj:FindFirstChild("Code")
                if code and code:IsA("StringValue") then
                    score = math.max(score, QuestFarm.textScore(code.Value, aliases))
                end

                local spec = QuestFarm.getTaskSpec(info, taskObj)
                if type(spec) == "table" then
                    for _, key in ipairs({"TargetNpc", "TargetNPC", "EnemyNpc", "EnemyNPC", "Enemy", "Mob", "TargetMob", "Npc", "NPC", "Target"}) do
                        score = math.max(score, QuestFarm.textScore(QuestFarm.valueText(spec[key]), aliases))
                    end
                end

                local marker = type(info.Markers) == "table" and info.Markers[taskObj.Name] or nil
                if type(marker) == "table" then
                    score = math.max(score, QuestFarm.textScore(marker.Npc or marker.npc or marker.useName, aliases))
                end
            end
        end
    end

    if type(info.MarkerData) == "table" then
        score = math.max(score, QuestFarm.textScore(info.MarkerData.Npc or info.MarkerData.npc or info.MarkerData.useName, aliases))
    end

    return score
end

function QuestFarm.questState(name)
    if Native.Quests and type(Native.Quests.GetPlayerQuestState) == "function" then
        local ok, result = pcall(Native.Quests.GetPlayerQuestState, LocalPlayer, name)
        if ok then
            return result
        end
    end
    return "None"
end

QuestFarm.Unfarmable = {
    ["Ill help clear them out"] = true,
    ["Ill eliminate the Mizunoto(Lv 62)"] = true,
}

function QuestFarm.dropUnfarmable()
    local data = State.SpinOps.spinGetData()
    local quests = data and data:FindFirstChild("Quests")
    local holder = quests and quests:FindFirstChild("Holder")
    if not holder then
        return false
    end
    for _, quest in ipairs(holder:GetChildren()) do
        local qString = quest:FindFirstChild("QuestString")
        local qName = (qString and qString.Value ~= "" and qString.Value) or quest.Name
        if QuestFarm.Unfarmable[qName] then
            return QuestFarm.removeActive(quest)
        end
    end
    return false
end

State.QuestBossCache = State.QuestBossCache or {}

State.RealBossKeys = State.RealBossKeys or {}
State.MiniBossKeys = State.MiniBossKeys or {}

function QuestFarm.refreshBossKeys()
    local now = os.clock()
    if now - (State.BossKeysAt or 0) < 5 then
        return
    end
    State.BossKeysAt = now
    local ok, tags = pcall(CollectionService.GetTagged, CollectionService, "BossTag")
    if not ok or type(tags) ~= "table" then
        return
    end
    for _, tag in ipairs(tags) do
        local title = lower(tag:GetAttribute("Title"))
        local set = string.find(title, "mini", 1, true) and State.MiniBossKeys or State.RealBossKeys
        local model = tag.Parent
        for _, value in ipairs({model and model.Name, tag:GetAttribute("NpcCode")}) do
            local key = npcKey(value)
            if key ~= "" then set[key] = true end
        end
    end
end

function QuestFarm.textNamesBoss(text, allowContains)
    QuestFarm.refreshBossKeys()
    local key = npcKey(text)
    if key == "" then return false end
    if State.RealBossKeys[key] then return true end
    if not allowContains then return false end
    for mini in pairs(State.MiniBossKeys) do
        if #mini >= 4 and string.find(key, mini, 1, true) then return false end
    end
    if string.find(key, "boss", 1, true) and not string.find(key, "miniboss", 1, true) then
        return true
    end
    for known in pairs(State.RealBossKeys) do
        if #known >= 5 and string.find(key, known, 1, true) then return true end
    end
    return false
end

function QuestFarm.questTargetsBoss(questName, info)
    local now = os.clock()
    local cached = State.QuestBossCache[questName]
    if cached and now - cached.t <= Config.FarmQuestMatchCacheDuration then
        return cached.v
    end

    local function compute()
        if type(info) ~= "table" then return false end
        for _, key in ipairs({"Boss", "IsBoss", "BossQuest", "BossFight"}) do
            if info[key] == true then return true end
        end
        if QuestFarm.textNamesBoss(questName, true) then return true end
        local qi = info.QuestInstance
        if not qi then return false end
        if QuestFarm.textNamesBoss(qi.Name, true) then return true end
        for _, key in ipairs({"Boss", "IsBoss", "BossQuest"}) do
            local ok, attr = pcall(qi.GetAttribute, qi, key)
            if ok and attr == true then return true end
        end
        local tasks = qi:FindFirstChild("Tasks")
        if not tasks then return false end
        for _, taskObj in ipairs(tasks:GetChildren()) do
            if QuestFarm.textNamesBoss(taskObj.Name, true) then return true end
            local codeObj = taskObj:FindFirstChild("Code")
            if codeObj and codeObj:IsA("StringValue") and QuestFarm.textNamesBoss(codeObj.Value, false) then
                return true
            end
            local spec = QuestFarm.getTaskSpec(info, taskObj)
            if type(spec) == "table" then
                if spec.Boss == true or spec.IsBoss == true then return true end
                if QuestFarm.textNamesBoss(QuestFarm.specTarget(spec), false) then return true end
            end
            local marker = type(info.Markers) == "table" and info.Markers[taskObj.Name] or nil
            if type(marker) == "table"
                and QuestFarm.textNamesBoss(marker.Npc or marker.npc or marker.useName, false) then
                return true
            end
        end
        return false
    end

    local result = compute()
    State.QuestBossCache[questName] = {v = result, t = now}
    return result
end

function QuestFarm.isMobKillQuest(questName,info)
    if type(questName)~="string" or type(info)~="table" or not info.QuestInstance then return false end
    if QuestFarm.Unfarmable[questName] then return false end
    if QuestFarm.questTargetsBoss(questName, info) then return false end
    if info.Category~=nil and tostring(info.Category)~="Combat" then return false end
    local ev=lower(tostring(info.Event or info.EventType or ""))
    if string.find(ev,"escort",1,true) or string.find(ev,"training",1,true) or string.find(ev,"minigame",1,true) then return false end
    local giverKnown=QuestFarm.Givers[questName]~=nil
    local reject={"plant","flower","herb","mushroom","ingredient","collect","gather","harvest","pickup","pick up","find","search","obtain","item","resource","ore","mineral","wood","log","fish","fruit","water","chest","crate","package","escort","reach","round","train","training","meditate","push up","pushup","squat","boulder","aim training","cup game","damage","scroll"}
    local neutral={"return","talk","speak","dialogue","dialog","report"}
    local kill={"kill","slay","defeat","eliminate","exterminate","destroy","hunt","take down","takedown","clear out","clearout","fell","thin them out","thinout","drive back","driveback"}
    local function has(v,list) if v==nil then return false end local t=lower(tostring(v)) for _,h in ipairs(list) do if string.find(t,h,1,true) then return true end end return false end
    local function nonempty(v) return v~=nil and trim(tostring(v))~="" end
    if has(questName,reject) or has(info.QuestInstance.Name,reject) then return false end
    local tasks=info.QuestInstance:FindFirstChild("Tasks")
    if not tasks then return false end
    local saw=false
    local any=false
    for _,t in ipairs(tasks:GetChildren()) do
        any=true
        local codeObj=t:FindFirstChild("Code")
        local code=codeObj and codeObj:IsA("StringValue") and codeObj.Value or nil
        local spec=QuestFarm.getTaskSpec(info,t)
        local action=type(spec)=="table" and (spec.Action or spec.Type or spec.TaskType or spec.ObjectiveType or spec.Kind) or nil
        if has(t.Name,reject) or has(code,reject) or has(action,reject) then return false end
        if type(spec)=="table" then
            for _,k in ipairs({"Item","ItemName","Collectible","CollectibleName","Plant","PlantName","Resource","ResourceName","Pickup","Object","RequiredItem"}) do
                if nonempty(spec[k]) then return false end
            end
        end
        local isNeutral=has(t.Name,neutral) or has(code,neutral) or has(action,neutral)
        if not isNeutral then
            if has(t.Name,kill) or has(code,kill) or has(action,kill) then saw=true end
            if type(spec)=="table" and QuestFarm.specTarget(spec) then saw=true end
            if nonempty(code) and QuestFarm.norm(code)~=QuestFarm.norm(t.Name) and registeredNPCByName(code,false) then saw=true end
        end
    end
    return saw or (giverKnown and any)
end

function QuestFarm.activeCombat()
    local data = State.SpinOps.spinGetData()
    local quests = data and data:FindFirstChild("Quests")
    local holder = quests and quests:FindFirstChild("Holder")
    if not holder then
        return nil
    end

    for _, quest in ipairs(holder:GetChildren()) do
        local qString = quest:FindFirstChild("QuestString")
        local qName = (qString and qString.Value ~= "" and qString.Value) or quest.Name
        local info = Native.Quests and Native.Quests.GetQuestInfo and Native.Quests.GetQuestInfo(qName) or nil
        if info
            and (info.Category or "Combat") == "Combat"
            and QuestFarm.isMobKillQuest(qName, info) then
            return qName, info, quest
        end
    end
    return nil
end

function QuestFarm.findForModel(model)
    if not Native.Quests or type(Native.Quests.Holder) ~= "table" or not model then
        return nil
    end

    local bestName, bestInfo, bestScore = nil, nil, 0
    for questName, info in pairs(Native.Quests.Holder) do
        if type(questName) == "string"
            and type(info) == "table"
            and info.QuestInstance
            and QuestFarm.isMobKillQuest(questName, info) then
            local state = QuestFarm.questState(questName)
            if state ~= "Done" or info.LogCompletion ~= true then
                local score = QuestFarm.infoScore(questName, info, model)
                if State.Flags.AutoQuestProgression == true
                    and State.ProgressionQuestName ~= ""
                    and questName == State.ProgressionQuestName then
                    score = score + 2000
                end
                if score >= 70 then
                    if state == "Doing" then
                        score = score + 1000
                    elseif Native.Quests and type(Native.Quests.CanAddQuest) == "function" then
                        local ok, can, reason = pcall(Native.Quests.CanAddQuest, LocalPlayer, questName)
                        if ok and can == true then
                            score = score + 300
                        elseif ok and reason == true then
                            score = score + 25
                        elseif ok and can ~= true then
                            score = score - 150
                        end
                    end
                end
                if score > bestScore then
                    bestName, bestInfo, bestScore = questName, info, score
                end
            end
        end
    end

    if bestScore >= 70 then
        return bestName, bestInfo, bestScore
    end
    return nil
end

function QuestFarm.playerLevel()
    local function readLevel(root)
        if not root then return nil end
        for _, name in ipairs({"Level", "Lvl", "PlayerLevel", "CurrentLevel"}) do
            local obj = root:FindFirstChild(name)
            if obj and obj:IsA("ValueBase") then
                local n = tonumber(obj.Value)
                if n then return n end
            end
            local ok, attr = pcall(root.GetAttribute, root, name)
            if ok then
                local n = tonumber(attr)
                if n then return n end
            end
        end
        return nil
    end

    local function readHudLevel()
        local gui = LocalPlayer:FindFirstChild("PlayerGui")
        local holder = gui and gui:FindFirstChild("ComponentsHolder")
        local hud = holder and holder:FindFirstChild("LeftHudPortion")
        local expFrame = hud and hud:FindFirstChild("ExpFrame")
        local context = expFrame and expFrame:FindFirstChild("Context")
        local label = context and context:FindFirstChild("Level")
        if label and label:IsA("TextLabel") then
            return tonumber(string.match(label.Text, "%d+"))
        end
        return nil
    end

    local hudLevel = readHudLevel()
    if hudLevel then
        State.LastPlayerLevel = hudLevel
    end

    local data = State.SpinOps.spinGetData()
    local level = hudLevel
        or State.LastPlayerLevel
        or readLevel(data)
        or readLevel(Native.Values)
        or readLevel(LocalPlayer:FindFirstChild("leaderstats"))
        or readLevel(LocalPlayer)
    return math.max(0, math.floor(tonumber(level) or 0))
end

function QuestFarm.requiredLevel(questName, info)
    local keys = {
        "RequiredLevel", "LevelRequirement", "MinLevel", "MinimumLevel",
        "ReqLevel", "LevelReq", "Level", "Lvl",
    }

    local function asNumber(value)
        local n = tonumber(value)
        if n and n >= 0 then
            return math.floor(n)
        end
        return nil
    end

    if type(info) == "table" then
        if type(info.Requirements) == "table" then
            local n = asNumber(info.Requirements.Level)
            if n then return n end
        end

        for _, key in ipairs(keys) do
            local n = asNumber(info[key])
            if n then return n end
        end

        local qi = info.QuestInstance
        if qi then
            for _, key in ipairs(keys) do
                local ok, attr = pcall(qi.GetAttribute, qi, key)
                if ok then
                    local n = asNumber(attr)
                    if n then return n end
                end
                local child = qi:FindFirstChild(key)
                if child and child:IsA("ValueBase") then
                    local n = asNumber(child.Value)
                    if n then return n end
                end
            end
        end
    end

    local text = tostring(questName or "")
    local parsed = text:match("[Ll][Vv]%s*(%d+)")
        or text:match("[Ll]evel%s*(%d+)")
    return tonumber(parsed) or 0
end

function QuestFarm.bestProgressionQuest()
    if not Native.Quests or type(Native.Quests.Holder) ~= "table" then
        return nil
    end

    local playerLevel = QuestFarm.playerLevel()
    local minLevel = playerLevel > 0 and playerLevel - Config.ProgressionLevelWindow or 0
    local activeName, activeInfo = QuestFarm.activeCombat()
    local activeDoing = activeName and activeInfo and QuestFarm.isDoing(activeName)

    local function scan(requireLevelFits)
        local bestName, bestInfo, bestLevel = nil, nil, -1
        for questName, info in pairs(Native.Quests.Holder) do
            if type(questName) == "string"
                and type(info) == "table"
                and info.QuestInstance
                and (info.Category or "Combat") == "Combat"
                and QuestFarm.isMobKillQuest(questName, info) then

                local state = QuestFarm.questState(questName)
                if (state ~= "Done" or info.LogCompletion ~= true)
                    and not QuestFarm.isUnavailable(questName) then
                    local reqLevel = QuestFarm.requiredLevel(questName, info)
                    local levelFits = playerLevel <= 0 or reqLevel <= playerLevel

                    if levelFits == requireLevelFits and (not requireLevelFits or reqLevel >= minLevel) then
                        local can = true
                        if type(Native.Quests.CanAddQuest) == "function" then
                            local ok, result, _, blocking = pcall(Native.Quests.CanAddQuest, LocalPlayer, questName)
                            can = ok and (result == true or (activeDoing and blocking == activeName))
                        end

                        if can then
                            local better
                            if requireLevelFits then
                                better = reqLevel > bestLevel
                                    or (reqLevel == bestLevel and (bestName == nil or questName < bestName))
                            else
                                better = bestLevel == -1 or reqLevel < bestLevel
                                    or (reqLevel == bestLevel and (bestName == nil or questName < bestName))
                            end
                            if better then
                                bestName, bestInfo, bestLevel = questName, info, reqLevel
                            end
                        end
                    end
                end
            end
        end
        return bestName, bestInfo, bestLevel
    end

    local bestName, bestInfo, bestLevel = scan(true)

    if activeDoing then
        local activeLevel = QuestFarm.requiredLevel(activeName, activeInfo)
        if bestName and bestName ~= activeName and bestLevel >= activeLevel + 10 then
            QuestFarm.removeActive({ Name = activeName })
            State.FarmQuestStatus = "Dropped low quest " .. activeName .. " for " .. bestName
            return nil
        end
        return activeName, activeInfo, activeLevel, true
    end

    if not bestName then
        local anyFitting = false
        for questName, info in pairs(Native.Quests.Holder) do
            if type(info) == "table" and info.QuestInstance and QuestFarm.isMobKillQuest(questName, info)
                and (QuestFarm.questState(questName) ~= "Done" or info.LogCompletion ~= true) then
                local reqLevel = QuestFarm.requiredLevel(questName, info)
                if reqLevel >= minLevel and (playerLevel <= 0 or reqLevel <= playerLevel) then
                    anyFitting = true
                    break
                end
            end
        end
        if anyFitting then
            State.FarmQuestStatus = "Waiting for a quest at my level (cooldown)"
            return nil
        end
        bestName, bestInfo, bestLevel = scan(false)
    end

    return bestName, bestInfo, bestLevel, false
end

function QuestFarm.findTargetForQuest(questName, info)
    if not questName or type(info) ~= "table" then
        return nil
    end

    local best, bestScore, bestDist = nil, 0, nil
    for _, model in ipairs(collectHostiles("", false, true)) do
        local score = QuestFarm.infoScore(questName, info, model)
        if score >= 70 then
            local d = distanceTo(model)
            if score > bestScore or (score == bestScore and (bestDist == nil or d < bestDist)) then
                best, bestScore, bestDist = model, score, d
            end
        end
    end
    return best, bestScore
end

FarmQuestModelValidator = function(model)
    local questName = QuestFarm.findForModel(model)
    return questName ~= nil
end

function QuestFarm.giverName(questName, info)
    if type(info) == "table" and type(info.OfferNpc) == "string" and trim(info.OfferNpc) ~= "" then
        return trim(info.OfferNpc)
    end
    return QuestFarm.Givers[questName]
end

function QuestFarm.markUnavailable(questName, reason, seconds)
    if not questName or questName == "" then return end
    local duration = tonumber(seconds) or Config.QuestUnavailableCooldown
    State.QuestUnavailableUntil[questName] = os.clock() + math.max(1, duration)
    State.QuestUnavailableReason[questName] = tostring(reason or "temporarily unavailable")

    if State.ProgressionQuestName == questName then
        State.ProgressionQuestName = ""
        State.ProgressionQuestTarget = ""
        State.LastProgressionScan = 0
    end
end

function QuestFarm.clearUnavailable(questName)
    if not questName then return end
    State.QuestUnavailableUntil[questName] = nil
    State.QuestUnavailableReason[questName] = nil
end

function QuestFarm.isUnavailable(questName)
    local untilAt = State.QuestUnavailableUntil[questName]
    if not untilAt then return false end
    if os.clock() >= untilAt then
        QuestFarm.clearUnavailable(questName)
        return false
    end
    return true
end

function QuestFarm.giverPosition(giverName, info)
    giverName = trim(giverName)
    if giverName ~= "" then
        local giver = findNPCByName(giverName, true)
        local root = giver and modelRoot(giver) or nil
        if root then return root.Position, giver end

        if Native.Regions and type(Native.Regions.GetNpcSpawn) == "function" then
            local ok, pos = pcall(Native.Regions.GetNpcSpawn, giverName)
            if ok and typeof(pos) == "Vector3" then
                return pos, nil
            elseif ok and typeof(pos) == "CFrame" then
                return pos.Position, nil
            end
        end

        local remembered = rememberedNPCPosition(giverName)
        if typeof(remembered) == "Vector3" then
            return remembered, nil
        end
    end

    if type(info) == "table" then
        if typeof(info.Position) == "Vector3" then return info.Position, nil end
        if typeof(info.Position) == "CFrame" then return info.Position.Position, nil end
    end

    return nil, nil
end

function QuestFarm.taskTarget()
    local questName, info, quest = QuestFarm.activeCombat()
    if not questName or not info or not quest then
        return nil
    end

    local tasks = quest:FindFirstChild("Tasks")
    if not tasks then
        return nil
    end

    local currentTask
    for _, taskObj in ipairs(tasks:GetChildren()) do
        local value = taskObj:FindFirstChild("Value")
        local max = taskObj:FindFirstChild("Max")
        if value and max and value.Value < max.Value then
            local needMet = true
            if Native.Quests and type(Native.Quests.TaskNeedMet) == "function" then
                pcall(function()
                    needMet = Native.Quests.TaskNeedMet(taskObj)
                end)
            end
            if needMet then
                currentTask = taskObj
                break
            end
        end
    end

    if not currentTask then return nil end
    if not QuestFarm.isKillTask(info,currentTask) then return nil,currentTask,currentTask.Name end

    local giverNorm = QuestFarm.norm(QuestFarm.giverName(questName, info) or "")
    local candidates, seen = {}, {}
    local function addCandidate(value)
        value = QuestFarm.valueText(value)
        if not value then return end
        value = value:gsub("%-AddedByAreaLocator$", "")
        local norm = QuestFarm.norm(value)
        if norm == "" or norm == giverNorm or seen[norm] then return end
        seen[norm] = true
        table.insert(candidates, value)
    end

    local spec = QuestFarm.getTaskSpec(info, currentTask)
    if type(spec) == "table" then
        for _, key in ipairs({"TargetNpc", "TargetNPC", "EnemyNpc", "EnemyNPC", "Enemy", "Mob", "TargetMob", "Npc", "NPC", "Target"}) do
            addCandidate(spec[key])
        end
    end

    local marker
    if Native.Quests and type(Native.Quests.GetTaskMarker) == "function" then
        pcall(function() marker = Native.Quests.GetTaskMarker(info, currentTask) end)
    end
    if type(marker) == "table" then
        addCandidate(marker.TargetNpc or marker.TargetNPC or marker.Enemy or marker.Mob or marker.Npc or marker.npc or marker.useName)
    end

    for _, key in ipairs({"TargetNpc", "TargetNPC", "Enemy", "Mob", "Npc", "NPC", "Target"}) do
        local obj = currentTask:FindFirstChild(key)
        if obj and obj:IsA("ValueBase") then
            addCandidate(obj.Value)
        end
    end

    local code = currentTask:FindFirstChild("Code")
    if code and code:IsA("ValueBase") then
        addCandidate(code.Value)
    end

    local rawHostiles = collectHostiles("", true, true)
    local function resolveCandidate(name)
        local wanted = QuestFarm.norm(name)
        local best, bestScore, bestDist
        for _, model in ipairs(rawHostiles) do
            local score = QuestFarm.textScore(name, QuestFarm.modelAliases(model))
            if QuestFarm.norm(model.Name) == wanted then
                score = math.max(score, 160)
            end
            local d = distanceTo(model)
            if score >= 70 and (not bestScore or score > bestScore or (score == bestScore and d < bestDist)) then
                best, bestScore, bestDist = model, score, d
            end
        end
        return best, bestScore or 0
    end

    if State.Flags.LockQuestTarget and State.LockedQuestTask == currentTask.Name then
        local locked = State.LockedQuestTarget
        if aliveModel(locked) then
            local lockedAliases = QuestFarm.modelAliases(locked)
            local matchedName = nil
            for _, name in ipairs(candidates) do
                if QuestFarm.textScore(name, lockedAliases) >= 70 then
                    matchedName = name
                    break
                end
            end
            if not matchedName and #candidates == 0 and QuestFarm.infoScore(questName, info, locked) >= 120 then
                matchedName = locked.Name
            end
            if matchedName then
                State.FarmQuestResolvedTargetName = matchedName
                State.FarmQuestTargetWaitSince = 0
                return locked, currentTask, matchedName
            end
        end
        State.LockedQuestTarget = nil
        State.LockedQuestTask = ""
    elseif State.LockedQuestTask ~= currentTask.Name then
        State.LockedQuestTarget = nil
        State.LockedQuestTask = ""
    end

    for _, name in ipairs(candidates) do
        local target = resolveCandidate(name)
        if target then
            State.FarmQuestResolvedTargetName = name
            State.FarmQuestTargetWaitSince = 0
            if State.Flags.LockQuestTarget then
                State.LockedQuestTarget = target
                State.LockedQuestTask = currentTask.Name
            end
            return target, currentTask, name
        end
    end

    local markerPos = objectivePosition(marker)
    if typeof(markerPos) == "Vector3" then
        local bestMarkerTarget, bestMarkerDist
        for _, hostile in ipairs(rawHostiles) do
            local rr = modelRoot(hostile)
            if rr then
                local d = (rr.Position - markerPos).Magnitude
                if d <= Config.QuestTargetMarkerRadius
                    and (bestMarkerDist == nil or d < bestMarkerDist) then
                    bestMarkerTarget, bestMarkerDist = hostile, d
                end
            end
        end

        if bestMarkerTarget then
            local resolvedName = candidates[1] or bestMarkerTarget.Name
            State.FarmQuestResolvedTargetName = resolvedName
            State.FarmQuestTargetWaitSince = 0
            if State.Flags.LockQuestTarget then
                State.LockedQuestTarget = bestMarkerTarget
                State.LockedQuestTask = currentTask.Name
            end
            return bestMarkerTarget, currentTask, resolvedName
        end
    end

    if #candidates == 0 then
        local best, bestScore = nil, 0
        for _, hostile in ipairs(rawHostiles) do
            local score = QuestFarm.infoScore(questName, info, hostile)
            if score > bestScore then
                best, bestScore = hostile, score
            end
        end
        if best and bestScore >= 120 then
            State.FarmQuestResolvedTargetName = best.Name
            State.FarmQuestTargetWaitSince = 0
            if State.Flags.LockQuestTarget then
                State.LockedQuestTarget = best
                State.LockedQuestTask = currentTask.Name
            end
            return best, currentTask, best.Name
        end
    end

    if State.FarmQuestTargetWaitSince == 0 then
        State.FarmQuestTargetWaitSince = os.clock()
    end
    local expected = candidates[1] or currentTask.Name
    State.FarmQuestResolvedTargetName = expected
    return nil, currentTask, expected
end

function QuestFarm.grindCandidates(excludeName)
    local now = os.clock()
    if State.GrindListAt and now - State.GrindListAt < 20 and State.GrindListExclude == excludeName then
        return State.GrindList
    end
    State.GrindListAt = now
    State.GrindListExclude = excludeName
    State.GrindList = {}
    local level = QuestFarm.playerLevel()
    if level <= 0 or not Native.Quests or type(Native.Quests.Holder) ~= "table" then return State.GrindList end
    local list = {}
    for questName, info in pairs(Native.Quests.Holder) do
        if type(questName) == "string" and questName ~= excludeName and type(info) == "table" and info.QuestInstance
            and (info.Category or "Combat") == "Combat"
            and QuestFarm.isMobKillQuest(questName, info)
            and not QuestFarm.questTargetsBoss(questName, info) then
            local reqLevel = QuestFarm.requiredLevel(questName, info)
            if reqLevel <= level then
                table.insert(list, { Name = questName, Info = info, Level = reqLevel })
            end
        end
    end
    table.sort(list, function(x, y) return x.Level > y.Level end)
    for index = 1, math.min(3, #list) do
        table.insert(State.GrindList, list[index])
    end
    return State.GrindList
end

function QuestFarm.grindTarget(questName, info)
    if not questName or type(info) ~= "table" then return nil end
    local names = {}
    for key in pairs(type(info.Markers) == "table" and info.Markers or {}) do
        local base = lower(tostring(key)):gsub("%s+defeated$", ""):gsub("%s+killed$", ""):gsub("^defeat%s+", ""):gsub("s$", "")
        if #base >= 4 then table.insert(names, base) end
    end
    local best, bestScore, bestDist
    for _, model in ipairs(collectHostiles("", true, false, 600)) do
        local score = QuestFarm.infoScore(questName, info, model)
        local key = lower(model.Name)
        for _, base in ipairs(names) do
            if string.find(key, base, 1, true) or (#key >= 4 and string.find(base, key, 1, true)) then
                score = math.max(score, 100)
            end
        end
        if score >= 70 then
            local d = distanceTo(model)
            if not bestScore or score > bestScore or (score == bestScore and d < bestDist) then
                best, bestScore, bestDist = model, score, d
            end
        end
    end
    return best
end

function QuestFarm.grindArea(info)
    if type(info) ~= "table" then return nil end
    for _, marker in pairs(type(info.Markers) == "table" and info.Markers or {}) do
        local pos = objectivePosition(marker)
        if typeof(pos) == "Vector3" then return pos end
        local raw = type(marker) == "table" and marker.Position
        if typeof(raw) == "Vector3" then return raw end
        if typeof(raw) == "CFrame" then return raw.Position end
    end
    if typeof(info.Position) == "Vector3" then return info.Position end
    return nil
end

function QuestFarm.grindPick(excludeName)
    local now = os.clock()
    local cached = State.GrindTarget
    if cached and aliveModel(cached) and State.GrindTargetExclude == excludeName then
        return cached
    end
    if now - (State.GrindScanAt or 0) < 1 then return nil end
    State.GrindScanAt = now
    State.GrindTarget = nil
    State.GrindTargetExclude = excludeName
    local candidates = QuestFarm.grindCandidates(excludeName)
    for _, candidate in ipairs(candidates) do
        local target = QuestFarm.grindTarget(candidate.Name, candidate.Info)
        if target then
            State.GrindTarget = target
            return target
        end
    end
    local first = candidates[1]
    local area = first and QuestFarm.grindArea(first.Info)
    if area and distanceTo(area) > 60 and now - (State.LastGrindTravel or 0) >= 3 then
        State.LastGrindTravel = now
        teleportToPosition(area, 5)
        State.FarmQuestStatus = string.format("Lv.%d | going to %s mobs", QuestFarm.playerLevel(), first.Name)
    end
    return nil
end

function QuestFarm.fillerTick(questName)
    return QuestFarm.grindPick(questName)
end

function QuestFarm.fillerMode(questName)
    if State.FillerModeQuest ~= questName then return false end
    if os.clock() < (State.FillerModeUntil or 0) then return true end
    State.FillerModeQuest = nil
    State.TargetWaitQuest = questName
    State.TargetWaitSince = os.clock()
    return false
end

function QuestFarm.questTargetFound(questName)
    State.FillerModeQuest = nil
    State.TargetWaitQuest = nil
    State.FillerCycles = State.FillerCycles or {}
    if questName then State.FillerCycles[questName] = nil end
end

function QuestFarm.waitFiller(questName)
    local now = os.clock()
    if State.TargetWaitQuest ~= questName then
        State.TargetWaitQuest = questName
        State.TargetWaitSince = now
    end
    if State.Flags.FarmDuringQuestCooldown == false or now - (State.TargetWaitSince or now) < 15 then
        return nil
    end
    State.FillerCycles = State.FillerCycles or {}
    local cycles = (State.FillerCycles[questName] or 0) + 1
    State.FillerCycles[questName] = cycles
    if cycles > 4 then
        State.FillerCycles[questName] = nil
        State.TargetWaitQuest = nil
        local activeName, _, activeQuest = QuestFarm.activeCombat()
        if activeName == questName and activeQuest then
            QuestFarm.removeActive(activeQuest)
        end
        QuestFarm.markUnavailable(questName, "quest mob does not spawn", Config.QuestAbandonCooldown)
        State.FarmQuestStatus = "Quest abandoned (mob does not spawn): " .. questName
        return nil
    end
    State.FillerModeQuest = questName
    State.FillerModeUntil = now + 90
    return QuestFarm.fillerTick(questName)
end

function QuestFarm.moveToKillArea(questName, info, taskObj, expectedTarget)
    if not taskObj or not QuestFarm.isKillTask(info, taskObj) then
        return false
    end

    local now = os.clock()
    if now - (State.LastQuestMobTravel or 0) < Config.QuestMobTravelDelay then
        return false
    end

    local marker
    if Native.Quests and type(Native.Quests.GetTaskMarker) == "function" then
        pcall(function()
            marker = Native.Quests.GetTaskMarker(info, taskObj)
        end)
    end

    local pos = objectivePosition(marker)
    if not pos and type(info) == "table" then
        if typeof(info.Position) == "Vector3" then
            pos = info.Position
        elseif typeof(info.Position) == "CFrame" then
            pos = info.Position.Position
        end
    end

    if typeof(pos)~="Vector3" then pos=rememberedNPCPosition(expectedTarget or (taskObj and taskObj.Name)) end
    if typeof(pos)~="Vector3" then return false end

    local giverName = QuestFarm.giverName(questName, info)
    local giver = giverName and findNPCByName(giverName, true) or nil
    local giverRoot = giver and modelRoot(giver) or nil
    if giverRoot and (giverRoot.Position - pos).Magnitude <= 8 then
        return false
    end

    if distanceTo(pos) > Config.QuestMobTravelDistance then
        State.LastQuestMobTravel = now
        teleportToPosition(pos, 5)
        State.FarmQuestStatus = "Quest active - going to mob area: " .. tostring(expectedTarget or taskObj.Name)
        setStatus(State.FarmQuestStatus)
        return true
    end

    return false
end

function QuestFarm.removeActive(activeQuest)
    if not activeQuest then
        return false
    end
    if os.clock() - State.LastQuestAction < 1.25 then
        return false
    end
    State.LastQuestAction = os.clock()
    return signalToServer("RemoveQuest", activeQuest.Name)
end

function QuestFarm.isDoing(questName)
    if not questName or questName == "" then
        return false
    end
    return QuestFarm.questState(questName) == "Doing"
end

function QuestFarm.confirmedDoing(questName)
    if not QuestFarm.isDoing(questName) then
        return false
    end

    local activeName, activeInfo, activeQuest = QuestFarm.activeCombat()
    return activeName == questName
        and activeInfo ~= nil
        and activeQuest ~= nil
        and activeQuest.Parent ~= nil
end

function QuestFarm.resetPrep(reason)
    State.FarmQuestPhase = "Idle"
    State.FarmQuestPendingName = ""
    State.FarmQuestPendingSince = 0
    State.FarmQuestRetryCount = 0
    State.FarmQuestResolvedTargetName = ""
    State.FarmQuestTargetWaitSince = 0
    State.LastQuestMobTravel = 0
    State.LockedQuestTarget = nil
    State.LockedQuestTask = ""
    State.QuestWatchdogSignature = ""
    State.QuestWatchdogSince = os.clock()
    if reason then
        State.FarmQuestStatus = reason
    end
end

function QuestFarm.clickGuiButton(button)
    if not button then
        return false
    end
    if type(firesignal) == "function" then
        local ok = pcall(firesignal, button.MouseButton1Click)
        if ok then
            return true
        end
    end
    if type(getconnections) == "function" then
        local ok, connections = pcall(getconnections, button.MouseButton1Click)
        if ok and type(connections) == "table" and #connections > 0 then
            for _, connection in ipairs(connections) do
                pcall(function()
                    connection:Fire()
                end)
            end
            return true
        end
    end
    return false
end

function QuestFarm.dialogueParts()
    local holder = PlayerGui:FindFirstChild("ComponentsHolder")
    local frame = holder and holder:FindFirstChild("DialogueFrame")
    local actual = frame and frame:FindFirstChild("Actual")
    if not actual then
        return nil
    end
    return actual, actual:FindFirstChild("ButtonHolder"), actual:FindFirstChild("ClickDetector")
end

QuestFarm.YapCache = {}

function QuestFarm.yapTree(npcName)
    local cached = QuestFarm.YapCache[npcName]
    if cached ~= nil and (cached ~= false or os.clock() - (QuestFarm.YapMissAt or 0) < 30) then
        return cached or nil
    end
    local tree = false
    local ouwland = ReplicatedStorage:FindFirstChild("Ouwland")
    local content = ouwland and ouwland:FindFirstChild("Content")
    for _, region in ipairs(content and content:GetChildren() or {}) do
        local npcContents = region:FindFirstChild("NpcContents")
        local dialogues = npcContents and npcContents:FindFirstChild("Dialogues")
        local yap = dialogues and dialogues:FindFirstChild("Yap")
        local module = yap and yap:FindFirstChild(npcName)
        if module and module:IsA("ModuleScript") then
            local ok, result = pcall(require, module)
            if ok and type(result) == "table" then
                tree = result
                break
            end
        end
    end
    QuestFarm.YapCache[npcName] = tree
    if not tree then QuestFarm.YapMissAt = os.clock() end
    return tree or nil
end

function QuestFarm.dialogueRoute(npcName, questName)
    local tree = npcName and QuestFarm.yapTree(npcName)
    if not tree or type(tree[npcName]) ~= "table" then return nil end
    local queue = { { Node = npcName, Path = {} } }
    local seen = { [npcName] = true }
    local head = 1
    while queue[head] do
        local current = queue[head]
        head = head + 1
        local node = tree[current.Node]
        local answers = type(node) == "table" and node.Answers
        if type(answers) == "table" then
            if answers[questName] ~= nil then
                local path = table.clone(current.Path)
                table.insert(path, questName)
                return path
            end
            for label, target in pairs(answers) do
                if type(target) == "string" and type(tree[target]) == "table" and not seen[target] then
                    seen[target] = true
                    local path = table.clone(current.Path)
                    table.insert(path, label)
                    table.insert(queue, { Node = target, Path = path })
                end
            end
        elseif answers == true and type(node.IfTrue) == "string" and type(tree[node.IfTrue]) == "table" and not seen[node.IfTrue] then
            seen[node.IfTrue] = true
            local path = table.clone(current.Path)
            table.insert(path, true)
            table.insert(queue, { Node = node.IfTrue, Path = path })
        end
    end
    return nil
end

function QuestFarm.followDialogueRoute(questName)
    local giverName = State.FarmQuestGiver ~= "" and State.FarmQuestGiver or nil
    local path = giverName and QuestFarm.dialogueRoute(giverName, questName)
    if not path then return false end
    local _, buttons = QuestFarm.dialogueParts()
    if not buttons then return false end
    for index = #path, 1, -1 do
        local label = path[index]
        if type(label) == "string" then
            local entry = buttons:FindFirstChild(label)
            local button = entry and entry:FindFirstChildWhichIsA("TextButton", true)
            if button and QuestFarm.clickGuiButton(button) then
                return true, label
            end
        end
    end
    for _, label in ipairs(path) do
        if label == true then
            QuestFarm.advanceDialogue()
            return true, "continue"
        end
    end
    return false
end

function QuestFarm.clickDialogueChoice(questName)
    local _, buttons = QuestFarm.dialogueParts()
    local entry = buttons and buttons:FindFirstChild(questName)
    local button = entry and entry:FindFirstChildWhichIsA("TextButton", true)
    return QuestFarm.clickGuiButton(button)
end

function QuestFarm.advanceDialogue()
    local _, _, clickDetector = QuestFarm.dialogueParts()
    return QuestFarm.clickGuiButton(clickDetector)
end

function QuestFarm.closeDialogue()
    local _, buttons = QuestFarm.dialogueParts()
    if not buttons then
        return false
    end
    for _, label in ipairs(buttons:GetDescendants()) do
        if label:IsA("TextLabel") and label.Text == "Close" then
            local entry = label:FindFirstAncestorWhichIsA("Frame")
            while entry and entry.Parent ~= buttons do
                entry = entry.Parent
            end
            local button = entry and entry:FindFirstChildWhichIsA("TextButton", true)
            if QuestFarm.clickGuiButton(button) then
                return true
            end
        end
    end
    return false
end

function QuestFarm.tryAdvanceObjective()
    if not State.Flags.AutoTurnInFarmQuest then
        return false
    end

    local activeName, activeInfo = QuestFarm.activeCombat()
    if activeName and activeInfo then
        local _, currentTask = QuestFarm.taskTarget()
        if currentTask and QuestFarm.isKillTask(activeInfo, currentTask) then
            return false
        end
    end

    local objective = activeQuestObjective()
    if not objective or not objective.Marker then
        return false
    end

    local marker = objective.Marker
    local npcName = marker.Npc or marker.npc or marker.useName
    if npcName then
        npcName = tostring(npcName):gsub("%-AddedByAreaLocator$", "")
        local npc = findNPCByName(npcName, true)
        if npc then
            local okFarm, farmable = pcall(isFarmableNPC, npc)
            if not (okFarm and farmable == true) then
                local root = modelRoot(npc)
                if root and distanceTo(root) > Config.FarmQuestInteractDistance then
                    teleportToPosition(root, 3)
                    State.FarmQuestStatus = "Quest objective - going to " .. tostring(npcName)
                    return true
                end
                local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt and os.clock() - State.LastQuestAction > 1.0 then
                    State.LastQuestAction = os.clock()
                    firePrompt(prompt)
                    State.FarmQuestStatus = "Quest objective - interacting with " .. tostring(npcName)
                    return true
                end
            end
        end
        return false
    end

    local pos = objectivePosition(marker)
    if pos and distanceTo(pos) > Config.FarmQuestInteractDistance then
        teleportToPosition(pos, 3)
        State.FarmQuestStatus = "Quest objective - moving to " .. tostring(objective.TaskName)
        return true
    end

    return false
end

function QuestFarm.advanceTurnInDialogue()
    local actual, buttons = QuestFarm.dialogueParts()
    if not actual then
        return false
    end
    if buttons then
        for _, label in ipairs(buttons:GetDescendants()) do
            if label:IsA("TextLabel") then
                local text = lower(label.Text)
                if string.find(text, "complete", 1, true) or string.find(text, "turn in", 1, true)
                    or string.find(text, "claim", 1, true) or string.find(text, "finish", 1, true)
                    or string.find(text, "reward", 1, true) then
                    local entry = label:FindFirstAncestorWhichIsA("Frame")
                    while entry and entry.Parent ~= buttons do
                        entry = entry.Parent
                    end
                    local button = entry and entry:FindFirstChildWhichIsA("TextButton", true)
                    if QuestFarm.clickGuiButton(button) then
                        return true
                    end
                end
            end
        end
    end
    return QuestFarm.advanceDialogue()
end

function QuestFarm.tryTurnIn()
    if not State.Flags.AutoTurnInFarmQuest then
        return false
    end

    local questName, info, quest = QuestFarm.activeCombat()
    if not questName or not info or not quest then
        return false
    end

    local tasks = quest:FindFirstChild("Tasks")
    if tasks then
        for _, taskObj in ipairs(tasks:GetChildren()) do
            local value = taskObj:FindFirstChild("Value")
            local max = taskObj:FindFirstChild("Max")
            if value and max and value.Value < max.Value then
                return false
            end
        end
    end

    if QuestFarm.dialogueParts() then
        QuestFarm.advanceTurnInDialogue()
        State.FarmQuestStatus = "Quest done - finishing dialogue"
        return true
    end

    local giverName = QuestFarm.giverName(questName, info)
    local giver = giverName and findNPCByName(giverName, true) or nil
    if giver then
        local root = modelRoot(giver)
        if root and distanceTo(root) > Config.FarmQuestInteractDistance then
            teleportToPosition(root, 3)
            State.FarmQuestStatus = "Quest done - returning to " .. tostring(giverName)
            return true
        end

        local prompt = giver:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt and os.clock() - State.LastQuestAction > 1.0 then
            State.LastQuestAction = os.clock()
            firePrompt(prompt)
            State.FarmQuestStatus = "Quest done - talking to " .. tostring(giverName)
            return true
        end
    elseif typeof(info.Position) == "Vector3" and distanceTo(info.Position) > Config.FarmQuestInteractDistance then
        teleportToPosition(info.Position, 3)
        State.FarmQuestStatus = "Quest done - returning to quest position"
        return true
    end

    return false
end

function QuestFarm.ensureQuest(questName, info, targetName, force)
    if force ~= true and (not State.Flags.AutoFarmQuest or not State.Flags.AutoFarm) then
        return true
    end
    if not questName or not info then
        State.FarmQuestStatus = "Waiting for quest data"
        State.FarmQuestPhase = "NoQuest"
        return false
    end

    local now = os.clock()
    State.FarmQuestName = questName
    State.FarmQuestTarget = targetName or State.ProgressionQuestTarget or ""
    State.FarmQuestGiver = QuestFarm.giverName(questName, info) or ""

    if QuestFarm.confirmedDoing(questName) then
        QuestFarm.clearUnavailable(questName)
        State.FarmQuestPhase = "Ready"
        State.FarmQuestPendingName = ""
        State.FarmQuestPendingSince = 0
        State.FarmQuestRetryCount = 0
        State.FarmQuestStatus = "Quest active: " .. questName
        return true
    end

    local activeName, _, activeQuest = QuestFarm.activeCombat()
    if activeName and activeName ~= questName then
        State.FarmQuestPhase = "WrongQuest"
        State.FarmQuestStatus = "Wrong combat quest active: " .. activeName
        if State.Flags.ReplaceFarmQuest then
            if QuestFarm.removeActive(activeQuest) then
                State.FarmQuestBusyUntil = now + 0.8
                State.FarmQuestStatus = "Removing wrong quest: " .. activeName
                setStatus(State.FarmQuestStatus)
            end
        end
        return false
    end

    if State.FarmQuestPendingName == questName then
        State.FarmQuestPhase = "Confirm"
        local elapsed = now - (State.FarmQuestPendingSince or now)
        if elapsed < Config.FarmQuestConfirmTimeout then
            State.FarmQuestStatus = string.format("Waiting quest confirmation: %s (%.1fs)", questName, elapsed)
            return false
        end
        State.FarmQuestPendingName = ""
        State.FarmQuestPendingSince = 0
        State.FarmQuestPhase = "Unavailable"
        State.FarmQuestStatus = "Quest was not accepted - trying another quest"
        QuestFarm.markUnavailable(questName, "server did not confirm AddQuest", Config.QuestConfirmFailCooldown)
        setStatus(State.FarmQuestStatus)
        return false
    end

    if now < (State.FarmQuestBusyUntil or 0) then
        return false
    end

    local can, reasonA, reasonB = true, nil, nil
    if Native.Quests and type(Native.Quests.CanAddQuest) == "function" then
        local ok
        ok, can, reasonA, reasonB = pcall(Native.Quests.CanAddQuest, LocalPlayer, questName)
        if not ok then
            can = false
        end
    end

    if can ~= true then
        State.FarmQuestPhase = "Blocked"
        if reasonA == 1 then
            if QuestFarm.confirmedDoing(questName) then
                State.FarmQuestPhase = "Ready"
                State.FarmQuestStatus = "Quest active: " .. questName
                return true
            end
            State.FarmQuestStatus = "Quest already present - waiting replication"
        elseif reasonA == true then
            State.FarmQuestStatus = "Quest cooldown: " .. questName
        elseif reasonA == 2 then
            State.FarmQuestStatus = "Quest already completed: " .. questName
        elseif reasonB then
            State.FarmQuestStatus = "Quest category occupied: " .. tostring(reasonB)
        else
            State.FarmQuestStatus = "Quest locked/requirements: " .. questName
        end
        if force == true and reasonA ~= 1 and not reasonB then
            QuestFarm.markUnavailable(questName, State.FarmQuestStatus, Config.QuestUnavailableCooldown)
        end
        return false
    end

    if QuestFarm.dialogueParts() then
        State.DialogueOpenSince = State.DialogueOpenSince or now
        if QuestFarm.clickDialogueChoice(questName) then
            State.DialogueOpenSince = nil
            State.LastFarmQuestAccept = now
            State.FarmQuestPendingName = questName
            State.FarmQuestPendingSince = now
            State.FarmQuestPhase = "Confirm"
            State.FarmQuestBusyUntil = now + 0.4
            State.FarmQuestStatus = "Quest chosen in dialogue: " .. questName
            setStatus(State.FarmQuestStatus)
            return false
        end

        local routed, routeStep = QuestFarm.followDialogueRoute(questName)
        if routed and now - State.DialogueOpenSince <= Config.DialogueStuckTimeout then
            State.FarmQuestBusyUntil = now + 0.6
            State.FarmQuestStatus = "Dialogue - choosing " .. tostring(routeStep)
            return false
        end

        if now - State.DialogueOpenSince > Config.DialogueStuckTimeout then
            QuestFarm.closeDialogue()
            QuestFarm.markUnavailable(questName, "dialogue offers no choice", Config.QuestNoChoiceCooldown)
            State.DialogueOpenSince = nil
            State.FarmQuestPhase = "Idle"
            State.FarmQuestBusyUntil = now + 0.5
            State.FarmQuestStatus = "Dialogue had no matching choice - closed"
            return false
        end

        QuestFarm.advanceDialogue()
        State.FarmQuestBusyUntil = now + 0.35
        State.FarmQuestStatus = "Dialogue open - waiting for quest choice"
        return false
    end
    State.DialogueOpenSince = nil

    local giverName = State.FarmQuestGiver
    local giver = giverName ~= "" and findNPCByName(giverName, true) or nil
    local giverPos = nil

    if giver then
        local root = modelRoot(giver)
        giverPos = root and root.Position or nil
    else
        giverPos = QuestFarm.giverPosition(giverName, info)
    end

    if typeof(giverPos) == "Vector3"
        and distanceTo(giverPos) > Config.FarmQuestInteractDistance then
        State.FarmQuestPhase = "Travel"
        teleportToPosition(giverPos, 3)
        State.FarmQuestBusyUntil = now + 0.45
        State.FarmQuestStatus = "Going to quest NPC: " .. tostring(giverName ~= "" and giverName or questName)
        setStatus(State.FarmQuestStatus)
        return false
    end

    if giverName ~= "" then
        giver = findNPCByName(giverName, true)
    end

    if giverName ~= "" and not giver then
        State.FarmQuestPhase = "GiverUnavailable"
        State.FarmQuestStatus = "Quest NPC unavailable: " .. giverName .. " | trying another quest"
        QuestFarm.markUnavailable(questName, "giver unavailable: " .. giverName, Config.QuestGiverMissingCooldown)
        setStatus(State.FarmQuestStatus)
        return false
    end

    if giver then
        local prompt = giver:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt and State.FarmQuestPhase ~= "Prompted" then
            State.FarmQuestPhase = "Prompted"
            firePrompt(prompt)
            State.FarmQuestBusyUntil = now + Config.FarmQuestPromptDelay
            State.FarmQuestStatus = "Talking to " .. giverName .. "..."
            setStatus(State.FarmQuestStatus)
            return false
        end
    end

    if now - (State.LastFarmQuestAccept or 0) < Config.FarmQuestAcceptRetry then
        State.FarmQuestPhase = "AcceptWait"
        State.FarmQuestStatus = "Waiting before quest accept retry: " .. questName
        return false
    end

    State.LastFarmQuestAccept = now
    State.FarmQuestPhase = "Accept"
    local ok, acceptReason, acceptPath = requestQuestAccept(questName)
    if ok then
        State.FarmQuestPendingName = questName
        State.FarmQuestPendingSince = now
        State.FarmQuestRetryCount = (State.FarmQuestRetryCount or 0) + 1
        State.FarmQuestPhase = "Confirm"
        State.FarmQuestBusyUntil = now + 0.15
        State.FarmQuestStatus = "Quest requested via " .. tostring(acceptPath or "client")
            .. " - waiting server confirmation: " .. questName
        setStatus(State.FarmQuestStatus)
        return false
    end

    State.FarmQuestPhase = "Failed"
    State.FarmQuestStatus = "AddQuest refused: " .. tostring(acceptReason or questName)
    QuestFarm.markUnavailable(questName, acceptReason or "AddQuest refused", Config.QuestUnavailableCooldown)
    setStatus(State.FarmQuestStatus)
    return false
end

State.QuestSelected = State.QuestSelected or {}

function QuestFarm.activateSelectedTick()
    if not State.Flags.AutoActivateQuest then
        return
    end
    if State.Flags.AutoQuestProgression == true or next(State.QuestSelected) == nil then
        return
    end
    if not Native.Quests or type(Native.Quests.Holder) ~= "table" then
        return
    end

    local now = os.clock()
    if now - (State.LastQuestActivateTick or 0) < 0.4 then
        return
    end
    State.LastQuestActivateTick = now

    local activeName, _, activeQuest = QuestFarm.activeCombat()
    if activeName then
        if State.QuestSelected[activeName] then
            QuestFarm.tryTurnIn()
        elseif State.Flags.ReplaceFarmQuest then
            QuestFarm.removeActive(activeQuest)
        end
        return
    end

    local bestName, bestInfo, bestLevel
    for questName in pairs(State.QuestSelected) do
        local info = Native.Quests.Holder[questName]
        if type(info) == "table"
            and QuestFarm.isMobKillQuest(questName, info)
            and not QuestFarm.isUnavailable(questName)
            and (QuestFarm.questState(questName) ~= "Done" or info.LogCompletion ~= true) then
            local level = QuestFarm.requiredLevel(questName, info)
            if not bestName or level < bestLevel or (level == bestLevel and questName < bestName) then
                bestName, bestInfo, bestLevel = questName, info, level
            end
        end
    end

    if not bestName then
        State.FarmQuestStatus = "Selected quests not available"
        return
    end
    QuestFarm.ensureQuest(bestName, bestInfo, "selected quest", true)
end

function QuestFarm.ensure(model)
    if not State.Flags.AutoFarmQuest or not State.Flags.AutoFarm then
        return true
    end
    if not model then
        State.FarmQuestStatus = "Waiting for NPC target"
        State.FarmQuestPhase = "Target"
        return false
    end

    local questName, info = QuestFarm.findForModel(model)
    if not questName or not info then
        State.FarmQuestName = ""
        State.FarmQuestGiver = ""
        State.FarmQuestTarget = model.Name
        State.FarmQuestPhase = "NoQuest"
        State.FarmQuestStatus = "No combat quest found for " .. model.Name
        return State.Flags.StrictFarmQuest ~= true
    end

    return QuestFarm.ensureQuest(questName, info, model.Name)
end

State.BossOps = State.BossOps or {}

State.BossOps.matches = function(model)
    if not aliveModel(model) or isCivilianNPC(model) or isPlayerCharacter(model) then
        return false
    end
    local queue = State.BossQueue
    if queue and #queue > 0 then
        local key = lower(model.Name)
        for _, name in ipairs(queue) do
            if lower(name) == key then return true end
        end
        return false
    end
    if State.EndGameActive then return false end
    local filter = trim(State.BossFilter)
    if filter == "" then
        return true
    end
    local title = tostring(model:GetAttribute("Title") or "")
    return contains(model.Name, filter) or contains(title, filter)
end

State.BossOps.exactMatches = function(name, pool)
    local wanted = lower(trim(name))
    local now = os.clock()
    local out = {}
    for _, model in ipairs(pool or collectBosses("")) do
        local skippedUntil = State.BossOps.skip[model]
        if aliveModel(model) and lower(model.Name) == wanted and (not skippedUntil or now >= skippedUntil) then
            table.insert(out, model)
        end
    end
    return out
end

State.BossOps.lock = function(model, entry, index)
    State.BossQueueIndex = index
    State.BossFilter = entry
    State.CurrentBoss = model
    State.BossLock = model
    State.BossStatus = string.format("Queue %d/%d: %s", index, #State.BossQueue, model.Name)
end

State.BossOps.endGameNames = function()
    local names, seen = {}, {}
    local ok, tags = pcall(CollectionService.GetTagged, CollectionService, "BossTag")
    if ok and tags then
        for _, tag in ipairs(tags) do
            local holder = tag.Parent
            local name = (holder and holder ~= workspace) and holder.Name or tag.Name
            if name ~= "" and not seen[name] and tostring(tag:GetAttribute("Chest") or "") == State.WorldChestName then
                seen[name] = true
                table.insert(names, name)
            end
        end
    end
    table.sort(names, function(a, b) return lower(a) < lower(b) end)
    return names
end

State.BossOps.tagFor = function(name)
    local wanted = lower(trim(name))
    local ok, tags = pcall(CollectionService.GetTagged, CollectionService, "BossTag")
    if not ok or not tags then return nil end
    for _, tag in ipairs(tags) do
        local holder = tag.Parent
        if holder and lower(holder.Name) == wanted then return tag end
        if lower(tostring(tag:GetAttribute("NpcCode") or "")) == wanted then return tag end
    end
    return nil
end

State.BossOps.scout = function()
    if State.BossScouting then return end
    State.BossScouting = true
    task.spawn(function()
        pcall(function()
            local queue = table.clone(State.BossQueue)
            local count = #queue
            local startIndex = State.BossQueueIndex
            local pool = collectBosses("")
            for step = 0, count - 1 do
                if not State.Flags.AutoBoss or State.Destroyed or #State.BossQueue == 0 or State.BossLock ~= nil then return end
                local index = ((startIndex - 1 + step) % count) + 1
                local entry = queue[index]
                local boss = chooseNearest(State.BossOps.exactMatches(entry, pool))
                if not boss then
                    local tag = State.BossOps.tagFor(entry)
                    local center = tag and tag:GetAttribute("Center")
                    if typeof(center) == "Vector3" then
                        local holder = tag.Parent
                        local despawnedAt = holder and tonumber(holder:GetAttribute("DespawnedAt"))
                        local spawnTime = tonumber(tag:GetAttribute("SpawnTime"))
                        local remaining = (despawnedAt and spawnTime)
                            and (despawnedAt + spawnTime - workspace:GetServerTimeNow()) or 0
                        if remaining > 5 and remaining < 900 then
                            State.BossStatus = string.format("%s respawns in %ds", entry, math.floor(remaining))
                        else
                            local _, _, root = getCharacter()
                            if root and (root.Position - center).Magnitude > Config.BossScoutNearDistance then
                                State.BossStatus = "Checking spawn: " .. entry
                                local ground = State.TravelOps.groundAt(center)
                                teleportToPosition(ground or center, ground and 3 or 6)
                            end
                            local deadline = os.clock() + Config.BossScoutWait
                            while os.clock() < deadline and not boss and State.Flags.AutoBoss and not State.Destroyed do
                                task.wait(0.5)
                                boss = chooseNearest(State.BossOps.exactMatches(entry))
                            end
                        end
                    end
                end
                if boss then
                    State.BossOps.lock(boss, entry, index)
                    return
                end
                State.FarmProgressAt = os.clock()
            end
            State.BossStatus = "Scouted all spawns: none spawned"
        end)
        State.BossScoutDoneAt = os.clock()
        State.BossScouting = false
    end)
end

State.BossOps.reset = function(reason)
    State.CurrentBoss = nil
    State.BossLock = nil
    State.LastBossScan = 0
    State.BossStatus = reason or "Idle"
    State.FarmPlannerForce = true
end

State.BossOps.skip = setmetatable({}, {__mode="k"})

State.BossOps.giveUp = function(model)
    State.BossOps.skip[model] = os.clock() + Config.FarmSkipDuration
    State.CurrentBoss = nil
    State.BossLock = nil
    State.LastBossScan = 0
    State.BossStatus = "Boss not taking damage - retrying"
    State.FarmPlannerForce = true
end

State.BossOps.acquire = function(force)
    local locked = State.BossLock
    if aliveModel(locked) and State.BossOps.matches(locked) then
        State.CurrentBoss = locked
        State.BossStatus = "Locked: " .. locked.Name
        return locked
    end

    local current = State.CurrentBoss
    if aliveModel(current) and State.BossOps.matches(current) then
        State.BossLock = current
        State.BossStatus = "Locked: " .. current.Name
        return current
    end

    local now = os.clock()
    if force ~= true and now - (State.LastBossScan or 0) < Config.BossScanDelay then
        return nil
    end
    State.LastBossScan = now

    if State.EndGameActive and #State.BossQueue == 0 then
        State.BossOps.setQueue(State.BossOps.endGameNames())
    end

    local queue = State.BossQueue
    if State.EndGameActive and #queue == 0 then
        State.CurrentBoss = nil
        State.BossLock = nil
        State.BossStatus = "End Game Farm: no world chest boss found"
        return nil
    end
    if #queue > 0 then
        local pool = collectBosses("")
        for step = 0, #queue - 1 do
            local index = ((State.BossQueueIndex - 1 + step) % #queue) + 1
            local entry = queue[index]
            local boss = chooseNearest(State.BossOps.exactMatches(entry, pool))
            if boss then
                State.BossOps.lock(boss, entry, index)
                return boss
            end
        end
        State.BossFilter = ""
        State.CurrentBoss = nil
        State.BossLock = nil
        if State.BossScouting then
            State.FarmProgressAt = now
            return nil
        end
        if State.Flags.AutoBoss and now - (State.BossScoutDoneAt or 0) >= Config.BossScoutCooldown then
            State.FarmProgressAt = now
            State.BossOps.scout()
            return nil
        end
        State.BossStatus = "Queue: no listed boss spawned"
        return nil
    end

    local candidates = {}
    for _, model in ipairs(collectBosses(State.BossFilter)) do
        local skippedUntil = State.BossOps.skip[model]
        if not skippedUntil or now >= skippedUntil then
            table.insert(candidates, model)
        end
    end
    local boss = chooseNearest(candidates)
    State.CurrentBoss = boss
    State.BossLock = boss
    State.BossStatus = boss and ("Target: " .. boss.Name) or "Waiting for boss"
    return boss
end

State.BossOps.refreshChoices = function()
    local bosses=collectBosses("")
    local names={}
    local seen={}
    for _,boss in ipairs(bosses) do
        local name=trim(boss.Name)
        local key=lower(name)
        if name~="" and not seen[key] then
            seen[key]=true
            table.insert(names,name)
        end
    end
    table.sort(names,function(a,b) return lower(a)<lower(b) end)
    State.BossChoices=names
    return names
end

State.BossQueue = State.BossQueue or {}
State.BossQueueIndex = State.BossQueueIndex or 1

State.BossOps.queueText = function()
    return table.concat(State.BossQueue, ", ")
end

State.BossOps.setQueue = function(names)
    local queue = {}
    for _, name in ipairs(names) do
        name = trim(name)
        if name ~= "" and not table.find(queue, name) then
            table.insert(queue, name)
        end
    end
    if #queue == #State.BossQueue then
        local same = true
        for i, name in ipairs(queue) do
            if State.BossQueue[i] ~= name then same = false break end
        end
        if same then return State.BossQueue end
    end
    State.BossQueue = queue
    State.BossQueueIndex = 1
    State.BossSelectedName = ""
    State.BossFilter = ""
    State.BossOps.reset(#queue > 0 and ("Queue set: " .. #queue .. " boss(es)") or "Queue cleared")
    return queue
end

State.BossOps.parseQueue = function(text)
    local names = {}
    for name in string.gmatch(tostring(text or ""), "[^,;\n]+") do
        table.insert(names, name)
    end
    return State.BossOps.setQueue(names)
end

State.BossOps.queueAdd = function(name)
    local names = table.clone(State.BossQueue)
    table.insert(names, name)
    return State.BossOps.setQueue(names)
end

State.BossOps.advanceQueue = function()
    local count = #State.BossQueue
    if count > 0 then
        State.BossQueueIndex = (State.BossQueueIndex % count) + 1
    end
end

State.BossOps.queueLines = function()
    local lines = {}
    local pool = #State.BossQueue > 0 and collectBosses("") or {}
    for i, entry in ipairs(State.BossQueue) do
        local spawned = #State.BossOps.exactMatches(entry, pool)
        local marker = (i == State.BossQueueIndex and State.Flags.AutoBoss) and "> " or "  "
        table.insert(lines, string.format("%s%d. %s - %s", marker, i, entry,
            spawned > 0 and ("spawned x" .. spawned) or "not spawned"))
    end
    return #lines > 0 and table.concat(lines, "\n") or "Queue is empty"
end

State.BossOps.select = function(name)
    name=trim(name)
    if lower(name)=="nearest" then name="" end
    State.BossQueue = {}
    State.BossQueueIndex = 1
    State.BossSelectedName=name
    State.BossFilter=name
    State.BossOps.reset(name~="" and ("Selected boss: "..name) or "Selected boss: Nearest")
    if State.Flags.AutoBoss then
        State.BossOps.acquire(true)
    end
    return name~="" and name or "Nearest"
end

State.BossOps.cycle = function(step)
    local names=State.BossOps.refreshChoices()
    local choices={"Nearest"}
    for _,name in ipairs(names) do table.insert(choices,name) end

    local current=State.BossSelectedName~="" and State.BossSelectedName or "Nearest"
    local index=table.find(choices,current) or 1
    index=((index-1+(tonumber(step) or 1))%#choices)+1
    State.BossChoiceIndex=index
    return State.BossOps.select(choices[index])
end

State.MobLockOps = State.MobLockOps or {}

State.MobLockOps.prepareNetwork = function(now)
    now=now or os.clock()
    if now-(State.LastMobLockNetworkPrep or 0)<Config.MobLockNetworkPrepInterval then return end
    State.LastMobLockNetworkPrep=now
    local radius=tonumber(Config.MobLockSimulationRadius) or 1000000
    if type(setsimulationradius)=="function" then
        pcall(setsimulationradius,radius,radius)
    elseif type(sethiddenproperty)=="function" then
        pcall(sethiddenproperty,LocalPlayer,"SimulationRadius",radius)
        pcall(sethiddenproperty,LocalPlayer,"MaximumSimulationRadius",radius)
    end
end

State.MobLockOps.owns = function(root)
    if not root or not root.Parent or not root:IsA("BasePart") then return false end
    if type(isnetworkowner)=="function" then
        local ok,owned=pcall(isnetworkowner,root)
        if ok then return owned==true end
    end
    local ok,age=pcall(function() return root.ReceiveAge end)
    return ok and tonumber(age)==0
end

State.MobLockOps.expectedName = function()
    if State.Flags.AutoBoss then
        local boss=State.BossOps.acquire(false)
        return boss and boss.Name or trim(State.BossFilter)
    end
    if State.Flags.AutoFarm and State.Flags.AutoFarmQuest then
        local name=trim(State.FarmQuestResolvedTargetName)
        if name~="" then return name end
        name=trim(State.ProgressionQuestTarget)
        if name~="" then return name end
        name=trim(State.FarmQuestTarget)
        if name~="" then return name end
    end
    if aliveModel(State.CurrentTarget) then return State.CurrentTarget.Name end
    return trim(State.FarmFilter)
end

State.MobLockOps.matches = function(model,expected)
    if not aliveModel(model) or isCivilianNPC(model) or isPlayerCharacter(model) then return false end
    if trim(expected)=="" then return true end
    if QuestFarm.norm(model.Name)==QuestFarm.norm(expected) then return true end
    return QuestFarm.textScore(expected,QuestFarm.modelAliases(model))>=70
end

State.MobLockOps.release = function(model,keepAnchor)
    local entry=State.MobLockCache[model]
    if entry then
        safeDisconnect(entry.KnockbackConn)
        if entry.Attachment then pcall(function() entry.Attachment:Destroy() end) end
        if entry.PositionHold then pcall(function() entry.PositionHold:Destroy() end) end
        if entry.OrientationHold then pcall(function() entry.OrientationHold:Destroy() end) end
        local hum=entry.Humanoid
        if hum and hum.Parent then
            pcall(function()
                if entry.WalkSpeed~=nil then hum.WalkSpeed=entry.WalkSpeed end
                if entry.JumpPower~=nil then hum.JumpPower=entry.JumpPower end
                if entry.JumpHeight~=nil then hum.JumpHeight=entry.JumpHeight end
                if entry.AutoRotate~=nil then hum.AutoRotate=entry.AutoRotate end
            end)
        end
    end
    State.MobLockCache[model]=nil
    if keepAnchor~=true then State.MobLockAnchors[model]=nil end
end

State.MobLockOps.clear = function()
    local models={}
    for model,_ in pairs(State.MobLockCache) do table.insert(models,model) end
    for _,model in ipairs(models) do State.MobLockOps.release(model,false) end
    State.MobLockAnchors=setmetatable({}, {__mode="k"})
    State.MobLockCandidates={}
    State.MobLockNetworkCount=0
    State.MobLockGroupKey=""
    State.MobLockNextSlot=1
end

State.MobLockOps.removeKnockback = function(root)
    if not root then return end
    for _,child in ipairs(root:GetChildren()) do
        if child.Name=="combat_knockback" or child.Name=="combat_knockbackLast" then
            pcall(function() child:Destroy() end)
        end
    end
end

State.MobLockOps.makeAnchor = function(playerRoot,slot)
    local base=playerRoot.CFrame*CFrame.new(0,0,-Config.BringDistance)
    local maxSlots=math.max(1,math.floor(tonumber(Config.BringMaxMobs) or 1))
    local spread=slot==1 and 0 or Config.BringSpread
    local angle=((slot-1)/maxSlots)*math.pi*2
    local pos=base.Position+Vector3.new(math.cos(angle)*spread,0,math.sin(angle)*spread)
    local face=Vector3.new(playerRoot.Position.X,pos.Y,playerRoot.Position.Z)
    if (face-pos).Magnitude<0.1 then face=pos+Vector3.new(0,0,-1) end
    return CFrame.lookAt(pos,face)
end

State.MobLockOps.attachConstraints = function(entry)
    local root=entry and entry.Root
    if not root or not root.Parent then return false end
    if not entry.Attachment or entry.Attachment.Parent~=root then
        local attachment=Instance.new("Attachment")
        attachment.Name="Cryptic_MobLockAttachment"
        attachment.Parent=root
        entry.Attachment=attachment
    end
    if not entry.PositionHold or entry.PositionHold.Parent~=root then
        local align=Instance.new("AlignPosition")
        align.Name="Cryptic_MobLockPosition"
        align.Mode=Enum.PositionAlignmentMode.OneAttachment
        align.Attachment0=entry.Attachment
        align.ApplyAtCenterOfMass=true
        align.MaxForce=1e9
        align.MaxVelocity=1e6
        align.Responsiveness=200
        align.RigidityEnabled=true
        align.Position=entry.Anchor.Position
        align.Parent=root
        entry.PositionHold=align
    else
        entry.PositionHold.Position=entry.Anchor.Position
    end
    if not entry.OrientationHold or entry.OrientationHold.Parent~=root then
        local align=Instance.new("AlignOrientation")
        align.Name="Cryptic_MobLockOrientation"
        align.Mode=Enum.OrientationAlignmentMode.OneAttachment
        align.Attachment0=entry.Attachment
        align.MaxTorque=1e9
        align.MaxAngularVelocity=1e6
        align.Responsiveness=200
        align.RigidityEnabled=true
        align.CFrame=entry.Anchor-entry.Anchor.Position
        align.Parent=root
        entry.OrientationHold=align
    else
        entry.OrientationHold.CFrame=entry.Anchor-entry.Anchor.Position
    end
    return true
end

State.MobLockOps.acquire = function(model,root,playerRoot)
    local entry=State.MobLockCache[model]
    if entry and entry.Root==root then return entry end
    if entry then State.MobLockOps.release(model,true) end
    local hum=model:FindFirstChildOfClass("Humanoid")
    local slot=State.MobLockNextSlot or 1
    local anchor=State.MobLockAnchors[model]
    if not anchor then
        State.MobLockNextSlot=(slot%math.max(1,Config.BringMaxMobs))+1
        anchor=State.MobLockOps.makeAnchor(playerRoot,slot)
        State.MobLockAnchors[model]=anchor
    end
    entry={
        Root=root,
        Humanoid=hum,
        Anchor=anchor,
        WalkSpeed=hum and hum.WalkSpeed or nil,
        JumpPower=hum and hum.JumpPower or nil,
        JumpHeight=hum and hum.JumpHeight or nil,
        AutoRotate=hum and hum.AutoRotate or nil,
    }
    State.MobLockCache[model]=entry
    State.MobLockOps.removeKnockback(root)
    entry.KnockbackConn=root.ChildAdded:Connect(function(child)
        if State.Flags.BringFreeze~=true then return end
        if child.Name=="combat_knockback" or child.Name=="combat_knockbackLast" then
            task.defer(function()
                if child.Parent then pcall(function() child:Destroy() end) end
            end)
        end
    end)
    if hum then
        pcall(function()
            hum.WalkSpeed=0
            hum.JumpPower=0
            hum.JumpHeight=0
            hum.AutoRotate=false
            hum.Jump=false
        end)
    end
    pcall(function()
        root.AssemblyLinearVelocity=Vector3.zero
        root.AssemblyAngularVelocity=Vector3.zero
        root.CFrame=anchor
    end)
    State.MobLockOps.attachConstraints(entry)
    return entry
end

State.MobLockOps.hold = function(model,entry)
    if not aliveModel(model) then State.MobLockOps.release(model,false) return false end
    local root=modelRoot(model)
    if not root or root~=entry.Root then State.MobLockOps.release(model,false) return false end

    if not entry.Attachment or entry.Attachment.Parent~=root
        or not entry.PositionHold or entry.PositionHold.Parent~=root
        or not entry.OrientationHold or entry.OrientationHold.Parent~=root then
        State.MobLockOps.attachConstraints(entry)
    end

    local errorDistance=(root.Position-entry.Anchor.Position).Magnitude
    if errorDistance>Config.MobLockPositionTolerance then
        pcall(function()
            root.CFrame=entry.Anchor
            root.AssemblyLinearVelocity=Vector3.zero
            root.AssemblyAngularVelocity=Vector3.zero
        end)
    end

    local hum=entry.Humanoid
    if hum and hum.Parent
        and (hum.WalkSpeed~=0 or hum.JumpPower~=0 or hum.JumpHeight~=0 or hum.AutoRotate~=false) then
        pcall(function()
            hum.WalkSpeed=0
            hum.JumpPower=0
            hum.JumpHeight=0
            hum.AutoRotate=false
            hum.Jump=false
        end)
    end
    return true
end

State.MobLockOps.refreshCandidates = function(now)
    now=now or os.clock()
    local expected=State.MobLockOps.expectedName()
    local key=QuestFarm.norm(expected)
    if key~=State.MobLockGroupKey then
        State.MobLockOps.clear()
        State.MobLockGroupKey=key
    end
    if now-(State.LastMobLockScan or 0)<Config.MobLockScanInterval
        and #State.MobLockCandidates>0 then
        return State.MobLockCandidates
    end
    State.LastMobLockScan=now
    local list
    if State.Flags.AutoBoss then
        local boss=State.BossOps.acquire(false)
        list=boss and {boss} or {}
    else
        list=collectHostiles(expected,false,true)
    end
    local out={}
    for _,model in ipairs(list) do
        if #out>=Config.BringMaxMobs then break end
        if distanceTo(model)<=Config.BringRadius and State.MobLockOps.matches(model,expected) then
            table.insert(out,model)
        end
    end
    local distances={}
    for _,model in ipairs(out) do distances[model]=distanceTo(model) end
    table.sort(out,function(a,b) return distances[a]<distances[b] end)
    State.MobLockCandidates=out
    return out
end

State.MobLockOps.isPhysicallyLocked = function(model)
    local entry=State.MobLockCache[model]
    return entry~=nil
        and entry.Root~=nil
        and entry.Root.Parent~=nil
        and State.MobLockOps.owns(entry.Root)
end

State.MobLockOps.tick = function()
    if State.Flags.BringFreeze~=true or State.Destroyed then
        if next(State.MobLockCache)~=nil or #State.MobLockCandidates>0 then
            State.MobLockOps.clear()
        end
        State.MobLockStatus="Idle"
        return
    end

    local now=os.clock()
    if now-(State.LastMobLockTick or 0)<Config.MobLockInterval then return end
    State.LastMobLockTick=now
    State.MobLockOps.prepareNetwork(now)

    local _,_,playerRoot=getCharacter()
    if not playerRoot then return end

    local candidates=State.MobLockOps.refreshCandidates(now)
    local active={}
    local ownedCount=0
    local serverOwnedCount=0

    for _,model in ipairs(candidates) do
        local root=modelRoot(model)
        if root then
            if State.MobLockOps.owns(root) then
                local entry=State.MobLockCache[model]
                if not entry then
                    entry=State.MobLockOps.acquire(model,root,playerRoot)
                end
                if entry and State.MobLockOps.hold(model,entry) then
                    active[model]=true
                    ownedCount=ownedCount+1
                end
            else
                serverOwnedCount=serverOwnedCount+1
                if State.MobLockCache[model] then
                    State.MobLockOps.release(model,true)
                end
            end
        end
    end

    local stale={}
    for model,_ in pairs(State.MobLockCache) do
        if not active[model] then table.insert(stale,model) end
    end
    for _,model in ipairs(stale) do
        State.MobLockOps.release(model,true)
    end

    State.MobLockNetworkCount=ownedCount
    if ownedCount>0 then
        State.MobLockStatus=string.format(
            "holding %d mob(s), %d not movable (server controls them)",
            ownedCount,serverOwnedCount
        )
    elseif #candidates>0 then
        State.MobLockStatus=string.format(
            "%d mob(s) in range, but the game server controls them - cannot bring or freeze",
            #candidates
        )
    else
        State.MobLockStatus="no matching mob in range"
    end
end

local skillNamesCache = nil
local skillIndex = 1

State.SkillSelected = {}

local function refreshSkillNames()
    local list = {}
    if next(State.SkillSelected) ~= nil then
        for name in pairs(State.SkillSelected) do table.insert(list, name) end
        table.sort(list)
        skillNamesCache = list
        skillIndex = 1
        State.SkillNamesAt = os.clock()
        return
    end
    local skipped = {["Dash"] = true, ["Double_Jump"] = true, ["Blocking"] = true}
    local provider = Native.SkillsProvider
    if provider and type(provider.get_current_keys) == "function" then
        local ok, keys = pcall(provider.get_current_keys)
        if ok and type(keys) == "table" then
            local slots = {}
            for slot in pairs(keys) do
                if type(slot) == "number" then table.insert(slots, slot) end
            end
            table.sort(slots)
            for _, slot in ipairs(slots) do
                local entry = keys[slot]
                local name = type(entry) == "table" and entry.Name or nil
                if type(name) == "string" and name ~= "" and not skipped[name] then
                    table.insert(list, name)
                end
            end
        end
    end
    if #list == 0 and Native.PlayerProfile and type(Native.PlayerProfile.skill_info) == "table"
        and not (provider and type(provider.get_current_keys) == "function") then
        for name, info in pairs(Native.PlayerProfile.skill_info) do
            if type(name) == "string" and not skipped[name] and type(info) == "table" then
                table.insert(list, name)
            end
        end
        table.sort(list)
    end
    skillNamesCache = list
    skillIndex = 1
    State.SkillNamesAt = os.clock()
end

local function callAsGameThread(fn, ...)
    local canSwitch = type(setthreadidentity) == "function"
    local previous = type(getthreadidentity) == "function" and getthreadidentity() or nil
    if canSwitch then pcall(setthreadidentity, 2) end
    local results = table.pack(pcall(fn, ...))
    if canSwitch and previous then pcall(setthreadidentity, previous) end
    return table.unpack(results, 1, results.n)
end

local function autoSkillTick()
    if not State.Flags.AutoSkills or not Native.SkillController or not Native.SkillsModule then
        return
    end
    if os.clock() - State.LastSkill < Config.SkillDelay then
        return
    end

    if not skillNamesCache or os.clock() - (State.SkillNamesAt or 0) > 3 then
        refreshSkillNames()
    end
    if #skillNamesCache == 0 then
        State.SkillStatus = "No attack skill equipped (only Blocking / Dash)"
        return
    end

    local usable = 0
    for _ = 1, #skillNamesCache do
        local name = skillNamesCache[skillIndex]
        skillIndex = skillIndex + 1
        if skillIndex > #skillNamesCache then
            skillIndex = 1
        end

        local can = false
        if type(Native.SkillsModule.Can_Skill) == "function" then
            local ok, result = callAsGameThread(Native.SkillsModule.Can_Skill, LocalPlayer, name)
            can = ok and result == true
        end

        if can then
            usable = usable + 1
        end
        if can and type(Native.SkillController.Attempt_Hold) == "function" then
            State.LastSkill = os.clock()
            local ok, used = callAsGameThread(Native.SkillController.Attempt_Hold, name, "Cryptic")
            if ok and used then
                State.SkillStatus = "Cast: " .. name
                if type(Native.SkillController.StopHold) == "function" then
                    task.delay(0.16, function()
                        callAsGameThread(Native.SkillController.StopHold, name)
                    end)
                end
                return
            end
        end
    end
    State.SkillStatus = usable == 0
        and ("No usable skill: " .. table.concat(skillNamesCache, ", ") .. " (locked, on cooldown or low stamina)")
        or "Skills ready but cast failed"
end

local function removeHighlight(model)
    local h = State.Highlights[model]
    if h then
        pcall(function()
            h:Destroy()
        end)
    end
    State.Highlights[model] = nil

    local tag = State.EspTags[model]
    if tag then
        pcall(function()
            tag:Destroy()
        end)
    end
    State.EspTags[model] = nil
end

local function ensureHighlight(model, isBoss)
    if not model or not model.Parent then
        return
    end
    local h = State.Highlights[model]
    if not h or not h.Parent then
        h = Instance.new("Highlight")
        h.Name = "Cryptic_Highlight"
        h.Adornee = model
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.FillTransparency = isBoss and 0.62 or 0.78
        h.OutlineTransparency = 0.05
        if isBoss then
            h.FillColor = Color3.fromRGB(220, 35, 55)
            h.OutlineColor = Color3.fromRGB(255, 120, 125)
        else
            h.FillColor = Color3.fromRGB(130, 25, 35)
            h.OutlineColor = Color3.fromRGB(240, 75, 90)
        end
        h.Parent = model
        State.Highlights[model] = h
    end

    local root = modelRoot(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not root then
        return
    end

    local tag = State.EspTags[model]
    if not tag or not tag.Parent then
        tag = Instance.new("BillboardGui")
        tag.Name = "Cryptic_EspTag"
        tag.Adornee = root
        tag.Size = UDim2.new(0, 160, 0, 36)
        tag.StudsOffset = Vector3.new(0, 2.4, 0)
        tag.AlwaysOnTop = true
        tag.MaxDistance = 500

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "NameLabel"
        nameLabel.BackgroundTransparency = 1
        nameLabel.Size = UDim2.new(1, 0, 0.55, 0)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 14
        nameLabel.TextColor3 = isBoss and Color3.fromRGB(255, 120, 125) or Color3.fromRGB(255, 200, 200)
        nameLabel.TextStrokeTransparency = 0.2
        nameLabel.Parent = tag

        local infoLabel = Instance.new("TextLabel")
        infoLabel.Name = "InfoLabel"
        infoLabel.BackgroundTransparency = 1
        infoLabel.Position = UDim2.new(0, 0, 0.55, 0)
        infoLabel.Size = UDim2.new(1, 0, 0.45, 0)
        infoLabel.Font = Enum.Font.Gotham
        infoLabel.TextSize = 12
        infoLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
        infoLabel.TextStrokeTransparency = 0.3
        infoLabel.Parent = tag

        tag.Parent = root
        State.EspTags[model] = tag
    end

    local nameLabel = tag:FindFirstChild("NameLabel")
    local infoLabel = tag:FindFirstChild("InfoLabel")
    if nameLabel then
        nameLabel.Text = tostring(model:GetAttribute("Title") or model.Name)
    end
    if infoLabel then
        local dist = distanceTo(root)
        local hpText = ""
        if hum then
            hpText = string.format("%d/%d HP  |  ", math.max(0, math.floor(hum.Health)), math.floor(hum.MaxHealth))
        end
        infoLabel.Text = string.format("%s%dm", hpText, math.floor(dist))
    end
end

local function espChests()
    local out, seen = {}, {}
    local ok, tagged = pcall(CollectionService.GetTagged, CollectionService, "Chest")
    if ok and type(tagged) == "table" then
        for _, chest in ipairs(tagged) do
            if chest and chest.Parent and chest:IsA("Model") and not seen[chest] then
                seen[chest] = true
                table.insert(out, chest)
            end
        end
    end
    local debree = workspace:FindFirstChild("Debree")
    local folder = debree and debree:FindFirstChild("Chests")
    for _, chest in ipairs(folder and folder:GetChildren() or {}) do
        if chest:IsA("Model") and not seen[chest] then
            seen[chest] = true
            table.insert(out, chest)
        end
    end
    return out
end

local function espLilies()
    local out = {}
    local debree = workspace:FindFirstChild("Debree")
    for _, child in ipairs(debree and debree:GetChildren() or {}) do
        if child:IsA("Model") and child.Name == "Spider Lily" then
            table.insert(out, child)
        end
    end
    return out
end

local function updateESP()
    local wanted = {}

    if State.Flags.NPCESP then
        for _, m in ipairs(collectHostiles(State.FarmFilter, true, nil, 250)) do
            wanted[m] = true
            ensureHighlight(m, false)
        end
    end

    if State.Flags.BossESP then
        for _, m in ipairs(collectBosses(State.BossFilter)) do
            wanted[m] = true
            ensureHighlight(m, true)
        end
    end

    if State.Flags.CivilianESP then
        local humanoids = workspace:FindFirstChild("Humanoids")
        local regions = humanoids and humanoids:FindFirstChild("Regions")
        for _, region in ipairs(regions and regions:GetChildren() or {}) do
            local active = region:FindFirstChild("ActiveNpcs")
            local holder = active and active:FindFirstChild("Civilian")
            for _, m in ipairs(holder and holder:GetChildren() or {}) do
                if m:IsA("Model") and aliveModel(m) then
                    wanted[m] = true
                    ensureHighlight(m, false)
                end
            end
        end
    end

    if State.Flags.ChestESP then
        for _, m in ipairs(espChests()) do
            wanted[m] = true
            ensureHighlight(m, false)
        end
    end

    if State.Flags.FlowerESP then
        for _, m in ipairs(espLilies()) do
            wanted[m] = true
            ensureHighlight(m, false)
        end
    end

    for model, _ in pairs(State.Highlights) do
        if not wanted[model] or not model.Parent then
            removeHighlight(model)
        end
    end
end

local function stopFly()
    safeDisconnect(State.FlyConn)
    State.FlyConn = nil
    if State.FlyBV then
        pcall(function() State.FlyBV:Destroy() end)
        State.FlyBV = nil
    end
    if State.FlyBG then
        pcall(function() State.FlyBG:Destroy() end)
        State.FlyBG = nil
    end
end

local function startFly()
    stopFly()
    local ch, hum, root = getCharacter()
    if not ch or not hum or not root then
        return
    end

    local bv = Instance.new("BodyVelocity")
    bv.Name = "Cryptic_FlyVelocity"
    bv.MaxForce = Vector3.new(9e6, 9e6, 9e6)
    bv.Velocity = Vector3.zero
    bv.Parent = root

    local bg = Instance.new("BodyGyro")
    bg.Name = "Cryptic_FlyGyro"
    bg.MaxTorque = Vector3.new(9e6, 9e6, 9e6)
    bg.P = 9e4
    bg.CFrame = root.CFrame
    bg.Parent = root

    State.FlyBV = bv
    State.FlyBG = bg

    State.FlyConn = RunService.RenderStepped:Connect(function()
        if not State.Flags.Fly or not root.Parent then
            stopFly()
            return
        end

        local cam = workspace.CurrentCamera
        if not cam then
            return
        end

        local direction = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction = direction + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction = direction - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction = direction + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction = direction - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction = direction - Vector3.new(0, 1, 0) end

        if direction.Magnitude > 0 then
            direction = direction.Unit
        end

        bv.Velocity = direction * math.min(Config.FlySpeed, 40)
        bg.CFrame = CFrame.lookAt(root.Position, root.Position + cam.CFrame.LookVector)
    end)
end

local function farmingTarget()
    if State.Flags.AutoBoss and os.clock() < (State.BossLootUntil or 0) then
        State.BossStatus = string.format("Waiting for boss drops (%ds)", math.ceil(State.BossLootUntil - os.clock()))
        State.FarmProgressAt = os.clock()
        if State.LootOps then pcall(State.LootOps.collect) end
        return nil, "BossLoot"
    end
    if State.Flags.AutoBoss then
        local boss = State.BossOps.acquire(false)
        if boss then
            return boss, "Boss"
        end
    end

    local killQuestFarmMode = State.Flags.AutoFarm
    if State.Flags.AutoQuest and not killQuestFarmMode then
        local qTarget, objective = findQuestTarget()
        if qTarget and aliveModel(qTarget) then
            return qTarget, "Quest"
        end
        if objective and objective.Marker then
            local pos = objectivePosition(objective.Marker)
            if pos and distanceTo(pos) > 12 then
                teleportToPosition(pos, 4)
                setStatus("Quest travel: " .. tostring(objective.TaskName))
            end
        end
    end

    if not State.Flags.AutoFarm then
        return nil
    end

    if State.Flags.AutoFarmQuest and State.Flags.AutoQuestProgression == true then
        QuestFarm.dropUnfarmable()
        local activeName, activeInfo, activeQuest = QuestFarm.activeCombat()

        if activeName and activeInfo and activeQuest then
            State.FarmQuestName = activeName
            State.ProgressionQuestName = activeName
            State.ProgressionQuestLevel = QuestFarm.requiredLevel(activeName, activeInfo)

            if not QuestFarm.confirmedDoing(activeName) then
                State.CurrentTarget = nil
                State.FarmPlanTarget = nil
                State.FarmQuestPhase = "Confirm"
                State.FarmQuestStatus = "Quest found - waiting server Doing: " .. activeName

                if QuestFarm.tryTurnIn() then
                    State.FarmQuestStatus = "Quest complete - turning in: " .. activeName
                end
                return nil, "QuestPrep"
            end

            local questTarget, questTask, expectedTarget = QuestFarm.taskTarget()

            if questTarget and questTask and QuestFarm.isKillTask(activeInfo, questTask)
                and aliveModel(questTarget) and not isCivilianNPC(questTarget) then
                State.ProgressionQuestTarget = expectedTarget or questTarget.Name
                State.FarmQuestResolvedTargetName = expectedTarget or questTarget.Name
                State.CurrentTarget = questTarget
                State.FarmQuestPhase = "Farm"
                State.FarmQuestStatus = "Quest confirmed | farming " .. questTarget.Name
                QuestFarm.questTargetFound(activeName)
                return questTarget, "FarmQuest"
            end

            if questTask and QuestFarm.isKillTask(activeInfo, questTask) then
                State.CurrentTarget = nil
                State.FarmPlanTarget = nil
                if QuestFarm.fillerMode(activeName) then
                    State.FarmQuestPhase = "TargetWait"
                    local fillerTarget = QuestFarm.fillerTick(activeName)
                    if fillerTarget then
                        State.FarmQuestStatus = "Quest mob not spawned - farming " .. fillerTarget.Name .. " meanwhile"
                        return fillerTarget, "Filler"
                    end
                    return nil, "QuestPrep"
                end
                local moved = QuestFarm.moveToKillArea(activeName, activeInfo, questTask, expectedTarget)
                if not moved and expectedTarget and expectedTarget ~= "" then
                    local remembered = rememberedNPCPosition(expectedTarget)
                    if typeof(remembered) == "Vector3"
                        and distanceTo(remembered) > Config.QuestMobTravelDistance then
                        moved = teleportToPosition(remembered, 5) == true
                    end
                end
                local filler = not moved and QuestFarm.waitFiller(activeName) or nil
                State.FarmQuestPhase = "TargetWait"
                State.FarmQuestStatus = moved
                    and ("Quest confirmed | going to " .. tostring(expectedTarget or questTask.Name))
                    or ("Quest confirmed | waiting mob " .. tostring(expectedTarget or questTask.Name))
                if filler then
                    State.FarmQuestStatus = "Quest mob not spawned - farming " .. filler.Name .. " meanwhile"
                    return filler, "Filler"
                end
                return nil, "QuestPrep"
            end

            State.CurrentTarget = nil
            State.FarmPlanTarget = nil
            if questTask then
                if QuestFarm.tryAdvanceObjective() then
                    State.FarmQuestPhase = "Objective"
                    return nil, "QuestPrep"
                end
                State.FarmQuestStatus = "Quest objective waiting: " .. tostring(questTask.Name)
                State.FarmQuestPhase = "Objective"
                return nil, "QuestPrep"
            end

            if QuestFarm.tryTurnIn() then
                State.FarmQuestPhase = "TurnIn"
                State.FarmQuestStatus = "Quest complete - returning to giver"
            else
                State.FarmQuestPhase = "CompleteWait"
                State.FarmQuestStatus = "Quest complete - waiting server update"
            end
            return nil, "QuestPrep"
        end

        local now = os.clock()
        if now - (State.LastProgressionScan or 0) >= Config.ProgressionScanDelay
            or State.ProgressionQuestName == "" then
            State.LastProgressionScan = now
            local nextName, nextInfo, nextLevel = QuestFarm.bestProgressionQuest()
            State.ProgressionQuestName = nextName or ""
            State.ProgressionQuestLevel = nextLevel or 0
            State.ProgressionQuestTarget = ""
        end

        local nextName = State.ProgressionQuestName
        local nextInfo
        if nextName ~= "" and Native.Quests and type(Native.Quests.GetQuestInfo) == "function" then
            pcall(function()
                nextInfo = Native.Quests.GetQuestInfo(nextName)
            end)
        end

        if nextName == "" or not nextInfo then
            State.CurrentTarget = nil
            State.FarmPlanTarget = nil
            State.FarmQuestPhase = "ProgressionWait"
            State.FarmQuestStatus = string.format(
                "Lv.%d | waiting for an available kill quest",
                QuestFarm.playerLevel()
            )
            if State.Flags.FarmDuringQuestCooldown ~= false then
                local filler = QuestFarm.grindPick(nil)
                if filler then
                    State.FarmQuestStatus = string.format("Lv.%d | no quest ready - farming %s meanwhile", QuestFarm.playerLevel(), filler.Name)
                    return filler, "Filler"
                end
            end
            return nil, "QuestPrep"
        end

        local questReady = QuestFarm.ensureQuest(nextName, nextInfo, "auto progression")
        if not questReady then
            State.CurrentTarget = nil
            State.FarmPlanTarget = nil
            local blocked = State.FarmQuestPhase == "Blocked" or State.FarmQuestPhase == "Unavailable"
            if blocked and State.Flags.FarmDuringQuestCooldown ~= false then
                local filler = chooseFarmTarget(collectHostiles(State.FarmFilter, true, false, 250))
                if filler then
                    State.FarmQuestStatus = "Quest not ready - farming nearby mobs meanwhile"
                    return filler, "Filler"
                end
            end
            return nil, "QuestPrep"
        end

        if not QuestFarm.confirmedDoing(nextName) then
            State.CurrentTarget = nil
            State.FarmPlanTarget = nil
            State.FarmQuestPhase = "Confirm"
            State.FarmQuestStatus = "Waiting replicated Doing state: " .. nextName
            return nil, "QuestPrep"
        end

        local questTarget, questTask, expectedTarget = QuestFarm.taskTarget()
        if questTarget and questTask and QuestFarm.isKillTask(nextInfo, questTask)
            and aliveModel(questTarget) and not isCivilianNPC(questTarget) then
            State.ProgressionQuestTarget = expectedTarget or questTarget.Name
            State.CurrentTarget = questTarget
            State.FarmQuestPhase = "Farm"
            State.FarmQuestStatus = "Quest confirmed | farming " .. questTarget.Name
            QuestFarm.questTargetFound(nextName)
            return questTarget, "FarmQuest"
        end

        if questTask and QuestFarm.isKillTask(nextInfo, questTask) then
            State.CurrentTarget = nil
            State.FarmPlanTarget = nil
            if QuestFarm.fillerMode(nextName) then
                State.FarmQuestPhase = "TargetWait"
                local fillerTarget = QuestFarm.fillerTick(nextName)
                if fillerTarget then
                    State.FarmQuestStatus = "Quest mob not spawned - farming " .. fillerTarget.Name .. " meanwhile"
                    return fillerTarget, "Filler"
                end
                return nil, "QuestPrep"
            end
            local moved = QuestFarm.moveToKillArea(nextName, nextInfo, questTask, expectedTarget)
            local filler = not moved and QuestFarm.waitFiller(nextName) or nil
            State.FarmQuestPhase = "TargetWait"
            State.FarmQuestStatus = "Quest confirmed | waiting mob " .. tostring(expectedTarget or questTask.Name)
            if filler then
                State.FarmQuestStatus = "Quest mob not spawned - farming " .. filler.Name .. " meanwhile"
                return filler, "Filler"
            end
            return nil, "QuestPrep"
        end

        State.CurrentTarget = nil
        State.FarmPlanTarget = nil
        State.FarmQuestPhase = "Objective"
        State.FarmQuestStatus = "Quest confirmed | waiting objective replication"
        return nil, "QuestPrep"
    end

    if State.FarmSelectActive or not State.FarmSelectHasMobs then
        local activeName = QuestFarm.activeCombat()
        if activeName and QuestFarm.confirmedDoing(activeName) then
            local activeInfo = Native.Quests and Native.Quests.GetQuestInfo and Native.Quests.GetQuestInfo(activeName)
            local questTarget, questTask, expectedTarget = QuestFarm.taskTarget()
            State.FarmQuestName = activeName
            State.FollowQuestName = activeName
            if questTarget and questTask and QuestFarm.isKillTask(activeInfo, questTask)
                and aliveModel(questTarget) and not isCivilianNPC(questTarget) then
                State.FarmQuestResolvedTargetName = expectedTarget or questTarget.Name
                State.CurrentTarget = questTarget
                State.FarmQuestStatus = "Active quest | farming " .. questTarget.Name
                QuestFarm.questTargetFound(activeName)
                return questTarget, "FarmQuest"
            end
            State.CurrentTarget = nil
            State.FarmPlanTarget = nil
            if questTask and QuestFarm.isKillTask(activeInfo, questTask) then
                QuestFarm.moveToKillArea(activeName, activeInfo, questTask, expectedTarget)
                State.FarmQuestStatus = "Active quest | waiting mob " .. tostring(expectedTarget or questTask.Name)
            elseif QuestFarm.tryTurnIn() then
                State.FarmQuestStatus = "Active quest done - returning to giver"
            else
                State.FarmQuestStatus = "Active quest | waiting objective"
            end
            return nil, "QuestPrep"
        end
        if not State.FarmSelectHasMobs then
            local repeatName = State.FollowQuestName
            local repeatInfo = repeatName and Native.Quests and Native.Quests.GetQuestInfo
                and Native.Quests.GetQuestInfo(repeatName)
            if State.Flags.AutoTurnInFarmQuest and type(repeatInfo) == "table"
                and not QuestFarm.isUnavailable(repeatName) then
                State.CurrentTarget = nil
                State.FarmPlanTarget = nil
                QuestFarm.ensureQuest(repeatName, repeatInfo, "repeat quest", true)
                return nil, "QuestPrep"
            end
            if State.FarmSelectActive then
                State.FarmQuestStatus = "No active kill quest - accept one or pick farm targets"
                return nil, "NoTarget"
            end
            State.FarmQuestStatus = "No quest - farming the nearest enemy"
        end
    end

    local selectedTarget = State.CurrentTarget
    local valid = aliveModel(selectedTarget)
        and not isCivilianNPC(selectedTarget)
        and not isBossModel(selectedTarget)
        and not farmNameBlocked(selectedTarget)
        and farmSelectionMatches(selectedTarget)

    if valid and State.Flags.FarmableOnly ~= false then
        local ok, farmable = pcall(isFarmableNPC, selectedTarget)
        valid = ok and farmable == true
    end

    if not valid then
        local pool = {}
        for _, model in ipairs(collectHostiles("", true)) do
            if farmSelectionMatches(model) then table.insert(pool, model) end
        end
        selectedTarget = chooseFarmTarget(pool)
        State.CurrentTarget = selectedTarget
    end

    if selectedTarget and aliveModel(selectedTarget) and not isCivilianNPC(selectedTarget) then
        return selectedTarget, "Farm"
    end

    return nil, "NoTarget"
end

local function bindTargetDeathCounter(model, source)
    if State.TargetDeathModel == model then
        return
    end
    safeDisconnect(State.TargetDeathConn)
    State.TargetDeathConn = nil
    State.TargetDeathModel = model

    if not model then
        return
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum then
        return
    end

    local counted = false
    State.TargetDeathConn = hum.Died:Connect(function()
        if counted then
            return
        end
        counted = true
        if State.LockedQuestTarget == model then
            State.LockedQuestTarget = nil
            State.LockedQuestTask = ""
        end
        if State.SmartFarmTarget == model then
            State.SmartFarmTarget = nil
            State.SmartFarmTargetSince = 0
            State.SmartFarmHealthTarget = nil
            State.SmartFarmLastHealth = nil
            State.SmartFarmLastDamageAt = 0
        end
        if State.CurrentTarget == model then
            State.CurrentTarget = nil
        end
        if State.FarmMoveTarget == model then
            State.FarmMoveTarget=nil
            State.FarmMoveOffsetTarget=nil
            State.FarmMoveOffsetDir=nil
        end
        if State.MobLockOps and State.MobLockCache and State.MobLockCache[model] then
            State.MobLockOps.release(model,false)
        end
        if State.FarmPlanTarget == model then
            State.FarmPlanTarget = nil
            State.FarmPlanSource = nil
            State.FarmPlannerForce = true
        end
        if source == "Boss" and (State.CurrentBoss == model or State.BossLock == model) then
            if State.Flags.WaitBossDrops ~= false then
                State.BossLootUntil = os.clock() + Config.BossLootWait
            end
            State.CurrentBoss = nil
            State.BossLock = nil
            State.LastBossScan = 0
            State.BossStatus = "Boss defeated - scanning next"
            State.BossOps.advanceQueue()
            State.FarmPlannerForce = true
        end
        if source == "Farm" or source == "FarmQuest" or source == "Boss" or source == "Quest" or source == "Filler" then
            State.SessionKills = (State.SessionKills or 0) + 1
        end
    end)
end

local function retreatFromTarget()
    local _, _, root = getCharacter()
    local target = State.FarmPlanTarget or State.CurrentTarget
    local targetRoot = target and modelRoot(target)
    if not root or not targetRoot then return end
    local away = (root.Position - targetRoot.Position) * Vector3.new(1, 0, 1)
    if away.Magnitude < 0.1 then away = Vector3.new(0, 0, 1) end
    local destination = root.Position + away.Unit * Config.LowHPRetreatDistance
    State.HorseOps.goTo(CFrame.new(destination))
end

local function lowHPRespawnTick()
    if not State.Flags.RespawnLowHP then
        return false
    end
    if not (State.Flags.AutoFarm or State.Flags.AutoBoss) then
        return false
    end
    local character, hum = getCharacter()
    if not character or not hum or hum.MaxHealth <= 0 or hum.Health <= 0 then
        return false
    end
    local now = os.clock()
    if now - (State.LastLowHPRespawn or 0) < Config.RespawnCooldown then
        return false
    end
    local pct = (hum.Health / hum.MaxHealth) * 100
    if pct > Config.RespawnHPPercent then
        return false
    end
    State.LastLowHPRespawn = now
    State.LowHPPaused = false
    setStatus(string.format("LOW HP %.0f%% - respawning", pct))
    pcall(function() hum.Health = 0 end)
    pcall(hum.ChangeState, hum, Enum.HumanoidStateType.Dead)
    pcall(character.BreakJoints, character)
    return true
end

local function lowHPSafetyActive()
    if not State.Flags.PauseLowHP then
        State.LowHPPaused = false
        return false
    end
    local _, hum = getCharacter()
    if not hum or hum.MaxHealth <= 0 then
        return false
    end
    local pct = (hum.Health / hum.MaxHealth) * 100
    if State.LowHPPaused then
        if pct >= Config.ResumeHPPercent then
            State.LowHPPaused = false
            setStatus(string.format("HP recovered %.0f%% - resuming", pct))
            return false
        end
        if os.clock() - (State.LowHPPausedAt or 0) >= Config.LowHPPauseMax then
            State.LowHPPaused = false
            State.FarmReturnAt = 0
            setStatus("Low HP pause timed out - resuming")
            return false
        end
        setStatus(string.format("LOW HP %.0f%% - farm paused", pct))
        return true
    end
    if pct <= Config.LowHPPercent then
        State.LowHPPaused = true
        State.LowHPPausedAt = os.clock()
        retreatFromTarget()
        setStatus(string.format("LOW HP %.0f%% - retreated, farm paused", pct))
        return true
    end
    return false
end

local function objectPosition(inst)
    if not inst or not inst.Parent then
        return nil
    end
    if inst:IsA("BasePart") then
        return inst.Position
    end
    if inst:IsA("Model") then
        local ok, pivot = pcall(inst.GetPivot, inst)
        if ok and pivot then
            return pivot.Position
        end
        local root = modelRoot(inst)
        return root and root.Position or nil
    end
    local part = inst:FindFirstChildWhichIsA("BasePart", true)
    return part and part.Position or nil
end

local function chestNameBlocked(chest)
    if not chest then
        return true
    end
    local blacklist = splitCSV(State.ChestBlacklist)
    if #blacklist == 0 then
        return false
    end
    local id = tostring(chest:GetAttribute("ChestId") or "")
    local model = tostring(chest:GetAttribute("ChestModel") or "")
    local combined = lower(chest.Name .. " " .. id .. " " .. model)
    for _, token in ipairs(blacklist) do
        if string.find(combined, token, 1, true) then
            return true
        end
    end
    return false
end

local function findPromptIn(inst)
    if not inst then
        return nil
    end
    local best = nil
    for _, descendant in ipairs(inst:GetDescendants()) do
        if descendant:IsA("ProximityPrompt") then
            if descendant.Enabled then
                local action = lower(descendant.ActionText)
                if string.find(action, "open", 1, true)
                    or string.find(action, "loot", 1, true)
                    or string.find(action, "claim", 1, true)
                    or string.find(action, "take", 1, true) then
                    return descendant
                end
                best = best or descendant
            end
        end
    end
    return best
end

local function collectSpawnedChests()
    local out, seen = {}, {}

    local ok, tagged = pcall(CollectionService.GetTagged, CollectionService, "Chest")
    if ok and type(tagged) == "table" then
        for _, chest in ipairs(tagged) do
            if chest and chest.Parent and chest:IsA("Model") and not seen[chest] then
                seen[chest] = true
                table.insert(out, chest)
            end
        end
    end

    local debree = workspace:FindFirstChild("Debree")
    local folder = debree and debree:FindFirstChild("Chests")
    if folder then
        for _, chest in ipairs(folder:GetChildren()) do
            if chest:IsA("Model") and not seen[chest] then
                seen[chest] = true
                table.insert(out, chest)
            end
        end
    end

    return out
end

State.ChestTries = State.ChestTries or setmetatable({}, { __mode = "k" })
State.WorldChestName = "World Events Chest"

local function chestMatchesOnlyType(chest)
    local only = State.ChestOnlyType
    if not only then return true end
    local wanted = lower(only)
    local model = lower(tostring(chest:GetAttribute("ChestModel") or ""))
    local id = lower(tostring(chest:GetAttribute("ChestId") or ""))
    return string.find(model, wanted, 1, true) ~= nil
        or string.find(id, wanted, 1, true) ~= nil
        or string.find(lower(chest.Name), wanted, 1, true) ~= nil
end

local function chestUsable(chest)
    if not chest or not chest.Parent or not chest:IsA("Model") then
        return false
    end
    if chestNameBlocked(chest) then
        return false
    end
    if not chestMatchesOnlyType(chest) then
        return false
    end
    if chest:GetAttribute("IsOpen") == true or chest:GetAttribute("Opened") == true then
        return false
    end

    local state = lower(chest:GetAttribute("ChestState") or chest:GetAttribute("State") or "")
    if state == "opened" or state == "open" or state == "claimed" or state == "empty" then
        return false
    end
    if state == "locked" and State.Flags.IncludeLockedChests ~= true then
        return false
    end

    local prompt = findPromptIn(chest)
    if not prompt or not prompt.Enabled then
        return false
    end

    local attemptedAt = State.ChestAttempts[chest]
    if attemptedAt then
        local sticky = chest == State.CurrentChest and (State.ChestTries[chest] or 0) < 6
        if not sticky and os.clock() - attemptedAt < Config.ChestRetryDelay then
            return false
        end
    end

    local pos = objectPosition(chest)
    if not pos then
        return false
    end
    local dist = distanceTo(pos)
    if Config.ChestMaxDistance > 0 and dist > Config.ChestMaxDistance then
        return false
    end
    return true, prompt, pos, dist
end

local function nearestUsableChest()
    local bestChest, bestPrompt, bestPos, bestDist
    for _, chest in ipairs(collectSpawnedChests()) do
        local ok, prompt, pos, dist = chestUsable(chest)
        if ok and (not bestDist or dist < bestDist) then
            bestChest, bestPrompt, bestPos, bestDist = chest, prompt, pos, dist
        end
    end
    return bestChest, bestPrompt, bestPos, bestDist
end

local function lootDropLabel(drop)
    if not drop then
        return "Loot"
    end
    for _, attr in ipairs({"DropItemId", "ItemId", "ItemName", "DropName", "LootId", "LootName"}) do
        local value = drop:GetAttribute(attr)
        if value ~= nil and trim(value) ~= "" then
            return tostring(value)
        end
    end
    return tostring(drop.Name or "Loot")
end

local function lootNameAllowed(drop)
    if not drop then
        return false
    end
    local label = lower(lootDropLabel(drop) .. " " .. tostring(drop.Name or ""))

    local blacklist = splitCSV(State.LootBlacklist)
    for _, token in ipairs(blacklist) do
        if string.find(label, token, 1, true) then
            return false
        end
    end

    local whitelist = splitCSV(State.LootWhitelist)
    if #whitelist > 0 then
        for _, token in ipairs(whitelist) do
            if string.find(label, token, 1, true) then
                return true
            end
        end
        return false
    end

    return true
end

local function lootDropEligible(drop)
    if not drop or not drop.Parent or (not drop:IsA("BasePart") and not drop:IsA("Model")) then
        return false
    end
    if not lootNameAllowed(drop) then
        return false
    end

    local claimed = drop:GetAttribute("DropClaimedBy")
    if claimed ~= nil and claimed ~= false and claimed ~= 0 and tostring(claimed) ~= "" then
        return false
    end

    local owner = drop:GetAttribute("DropOwnerUserId")
    if owner ~= nil and tostring(owner) ~= "" then
        local ownerId = tonumber(owner)
        if ownerId and ownerId ~= LocalPlayer.UserId then
            return false
        end
    end

    local reserved = drop:GetAttribute("DropReservedFor")
    if typeof(reserved) == "string" and trim(reserved) ~= "" then
        local normalized = "," .. reserved:gsub("%s+", ""):gsub("^,+", ""):gsub(",+$", "") .. ","
        if not string.find(normalized, "," .. tostring(LocalPlayer.UserId) .. ",", 1, true) then
            return false
        end
    end

    local prompt = drop:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not prompt or not prompt.Enabled then
        return false
    end

    local attemptedAt = State.LootAttempts[drop]
    if attemptedAt and os.clock() - attemptedAt < Config.LootRetryDelay then
        return false
    end
    if (State.LootTries[drop] or 0) >= 4 then
        return false
    end

    local pos = objectPosition(drop)
    if not pos then
        return false
    end

    return true, prompt, pos
end

local function holdChestRoute(seconds, phase)
    if State.Flags.ChestInterruptFarm ~= true then
        return
    end
    State.ChestRouteUntil = math.max(State.ChestRouteUntil or 0, os.clock() + (seconds or 0.75))
    State.ChestRoutePhase = phase or State.ChestRoutePhase or "Loot"
end

local function chestRouteBusy()
    if State.Flags.ChestInterruptFarm ~= true then
        return false
    end
    if State.Flags.AutoChestLoot ~= true and State.Flags.AutoLootDrops ~= true then
        return false
    end
    return os.clock() < (State.ChestRouteUntil or 0)
end

local function collectLootDrops()
    local _, _, root = getCharacter()
    if not root then
        return false
    end

    local tagged = {}
    pcall(function()
        tagged = CollectionService:GetTagged("LootDrop")
    end)

    local best, bestPrompt, bestPos, bestDist
    for _, drop in ipairs(tagged) do
        local eligible, prompt, pos = lootDropEligible(drop)
        if eligible then
            local dist = (root.Position - pos).Magnitude
            if not bestDist or dist < bestDist then
                best, bestPrompt, bestPos, bestDist = drop, prompt, pos, dist
            end
        end
    end

    if not best then
        return false
    end

    local farmBusy = State.Flags.AutoFarm == true or State.Flags.AutoBoss == true or State.Flags.AutoQuest == true
    local canInterrupt = State.Flags.ChestInterruptFarm == true or not farmBusy

    if not canInterrupt and bestDist > Config.NearbyLootRadius then
        return false
    end

    if bestDist > Config.ChestInteractDistance then
        if not canInterrupt then
            return false
        end
        holdChestRoute(0.9, "Loot travel")
        teleportToPosition(bestPos, 2.5)
        State.ChestStatus = "Moving to loot: " .. lootDropLabel(best)
        setStatus(State.ChestStatus)
        return true
    end

    if os.clock() - State.LastLootAction < 0.20 then
        return true
    end

    State.LastLootAction = os.clock()
    State.LootAttempts[best] = os.clock()
    State.LootTries[best] = (State.LootTries[best] or 0) + 1
    holdChestRoute(0.7, "Loot claim")

    if firePrompt(bestPrompt) then
        if not State.LootCounted[best] then
            State.LootCounted[best] = true
            State.LootCollected = (State.LootCollected or 0) + 1
        end
        State.ChestStatus = "Looting: " .. lootDropLabel(best)
        setStatus(State.ChestStatus)
        return true
    end

    return false
end

State.LootOps = State.LootOps or {}
State.LootOps.collect = collectLootDrops

local function chestLootTick()
    if (State.Flags.AutoChestLoot ~= true and State.Flags.AutoLootDrops ~= true) or State.Destroyed then
        State.ChestRoutePhase = "Idle"
        return false
    end

    local now = os.clock()
    if now - (State.LastChestScan or 0) < Config.ChestScanDelay then
        return false
    end
    State.LastChestScan = now

    if (State.Flags.AutoLootDrops == true or State.Flags.AutoChestLoot == true) and collectLootDrops() then
        return true
    end

    if State.Flags.AutoChestLoot ~= true then
        State.CurrentChest = nil
        State.ChestStatus = "Watching loot drops"
        return false
    end

    local farmBusy = State.Flags.AutoFarm == true or State.Flags.AutoBoss == true or State.Flags.AutoQuest == true
    local canInterrupt = State.Flags.ChestInterruptFarm == true or not farmBusy

    local chest, prompt, pos, dist = nearestUsableChest()
    if not chest then
        State.CurrentChest = nil
        if not chestRouteBusy() then
            State.ChestRoutePhase = "Idle"
        end
        State.ChestStatus = "No usable chest nearby"
        return false
    end

    State.CurrentChest = chest

    if not canInterrupt and dist > Config.ChestInteractDistance then
        State.ChestStatus = string.format("Chest %.0f studs away (farm protected)", dist)
        return false
    end

    if dist > Config.ChestInteractDistance then
        holdChestRoute(1.0, "Chest travel")
        teleportToPosition(pos, 3)
        State.ChestStatus = "Going to chest: " .. tostring(chest:GetAttribute("ChestId") or chest.Name)
        setStatus(State.ChestStatus)
        return true
    end

    if now - (State.LastChestAction or 0) < Config.ChestOpenWait then
        holdChestRoute(0.5, "Chest wait")
        return true
    end

    State.LastChestAction = now
    State.ChestAttempts[chest] = now
    State.ChestTries[chest] = (State.ChestTries[chest] or 0) + 1
    holdChestRoute(Config.ChestRouteHold, "Chest open")

    if firePrompt(prompt) then
        State.ChestStatus = "Opening chest: " .. tostring(chest:GetAttribute("ChestId") or chest.Name)
        setStatus(State.ChestStatus)
        task.delay(math.max(0.8, Config.ChestOpenWait), function()
            if not chest then
                return
            end
            local state = chest.Parent and lower(chest:GetAttribute("ChestState") or chest:GetAttribute("State") or "") or "gone"
            local opened = (not chest.Parent)
                or chest:GetAttribute("IsOpen") == true
                or chest:GetAttribute("Opened") == true
                or state == "opened"
                or state == "open"
                or state == "claimed"
                or state == "empty"
            if opened and not State.ChestCounted[chest] then
                State.ChestCounted[chest] = true
                State.ChestOpened = (State.ChestOpened or 0) + 1
                State.ChestStatus = "Chest opened - collecting drops"
                holdChestRoute(Config.ChestRouteHold, "Chest loot")
            end
        end)
        return true
    end

    State.ChestStatus = "Chest prompt failed"
    return false
end

local function smartFarmExpectedName()
    if State.Flags.AutoFarmQuest ~= true then
        return trim(State.FarmFilter)
    end
    for _, value in ipairs({
        State.FarmQuestResolvedTargetName,
        State.ProgressionQuestTarget,
        State.FarmQuestTarget,
        State.FarmFilter,
    }) do
        local text = trim(value)
        if text ~= "" and lower(text) ~= "auto progression" then
            return text
        end
    end
    return ""
end

local function smartFarmTargetMatches(model, expectedName)
    if not model or not aliveModel(model) then return false end
    if isCivilianNPC(model) or isBossModel(model) then return false end
    if farmNameBlocked(model) or not farmFilterMatches(model, State.FarmFilter) then return false end
    if State.Flags.AutoFarmQuest ~= true and not farmSelectionMatches(model) then return false end
    local skippedUntil = State.SmartFarmSkip[model]
    if skippedUntil and os.clock() < skippedUntil then return false end

    if State.Flags.FarmableOnly ~= false then
        local ok, farmable = pcall(isFarmableNPC, model)
        if not ok or farmable ~= true then return false end
    end

    expectedName = trim(expectedName)
    if expectedName == "" then return true end
    local wanted = npcKey(expectedName)
    if wanted == "" then return true end

    for _, alias in ipairs(npcAliases(model)) do
        if alias == wanted then return true end
        if #alias >= 3 and #wanted >= 3
            and (string.find(alias, wanted, 1, true) or string.find(wanted, alias, 1, true)) then
            return true
        end
    end

    local title = npcKey(model:GetAttribute("Title"))
    return title == wanted
        or (#title >= 3 and #wanted >= 3
            and (string.find(title, wanted, 1, true) or string.find(wanted, title, 1, true)))
end

local function smartFarmScore(model, expectedName)
    local d = distanceTo(model)
    local hum = model and model:FindFirstChildOfClass("Humanoid")
    local score = -math.min(d, 100000) * 0.01

    expectedName = trim(expectedName)
    if expectedName ~= "" then
        local wanted = npcKey(expectedName)
        for _, alias in ipairs(npcAliases(model)) do
            if alias == wanted then
                score = score + 10000
            elseif #alias >= 3 and #wanted >= 3
                and (string.find(alias, wanted, 1, true) or string.find(wanted, alias, 1, true)) then
                score = score + 5000 + math.min(#alias, #wanted)
            end
        end
    end

    if State.FarmPriority == "LowestHP" and hum then
        score = score - math.min(hum.Health, 100000) * 0.001
    elseif State.FarmPriority == "HighestHP" and hum then
        score = score + math.min(hum.Health, 100000) * 0.001
    end

    if model == State.SmartFarmTarget then
        score = score + 350
    end
    return score
end

local function smartFarmAcquire(expectedName)
    expectedName = trim(expectedName or smartFarmExpectedName())

    local locked = State.SmartFarmTarget
    if locked and smartFarmTargetMatches(locked, expectedName) then
        if os.clock() - (State.SmartFarmTargetSince or 0) <= Config.FarmTargetHold then
            return locked
        end
    end

    local list = collectHostiles(State.FarmFilter, true)
    local best, bestScore
    for _, model in ipairs(list) do
        if smartFarmTargetMatches(model, expectedName) then
            local score = smartFarmScore(model, expectedName)
            if bestScore == nil or score > bestScore then
                best, bestScore = model, score
            end
        end
    end

    if not best and expectedName ~= "" then
        for _, model in ipairs(list) do
            if smartFarmTargetMatches(model, "") then
                local score = smartFarmScore(model, "")
                if bestScore == nil or score > bestScore then
                    best, bestScore = model, score
                end
            end
        end
    end

    if best then
        State.SmartFarmTarget = best
        State.SmartFarmTargetSince = os.clock()
        State.SmartFarmHealthTarget = nil
        return best
    end
    return nil
end

local function smartFarmClearTarget(target, skipSeconds)
    target = target or State.SmartFarmTarget
    if target and skipSeconds and skipSeconds > 0 then
        State.SmartFarmSkip[target] = os.clock() + skipSeconds
    end
    if State.SmartFarmTarget == target then
        State.SmartFarmTarget = nil
        State.SmartFarmTargetSince = 0
    end
    if State.CurrentTarget == target then
        State.CurrentTarget = nil
    end
    State.SmartFarmHealthTarget = nil
    State.SmartFarmLastHealth = nil
    State.SmartFarmLastDamageAt = 0
end

local function smartFarmFallbackAttack()
    local now = os.clock()
    if now - (State.SmartFarmLastFallbackAttack or 0) < Config.FarmFallbackAttackDelay then
        return false
    end
    State.SmartFarmLastFallbackAttack = now

    if State.Flags.AutoEquip ~= false then
        ensureCombatTool()
    end

    local character = LocalPlayer.Character
    local tool = character and character:FindFirstChildOfClass("Tool")
    if not tool then return false end

    local ok = pcall(function()
        tool:Activate()
    end)
    return ok
end

local function smartFarmObserveTarget(target)
    if not target or not aliveModel(target) then
        smartFarmClearTarget(target, 0)
        return false
    end

    local hum = target:FindFirstChildOfClass("Humanoid")
    local root = modelRoot(target)
    if not hum or not root then
        smartFarmClearTarget(target, Config.FarmSkipDuration)
        return false
    end

    local now = os.clock()
    if State.SmartFarmHealthTarget ~= target then
        State.SmartFarmHealthTarget = target
        State.SmartFarmLastHealth = hum.Health
        State.SmartFarmLastDamageAt = now
        State.SmartFarmLastReposition = 0
        return true
    end

    local lastHealth = tonumber(State.SmartFarmLastHealth)
    if lastHealth == nil or hum.Health < lastHealth - 0.01 then
        State.SmartFarmLastDamageAt = now
        State.SmartFarmHitAt = now
    end
    local _, _, selfRoot = getCharacter()
    if selfRoot and (selfRoot.Position - root.Position).Magnitude > Config.FarmDistance + 20 then
        State.SmartFarmLastDamageAt = now
    end
    State.SmartFarmLastHealth = hum.Health

    local noDamageFor = now - (State.SmartFarmLastDamageAt or now)

    if noDamageFor >= Config.FarmDamageProbeDelay and State.Flags.AutoAttack then
        smartFarmFallbackAttack()
    end

    if noDamageFor >= Config.FarmNoDamageTimeout
        and now - (State.SmartFarmLastReposition or 0) >= Config.FarmRepositionDelay then
        State.SmartFarmLastReposition = now
        local _, _, myRoot = getCharacter()
        if myRoot then
            local side = (State.SmartFarmStuckRecoveries or 0) % 2 == 0 and 1 or -1
            local pos = root.Position
                + root.CFrame.RightVector * (Config.FarmDistance * side)
                + Vector3.new(0, math.max(3, Config.FarmHeight * 0.5), 0)
            State.HorseOps.goTo(CFrame.lookAt(pos, Vector3.new(root.Position.X, pos.Y, root.Position.Z)))
        end
        if Native.ComboValue then
            pcall(function() Native.ComboValue.Value = 1 end)
        end
    end

    local hardTimeout = isBossModel(target) and Config.BossHardStuckTimeout or Config.FarmHardStuckTimeout
    if State.FarmLockTarget == target then
        hardTimeout = math.max(hardTimeout, Config.FarmLockStuckTimeout)
    end
    if noDamageFor >= hardTimeout then
        State.SmartFarmStuckRecoveries = (State.SmartFarmStuckRecoveries or 0) + 1
        smartFarmClearTarget(target, Config.FarmSkipDuration)
        requestNPCRegistryScan(false)
        return false
    end

    return true
end

local function smartFarmDiscoverySweep()
    local now = os.clock()
    if now - (State.SmartFarmLastDiscoveryTravel or 0) < Config.FarmDiscoveryTravelDelay then
        return false
    end

    local regions = regionFolders()
    if #regions == 0 then
        requestNPCRegistryScan(true)
        return false
    end

    local index = math.clamp(State.SmartFarmDiscoveryIndex or 1, 1, #regions)
    local region = regions[index]
    State.SmartFarmDiscoveryIndex = (index % #regions) + 1
    State.SmartFarmLastDiscoveryTravel = now

    local anchor = regionAnchor(region)
    if anchor then
        teleportToPosition(anchor, 5)
        requestNPCRegistryScan(false)
        setStatus("NPC discovery: " .. tostring(region.Name))
        return true
    end
    return false
end

local function questWatchdogTick(source, target)
    if State.Flags.QuestWatchdog ~= true
        or State.Flags.AutoFarm ~= true
        or State.Flags.AutoFarmQuest ~= true then
        State.QuestWatchdogSignature = ""
        State.QuestWatchdogSince = os.clock()
        return false
    end

    if target and aliveModel(target) then
        State.QuestWatchdogSignature = "combat:" .. tostring(target.Name)
        State.QuestWatchdogSince = os.clock()
        return false
    end

    if source ~= "QuestPrep" then
        State.QuestWatchdogSignature = ""
        State.QuestWatchdogSince = os.clock()
        return false
    end

    if State.Flags.FarmDuringQuestCooldown ~= false
        and (State.FarmQuestPhase == "TargetWait" or State.FarmQuestPhase == "ProgressionWait") then
        State.QuestWatchdogSignature = ""
        State.QuestWatchdogSince = os.clock()
        return false
    end

    local signature = table.concat({
        tostring(State.FarmQuestPhase or ""),
        tostring(State.FarmQuestName or ""),
        tostring(State.FarmQuestResolvedTargetName or ""),
        tostring(State.ProgressionQuestName or ""),
    }, "|")

    local now = os.clock()
    if signature ~= State.QuestWatchdogSignature then
        State.QuestWatchdogSignature = signature
        State.QuestWatchdogSince = now
        return false
    end

    if now - (State.QuestWatchdogSince or now) < Config.QuestStuckTimeout then
        return false
    end
    if now - (State.QuestWatchdogLastRecovery or 0) < Config.QuestRecoveryCooldown then
        return false
    end

    State.QuestWatchdogLastRecovery = now
    State.QuestRecoveries = (State.QuestRecoveries or 0) + 1

    local stuckQuest = State.FarmQuestName ~= "" and State.FarmQuestName or State.ProgressionQuestName
    if State.FarmQuestPhase == "TargetWait" and stuckQuest ~= "" then
        State.QuestStuckCounts = State.QuestStuckCounts or {}
        local count = (State.QuestStuckCounts[stuckQuest] or 0) + 1
        State.QuestStuckCounts[stuckQuest] = count
        if count >= Config.QuestAbandonAfterRecoveries then
            State.QuestStuckCounts[stuckQuest] = nil
            local activeName, _, activeQuest = QuestFarm.activeCombat()
            if activeName == stuckQuest then
                State.LastQuestAction = 0
                QuestFarm.removeActive(activeQuest)
            end
            QuestFarm.markUnavailable(stuckQuest, "target mob never found", Config.QuestAbandonCooldown)
            State.FarmQuestName = ""
            State.FarmQuestBusyUntil = now + 1.0
            State.FarmQuestPhase = "Watchdog"
            State.FarmQuestStatus = "Quest abandoned (target mob not found): " .. stuckQuest
            State.QuestWatchdogSince = now
            State.QuestWatchdogSignature = ""
            setStatus(State.FarmQuestStatus)
            return true
        end
    end

    State.CurrentTarget = nil
    State.LockedQuestTarget = nil
    State.LockedQuestTask = ""
    State.FarmQuestResolvedTargetName = ""
    State.FarmQuestTargetWaitSince = 0
    State.LastQuestMobTravel = 0
    State.LastProgressionScan = 0
    State.FarmQuestBusyUntil = 0
    State.FarmabilityCache = setmetatable({}, { __mode = "k" })
    State.FarmQuestMatchCache = setmetatable({}, { __mode = "k" })

    if State.FarmQuestPendingName ~= ""
        and now - (State.FarmQuestPendingSince or now) >= Config.FarmQuestConfirmTimeout then
        State.FarmQuestPendingName = ""
        State.FarmQuestPendingSince = 0
    end

    State.FarmQuestPhase = "Watchdog"
    State.FarmQuestStatus = string.format(
        "Quest watchdog recovery #%d - rescanning objective",
        State.QuestRecoveries
    )
    State.QuestWatchdogSince = now
    State.QuestWatchdogSignature = ""
    setStatus(State.FarmQuestStatus)
    return true
end

local HUB_SCRIPT_URL = "https://raw.githubusercontent.com/D3f4ultscript/Open-Source-Scripts/main/Slayers_2.lua"
local HUB_LOADSTRING = nil
do
    local url = type(ENV.CRYPTIC_HUB_URL) == "string" and ENV.CRYPTIC_HUB_URL or HUB_SCRIPT_URL
    if url ~= "" then
        HUB_LOADSTRING = string.format("loadstring(game:HttpGet(%q))()", url)
    end
end

local RaceOps = {}

function RaceOps.currentRaceName()
    local data = getData()
    local race = data and data:FindFirstChild("Race")
    if race and race:IsA("ValueBase") then
        return tostring(race.Value), data
    end
    return "Unknown", data
end

function RaceOps.currentRaceLevel(data)
    if QuestFarm and type(QuestFarm.playerLevel) == "function" then
        local ok, level = pcall(QuestFarm.playerLevel)
        if ok and tonumber(level) then
            return math.floor(tonumber(level))
        end
    end
    data = data or getData()
    if data then
        for _, name in ipairs({"Level", "Lvl", "PlayerLevel"}) do
            local obj = data:FindFirstChild(name, true)
            if obj and obj:IsA("ValueBase") and tonumber(obj.Value) then
                return math.floor(tonumber(obj.Value))
            end
        end
    end
    return 0
end

function RaceOps.currentReputation(data)
    data = data or getData()
    local rep = data and data:FindFirstChild("Reputation")
    if rep and rep:IsA("ValueBase") then
        return tonumber(rep.Value)
    end
    return nil
end

function RaceOps.raceInventory(data)
    local inventory = data and data:FindFirstChild("Inventory")
    local items = inventory and inventory:FindFirstChild("Inventory")
    local toolbar = inventory and inventory:FindFirstChild("Toolbar")
    return inventory, items, toolbar
end

function RaceOps.raceInventoryItem(data, itemName)
    local _, items = RaceOps.raceInventory(data)
    return items and items:FindFirstChild(itemName) or nil
end

function RaceOps.inventoryItemId(item)
    if not item then return nil end
    local idObj = item:FindFirstChild("Id")
        or item:FindFirstChild("ID")
        or item:FindFirstChild("ItemId")
    if idObj and idObj:IsA("ValueBase") then
        return tonumber(idObj.Value)
    end
    for _, attrName in ipairs({"Id", "ID", "ItemId"}) do
        local ok, value = pcall(item.GetAttribute, item, attrName)
        if ok and tonumber(value) then return tonumber(value) end
    end
    if item:IsA("ValueBase") and tonumber(item.Value) then
        return tonumber(item.Value)
    end
    return nil
end

local TOOLBAR_KEYS = {"One", "Two", "Three", "Four", "Five"}

function RaceOps.findRaceItemSlot(data, itemName, itemId)
    local _, _, toolbar = RaceOps.raceInventory(data)
    if not toolbar then return nil end

    if Native.CharacterInfo and type(Native.CharacterInfo.GetItemFromId) == "function" then
        for index, key in ipairs(TOOLBAR_KEYS) do
            local slot = toolbar:FindFirstChild(key)
            local id = slot and tonumber(slot.Value)
            if id and id ~= 0 then
                local ok, item = pcall(Native.CharacterInfo.GetItemFromId, LocalPlayer, id)
                if ok and item and item.Name == itemName then
                    return index, key, slot, id, false
                end
            end
        end
    end

    if not itemId then return nil end
    for index, key in ipairs(TOOLBAR_KEYS) do
        local slot = toolbar:FindFirstChild(key)
        if slot and tonumber(slot.Value) == tonumber(itemId) then
            return index, key, slot, itemId, false
        end
    end
    for index, key in ipairs(TOOLBAR_KEYS) do
        local slot = toolbar:FindFirstChild(key)
        if slot and (tonumber(slot.Value) or 0) == 0 then
            return index, key, slot, itemId, false
        end
    end

    local slot = toolbar:FindFirstChild("Five")
    if slot then return 5, "Five", slot, itemId, true end
    return nil
end

function RaceOps.restoreDemonToolbar()
    local restore = State.DemonToolbarRestore
    State.DemonToolbarRestore = nil
    if type(restore) ~= "table" then return end
    if not Native.SignalEvent or type(Native.SignalEvent.ToServer) ~= "function" then return end
    pcall(Native.SignalEvent.ToServer, "Toolbar_Equip", restore.key, restore.value)
    local data = getData()
    local _, _, toolbar = RaceOps.raceInventory(data)
    local slot = toolbar and toolbar:FindFirstChild(restore.key)
    if slot and slot:IsA("ValueBase") then
        pcall(function() slot.Value = restore.value end)
    end
end

function RaceOps.raceCaptureFarm()
    if State.RaceFarmSnapshot then return end
    State.RaceFarmSnapshot = {
        AutoFarm = State.Flags.AutoFarm == true,
        AutoBoss = State.Flags.AutoBoss == true,
        AutoQuest = State.Flags.AutoQuest == true,
        AutoFarmQuest = State.Flags.AutoFarmQuest == true,
        AutoQuestProgression = State.Flags.AutoQuestProgression == true,
        AutoAttack = State.Flags.AutoAttack == true,
        AttackCivilians = State.Flags.AttackCivilians == true,
        FarmNoclip = State.Flags.FarmNoclip == true,
    }
end

RaceOps.CivilianCenter = Vector3.new(170.7, 896, 603.5)

function RaceOps.nearestCivilian()
    local _, _, root = getCharacter()
    local humanoids = workspace:FindFirstChild("Humanoids")
    local regions = humanoids and humanoids:FindFirstChild("Regions")
    if not root or not regions then return nil end
    local best, bestDist
    for _, region in ipairs(regions:GetChildren()) do
        local active = region:FindFirstChild("ActiveNpcs")
        local holder = active and active:FindFirstChild("Civilian")
        if holder then
            for _, model in ipairs(holder:GetChildren()) do
                local modelRootPart = model:IsA("Model") and aliveModel(model) and modelRoot(model) or nil
                if modelRootPart then
                    local dist = (modelRootPart.Position - root.Position).Magnitude
                    if not bestDist or dist < bestDist then best, bestDist = modelRootPart, dist end
                end
            end
        end
    end
    return best, bestDist
end

function RaceOps.farmCivilians(reputation, target)
    State.Flags.AttackCivilians = true
    State.Flags.AutoAttack = true
    local civilianRoot, dist = RaceOps.nearestCivilian()
    if civilianRoot then
        if dist > 8 then teleportToPosition(civilianRoot.Position, 3) end
    else
        teleportToPosition(RaceOps.CivilianCenter, 0)
    end
    State.RaceStatus = string.format("Auto Demon | killing civilians for reputation %.0f -> %d", reputation, target)
    return true
end

function RaceOps.stopCivilianFarm()
    local snap = State.RaceFarmSnapshot
    State.Flags.AttackCivilians = snap and snap.AttackCivilians or false
    State.Flags.AutoAttack = snap and snap.AutoAttack or false
end

RaceOps.SoulNames = {["Weak Soul"] = true, ["Strong Soul"] = true, ["Brave Soul"] = true}
RaceOps.Souls = setmetatable({}, {__mode = "k"})
RaceOps.SoulTries = setmetatable({}, {__mode = "k"})

function RaceOps.isSoul(inst)
    if not inst:IsA("Model") or inst:FindFirstChildOfClass("Humanoid") then return false end
    return RaceOps.SoulNames[inst.Name] == true or inst.Name:match("%sSoul$") ~= nil
end

function RaceOps.soulRoot(soul)
    return soul:FindFirstChild("Root") or soul.PrimaryPart or soul:FindFirstChildWhichIsA("BasePart", true)
end

function RaceOps.watchSouls()
    if RaceOps.SoulWatch then return end
    RaceOps.SoulWatch = true
    local assets = ReplicatedStorage:FindFirstChild("Assets")
    local folder = assets and assets:FindFirstChild("Souls")
    if folder then
        for _, asset in ipairs(folder:GetChildren()) do RaceOps.SoulNames[asset.Name] = true end
    end
    for _, inst in ipairs(workspace:GetDescendants()) do
        if RaceOps.isSoul(inst) then RaceOps.Souls[inst] = true end
    end
    track(workspace.DescendantAdded:Connect(function(inst)
        if RaceOps.isSoul(inst) then RaceOps.Souls[inst] = true end
    end))
end

function RaceOps.collectSouls()
    RaceOps.watchSouls()
    local _, _, root = getCharacter()
    if not root then return end
    local best, bestRoot, bestDist
    for soul in pairs(RaceOps.Souls) do
        local soulRoot = soul.Parent and RaceOps.soulRoot(soul)
        if soulRoot and (RaceOps.SoulTries[soul] or 0) < 6 then
            local dist = (soulRoot.Position - root.Position).Magnitude
            if not bestDist or dist < bestDist then best, bestRoot, bestDist = soul, soulRoot, dist end
        end
    end
    if not best then
        State.SoulStatus = "No souls around"
        return
    end
    if bestDist > 5 then
        teleportToPosition(bestRoot.Position, 1)
        State.SoulStatus = string.format("Walking to %s [%dm]", best.Name, math.floor(bestDist))
        return
    end
    RaceOps.SoulTries[best] = (RaceOps.SoulTries[best] or 0) + 1
    local prompt = best:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt and prompt.Enabled then firePrompt(prompt) end
    if firetouchinterest then
        pcall(firetouchinterest, root, bestRoot, 0)
        pcall(firetouchinterest, root, bestRoot, 1)
    end
    State.SoulStatus = "Collecting " .. best.Name
end

function RaceOps.raceLevelFarm()
    RaceOps.raceCaptureFarm()
    State.Flags.AutoBoss = false
    State.Flags.AutoQuest = false
    State.Flags.AutoFarm = true
    State.Flags.AutoFarmQuest = true
    State.Flags.AutoQuestProgression = true
    State.Flags.AutoAttack = true
    State.Flags.FarmNoclip = true
    State.FarmPlannerForce = true
end

function RaceOps.racePauseFarm()
    RaceOps.raceCaptureFarm()
    State.Flags.AutoFarm = false
    State.Flags.AutoBoss = false
    State.Flags.AutoQuest = false
    State.FarmPlanTarget = nil
    State.FarmPlanSource = nil
    State.CurrentTarget = nil
    State.FarmPlannerForce = true
end

function RaceOps.raceRestoreFarm()
    local snap = State.RaceFarmSnapshot
    State.RaceFarmSnapshot = nil
    if not snap then return end
    State.Flags.AutoFarm = snap.AutoFarm
    State.Flags.AutoBoss = snap.AutoBoss
    State.Flags.AutoQuest = snap.AutoQuest
    State.Flags.AutoFarmQuest = snap.AutoFarmQuest
    State.Flags.AutoQuestProgression = snap.AutoQuestProgression
    State.Flags.AutoAttack = snap.AutoAttack
    State.Flags.AttackCivilians = snap.AttackCivilians
    State.Flags.FarmNoclip = snap.FarmNoclip
    State.FarmPlannerForce = true
end

function RaceOps.setRaceResume(kind, enabled)
    if kind == "Slayer" then
        ENV.CRYPTIC_AUTO_SLAYER_RESUME = enabled == true or nil
    elseif kind == "Demon" then
        ENV.CRYPTIC_AUTO_DEMON_RESUME = enabled == true or nil
    end
end

function RaceOps.queueRaceResume(kind)
    if not HUB_LOADSTRING then return false end
    local queueFn = nil
    pcall(function()
        queueFn = (syn and syn.queue_on_teleport)
            or queue_on_teleport
            or queueonteleport
            or (fluxus and fluxus.queue_on_teleport)
    end)
    if type(queueFn) ~= "function" then return false end

    local flag = kind == "Slayer" and "CRYPTIC_AUTO_SLAYER_RESUME" or "CRYPTIC_AUTO_DEMON_RESUME"
    local source = string.format(
        "local e=(getgenv and getgenv()) or _G;e.%s=true;if not game:IsLoaded() then game.Loaded:Wait() end;task.wait(%d);%s",
        flag,
        Config.RaceResumeDelay,
        HUB_LOADSTRING
    )
    local ok = pcall(queueFn, source)
    State.RaceTeleportQueued = ok
    return ok
end

function RaceOps.finishRaceAutomation(kind, message)
    if kind == "Slayer" then
        State.Flags.AutoBecomeSlayer = false
        RaceOps.setRaceResume("Slayer", false)
    else
        State.Flags.AutoBecomeDemon = false
        RaceOps.setRaceResume("Demon", false)
    end
    State.RaceStage = "Complete"
    State.RaceStatus = message
    RaceOps.restoreDemonToolbar()
    RaceOps.raceRestoreFarm()
end

function RaceOps.raceUseTool(data, itemName, holdSeconds)
    local item = RaceOps.raceInventoryItem(data, itemName)
    if not item then return false, "missing " .. itemName end
    if not Native.SignalEvent or type(Native.SignalEvent.ToServer) ~= "function" then
        return false, "SignalEvent unavailable"
    end

    local itemId = RaceOps.inventoryItemId(item)
    local slotIndex, slotKey, slotObj, useId, temporary =
        RaceOps.findRaceItemSlot(data, itemName, itemId)
    if not slotIndex then return false, itemName .. " toolbar slot unavailable" end

    if temporary and not State.DemonToolbarRestore then
        State.DemonToolbarRestore = {key = slotKey, value = tonumber(slotObj.Value) or 0}
    end

    if tonumber(slotObj.Value) ~= tonumber(useId) then
        pcall(Native.SignalEvent.ToServer, "Toolbar_Equip", slotKey, useId)
        pcall(function() slotObj.Value = useId end)
        task.wait(0.15)
    end

    local itemsConfig = LocalPlayer:FindFirstChild("Items_Config")
    local equipped = itemsConfig and itemsConfig:FindFirstChild("Equipped")
    if equipped and equipped:IsA("IntValue") then
        pcall(function() equipped.Value = slotIndex end)
    end
    pcall(Native.SignalEvent.ToServer, "Item_Equip", slotIndex)
    task.wait(0.10)

    local toolScripts = ReplicatedStorage:FindFirstChild("ToolScripts")
    local folder = toolScripts and toolScripts:FindFirstChild(itemName)
    local clientModule = folder and folder:FindFirstChild(itemName)
    if clientModule and clientModule:IsA("ModuleScript") then
        local okModule, module = pcall(require, clientModule)
        if okModule and type(module) == "table" and type(module.MouseDown) == "function" then
            task.spawn(module.MouseDown, LocalPlayer.Character, itemName)
        end
    end

    local okDown = pcall(Native.SignalEvent.ToServer, "Tool_Mouse", "Down", nil)
    if not okDown then return false, itemName .. " Tool_Mouse failed" end
    task.delay(holdSeconds or 0.30, function()
        if Native.SignalEvent and type(Native.SignalEvent.ToServer) == "function" then
            pcall(Native.SignalEvent.ToServer, "Tool_Mouse", "Up", nil)
        end
    end)
    State.RaceLastToolUseAt = os.clock()
    return true
end

function RaceOps.raceQuestObjective(data, wantedQuest)
    local quests = data and data:FindFirstChild("Quests")
    local holder = quests and quests:FindFirstChild("Holder")
    if not holder then return nil end

    for _, quest in ipairs(holder:GetChildren()) do
        local qString = quest:FindFirstChild("QuestString")
        local qName = qString and qString.Value ~= "" and qString.Value or quest.Name
        if wantedQuest == nil or qName == wantedQuest or quest.Name == wantedQuest then
            local info = Native.Quests and Native.Quests.GetQuestInfo
                and Native.Quests.GetQuestInfo(qName) or nil
            local tasks = quest:FindFirstChild("Tasks")
            if tasks then
                for _, taskObj in ipairs(tasks:GetChildren()) do
                    local value = taskObj:FindFirstChild("Value")
                    local max = taskObj:FindFirstChild("Max")
                    if value and max and value.Value < max.Value then
                        local needMet = true
                        if Native.Quests and type(Native.Quests.TaskNeedMet) == "function" then
                            pcall(function() needMet = Native.Quests.TaskNeedMet(taskObj) end)
                        end
                        if needMet then
                            local marker
                            if info and Native.Quests and type(Native.Quests.GetTaskMarker) == "function" then
                                pcall(function() marker = Native.Quests.GetTaskMarker(info, taskObj) end)
                            end
                            local spec = info and QuestFarm.getTaskSpec(info, taskObj) or nil
                            local candidate = type(spec) == "table" and QuestFarm.specTarget(spec) or nil
                            if not candidate and type(marker) == "table" then
                                candidate = marker.Npc or marker.npc or marker.useName
                            end
                            local code = taskObj:FindFirstChild("Code")
                            if not candidate and code and code:IsA("ValueBase") then
                                candidate = tostring(code.Value)
                            end
                            return {
                                Quest = quest, QuestName = qName, Info = info,
                                Task = taskObj, TaskName = taskObj.Name,
                                Value = value.Value, Max = max.Value,
                                Marker = marker, Candidate = candidate,
                            }
                        end
                    end
                end
            end
        end
    end
    return nil
end

function RaceOps.raceClosestNamedModel(name)
    local _, _, root = getCharacter()
    local best, bestDist
    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("Model") and lower(inst.Name) == lower(name) then
            local pos = State.GameOps.verifiedWorldPosition(inst)
            if pos then
                local d = root and (root.Position - pos).Magnitude or 0
                if not bestDist or d < bestDist then best, bestDist = inst, d end
            end
        end
    end
    return best, bestDist
end

function RaceOps.raceAttackTarget(target)
    if not target or not aliveModel(target) or isCivilianNPC(target) then return false end
    local okFarmable, farmable = pcall(isFarmableNPC, target)
    if not okFarmable or farmable ~= true then return false end

    moveToTarget(target)
    State.CurrentTarget = target
    local attacked = nativeAttack()
    if attacked ~= true then smartFarmFallbackAttack() end
    autoSkillTick()
    return true
end

function RaceOps.raceDriveObjective(objective)
    if not objective then return false end

    local taskName = lower(objective.TaskName or "")
    local now = os.clock()
    if now - (State.RaceLastObjectiveAt or 0) < Config.RaceObjectiveRetry then return true end
    State.RaceLastObjectiveAt = now

    if string.find(taskName, "spider lilies", 1, true) then
        local lily = RaceOps.raceClosestNamedModel("Spider Lily")
        if lily then
            local pos = State.GameOps.verifiedWorldPosition(lily)
            if pos then
                teleportToPosition(pos, 2)
                State.TravelOps.waitArrive(6)
            end
            task.wait(0.08)
            local prompt = lily:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and prompt.Enabled then firePrompt(prompt) end
            State.RaceStatus = string.format(
                "Demon quest | Spider Lilies %d/%d",
                objective.Value or 0, objective.Max or 9
            )
            return true
        end
    end

    if string.find(taskName, "deliver dr. higoshima", 1, true) then
        local deliverTo = objective.Quest:GetAttribute("HigoshimaDeliverTo")
        if typeof(deliverTo) == "CFrame" then
            teleportToPosition(deliverTo.Position, 2)
            State.RaceStatus = "Demon quest | delivering Dr. Higoshima"
            return true
        end
        local doctor = findNPCByName("Dr. Higoshima", true) or RaceOps.raceClosestNamedModel("Dr. Higoshima")
        if doctor then
            local pos = State.GameOps.verifiedWorldPosition(doctor)
            if pos then teleportToPosition(pos, 3) end
            task.wait(0.08)
            local prompt = doctor:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and prompt.Enabled then firePrompt(prompt) end
            State.RaceStatus = "Demon quest | picking up Dr. Higoshima"
            return true
        end
    end

    local candidate = objective.Candidate
    if candidate and candidate ~= "" then
        candidate = tostring(candidate):gsub("%-AddedByAreaLocator$", "")
        local npc = findNPCByName(candidate, true)
        if npc then
            if RaceOps.raceAttackTarget(npc) then
                State.RaceStatus = "Race objective | fighting " .. npc.Name
                return true
            end
            local pos = State.GameOps.verifiedWorldPosition(npc)
            if pos then teleportToPosition(pos, 3) end
            task.wait(0.06)
            local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and prompt.Enabled then firePrompt(prompt) end
            State.RaceStatus = "Race objective | " .. tostring(candidate)
            return true
        end
    end

    local markerPos = objectivePosition(objective.Marker)
    if markerPos then
        teleportToPosition(markerPos, 3)
        State.TravelOps.waitArrive(6)
        task.wait(0.06)
        local prompt = nearestPrompt(16)
        if prompt then firePrompt(prompt) end

        local best, bestDist
        for _, hostile in ipairs(collectHostiles("", true)) do
            local rr = modelRoot(hostile)
            if rr then
                local d = (rr.Position - markerPos).Magnitude
                if d <= 70 and (not bestDist or d < bestDist) then
                    best, bestDist = hostile, d
                end
            end
        end
        if best then RaceOps.raceAttackTarget(best) end
        State.RaceStatus = "Race objective | " .. tostring(objective.TaskName)
        return true
    end

    return false
end

function RaceOps.inFinalSelection()
    return LocalPlayer:GetAttribute("Situation") == "Final Selection"
end

function RaceOps.goToFinalSelection()
    if os.clock() - (State.RaceLastTeleportAt or 0) < Config.SlayerTeleportRetry then return end
    State.RaceLastTeleportAt = os.clock()
    RaceOps.racePauseFarm()
    State.GameOps.verifiedTeleportActivity("Final Selection Plains")
end

function RaceOps.sendFinalSelectionCompletion()
    if not Native.SignalEvent or type(Native.SignalEvent.ToServer) ~= "function" then return false end
    if os.clock() - (State.RaceLastCompletionAt or 0) < Config.SlayerCompletionRetry then return false end

    State.RaceLastCompletionAt = os.clock()
    task.spawn(function()
        for _, step in ipairs({"GiveClothing","GiveOre","GiveIngot","GiveCrow","ClosingDone"}) do
            if State.Flags.AutoBecomeSlayer ~= true then return end
            pcall(Native.SignalEvent.ToServer, "FinalSelection_Completion_Helper", step)
            task.wait(0.18)
        end
    end)
    return true
end

function RaceOps.tryBecomeSlayer()
    local race, data = RaceOps.currentRaceName()
    if race == "Slayer" then
        RaceOps.finishRaceAutomation("Slayer", "Slayer conversion complete")
        return true
    end
    if race ~= "Human" then
        RaceOps.finishRaceAutomation("Slayer", "Slayer requires Human | current: " .. tostring(race))
        return false
    end

    RaceOps.setRaceResume("Slayer", true)
    State.RaceStage = "Slayer"

    local level = RaceOps.currentRaceLevel(data)
    if not RaceOps.inFinalSelection() then
        if level < 45 then
            RaceOps.raceLevelFarm()
            State.RaceStatus = string.format("Auto Slayer | leveling %d/45", level)
            return true
        end
        RaceOps.goToFinalSelection()
        State.RaceStatus = "Auto Slayer | waiting for the Final Selection event (every 2 hours)"
        return true
    end

    RaceOps.racePauseFarm()
    if not Native.Quests then
        State.RaceStatus = "Auto Slayer | quest module unavailable"
        return false
    end

    local objective = RaceOps.raceQuestObjective(data, nil)
    if objective then
        State.RaceStatus = "Auto Slayer | " .. tostring(objective.TaskName)
        RaceOps.raceDriveObjective(objective)
        return true
    end

    local locateState = QuestFarm.questState("Locate Rem")
    if locateState == "None" then
        local ok = requestQuestAccept("Locate Rem")
        State.RaceStatus = ok and "Auto Slayer | Locate Rem requested"
            or "Auto Slayer | waiting for Locate Rem"
        return ok
    end

    for _, npcName in ipairs({"Rem", "UbuSister1", "UbuSister2", "Fujiko"}) do
        local npc = findNPCByName(npcName, true)
        if npc then
            local pos = State.GameOps.verifiedWorldPosition(npc)
            if pos then teleportToPosition(pos, 3) end
            local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and prompt.Enabled then
                firePrompt(prompt)
                State.RaceStatus = "Auto Slayer | interacting with " .. npcName
                break
            end
        end
    end

    RaceOps.sendFinalSelectionCompletion()
    State.RaceStatus = "Auto Slayer | completing Final Selection"
    return true
end

function RaceOps.tryBecomeDemon()
    local race, data = RaceOps.currentRaceName()
    if race == "Demon" or race == "Hybrid" then
        RaceOps.finishRaceAutomation("Demon", "Demon conversion complete: " .. race)
        return true
    end
    if race ~= "Human" then
        RaceOps.finishRaceAutomation("Demon", "Demon conversion requires Human | current: " .. tostring(race))
        return false
    end
    if not data then
        State.RaceStatus = "Auto Demon | player data unavailable"
        return false
    end
    if not Native.SignalEvent or type(Native.SignalEvent.ToServer) ~= "function" then
        State.RaceStatus = "Auto Demon | SignalEvent unavailable"
        return false
    end

    RaceOps.setRaceResume("Demon", true)
    State.RaceStage = "Demon"
    RaceOps.racePauseFarm()

    local blood = RaceOps.raceInventoryItem(data, "Muzan's Blood")
    if blood then
        if os.clock() - (State.DemonTransformTriggeredAt or 0) < Config.DemonTransformRetry then
            State.RaceStatus = "Auto Demon | transformation in progress"
            return true
        end
        local okUse, reason = RaceOps.raceUseTool(data, "Muzan's Blood")
        if okUse then
            State.DemonTransformTriggeredAt = os.clock()
            State.LastRaceAction = os.clock()
            State.RaceStatus = "Auto Demon | drinking Muzan's Blood"
            return true
        end
        State.RaceStatus = "Auto Demon | " .. tostring(reason)
        return false
    end

    local reputation = RaceOps.currentReputation(data)
    local bell = RaceOps.raceInventoryItem(data, "Biwa Bell")
    if reputation ~= nil and reputation <= (bell and -21 or -40) then
        RaceOps.stopCivilianFarm()
    end

    if not bell then
        if reputation == nil then
            State.RaceStatus = "Auto Demon | reputation unavailable"
            return false
        end
        if reputation > -40 then
            return RaceOps.farmCivilians(reputation, -40)
        end

        local muzan = findNPCByName("Muzan", true)
        if not muzan then
            State.RaceStatus = "Auto Demon | waiting for Muzan night spawn"
            return true
        end
        local mr = modelRoot(muzan)
        if mr then teleportToPosition(mr.Position, 4) end

        if os.clock() - (State.RaceLastBellAt or 0) >= Config.DemonBellRetry then
            State.RaceLastBellAt = os.clock()
            pcall(Native.SignalEvent.ToServer, "MuzanGiveBell")
        end
        State.RaceStatus = "Auto Demon | getting Biwa Bell"
        return true
    end

    if LocalPlayer:GetAttribute("IsInMuzanLayor") ~= true then
        if reputation ~= nil and reputation >= -20 then
            return RaceOps.farmCivilians(reputation, -21)
        end
        if os.clock() - (State.RaceLastToolUseAt or 0) >= 2.0 then
            local okUse, reason = RaceOps.raceUseTool(data, "Biwa Bell")
            State.RaceStatus = okUse and "Auto Demon | entering Muzan's Lair"
                or ("Auto Demon | " .. tostring(reason))
        end
        return true
    end

    local questState = QuestFarm.questState("Muzan Quest")
    if questState ~= "Doing" then
        if os.clock() - (State.RaceLastQuestAssignAt or 0) >= Config.DemonQuestRetry then
            State.RaceLastQuestAssignAt = os.clock()
            pcall(Native.SignalEvent.ToServer, "MuzanLairAssign")
        end
        State.RaceStatus = "Auto Demon | requesting Muzan Quest"
        return true
    end

    local objective = RaceOps.raceQuestObjective(data, "Muzan Quest")
    if objective then
        RaceOps.raceDriveObjective(objective)
        return true
    end

    State.RaceStatus = "Auto Demon | waiting for Muzan's Blood reward"
    return true
end

State.TrainOps = State.TrainOps or {}

State.TrainOps.modes = {
    AutoPushups = {
        Folder = "Pushups", Type = "Pushups", Solver = "pods", Label = "Pushups",
        Spots = {Vector3.new(-1891.7, 315.3, 78), Vector3.new(-1680.2, 315.8, -195.5)},
    },
    AutoMeditation = {
        Folder = "Meditation", Type = "Meditation", Solver = "bubbles", Label = "Meditation",
        Spots = {Vector3.new(-1895, 315.3, 34.4), Vector3.new(-1635.1, 315.8, -193.8)},
    },
    AutoSquat = {
        Folder = "Squat Rack", Type = "Squat", Solver = "bar", Label = "Squat Rack",
        Spots = {Vector3.new(-1858.4, 314.1, -75), Vector3.new(-1797.3, 314.1, 227.4)},
    },
    AutoCupGame = {
        Folder = "Cup Game", Type = "Cup Game", Solver = "cups", Label = "Cup Game",
        Spots = {Vector3.new(-1898.7, 315.7, -3.1), Vector3.new(-1591.1, 316.5, -206.1)},
    },
    AutoAimTraining = {
        Folder = "Aim Training", Type = "Target Shooting", Solver = "targets", Label = "Aim Training",
        Spots = {Vector3.new(-1491.1, 314.3, -112.6), Vector3.new(-1499.6, 315, -155.5)},
    },
}

State.TrainOps.click = {UserInputType = Enum.UserInputType.MouseButton1}

State.TrainOps.findPrompt = function(mode)
    local training = workspace:FindFirstChild("Training")
    local folder = training and training:FindFirstChild(mode.Folder)
    if not folder then return nil end
    local now = os.clock()
    for _, inst in ipairs(folder:GetDescendants()) do
        local fails = State.TrainStationFails[inst]
        local blocked = fails and fails.Count >= 2 and now < fails.Until
        if inst:IsA("ProximityPrompt") and inst.Enabled and not blocked then return inst end
    end
    return nil
end

State.TrainOps.solvers = {}

State.TrainOps.solvers.pods = function(misc, _, _, clicked)
    clicked = clicked or State.TrainClicked
    for _, pod in ipairs(misc:GetDescendants()) do
        if pod.Name == "Pod" and pod:IsA("Frame") and not clicked[pod] then
            local shrink = pod:FindFirstChild("Shrink")
            local holder = pod:FindFirstChild("Holder")
            local button = pod:FindFirstChildOfClass("TextButton")
            if shrink and holder and button
                and math.abs(shrink.Size.X.Scale - holder.Size.X.Scale) < 0.09 then
                clicked[pod] = true
                pcall(firesignal, button.MouseButton1Up)
            end
        end
    end
end

State.TrainOps.progressText = function(misc)
    local holder = misc:FindFirstChild("Progressholder", true)
    local label = holder and holder:FindFirstChildWhichIsA("TextLabel")
    return label and label.Text or nil
end

State.TrainOps.solvers.bubbles = function(misc)
    local holder = misc:FindFirstChild("BarHolder", true)
    local slider = holder and holder:FindFirstChild("Slider")
    local hitbox = holder and holder:FindFirstAncestor("Hitbox")
    if not slider or not hitbox then return end
    for _, bubble in ipairs(holder:GetChildren()) do
        if bubble:IsA("Frame") and bubble ~= slider and not State.TrainClicked[bubble] then
            local width = bubble.Size.X.Scale
            if width >= 0.02
                and math.abs(slider.Position.X.Scale - bubble.Position.X.Scale) <= width * 0.4 then
                State.TrainClicked[bubble] = true
                pcall(firesignal, hitbox.InputBegan, State.TrainOps.click)
            end
        end
    end
end

State.TrainOps.solvers.bar = function(misc, _, dt)
    local tracker = misc:FindFirstChild("tracker", true)
    local bar = tracker and tracker.Parent and tracker.Parent:FindFirstChild("Bar")
    local canvas = tracker and tracker:FindFirstAncestorOfClass("CanvasGroup")
    if not bar or not canvas then return end
    local trackerY = tracker.AbsolutePosition.Y + tracker.AbsoluteSize.Y / 2
    local barY = bar.AbsolutePosition.Y + bar.AbsoluteSize.Y / 2
    local velocity = State.TrainLastBarY and dt > 0 and (barY - State.TrainLastBarY) / dt or 0
    State.TrainLastBarY = barY
    local shouldHold = barY + velocity * 0.1 > trackerY
    if shouldHold == State.TrainHolding then return end
    State.TrainHolding = shouldHold
    pcall(firesignal, shouldHold and canvas.InputBegan or canvas.InputEnded, State.TrainOps.click)
end

State.TrainOps.solvers.cups = function(_, prompt)
    local station = prompt and prompt.Parent and prompt.Parent.Parent
    local cups = station and station:FindFirstChild("Cups")
    local ball = cups and cups:FindFirstChild("Ball")
    if not ball then return end
    local ballPosition = ball:GetPivot().Position
    local bestDetector, bestDistance
    for _, cup in ipairs(cups:GetChildren()) do
        local detector = cup:IsA("BasePart") and cup:FindFirstChildOfClass("ClickDetector")
        if detector and not State.TrainClicked[detector] then
            local flat = (cup.Position - ballPosition) * Vector3.new(1, 0, 1)
            if not bestDistance or flat.Magnitude < bestDistance then
                bestDetector, bestDistance = detector, flat.Magnitude
            end
        end
    end
    if bestDetector then
        State.TrainClicked[bestDetector] = true
        pcall(fireclickdetector, bestDetector)
    end
end

State.TrainOps.solvers.targets = function()
    local debris = workspace:FindFirstChild("Debree")
    if not debris then return end
    for _, inst in ipairs(debris:GetDescendants()) do
        if inst:IsA("ClickDetector") and not State.TrainClicked[inst] then
            local board = inst.Parent and inst.Parent.Parent
            if board and board.Name == "DarBoard" then
                State.TrainClicked[inst] = true
                pcall(fireclickdetector, inst)
            end
        end
    end
end

State.TrainOps.endSession = function()
    local values = Native.Values
    local session = values and values:FindFirstChild("Training")
    if session and Native.SignalEvent and type(Native.SignalEvent.ToServer) == "function" then
        pcall(Native.SignalEvent.ToServer, "training_signaler", "Stop", false)
    end
end

State.TrainOps.start = function(flagName)
    local mode = State.TrainOps.modes[flagName]
    if not mode then return end
    if type(firesignal) ~= "function" or type(fireclickdetector) ~= "function" then
        State.TrainStatus = "Executor lacks firesignal or fireclickdetector"
        return
    end
    State.TrainNonce = (State.TrainNonce or 0) + 1
    local nonce = State.TrainNonce
    State.TrainClicked = setmetatable({}, {__mode = "k"})
    State.TrainStationFails = setmetatable({}, {__mode = "k"})
    State.TrainHolding = false
    State.TrainLastBarY = nil
    State.TrainActive = flagName

    task.spawn(function()
        local _, _, root = getCharacter()
        local origin = root and root.CFrame
        local solve = State.TrainOps.solvers[mode.Solver]
        local lastFrame = os.clock()
        local hadSession = false
        while State.Flags[flagName] == true and not State.Destroyed and nonce == State.TrainNonce do
            local now = os.clock()
            local dt = now - lastFrame
            lastFrame = now
            local values = Native.Values
            local misc = LocalPlayer.PlayerGui:FindFirstChild("Misc")
            local session = values and values:FindFirstChild("Training")
            if session and session:GetAttribute("Type") ~= mode.Type then
                State.TrainOps.endSession()
                task.wait(1)
            elseif session and misc then
                hadSession = true
                State.TrainStatus = "Playing " .. mode.Label .. " | " .. tostring(State.TrainOps.progressText(misc) or "...")
                local promptValue = session:FindFirstChild("Prompt")
                pcall(solve, misc, promptValue and promptValue.Value, dt)
                task.wait()
            else
                State.TrainHolding = false
                if hadSession then
                    hadSession = false
                    State.TrainSessions = (State.TrainSessions or 0) + 1
                end
                local prompt = State.TrainOps.findPrompt(mode)
                local graceUntil = os.clock() + 1.2
                while not prompt and os.clock() < graceUntil
                    and State.Flags[flagName] == true and nonce == State.TrainNonce do
                    task.wait(0.1)
                    prompt = State.TrainOps.findPrompt(mode)
                end
                if not prompt then
                    State.TrainSpotTries = (State.TrainSpotTries or 0) + 1
                    if State.TrainSpotTries > #mode.Spots * 2 then
                        State.TrainStatus = "No " .. mode.Label .. " station available"
                        State.TrainSpotTries = 0
                        task.wait(5)
                    else
                        State.TrainStatus = "Loading " .. mode.Label .. " stations"
                        local spot = mode.Spots[(State.TrainSpotTries - 1) % #mode.Spots + 1]
                        pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, spot)
                        teleportToPosition(spot, 4)
                        local deadline = os.clock() + 2.5
                        while os.clock() < deadline and not State.TrainOps.findPrompt(mode)
                            and State.Flags[flagName] == true and nonce == State.TrainNonce do
                            task.wait(0.15)
                        end
                    end
                else
                    State.TrainSpotTries = 0
                    State.TrainStatus = "Starting " .. mode.Label
                    local part = prompt.Parent
                    local standAt = part:GetPivot().Position + Vector3.new(0, 0, 4)
                    local _, _, me = getCharacter()
                    if not me or (me.Position - standAt).Magnitude > 8 then
                        teleportToPosition(standAt, 3)
                        State.TravelOps.waitArrive(8)
                        task.wait(0.25)
                    end
                    firePrompt(prompt)
                    local startDeadline = os.clock() + 2
                    while os.clock() < startDeadline and not (values and values:FindFirstChild("Training")) do
                        task.wait(0.05)
                    end
                    local fails = State.TrainStationFails[prompt] or {Count = 0, Until = 0}
                    if values and values:FindFirstChild("Training") then
                        fails.Count = 0
                    else
                        fails.Count = fails.Count + 1
                        fails.Until = os.clock() + 45
                    end
                    State.TrainStationFails[prompt] = fails
                end
            end
        end
        if nonce == State.TrainNonce then
            State.TrainActive = nil
            State.TrainStatus = "Idle"
        end
        if not State.Destroyed and State.Flags[flagName] ~= true then
            local _, _, currentRoot = getCharacter()
            if origin and currentRoot then teleportToPosition(origin.Position, 3) end
        end
    end)
end

State.TrainOps.stop = function()
    State.TrainNonce = (State.TrainNonce or 0) + 1
    State.TrainOps.endSession()
    State.TrainActive = nil
    State.TrainStatus = "Idle"
end

State.HorseOps = State.HorseOps or {}

State.HorseOps.findWildHorse = function()
    local debris = workspace:FindFirstChild("Debree")
    local regions = debris and debris:FindFirstChild("Regions")
    local misc = regions and regions:FindFirstChild("Misc")
    local active = misc and misc:FindFirstChild("ActiveNpcs")
    local folder = active and active:FindFirstChild("Horse")
    if not folder then return nil end
    for _, inst in ipairs(folder:GetDescendants()) do
        if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then
            local prompt = inst:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and prompt.Enabled then return inst, prompt end
        end
    end
    return nil
end

State.HorseOps.isHorseSession = function(session)
    local kind = tostring(session:GetAttribute("Type") or "")
    if string.find(lower(kind), "horse", 1, true) or string.find(lower(kind), "tam", 1, true) then
        return true
    end
    for _, mode in pairs(State.TrainOps.modes) do
        if mode.Type == kind then return false end
    end
    return true
end

State.HorseOps.WildSpots = {
    Vector3.new(-1740.47, 311.5, 881.24),
    Vector3.new(128.307, 827.359, 987.86),
    Vector3.new(607.25, 1017.5, -224.46),
    Vector3.new(-1035.752, 1130.074, -718.828),
    Vector3.new(-299.885, 1307.598, -1775.326),
    Vector3.new(1165.37, 1102.5, -963.35),
}

State.HorseOps.walkNear = function(targetPart, range, nonce)
    local deadline = os.clock() + 120
    while os.clock() < deadline and not State.Destroyed and nonce == State.HorseNonce do
        local _, hum, me = getCharacter()
        if not hum or not me or not targetPart.Parent then
            return false
        end
        if (me.Position - targetPart.Position).Magnitude <= range then
            return true
        end
        pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, targetPart.Position, 1)
        hum:MoveTo(targetPart.Position)
        task.wait(0.25)
    end
    return false
end

State.HorseOps.tameStep = function(nonce, clicked)
    local ops = State.HorseOps
    local values = Native.Values
    local session = values and values:FindFirstChild("Training")
    local misc = LocalPlayer.PlayerGui:FindFirstChild("Misc")
    if session and misc and ops.isHorseSession(session) then
        State.HorseStatus = "Taming | " .. tostring(State.TrainOps.progressText(misc) or "...")
        pcall(State.TrainOps.solvers.pods, misc, nil, nil, clicked)
        task.wait()
        return
    end
    if session then
        State.HorseStatus = "Another training is running"
        task.wait(1)
        return
    end
    local horse, prompt = ops.findWildHorse()
    local horseRoot = horse and modelRoot(horse)
    if not horseRoot then
        State.HorseStatus = "Looking for a wild horse"
        ops.SpotIndex = (ops.SpotIndex or 0) % #ops.WildSpots + 1
        pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, ops.WildSpots[ops.SpotIndex], 3)
        task.wait(0.5)
        return
    end
    State.HorseStatus = "Starting to tame " .. horse.Name
    local function trainingStarted()
        local deadline = os.clock() + 2
        while os.clock() < deadline do
            if Native.Values and Native.Values:FindFirstChild("Training") then
                return true
            end
            task.wait(0.05)
        end
        return false
    end
    local _, _, me = getCharacter()
    if me then
        pcall(function()
            horseRoot.AssemblyLinearVelocity = Vector3.zero
            horseRoot.CFrame = me.CFrame * CFrame.new(0, 0, -4)
        end)
        task.wait(0.15)
    end
    firePrompt(prompt)
    if trainingStarted() then
        return
    end
    if ops.walkNear(horseRoot, 7, nonce) then
        firePrompt(prompt)
        trainingStarted()
    end
end

State.HorseOps.tameUntilOwned = function()
    local ops = State.HorseOps
    local nonce = State.HorseNonce
    local clicked = setmetatable({}, {__mode = "k"})
    local deadline = os.clock() + 300
    while os.clock() < deadline and not State.Destroyed and nonce == State.HorseNonce and not ops.horseId() do
        ops.tameStep(nonce, clicked)
    end
    return ops.horseId() ~= nil
end

State.HorseOps.start = function()
    if type(firesignal) ~= "function" then
        State.HorseStatus = "Executor lacks firesignal"
        return
    end
    State.HorseNonce = (State.HorseNonce or 0) + 1
    local nonce = State.HorseNonce
    local clicked = setmetatable({}, {__mode = "k"})
    task.spawn(function()
        while State.Flags.AutoHorse == true and not State.Destroyed and nonce == State.HorseNonce do
            State.HorseOps.tameStep(nonce, clicked)
        end
        if nonce == State.HorseNonce then State.HorseStatus = "Idle" end
    end)
end

State.HorseOps.stop = function()
    State.HorseNonce = (State.HorseNonce or 0) + 1
    State.HorseStatus = "Idle"
end

function RaceOps.autoHealTick()
    if State.Flags.AutoHealPotion ~= true then return end
    if os.clock() - (State.LastHealAt or 0) < Config.HealCooldown then return end

    local _, hum = getCharacter()
    if not hum or hum.Health <= 0 or hum.MaxHealth <= 0 then return end
    if (hum.Health / hum.MaxHealth) * 100 > Config.HealBelowPercent then return end

    local data = getData()
    local potion = RaceOps.raceInventoryItem(data, "Health Potion")
    local amount = potion and potion:FindFirstChild("Amount")
    State.LastHealAt = os.clock()
    if not amount or (tonumber(amount.Value) or 0) <= 0 then return end

    task.spawn(RaceOps.raceUseTool, data, "Health Potion", 2.6)
end

function RaceOps.raceAutomationTick()
    if State.Destroyed then return end
    local now = os.clock()
    if now - (State.LastRaceAction or 0) < Config.RaceAutomationDelay then return end

    if State.Flags.AutoCollectSouls or State.Flags.AutoBecomeDemon then
        RaceOps.collectSouls()
    end

    if State.Flags.AutoBecomeDemon then
        State.LastRaceAction = now
        RaceOps.tryBecomeDemon()
        return
    end
    if State.Flags.AutoBecomeSlayer then
        State.LastRaceAction = now
        RaceOps.tryBecomeSlayer()
    end
end

State.Runtime = State.Runtime or {}

State.Runtime.farmPlannerTick = function(now)
    if not (State.Flags.AutoFarm or State.Flags.AutoBoss or State.Flags.AutoQuest) then
        State.FarmPlanTarget=nil
        State.FarmPlanSource=nil
        State.FarmLockTarget=nil
        State.FarmPlannerForce=true
        return
    end

    local locked=State.FarmLockTarget
    if locked then
        if aliveModel(locked) and not isCivilianNPC(locked) then
            State.FarmPlanTarget=locked
            State.FarmPlanSource=State.FarmLockSource or "Farm"
            State.CurrentTarget=locked
            return
        end
        State.FarmLockTarget=nil
        State.FarmPlannerForce=true
    end

    local sinceLast=now-(State.FarmPlannerLastTick or 0)
    local due=State.FarmPlannerForce==true
        or sinceLast>=Config.FarmPlannerInterval
        or (sinceLast>=0.4 and not aliveModel(State.FarmPlanTarget))

    if not due then return end
    State.FarmPlannerLastTick=now
    State.FarmPlannerForce=false

    local ok,target,source=pcall(farmingTarget)
    if not ok then
        target=nil
        source=nil
    end

    if State.Flags.AutoFarm
        and State.Flags.AutoFarmQuest ~= true
        and (State.FarmSelectHasMobs or not State.FarmSelectActive)
        and (not target or not aliveModel(target)) then
        local fallback=smartFarmAcquire(smartFarmExpectedName())
        if fallback then
            target=fallback
            source="Farm"
        end
    end

    if questWatchdogTick(source,target) then
        State.FarmPlanTarget=nil
        State.FarmPlanSource="QuestPrep"
        State.FarmPlannerForce=true
        return
    end

    if target and aliveModel(target) then
        if isCivilianNPC(target) then
            smartFarmClearTarget(target,Config.FarmSkipDuration)
            State.FarmabilityCache[target]={ok=false,reason="civilian",t=now}
            State.FarmPlannerForce=true
            State.FarmPlanTarget=nil
            State.FarmPlanSource=nil
            return
        end

        State.FarmPlanTarget=target
        State.FarmPlanSource=source or "Farm"
        State.CurrentTarget=target
        State.FarmLockTarget=target
        State.FarmLockSource=source or "Farm"
        return
    end

    State.FarmPlanTarget=nil
    State.FarmPlanSource=source
    State.FarmPlanUpdatedAt=now
end

State.Runtime.farmCombatTick = function(now)
    local target=State.FarmPlanTarget
    local source=State.FarmPlanSource

    if not target or not aliveModel(target) then
        if target then smartFarmClearTarget(target,0) end
        State.FarmPlanTarget=nil
        State.FarmLockTarget=nil
        State.FarmPlannerForce=true
        return false
    end

    if isCivilianNPC(target) then
        smartFarmClearTarget(target,Config.FarmSkipDuration)
        State.FarmPlanTarget=nil
        State.FarmLockTarget=nil
        State.FarmPlannerForce=true
        setStatus("Civilian ignored - switching target...")
        return false
    end

    if State.Flags.FarmableOnly~=false then
        local ok,farmable=pcall(isFarmableNPC,target)
        if not ok or farmable~=true then
            smartFarmClearTarget(target,Config.FarmSkipDuration)
            State.FarmPlanTarget=nil
        State.FarmLockTarget=nil
            State.FarmPlannerForce=true
            return false
        end
    end

    if source == "Farm" and isBossModel(target) then
        smartFarmClearTarget(target,Config.FarmSkipDuration)
        State.FarmPlanTarget=nil
        State.FarmLockTarget=nil
        State.FarmPlannerForce=true
        return false
    end

    if State.Flags.AutoFarm and State.Flags.AutoFarmQuest and source ~= "Boss" and source ~= "Filler" then
        local questName = State.FarmQuestName ~= "" and State.FarmQuestName or State.ProgressionQuestName

        if source ~= "FarmQuest" or questName == "" then
            State.FarmPlanTarget=nil
        State.FarmLockTarget=nil
            State.CurrentTarget=nil
            State.FarmPlannerForce=true
            State.FarmQuestAttackConfirmed=false
            State.FarmQuestPhase="Confirm"
            State.FarmQuestStatus="Quest not confirmed - attack locked"
            return false
        end

        if State.FarmQuestAttackCheckName ~= questName
            or now >= (State.FarmQuestAttackCheckAt or 0) then
            State.FarmQuestAttackCheckName=questName
            State.FarmQuestAttackConfirmed=QuestFarm.confirmedDoing(questName)
            State.FarmQuestAttackCheckAt=now+Config.FarmQuestAttackRecheck
        end

        if State.FarmQuestAttackConfirmed ~= true then
            State.FarmPlanTarget=nil
        State.FarmLockTarget=nil
            State.CurrentTarget=nil
            State.FarmPlannerForce=true
            State.FarmQuestPhase="Confirm"
            State.FarmQuestStatus="Quest not confirmed - attack locked"
            return false
        end
    end

    State.CurrentTarget=target
    State.SmartFarmTarget=target
    if (State.SmartFarmTargetSince or 0)==0 then State.SmartFarmTargetSince=now end

    local rr=modelRoot(target)
    if rr then
        rememberNPCPosition(target,rr)
        State.FarmAnchor={Pos=rr.Position,At=now}
    end

    if source=="Boss" then State.CurrentBoss=target end
    bindTargetDeathCounter(target,source)

    local physicallyLocked=State.Flags.BringFreeze
        and State.MobLockOps
        and State.MobLockOps.isPhysicallyLocked(target)

    if not physicallyLocked then
        moveToTarget(target)
    end

    local hovering = (State.FarmStyle == "Above" or State.FarmStyle == "Under")
        and not State.TweenOps.Connection and not State.WalkOps.Active and not State.Flags.Fly
    if hovering then
        State.HoverOps.hold()
    else
        State.HoverOps.release()
    end

    if State.Flags.AutoAttack then
        local attacked=nativeAttack()
        if attacked==true then
        elseif now>=(State.NextAttackAt or 0) then
            smartFarmFallbackAttack()
        end
    end

    autoSkillTick()
    State.DistanceOps.tick(target,now)

    if (State.Flags.AutoFarm or source=="Boss") and not smartFarmObserveTarget(target) then
        State.FarmPlanTarget=nil
        State.FarmLockTarget=nil
        State.FarmPlannerForce=true
        if source=="Boss" then
            State.BossOps.giveUp(target)
            setStatus("Boss not taking damage - retrying...")
        else
            setStatus("Target blocked - switching...")
        end
        return false
    end

    local hum=target:FindFirstChildOfClass("Humanoid")
    local hpText=hum and string.format(" | %.0f/%.0f HP",hum.Health,hum.MaxHealth) or ""
    local blockText=""
    if State.Flags.AutoAttack and (State.AttackBlockReason or "")~="" and now-(State.LastAttack or 0)>1.5 then
        blockText=" | no attack: "..State.AttackBlockReason
    end
    setStatus(tostring(source or "Farm")..": "..target.Name..hpText..blockText)
    return true
end

State.Runtime.autoAttackTick = function(now)
    if not State.Flags.AutoAttack then
        State.AutoAttackStatus = "off"
        return
    end
    if State.Flags.AutoFarm or State.Flags.AutoBoss or State.Flags.AutoQuest or State.Flags.PlayerFarm then
        State.AutoAttackStatus = "handled by the running farm"
        return
    end
    local _, hum, root = getCharacter()
    if not hum or hum.Health <= 0 or not root then
        State.AutoAttackStatus = "waiting for character"
        return
    end

    local current = State.AutoAttackTarget
    local currentRoot = aliveModel(current) and modelRoot(current) or nil
    local keepTarget = currentRoot ~= nil
        and (currentRoot.Position - root.Position).Magnitude <= Config.AutoAttackRange + 3
    if not keepTarget and now - (State.AutoAttackScanAt or 0) >= Config.AutoAttackScanInterval then
        State.AutoAttackScanAt = now
        local best, bestDist
        for _, model in ipairs(collectHostiles("", true, true, Config.AutoAttackRange + 5)) do
            local targetRoot = modelRoot(model)
            if targetRoot then
                local d = (targetRoot.Position - root.Position).Magnitude
                if d <= Config.AutoAttackRange and (not bestDist or d < bestDist) then
                    best, bestDist = model, d
                end
            end
        end
        if State.Flags.AttackCivilians then
            for model in pairs(State.NPCRegistry) do
                if model.Parent and aliveModel(model) and isCivilianNPC(model) and not isPlayerCharacter(model) then
                    local targetRoot = modelRoot(model)
                    if targetRoot then
                        local d = (targetRoot.Position - root.Position).Magnitude
                        if d <= Config.AutoAttackRange and (not bestDist or d < bestDist) then
                            best, bestDist = model, d
                        end
                    end
                end
            end
        end
        State.AutoAttackTarget = best
    end

    local target = State.AutoAttackTarget
    local targetRoot = aliveModel(target) and modelRoot(target)
    if not targetRoot or (targetRoot.Position - root.Position).Magnitude > Config.AutoAttackRange + 3 then
        State.AutoAttackTarget = nil
        State.AutoAttackStatus = string.format("no enemy within %d studs", Config.AutoAttackRange)
        return
    end
    local lookAt = Vector3.new(targetRoot.Position.X, root.Position.Y, targetRoot.Position.Z)
    pcall(function()
        root.CFrame = CFrame.lookAt(root.Position, lookAt)
    end)
    if nativeAttack() == true then
        State.AutoAttackStatus = "attacking " .. target.Name
    else
        local reason = State.AttackBlockReason or ""
        if reason ~= "" then
            State.AutoAttackStatus = "blocked: " .. reason
            if QuestFarm.dialogueParts() then QuestFarm.closeDialogue() end
        end
        if now >= (State.NextAttackAt or 0) then
            smartFarmFallbackAttack()
        end
    end
    autoSkillTick()
end

State.PvPOps = State.PvPOps or {}
State.PvPOps.Priority = "Nearest"
State.PvPOps.MaxDistance = 300
State.PvPOps.OnlyFlagged = false
State.PvPOps.RespectProtection = true
State.PvPOps.IgnoreFriends = true
State.PvPOps.IgnoreParty = true
State.PvPOps.IgnoreClan = false
State.PvPOps.StayInPlace = false
State.PvPOps.MinHealthPct = 0
State.PvPOps.MaxHealthPct = 100
State.PvPOps.OnlyNames = {}
State.PvPOps.SkipNames = {}
State.PvPOps.Kills = 0
State.PvPOps.Status = "Idle"
State.PvPOps.FriendCache = {}
State.PvPOps.EspObjects = {}
State.PvPOps.LastPick = 0

State.PvPOps.isFriend = function(player)
    local cache = State.PvPOps.FriendCache
    local entry = cache[player.UserId]
    if entry and os.clock() - entry.At <= 120 then
        return entry.Value
    end
    cache[player.UserId] = { Value = entry and entry.Value or true, At = os.clock() }
    task.spawn(function()
        local ok, result = pcall(LocalPlayer.IsFriendsWith, LocalPlayer, player.UserId)
        cache[player.UserId] = { Value = ok and result == true, At = os.clock() }
    end)
    return cache[player.UserId].Value
end

State.PvPOps.allegiance = function()
    if State.PvPOps.AllegianceModule == nil then
        local cam = ReplicatedStorage:FindFirstChild("CAM")
        local global = cam and cam:FindFirstChild("Global")
        local module = global and global:FindFirstChild("Allegiance")
        local ok, result = pcall(function() return module and require(module) end)
        State.PvPOps.AllegianceModule = ok and type(result) == "table" and result or false
    end
    return State.PvPOps.AllegianceModule or nil
end

State.PvPOps.gameProtects = function(myChar, char)
    local allegiance = State.PvPOps.allegiance()
    if not allegiance or not myChar then return false end
    for _, name in ipairs({"Protected", "AreFriendly", "Allied"}) do
        local fn = allegiance[name]
        if type(fn) == "function" then
            local ok, result = pcall(fn, myChar, char)
            if ok and result == true then return true end
        end
    end
    return false
end

State.PvPOps.validTarget = function(player, myRoot, myChar)
    local ops = State.PvPOps
    if player == LocalPlayer then return nil end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return nil end
    if char:FindFirstChildOfClass("ForceField") then return nil end
    if ops.RespectProtection and ops.gameProtects(myChar, char) then return nil end
    if ops.OnlyFlagged and char:GetAttribute("Pvp") ~= true then return nil end
    if next(ops.OnlyNames) ~= nil and not ops.OnlyNames[player.Name] then return nil end
    if ops.SkipNames[player.Name] then return nil end
    if ops.IgnoreFriends and ops.isFriend(player) then return nil end
    local party = myChar and myChar:GetAttribute("partyId")
    if ops.IgnoreParty and type(party) == "string" and party ~= "" and char:GetAttribute("partyId") == party then
        return nil
    end
    local clan = myChar and myChar:GetAttribute("Clan")
    if ops.IgnoreClan and clan ~= nil and char:GetAttribute("Clan") == clan then return nil end
    local pct = hum.MaxHealth > 0 and hum.Health / hum.MaxHealth * 100 or 100
    if pct < ops.MinHealthPct or pct > ops.MaxHealthPct then return nil end
    local distance = (root.Position - myRoot.Position).Magnitude
    local limit = ops.StayInPlace and math.min(ops.MaxDistance, Config.AutoAttackRange) or ops.MaxDistance
    if distance > limit then return nil end
    return { Player = player, Char = char, Humanoid = hum, Root = root, Distance = distance, Health = hum.Health, Pct = pct }
end

State.PvPOps.better = function(a, b)
    local priority = State.PvPOps.Priority
    if priority == "Lowest HP" then return a.Health < b.Health end
    if priority == "Lowest HP %" then return a.Pct < b.Pct end
    if priority == "Highest HP" then return a.Health > b.Health end
    return a.Distance < b.Distance
end

State.PvPOps.pick = function(myRoot, myChar)
    local best
    for _, player in ipairs(Players:GetPlayers()) do
        local info = State.PvPOps.validTarget(player, myRoot, myChar)
        if info and (not best or State.PvPOps.better(info, best)) then
            best = info
        end
    end
    return best
end

State.PvPOps.tick = function(now)
    local ops = State.PvPOps
    if State.Flags.PlayerFarm ~= true then
        ops.Target = nil
        return
    end
    local char, hum, root = getCharacter()
    if not char or not hum or hum.Health <= 0 or not root then
        ops.Status = "Waiting for character"
        return
    end
    if State.Flags.AutoFarm or State.Flags.AutoBoss or State.Flags.AutoQuest then
        ops.Status = "Turn off Auto Farm / Auto Boss / Auto Quest first"
        return
    end

    local current = ops.Target
    local info = current and ops.validTarget(current.Player, root, char)
    if current and not info then
        if current.Humanoid.Health <= 0 then ops.Kills = ops.Kills + 1 end
        ops.Target = nil
    end
    if not info then
        if now - ops.LastPick < 0.25 then return end
        ops.LastPick = now
        info = ops.pick(root, char)
    end
    if not info then
        ops.Target = nil
        ops.Status = LocalPlayer:GetAttribute("Situation") == "Safezone"
            and "No valid player target (you are in a safe zone)"
            or "No valid player target"
        return
    end

    ops.Target = info
    State.FarmNoclipUntil = now + 3
    if ops.StayInPlace then
        local lookAt = Vector3.new(info.Root.Position.X, root.Position.Y, info.Root.Position.Z)
        pcall(function() root.CFrame = CFrame.lookAt(root.Position, lookAt) end)
    else
        moveToTarget(info.Char)
    end
    if nativeAttack() ~= true and now >= (State.NextAttackAt or 0) then
        smartFarmFallbackAttack()
    end
    autoSkillTick()
    State.DistanceOps.tick(info.Char, now)
    ops.Status = string.format(
        "%s | %.0f/%.0f HP | %.0f studs | kills %d",
        info.Player.Name, info.Health, info.Humanoid.MaxHealth, info.Distance, ops.Kills
    )
end

State.PvPOps.clearEsp = function()
    for player, highlight in pairs(State.PvPOps.EspObjects) do
        pcall(function() highlight:Destroy() end)
        State.PvPOps.EspObjects[player] = nil
    end
end

State.PvPOps.espTick = function()
    local ops = State.PvPOps
    if State.Flags.PlayerESP ~= true then
        ops.clearEsp()
        return
    end
    local okHui, hui = pcall(function() return type(gethui) == "function" and gethui() or nil end)
    local parent = okHui and hui or game:GetService("CoreGui")
    local present = {}
    for _, player in ipairs(Players:GetPlayers()) do
        local char = player.Character
        if player ~= LocalPlayer and char then
            present[player] = true
            local highlight = ops.EspObjects[player]
            if not highlight or not highlight.Parent or highlight.Adornee ~= char then
                if highlight then pcall(function() highlight:Destroy() end) end
                highlight = Instance.new("Highlight")
                highlight.Name = "Cryptic_PlayerESP"
                highlight.FillTransparency = 0.6
                highlight.OutlineTransparency = 0
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.Adornee = char
                highlight.Parent = parent
                ops.EspObjects[player] = highlight
            end
            local flagged = char:GetAttribute("Pvp") == true
            highlight.FillColor = flagged and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 255, 255)
            highlight.OutlineColor = highlight.FillColor
        end
    end
    for player, highlight in pairs(ops.EspObjects) do
        if not present[player] then
            pcall(function() highlight:Destroy() end)
            ops.EspObjects[player] = nil
        end
    end
end

State.PvPOps.stopSpectate = function()
    if not State.PvPOps.Spectating then return end
    State.PvPOps.Spectating = false
    local camera = workspace.CurrentCamera
    local _, hum = getCharacter()
    if camera and hum then camera.CameraSubject = hum end
end

State.PvPOps.spectateTick = function()
    local ops = State.PvPOps
    local camera = workspace.CurrentCamera
    local target = ops.Target
    if State.Flags.PlayerSpectate == true and camera and target and target.Humanoid.Parent then
        ops.Spectating = true
        camera.CameraSubject = target.Humanoid
    else
        ops.stopSpectate()
    end
end

State.Runtime.farmReturnTick = function(now)
    if now-(State.FarmReturnCheckAt or 0)<0.5 then return end
    State.FarmReturnCheckAt=now

    local anchor=State.FarmAnchor
    if not anchor or now-anchor.At>Config.FarmReturnAnchorMaxAge then return end

    local _,hum,root=getCharacter()
    if not root or not hum or hum.Health<=0 then return end

    local distance=(root.Position-anchor.Pos).Magnitude
    local farmingFree=State.Flags.AutoBoss
        or (State.Flags.AutoFarm and not State.Flags.AutoFarmQuest and not State.Flags.AutoQuest)
    local scoutingBosses=State.Flags.AutoBoss and #State.BossQueue>0
    local lost=farmingFree
        and not scoutingBosses
        and not aliveModel(State.FarmPlanTarget)
        and distance>Config.FarmReturnDistance
        and now-anchor.At>Config.FarmReturnLostDelay
    local voided=root.Position.Y<anchor.Pos.Y-80

    if not (lost or voided) then return end
    if now-(State.FarmReturnAt or 0)<Config.FarmReturnCooldown then return end
    State.FarmReturnAt=now

    teleportToPosition(anchor.Pos,3)
    State.FarmPlannerForce=true
    State.FarmMoveOffsetTarget=nil
    setStatus("Returning to farm area")
end

State.Runtime.reportFarmError = function(err)
    State.FarmErrorCount=(State.FarmErrorCount or 0)+1
    State.FarmPlanTarget=nil
    State.CurrentTarget=nil
    State.FarmPlannerForce=true
    local now=os.clock()
    if now-(State.FarmErrorLoggedAt or 0)>=5 then
        State.FarmErrorLoggedAt=now
        setStatus("Farm error recovered: "..tostring(err))
        warn("[Cryptic] farm error:",err)
    end
end

State.Runtime.farmWatchdogTick = function(now)
    if not State.FarmProgressAt then
        State.FarmProgressAt=now
        return
    end
    if now-State.FarmProgressAt<Config.FarmWatchdogTimeout then return end
    if now-(State.FarmWatchdogAt or 0)<Config.FarmWatchdogTimeout then return end
    State.FarmWatchdogAt=now
    State.FarmWatchdogRecoveries=(State.FarmWatchdogRecoveries or 0)+1

    State.SmartFarmSkip=setmetatable({}, {__mode="k"})
    State.BossOps.skip=setmetatable({}, {__mode="k"})
    State.FarmPlanTarget=nil
    State.CurrentTarget=nil
    State.SmartFarmTarget=nil
    State.BossLock=nil
    State.CurrentBoss=nil
    State.LastBossScan=0
    State.LockedQuestTarget=nil
    State.FarmPlannerForce=true
    requestNPCRegistryScan(true)
    setStatus("Farm watchdog: recovering ("..State.FarmWatchdogRecoveries..")")
end

State.Runtime.CameraReleasable = { Dialogue = true, Cutscene = true, PvPVictory = true }

State.Runtime.releaseCamera = function()
    local dialogue=Native.Dialogue
    local cancel=type(dialogue)=="table" and type(dialogue.CurrentDialogue)=="table" and dialogue.CurrentDialogue.Cancel or nil
    if cancel then pcall(function() cancel:Fire() end) end
    local traffic=Native.CameraTraffic
    if traffic then
        for name in pairs(State.Runtime.CameraReleasable) do
            pcall(function() traffic[name]=false end)
        end
    end
    local cam=workspace.CurrentCamera
    local _,hum,root=getCharacter()
    if cam then
        pcall(function()
            cam.CameraType=Enum.CameraType.Custom
            if hum then cam.CameraSubject=hum end
            if root then
                local back=root.CFrame.LookVector*Vector3.new(1,0,1)
                back=back.Magnitude>0.01 and back.Unit or Vector3.new(0,0,1)
                local focus=root.Position+Vector3.new(0,1.5,0)
                cam.CFrame=CFrame.lookAt(focus-back*12+Vector3.new(0,3,0),focus)
            end
        end)
    end
end

State.Runtime.dialogueVisible = function()
    local ok,value=pcall(function()
        return ReplicatedStorage.CAM.Client.Components.Layout.Visibility.Dialogue.Value
    end)
    return ok and value==true
end

State.Runtime.cameraGuardTick = function(now)
    local cam=workspace.CurrentCamera
    local traffic=Native.CameraTraffic
    local active=traffic and rawget(traffic,"Equipped_Hirearchy") or ""
    local stuck=cam~=nil and cam.CameraType==Enum.CameraType.Scriptable
        and (active=="" or State.Runtime.CameraReleasable[active]==true)
    local farming=State.Flags.AutoFarm or State.Flags.AutoBoss or State.Flags.AutoQuest
    if not stuck or (not farming and State.Runtime.dialogueVisible()) then
        State.CameraStuckSince=nil
        return
    end
    State.CameraStuckSince=State.CameraStuckSince or now
    local limit=farming and Config.CameraStuckFarmTime or Config.CameraStuckIdleTime
    if now-State.CameraStuckSince<limit then return end
    State.CameraStuckSince=nil
    State.Runtime.releaseCamera()
end

State.Runtime.lastEspTick = 0
State.QuestOps = State.QuestOps or {}
State.QuestOps.AutoAccept = true
State.QuestOps.Mode = "Smart"
State.QuestOps.Preferred = {}
State.QuestOps.LastAcceptAt = {}

State.QuestOps.questsOfGiver = function(giver)
    local out = {}
    local holder = Native.Quests and Native.Quests.Holder
    if type(holder) ~= "table" then return out end
    local key = QuestFarm.norm(giver)
    for questName, info in pairs(holder) do
        if type(questName) == "string" and type(info) == "table" then
            local offer = QuestFarm.giverName(questName, info)
            if type(offer) == "string" and QuestFarm.norm(offer) == key then
                table.insert(out, { Name = questName, Level = QuestFarm.requiredLevel(questName, info) })
            end
        end
    end
    return out
end

State.QuestOps.giverForPrompt = function(prompt)
    local inst = prompt.Parent
    while inst and inst ~= workspace do
        if inst:IsA("Model") then
            return (string.gsub(inst.Name, "%-AddedByAreaLocator$", ""))
        end
        inst = inst.Parent
    end
    return nil
end

State.QuestOps.canAdd = function(questName)
    if not Native.Quests or type(Native.Quests.CanAddQuest) ~= "function" then return true end
    local ok, can = pcall(Native.Quests.CanAddQuest, LocalPlayer, questName)
    return ok and can == true
end

State.QuestOps.choose = function(entries)
    local ops = State.QuestOps
    local usable = {}
    for _, entry in ipairs(entries) do
        if not QuestFarm.isUnavailable(entry.Name) and ops.canAdd(entry.Name) then
            table.insert(usable, entry)
        end
    end
    if #usable == 0 then return nil end
    table.sort(usable, function(a, b)
        if a.Level ~= b.Level then return a.Level < b.Level end
        return a.Name < b.Name
    end)
    for _, entry in ipairs(usable) do
        if ops.Preferred[entry.Name] then return entry end
    end
    if ops.Mode == "Lowest level first" then return usable[1] end
    if ops.Mode == "Highest level first" then return usable[#usable] end
    local level = QuestFarm.playerLevel()
    local best
    for _, entry in ipairs(usable) do
        if entry.Level <= level then best = entry end
    end
    return best or usable[1]
end

State.QuestOps.autoAccept = function(prompt)
    local ops = State.QuestOps
    if not ops.AutoAccept then return end
    local giver = ops.giverForPrompt(prompt)
    if not giver then return end
    local now = os.clock()
    if now - (ops.LastAcceptAt[giver] or 0) < 6 then return end
    local pick = ops.choose(ops.questsOfGiver(giver))
    if not pick then return end
    ops.LastAcceptAt[giver] = now
    task.spawn(function()
        task.wait(0.35)
        local ok, message = acceptQuest(pick.Name)
        setStatus(ok and ("Auto Interact accepted: " .. pick.Name) or message)
    end)
end

State.Runtime.lastMiscTick = 0
State.Runtime.ObsidianUrl = "https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/Obsidian_UI.lua"

State.Runtime.syncDescendantHook = function()
    local wanted = not State.Destroyed and (State.Flags.NoHitFlash or State.Flags.DisableAnimations)
    local conn = State.Runtime.DescendantHook
    if wanted and not conn then
        State.Runtime.DescendantHook = track(workspace.DescendantAdded:Connect(function(descendant)
            if State.Flags.DisableAnimations and descendant:IsA("Animator") then
                State.AnimOps.mute(descendant)
                return
            end
            if not State.Flags.NoHitFlash or not descendant:IsA("Highlight") then return end
            local model = descendant:FindFirstAncestorOfClass("Model")
            if model and model:FindFirstChildOfClass("Humanoid") then
                descendant:Destroy()
            end
        end))
    elseif not wanted and conn then
        safeDisconnect(conn)
        State.Runtime.DescendantHook = nil
    end
end

State.Runtime.uiSafe = function(body)
    task.spawn(pcall, body)
end

State.Runtime.LabelText = setmetatable({}, { __mode = "k" })

State.Runtime.setText = function(element, text)
    if State.Runtime.LabelText[element] == text then return end
    State.Runtime.LabelText[element] = text
    State.Runtime.uiSafe(function()
        element:SetText(text)
    end)
end

State.Runtime.uiAlive = function()
    local library = State.Library
    return not State.Destroyed and library ~= nil and not library.Unloaded
end

State.Runtime.uiVisible = function()
    local library = State.Library
    return library ~= nil and library.Toggled == true
end

State.Runtime.logicLoop = function(interval, body)
    task.spawn(function()
        task.wait(math.random() * 3)
        while State.Runtime.uiAlive() do
            pcall(body)
            task.wait(math.max(interval, 1))
        end
    end)
end

State.Runtime.liveLoop = function(interval, body)
    task.spawn(function()
        task.wait(math.random() * 3)
        while State.Runtime.uiAlive() do
            if State.Runtime.uiVisible() then
                pcall(body)
                task.wait(math.max(interval, 3))
            else
                task.wait(1)
            end
        end
    end)
end

State.Runtime.dynamicChoices = function(dropdown, compute, interval)
    interval = math.max(interval, 20)
    local pending, applied, force = nil, "", true
    task.spawn(function()
        local last = 0
        task.wait(math.random() * 5)
        while State.Runtime.uiAlive() do
            if force or (os.clock() - last >= interval and State.Runtime.uiVisible()) then
                force = false
                last = os.clock()
                local ok, result = pcall(compute)
                if ok and type(result) == "table" then
                    pending = result
                end
            end
            task.wait(5)
        end
    end)
    task.spawn(function()
        while State.Runtime.uiAlive() do
            local names = pending
            if names then
                pending = nil
                local key = table.concat(names, "|")
                if key ~= applied then
                    applied = key
                    pcall(dropdown.SetValues, dropdown, names)
                end
            end
            task.wait(3)
        end
    end)
    return function()
        force = true
    end
end

State.Runtime.inputValue = function(idx)
    local library = State.Library
    local input = library and library.Options[idx]
    return input and tostring(input.Value or "") or ""
end

State.Runtime.syncInput = function(idx, value)
    local library = State.Library
    local input = library and library.Options[idx]
    local text = tostring(value)
    if input and input.Value ~= text then
        input:SetValue(text)
    end
end

State.Runtime.syncToggle = function(idx, value)
    local library = State.Library
    local toggle = library and library.Toggles and library.Toggles[idx]
    if toggle and toggle.Value ~= value then
        toggle:SetValue(value)
    end
end

State.Runtime.spawned = function(body)
    return function(...)
        task.spawn(body, ...)
    end
end

State.Runtime.toggle = function(groupbox, idx, info)
    info.Callback = State.Runtime.spawned(info.Callback)
    return groupbox:AddToggle(idx, info)
end

State.Runtime.button = function(groupbox, info)
    info.Func = State.Runtime.spawned(info.Func)
    return groupbox:AddButton(info)
end

State.Runtime.obsidianInput = function(groupbox, idx, info)
    info.Callback = State.Runtime.spawned(info.Callback)
    info.Default = tostring(info.Default or "")
    info.Finished = true
    info.ClearTextOnFocus = false
    local input = groupbox:AddInput(idx, info)
    local box = input and input.Holder and input.Holder:FindFirstChildOfClass("TextBox")
    if box then
        track(box.FocusLost:Connect(function(enter)
            if not enter and box.Text ~= input.Value then
                input:SetValue(box.Text)
            end
        end))
    end
    return input
end

State.Runtime.infoLabel = function(groupbox, text)
    return groupbox:AddLabel({
        Text = text,
        DoesWrap = true,
    })
end

State.Runtime.loadObsidian = function()
    local previous = ENV.CRYPTIC_SLAYERS_2_LIBRARY
    if previous then
        if type(previous) == "table" and not previous.Unloaded then
            pcall(function()
                previous:Unload()
            end)
        end
        ENV.CRYPTIC_SLAYERS_2_LIBRARY = nil
    end

    if type(loadstring) ~= "function" then
        return nil, "loadstring unavailable"
    end

    local ok, library = pcall(function()
        return loadstring(game:HttpGet(State.Runtime.ObsidianUrl))()
    end)
    if not ok or type(library) ~= "table" then
        return nil, library
    end
    return library
end

State.Runtime.destroyAll = function()
    if State.Destroyed then
        return
    end
    State.Destroyed = true
    pcall(State.PvPOps.clearEsp)
    pcall(State.GuideOps.clear)
    pcall(State.SprintOps.sprint, false)
    pcall(State.PvPOps.stopSpectate)
    pcall(State.GameOps.fishingUnhookLinks)
    if State.WinterGuardOriginal and type(hookmetamethod)=="function" then
        pcall(hookmetamethod,State.WinterGuardOriginal.Object,"__namecall",State.WinterGuardOriginal.Original)
    end
    State.WinterGuardOriginal=nil
    State.WinterGuardHooked=false
    safeDisconnect(State.TargetDeathConn)
    State.TargetDeathConn = nil
    stopFly()
    State.TweenOps.stop()
    State.HoverOps.release()
    if State.MobLockOps then State.MobLockOps.clear() end
    State.WalkOps.Active = false
    State.VoidOps.Rising = false
    pcall(State.RideOps.stop)
    State.Flags.InfiniteBreath = false
    State.Flags.AntiSunDamage = false
    State.Flags.InfiniteClimb = false
    State.Flags.AntiFling = false
    pcall(State.WorldOps.syncMinigame)
    pcall(function() game:GetService("GuiService"):SetGameplayPausedNotificationEnabled(true) end)
    if State.VoidOps.Platform then pcall(function() State.VoidOps.Platform:Destroy() end) end
    State.Flags.AntiRagdoll = false
    State.Flags.AntiKnockback = false
    State.Flags.NoAttackSlowdown = false
    State.Flags.DisableAnimations = false
    State.DefenseOps.LastPresetAt = 0
    pcall(State.DefenseOps.tick)
    State.AnimOps.clear()
    State.Flags.NoCameraShake = false
    State.Flags.NoBreathingVfx = false
    State.Flags.UltraFpsBoost = false
    State.Flags.FullBright = false
    State.VisualOps.apply()
    restoreNoclip()
    for model, _ in pairs(State.Highlights) do
        removeHighlight(model)
    end
    for _, c in ipairs(State.Connections) do
        safeDisconnect(c)
    end
    State.Connections = {}

    local library = State.Library
    State.Library = nil
    State.Window = nil
    if library and not library.Unloaded then
        task.spawn(pcall, library.Unload, library)
    end
    if library and ENV.CRYPTIC_SLAYERS_2_LIBRARY == library then
        ENV.CRYPTIC_SLAYERS_2_LIBRARY = nil
    end
    ENV.CRYPTIC_SLAYERS_2 = nil
end

State.Destroy = State.Runtime.destroyAll
ENV.CRYPTIC_SLAYERS_2 = State

State.Runtime.weaponDropdown = function(groupbox, idx, key)
    local refresh
    local dropdown = groupbox:AddDropdown(idx, {
        Text = "Weapon",
        Values = {State.WeaponOps.Auto, State.WeaponOps.Fists},
        Default = State.WeaponOps.Auto,
        Multi = false,
        Searchable = true,
        RefreshValues = function()
            if refresh then refresh() end
        end,
        Callback = function(value)
            State.WeaponOps[key] = (value == nil or value == State.WeaponOps.Auto) and "" or value
            State.NextAttackAt = 0
        end,
    })
    refresh = State.Runtime.dynamicChoices(dropdown, State.WeaponOps.choices, 20)
end

local function buildReadThisTab(Tab)
    local notice = Tab:AddGroupbox({ Side = "Left", Name = "Read This", IconName = "info" })
    State.Runtime.infoLabel(notice, "Instead of hating on the script in the comments, please make suggestions about what does not work or what is missing. I will add it, of course. The script is not perfect yet.")

    local executor = Tab:AddGroupbox({ Side = "Right", Name = "Executor", IconName = "terminal" })
    State.Runtime.infoLabel(executor, "Solara and Xeno do not support some features of this script. If you use one of them, please join the Discord. I can recommend better executors there.")
    State.Runtime.button(executor, {
        Text = "Copy Discord link",
        Func = function()
            if setclipboard then
                pcall(setclipboard, "https://discord.gg/XDpsSW7Ybs")
                setStatus("Discord link copied")
            else
                setStatus("https://discord.gg/XDpsSW7Ybs")
            end
        end,
    })

    local bug = Tab:AddGroupbox({ Side = "Right", Name = "Found a Bug?", IconName = "bug" })
    State.Runtime.infoLabel(bug, "Please message me in the Discord right away. Report the bug in a ticket or simply in the chat so I can fix it as fast as possible.")
    State.Runtime.button(bug, {
        Text = "Copy Discord link",
        Func = function()
            if setclipboard then
                pcall(setclipboard, "https://discord.gg/XDpsSW7Ybs")
                setStatus("Discord link copied")
            else
                setStatus("https://discord.gg/XDpsSW7Ybs")
            end
        end,
    })
end

local function buildDungeonsTab(Tab)
    local travel = Tab:AddGroupbox({ Side = "Left", Name = "Dungeon Travel", IconName = "door-open" })
    for _, entry in ipairs({
        {"Parkour Dungeon", "Parkour Dungeon"},
        {"Grove Raid", "Grove Raid"},
        {"Muzan's Lair", "Muzan's Lair"},
        {"Final Selection Plains", "Final Selection Plains"},
    }) do
        State.Runtime.button(travel, {
            Text = entry[1],
            Func = function()
                local ok, msg = State.GameOps.verifiedTeleportActivity(entry[2])
                setStatus(ok and ("Dungeon: " .. msg) or msg)
            end,
        })
    end

    local parkour = Tab:AddGroupbox({ Side = "Left", Name = "Parkour Dungeon", IconName = "footprints" })
    local function checkpointFolder()
        local map = workspace:FindFirstChild("Map")
        local detached = map and map:FindFirstChild("DetachedMaps")
        local course = detached and detached:FindFirstChild("ParkourTraining")
        return course and course:FindFirstChild("Checkpoints")
    end
    local function checkpointNames()
        local names = {}
        local folder = checkpointFolder()
        if folder then
            for _, child in ipairs(folder:GetChildren()) do table.insert(names, child.Name) end
        end
        table.sort(names, function(a, b)
            return (tonumber(string.match(a, "%d+")) or 0) < (tonumber(string.match(b, "%d+")) or 0)
        end)
        return names
    end
    local selectedCheckpoint
    local checkpointDropdown = parkour:AddDropdown("ParkourCheckpoint", {
        Text = "Checkpoint",
        Values = checkpointNames(),
        Multi = false,
        Searchable = true,
        Callback = function(value) selectedCheckpoint = value end,
    })
    State.Runtime.dynamicChoices(checkpointDropdown, checkpointNames, 20)
    State.Runtime.button(parkour, {
        Text = "Go to checkpoint",
        Func = function()
            local folder = checkpointFolder()
            local model = folder and selectedCheckpoint and folder:FindFirstChild(selectedCheckpoint)
            local pos = model and State.GameOps.verifiedWorldPosition(model)
            if not pos then
                setStatus("Parkour: select a checkpoint first")
                return
            end
            teleportToPosition(pos, 5)
            setStatus("Parkour: went to " .. selectedCheckpoint)
        end,
    })
    State.Runtime.button(parkour, {
        Text = "Go to last checkpoint",
        Func = function()
            local names = checkpointNames()
            local folder = checkpointFolder()
            local model = folder and names[#names] and folder:FindFirstChild(names[#names])
            local pos = model and State.GameOps.verifiedWorldPosition(model)
            if not pos then
                setStatus("Parkour: no checkpoints found")
                return
            end
            teleportToPosition(pos, 5)
            setStatus("Parkour: went to " .. names[#names])
        end,
    })

    local raid = Tab:AddGroupbox({ Side = "Left", Name = "Grove Raid Farm", IconName = "swords" })
    local raidNames = {"groveraider1", "groveraider2", "groveraider3", "groveraider4", "groveraider5", "raidcaptain"}
    local raidActive = false
    local captainFirst = false
    local savedSelection

    local function isRaidName(name)
        local key = lower(name)
        return string.find(key, "raider", 1, true) ~= nil or string.find(key, "raidcaptain", 1, true) ~= nil
            or string.find(key, "raid captain", 1, true) ~= nil
    end

    local function isCaptainName(name)
        return string.find(lower(name), "captain", 1, true) ~= nil
    end

    local function applyRaidSelection()
        local selected, captains = {}, {}
        for model in pairs(State.NPCRegistry) do
            if model.Parent and isRaidName(model.Name) then
                local key = lower(trim(model.Name))
                selected[key] = true
                if aliveModel(model) and isCaptainName(model.Name) then captains[key] = true end
            end
        end
        if captainFirst and next(captains) then
            selected = captains
        else
            for _, name in ipairs(raidNames) do selected[name] = true end
        end
        State.FarmSelected = selected
        State.FarmSelectHasMobs = true
        State.FarmSelectActive = false
        State.FarmPlannerForce = true
    end

    State.Runtime.toggle(raid, "AutoGroveRaid", {
        Text = "Auto Grove Raid (raiders + chests)",
        Default = false,
        Callback = function(v)
            raidActive = v
            if v then
                savedSelection = {
                    Selected = State.FarmSelected,
                    HasMobs = State.FarmSelectHasMobs,
                    Active = State.FarmSelectActive,
                }
                applyRaidSelection()
                for _, idx in ipairs({"AutoFarm", "AutoChestLoot", "AutoLootDrops", "ChestInterruptFarm"}) do
                    State.Runtime.syncToggle(idx, true)
                end
                setStatus("Auto Grove Raid enabled")
            else
                State.Runtime.syncToggle("AutoFarm", false)
                if savedSelection then
                    State.FarmSelected = savedSelection.Selected
                    State.FarmSelectHasMobs = savedSelection.HasMobs
                    State.FarmSelectActive = savedSelection.Active
                    savedSelection = nil
                end
                State.FarmPlannerForce = true
                setStatus("Auto Grove Raid disabled")
            end
        end,
    })

    State.Runtime.toggle(raid, "RaidCaptainFirst", {
        Text = "Kill Raid Captain first",
        Default = false,
        Callback = function(v)
            captainFirst = v
            if raidActive then applyRaidSelection() end
        end,
    })

    local function raidSnapshot()
        local _, _, root = getCharacter()
        local snap = { Raiders = 0, Captains = 0, Chests = {}, ChestCount = 0 }
        for model in pairs(State.NPCRegistry) do
            if model.Parent and isRaidName(model.Name) and aliveModel(model) then
                if isCaptainName(model.Name) then
                    snap.Captains = snap.Captains + 1
                else
                    snap.Raiders = snap.Raiders + 1
                end
                local d = distanceTo(model)
                if not snap.NearestDist or d < snap.NearestDist then
                    snap.Nearest, snap.NearestDist = model, d
                end
            end
        end
        for _, chest in ipairs(collectSpawnedChests()) do
            if string.find(lower(chest.Name), "sealed", 1, true)
                or string.find(lower(tostring(chest:GetAttribute("ChestModel") or "")), "sealed", 1, true) then
                local state = tostring(chest:GetAttribute("ChestState") or chest:GetAttribute("State") or "Unknown")
                snap.Chests[state] = (snap.Chests[state] or 0) + 1
                snap.ChestCount = snap.ChestCount + 1
                if root and chestUsable(chest) then
                    local d = (chest:GetPivot().Position - root.Position).Magnitude
                    if not snap.ChestDist or d < snap.ChestDist then
                        snap.NearestChest, snap.ChestDist = chest, d
                    end
                end
            end
        end
        return snap
    end

    local raidInfo = State.Runtime.infoLabel(raid, "Raiders: 0 | Captains: 0 | Sealed chests: 0")
    State.Runtime.logicLoop(1, function()
        if not raidActive and not State.Runtime.uiVisible() then return end
        local snap = raidSnapshot()
        if raidActive and (snap.Raiders + snap.Captains) > 0 then applyRaidSelection() end
        local states = {}
        for state, count in pairs(snap.Chests) do table.insert(states, state .. " " .. count) end
        table.sort(states)
        State.Runtime.setText(raidInfo, string.format(
            "Raiders: %d | Captains: %d%s | Sealed chests: %d%s",
            snap.Raiders,
            snap.Captains,
            snap.NearestDist and string.format(" | nearest %.0f", snap.NearestDist) or "",
            snap.ChestCount,
            #states > 0 and (" (" .. table.concat(states, ", ") .. ")") or ""
        ))
    end)

    State.Runtime.button(raid, {
        Text = "Go to nearest raider",
        Func = function()
            local snap = raidSnapshot()
            local pos = snap.Nearest and State.GameOps.verifiedWorldPosition(snap.Nearest)
            if not pos then
                setStatus("Raid: no raider found")
                return
            end
            teleportToPosition(pos, 4)
            setStatus("Raid: went to " .. snap.Nearest.Name)
        end,
    })
    State.Runtime.button(raid, {
        Text = "Go to nearest sealed chest",
        Func = function()
            local snap = raidSnapshot()
            local pos = snap.NearestChest and State.GameOps.verifiedWorldPosition(snap.NearestChest)
            if not pos then
                setStatus("Raid: no usable sealed chest found")
                return
            end
            teleportToPosition(pos, 4)
            setStatus("Raid: went to " .. snap.NearestChest.Name)
        end,
    })

    local tower = Tab:AddGroupbox({ Side = "Right", Name = "Ranked Tower", IconName = "trophy" })
    local towerInfo = State.Runtime.infoLabel(tower, "Season: loading...")
    local towerModes = State.Runtime.infoLabel(tower, "Modes: loading...")
    State.Runtime.liveLoop(5, function()
        local board = ReplicatedStorage:FindFirstChild("CAM")
        board = board and board:FindFirstChild("Global")
        board = board and board:FindFirstChild("TowerBoard")
        local okModule, module = pcall(function() return board and require(board) end)
        if not okModule or type(module) ~= "table" then
            State.Runtime.setText(towerInfo, "Season: unavailable")
            return
        end
        local okSeason, season = pcall(module.Season)
        local okEnds, ends = pcall(module.SeasonEnds)
        local remaining = okEnds and tonumber(ends) and (tonumber(ends) - os.time()) or nil
        local text = "Season: " .. tostring(okSeason and season or "?")
        if remaining then
            text = remaining > 0
                and string.format("%s | ends in %dd %dh %dm", text,
                    math.floor(remaining / 86400), math.floor(remaining % 86400 / 3600), math.floor(remaining % 3600 / 60))
                or (text .. " | ended")
        end
        State.Runtime.setText(towerInfo, text)
        local okModes, modes = pcall(module.Modes)
        if okModes and type(modes) == "table" then
            State.Runtime.setText(towerModes, "Modes: " .. table.concat(modes, ", "))
        end
    end)

    local notes = Tab:AddGroupbox({ Side = "Right", Name = "Dungeon Info", IconName = "info" })
    State.Runtime.infoLabel(notes, "Parkour Dungeon and the ranked Tower are parkour courses with server-checked scores, so they have no auto mode here. The checkpoint go-tos only move you locally.")
    State.Runtime.infoLabel(notes, "Grove Raid: enable Auto Grove Raid while a raid is running to kill raiders and open sealed chests. Kill Raid Captain first makes the farm hit the captain before the raiders.")
    State.Runtime.infoLabel(notes, "Have an idea for another dungeon system? Suggest it and it may get added.")
end

local function buildFarmTab(Tab)
    local automation = Tab:AddGroupbox({ Side = "Left", Name = "Farm Automation", IconName = "swords" })
    State.Runtime.toggle(automation, "AutoFarm", {
        Text = "Auto Farm",
        Default = false,
        Callback = function(v)
            State.Flags.AutoFarm=v
            State.FarmLockTarget=nil
            State.Flags.AutoFarmQuest=State.Flags.AutoQuestProgression==true
            State.CurrentTarget=nil
            State.SmartFarmTarget=nil
            State.SmartFarmTargetSince=0
            State.SmartFarmHealthTarget=nil
            State.SmartFarmLastHealth=nil
            State.SmartFarmLastDamageAt=0
            State.SmartFarmSkip=setmetatable({}, {__mode="k"})
            State.FarmPlanTarget=nil
            State.FarmPlanSource=nil
            State.FarmPlannerForce=true
            State.FarmPlannerLastTick=0
            State.FarmCombatLastTick=0
            State.FarmQuestAttackCheckAt=0
            State.FarmQuestAttackCheckName=""
            State.FarmQuestAttackConfirmed=false
            if v then
                State.NextAttackAt=0
                State.LastAttack=0
                State.LockedQuestTarget=nil
                State.LockedQuestTask=""
                if State.MobLockOps then State.MobLockOps.clear() end
                requestNPCRegistryScan(true)
                State.FarmabilityCache=setmetatable({}, {__mode="k"})
                State.FarmQuestMatchCache=setmetatable({}, {__mode="k"})
                State.LastProgressionScan=0
                setStatus("Auto Farm enabled")
            else
                State.NextAttackAt=0
                State.AutoAttackTarget=nil
                State.AutoAttackScanAt=0
                pcall(QuestFarm.closeDialogue)
                setStatus("Auto Farm disabled")
            end
        end,
    })
    State.Runtime.toggle(automation, "AutoAttack", {
        Text = "Auto Attack (nearby enemies)",
        Default = true,
        Callback = function(v) State.Flags.AutoAttack = v end,
    })
    local autoAttackInfo = State.Runtime.infoLabel(automation, "Auto Attack: idle")
    State.Runtime.liveLoop(0.6, function()
        State.Runtime.setText(autoAttackInfo, "Auto Attack: " .. tostring(State.AutoAttackStatus or "idle"))
    end)
    State.Runtime.toggle(automation, "FarmDuringQuestCooldown", {
        Text = "Farm nearby mobs while the quest is on cooldown",
        Default = true,
        Callback = function(v)
            State.Flags.FarmDuringQuestCooldown = v
        end,
    })
    State.Runtime.toggle(automation, "AutoTurnInFarmQuest", {
        Text = "Auto return quest when done (and take it again)",
        Default = true,
        Callback = function(v)
            State.Flags.AutoTurnInFarmQuest = v
        end,
    })
    State.Runtime.toggle(automation, "AttackCivilians", {
        Text = "Attack Civilians",
        Default = false,
        Callback = function(v)
            State.Flags.AttackCivilians = v
            State.AutoAttackScanAt = 0
        end,
    })
    State.Runtime.weaponDropdown(automation, "FarmWeapon", "Farm")
    State.Runtime.toggle(automation, "AutoSkills", {
        Text = "Auto Skills",
        Default = false,
        Callback = function(v)
            State.Flags.AutoSkills = v
            if v then refreshSkillNames() end
        end,
    })
    local refreshSkills
    local skillDropdown = automation:AddDropdown("SkillSelection", {
        Text = "Skills to use",
        Values = {},
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        RefreshValues = function()
            if refreshSkills then refreshSkills() end
        end,
        Callback = function(value)
            local selected = {}
            for name, on in pairs(value or {}) do
                if on == true then selected[name] = true end
            end
            State.SkillSelected = selected
            State.SkillNamesAt = 0
        end,
    })
    refreshSkills = State.Runtime.dynamicChoices(skillDropdown, function()
        local names = {}
        local skipped = {["Dash"] = true, ["Double_Jump"] = true, ["Blocking"] = true}
        local provider = Native.SkillsProvider
        if provider and type(provider.get_current_keys) == "function" then
            local ok, keys = pcall(provider.get_current_keys)
            if ok and type(keys) == "table" then
                for _, entry in pairs(keys) do
                    local name = type(entry) == "table" and entry.Name or nil
                    if type(name) == "string" and name ~= "" and not skipped[name] then
                        table.insert(names, name)
                    end
                end
            end
        end
        table.sort(names)
        return names
    end, 15)
    State.Runtime.infoLabel(automation, "Skills to use only shows the skills of the weapon you are holding right now. Hold your weapon, then press refresh on the dropdown.")
    local skillInfo = State.Runtime.infoLabel(automation, "Skills: idle")
    State.Runtime.liveLoop(0.6, function()
        State.Runtime.setText(skillInfo, "Skills: " .. tostring(State.SkillStatus or "idle"))
    end)
    State.Runtime.toggle(automation, "FarmNoclip", {
        Text = "Noclip while farming",
        Default = true,
        Callback = function(v) State.Flags.FarmNoclip = v end,
    })
    State.Runtime.toggle(automation, "BringFreeze", {
        Text = "Bring + Freeze Mobs",
        Default = false,
        Callback = function(v)
            State.Flags.BringFreeze=v
            State.LastMobLockTick=0
            State.LastMobLockScan=0
            State.MobLockOps.clear()
            State.MobLockStatus=v and "looking for mobs..." or "Idle"
            setStatus(v and "Bring + Freeze enabled" or "Bring + Freeze disabled")
        end,
    })

    local targetSec = Tab:AddGroupbox({ Side = "Left", Name = "Farm Targets", IconName = "crosshair" })
    local activeLabel = "[Active Quests]"
    State.FarmSelectedNames = State.FarmSelectedNames or {}
    local function mobChoices()
        local names, seen, mobs = {activeLabel}, {}, {}
        for label in pairs(State.FarmSelectedNames) do
            seen[lower(trim(label))] = true
            table.insert(mobs, label)
        end
        for _, model in ipairs(collectHostiles("", true)) do
            local key = lower(trim(model.Name))
            if key ~= "" and not seen[key] then
                seen[key] = true
                table.insert(mobs, model.Name)
            end
        end
        table.sort(mobs, function(a, b) return lower(a) < lower(b) end)
        for _, name in ipairs(mobs) do table.insert(names, name) end
        return names
    end
    local refreshMobs
    local mobDropdown = targetSec:AddDropdown("FarmTargets", {
        Text = "Farm targets",
        Values = {activeLabel},
        SelectAllButtons = true,
        RefreshValues = function()
            requestNPCRegistryScan(true)
            if refreshMobs then refreshMobs() end
        end,
        Multi = true,
        Searchable = true,
        Callback = function(value)
            local selected, hasMobs, active = {}, false, false
            State.FarmSelectedNames = {}
            for label, on in pairs(value or {}) do
                if on == true then
                    if label == activeLabel then
                        active = true
                    else
                        selected[lower(trim(label))] = true
                        State.FarmSelectedNames[label] = true
                        hasMobs = true
                    end
                end
            end
            State.FarmSelected = selected
            State.FarmSelectHasMobs = hasMobs
            State.FarmSelectActive = active
            State.CurrentTarget = nil
            State.FarmPlanTarget = nil
            State.SmartFarmTarget = nil
            State.FarmPlannerForce = true
        end,
    })
    refreshMobs = State.Runtime.dynamicChoices(mobDropdown, mobChoices, 60)
    State.Runtime.infoLabel(targetSec, "Nothing selected = Auto Farm follows your active quest and takes it again when it is done. Select mobs to farm only those.")
    local blacklistPicked = {}
    local blacklistDropdown = targetSec:AddDropdown("FarmBlacklist", {
        Text = "Blacklist",
        Values = {},
        Multi = true,
        Searchable = true,
        Callback = function(value)
            local picked = {}
            blacklistPicked = {}
            for name, on in pairs(value or {}) do
                if on == true then
                    table.insert(picked, name)
                    blacklistPicked[name] = true
                end
            end
            table.sort(picked)
            State.FarmBlacklist = table.concat(picked, ", ")
            State.CurrentTarget = nil
        end,
    })
    State.Runtime.dynamicChoices(blacklistDropdown, function()
        local names = {}
        for _, name in ipairs(mobChoices()) do
            if name ~= activeLabel then table.insert(names, name) end
        end
        for name in pairs(blacklistPicked) do
            if not table.find(names, name) then table.insert(names, name) end
        end
        table.sort(names, function(a, b) return lower(a) < lower(b) end)
        return names
    end, 60)
    State.Runtime.toggle(targetSec, "LockQuestTarget", {
        Text = "Lock quest target until death",
        Default = true,
        Callback = function(v)
            State.Flags.LockQuestTarget = v
            if not v then
                State.LockedQuestTarget = nil
                State.LockedQuestTask = ""
            end
        end,
    })
    State.Runtime.obsidianInput(targetSec, "MaxFarmDistance", {
        Text = "Max target distance",
        Default = Config.MaxFarmDistance,
        Numeric = true,
        Placeholder = "0 = unlimited",
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.MaxFarmDistance = math.clamp(n, 0, 5000) end
            State.Runtime.syncInput("MaxFarmDistance", Config.MaxFarmDistance)
            State.CurrentTarget = nil
        end,
    })
    local currentInfo = State.Runtime.infoLabel(targetSec, "Current: none")
    local farmQuestInfo = State.Runtime.infoLabel(targetSec, "Quest sync: Idle")

    local positionSec = Tab:AddGroupbox({ Side = "Right", Name = "Farm Position", IconName = "move" })
    State.Runtime.obsidianInput(positionSec, "FarmDistance", {
        Text = "Distance",
        Default = Config.FarmDistance,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.FarmDistance = math.clamp(n, 1, 25) end
            State.Runtime.syncInput("FarmDistance", Config.FarmDistance)
        end,
    })
    State.Runtime.toggle(positionSec, "AutoHeight", {
        Text = "Auto height (highest spot that still hits)",
        Default = false,
        Callback = function(v)
            State.Flags.AutoHeight = v
            State.AutoHeightOps.Target = nil
        end,
    })
    State.Runtime.obsidianInput(positionSec, "FarmHeight", {
        Text = "Height",
        Default = Config.FarmHeight,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.FarmHeight = math.clamp(n, 2, 30) end
            State.Runtime.syncInput("FarmHeight", Config.FarmHeight)
        end,
    })
    State.Runtime.obsidianInput(positionSec, "BringRadius", {
        Text = "Bring radius",
        Default = Config.BringRadius,
        Numeric = true,
        Placeholder = "20 - 500",
        Callback = function(text)
            local n=tonumber(text)
            if n then Config.BringRadius=math.clamp(n,20,500) end
            State.Runtime.syncInput("BringRadius", Config.BringRadius)
        end,
    })
    State.Runtime.obsidianInput(positionSec, "BringMaxMobs", {
        Text = "Max bring mobs",
        Default = Config.BringMaxMobs,
        Numeric = true,
        Placeholder = "1 - 25",
        Callback = function(text)
            local n=tonumber(text)
            if n then Config.BringMaxMobs=math.clamp(math.floor(n),1,25) end
            State.Runtime.syncInput("BringMaxMobs", Config.BringMaxMobs)
        end,
    })
    local lockInfo = State.Runtime.infoLabel(positionSec, "Mob Lock: Idle")
    State.Runtime.liveLoop(0.4, function()
        State.Runtime.setText(lockInfo, "Mob Lock: "..tostring(State.MobLockStatus or "Idle"))
    end)
    State.Runtime.toggle(positionSec, "SmartDistance", {
        Text = "Smart distance (adjusts to your weapon)",
        Default = true,
        Callback = function(v)
            State.DistanceOps.Enabled = v
            State.LastFarmMove = 0
        end,
    })
    local smartDistanceInfo = State.Runtime.infoLabel(positionSec, "Learned distance: nothing learned yet")
    State.Runtime.liveLoop(1, function()
        State.Runtime.setText(smartDistanceInfo, "Learned distance: " .. State.DistanceOps.summary())
    end)
    positionSec:AddDropdown("FarmPosition", {
        Text = "Position around enemy",
        Values = {"Current side", "Behind enemy", "In front of enemy", "Left of enemy", "Right of enemy", "Above", "Under"},
        Default = 1,
        Multi = false,
        Searchable = true,
        Callback = function(value)
            State.FarmStyle =(value == nil or value == "Current side") and "Behind" or value
            State.FarmMoveOffsetTarget = nil
            State.LastFarmMove = 0
            setStatus("Farm position: " .. tostring(value or "Current side"))
        end,
    })
    local priorityButton
    priorityButton = State.Runtime.button(positionSec, {
        Text = "Priority: Nearest",
        Func = function()
            local order = {"Nearest", "LowestHP", "HighestHP"}
            local idx = table.find(order, State.FarmPriority) or 1
            idx = idx + 1
            if idx > #order then idx = 1 end
            State.FarmPriority = order[idx]
            State.CurrentTarget = nil
            if priorityButton then
                State.Runtime.setText(priorityButton, "Priority: " .. State.FarmPriority)
            end
            setStatus("Farm priority: " .. State.FarmPriority)
        end,
    })
    State.Runtime.button(positionSec, {
        Text = "Go to nearest target",
        Func = function()
            local m = chooseNearest(collectHostiles(State.FarmFilter))
            if m then
                moveToTarget(m)
                setStatus("Went to: " .. m.Name)
            else
                setStatus("No target found")
            end
        end,
    })

    local safetySec = Tab:AddGroupbox({ Side = "Right", Name = "Farm Safety + Session", IconName = "shield" })
    State.Runtime.toggle(safetySec, "PauseLowHP", {
        Text = "Retreat + pause farm on low HP",
        Default = true,
        Callback = function(v)
            State.Flags.PauseLowHP = v
            if not v then State.LowHPPaused = false end
        end,
    })
    State.Runtime.obsidianInput(safetySec, "LowHPPercent", {
        Text = "Pause below HP %",
        Default = Config.LowHPPercent,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.LowHPPercent = math.clamp(n, 1, 95) end
            if Config.ResumeHPPercent <= Config.LowHPPercent then
                Config.ResumeHPPercent = math.min(100, Config.LowHPPercent + 10)
            end
            State.Runtime.syncInput("LowHPPercent", Config.LowHPPercent)
        end,
    })
    State.Runtime.obsidianInput(safetySec, "ResumeHPPercent", {
        Text = "Resume above HP %",
        Default = Config.ResumeHPPercent,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.ResumeHPPercent = math.clamp(n, Config.LowHPPercent + 1, 100) end
            State.Runtime.syncInput("ResumeHPPercent", Config.ResumeHPPercent)
        end,
    })
    State.Runtime.toggle(safetySec, "RespawnLowHP", {
        Text = "Auto respawn on low HP",
        Default = false,
        Callback = function(v)
            State.Flags.RespawnLowHP = v
            State.LastLowHPRespawn = 0
        end,
    })
    State.Runtime.obsidianInput(safetySec, "RespawnHPPercent", {
        Text = "Respawn below HP %",
        Default = Config.RespawnHPPercent,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.RespawnHPPercent = math.clamp(n, 1, 90) end
            State.Runtime.syncInput("RespawnHPPercent", Config.RespawnHPPercent)
        end,
    })
    State.Runtime.toggle(safetySec, "QuestWatchdog", {
        Text = "Quest stuck recovery",
        Default = true,
        Callback = function(v)
            State.Flags.QuestWatchdog = v
            State.QuestWatchdogSignature = ""
            State.QuestWatchdogSince = os.clock()
        end,
    })
    State.Runtime.obsidianInput(safetySec, "QuestStuckTimeout", {
        Text = "Recover quest after sec",
        Default = Config.QuestStuckTimeout,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.QuestStuckTimeout = math.clamp(n, 6, 60) end
            State.Runtime.syncInput("QuestStuckTimeout", Config.QuestStuckTimeout)
        end,
    })
    State.Runtime.toggle(safetySec, "AutoHealPotion", {
        Text = "Auto use Health Potion",
        Default = false,
        Callback = function(v)
            State.Flags.AutoHealPotion = v
            State.LastHealAt = 0
        end,
    })
    State.Runtime.obsidianInput(safetySec, "HealBelowPercent", {
        Text = "Heal below HP %",
        Default = Config.HealBelowPercent,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.HealBelowPercent = math.clamp(n, 5, 100) end
            State.Runtime.syncInput("HealBelowPercent", Config.HealBelowPercent)
        end,
    })
    State.Runtime.toggle(safetySec, "AntiAFK", {
        Text = "Anti AFK",
        Default = true,
        Callback = function(v) State.Flags.AntiAFK = v end,
    })
    local sessionInfo = State.Runtime.infoLabel(safetySec, "Session: 0 kills")
    State.Runtime.button(safetySec, {
        Text = "Reset session stats",
        Func = function()
            State.SessionKills = 0
            State.QuestRecoveries = 0
            State.SessionStart = os.clock()
            State.SessionWenStart = nil
            setStatus("Session stats reset")
        end,
    })

    State.Runtime.liveLoop(5, function()
        local m = State.CurrentTarget
        if m and m.Parent then
            local h = m:FindFirstChildOfClass("Humanoid")
            State.Runtime.setText(currentInfo, string.format("Current: %s\nHP: %s  Dist: %.1f", m.Name, h and math.floor(h.Health) or "?", distanceTo(m)))
        else
            State.Runtime.setText(currentInfo, "Current: none")
        end
        State.Runtime.setText(farmQuestInfo, "Quest sync: " .. tostring(State.FarmQuestStatus or "Idle"))
        local elapsed = math.max(0, os.clock() - (State.SessionStart or os.clock()))
        local mins = math.floor(elapsed / 60)
        local secs = math.floor(elapsed % 60)
        local sessionData = getData()
        local wenObj = sessionData and sessionData:FindFirstChild("Wen")
        local wenNow = wenObj and tonumber(wenObj.Value)
        if wenNow and not State.SessionWenStart then State.SessionWenStart = wenNow end
        local wenGained = wenNow and (wenNow - (State.SessionWenStart or wenNow)) or 0
        local wenPerHour = elapsed > 30 and math.floor(wenGained / elapsed * 3600) or 0
        State.Runtime.setText(sessionInfo, string.format(
            "Session: %d kills | %02d:%02d | Wen %+d (%d/h)\nPriority: %s | Progress: Lv.%d %s | Recoveries: %d",
            State.SessionKills or 0, mins, secs, wenGained, wenPerHour, State.FarmPriority or "Nearest",
            State.ProgressionQuestLevel or 0,
            State.ProgressionQuestName ~= "" and State.ProgressionQuestName or "waiting",
            State.QuestRecoveries or 0
        ))
    end)
end

State.SkillOps = State.SkillOps or {}
State.SkillOps.Order = {
    "Max Health", "Additional Damage", "Max Stamina", "Health Regen Speed",
    "Stamina Regen Speed", "Block Points", "Block Regen", "Double Jump", "Wall Climb",
}
State.SkillOps.Selected = {}
for _, name in ipairs(State.SkillOps.Order) do State.SkillOps.Selected[name] = true end
State.SkillOps.Cooldown = {}
State.SkillOps.Status = "Idle"

State.SkillOps.statsModule = function()
    if State.SkillOps.Stats ~= nil then return State.SkillOps.Stats or nil end
    local ok, module = pcall(function()
        local cam = ReplicatedStorage:FindFirstChild("CAM")
        local global = cam and cam:FindFirstChild("Global")
        local service = global and global:FindFirstChild("SkillService")
        local stats = service and service:FindFirstChild("Stats")
        return stats and require(stats) or nil
    end)
    State.SkillOps.Stats = (ok and module) or false
    return State.SkillOps.Stats or nil
end

State.SkillOps.points = function()
    local data = getData()
    local points = data and data:FindFirstChild("SkillPoints")
    return points and tonumber(points.Value) or nil
end

State.SkillOps.unlockedCount = function(category)
    local data = getData()
    local list = data and data:FindFirstChild("SkillTreeUnlockedList")
    local entry = list and list:FindFirstChild(category)
    return entry and tonumber(entry.Value) or 0
end

State.SkillOps.cost = function(name)
    local stats = State.SkillOps.statsModule()
    if not stats then return nil end
    local isInnate = name == "Double Jump" or name == "Wall Climb"
    local index = isInnate and 1 or (State.SkillOps.unlockedCount(name) + 1)
    if not isInnate then
        local okMax, maxIndex = pcall(stats.GetMaxIndexForCategory, name)
        if okMax and tonumber(maxIndex) and index > maxIndex then return nil end
    end
    local ok, requirements = pcall(stats.GetRequirementsAt, LocalPlayer, name, index)
    if not ok or type(requirements) ~= "table" then return nil end
    return tonumber(requirements.SkillPoints) or 0
end

State.SkillOps.unlock = function(name)
    if not Native.SignalFunction or type(Native.SignalFunction.ToServer) ~= "function" then
        return false
    end
    local before = State.SkillOps.points()
    local beforeCount = State.SkillOps.unlockedCount(name)
    pcall(Native.SignalFunction.ToServer, "UnlockSkillTreeNode", name)
    task.wait(0.35)
    local after = State.SkillOps.points()
    return before ~= nil and after ~= nil and after < before
        or State.SkillOps.unlockedCount(name) > beforeCount
end

State.SkillOps.pass = function(limit)
    local unlocked = 0
    local points = State.SkillOps.points()
    if not points then
        State.SkillOps.Status = "Player data unavailable"
        return 0
    end
    for _, name in ipairs(State.SkillOps.Order) do
        if unlocked >= limit then break end
        if State.SkillOps.Selected[name] == true then
            local coolUntil = State.SkillOps.Cooldown[name] or 0
            local cost = State.SkillOps.cost(name)
            if cost and os.clock() >= coolUntil and points >= cost then
                if State.SkillOps.unlock(name) then
                    unlocked = unlocked + 1
                    State.SkillOps.Status = "Unlocked: " .. name
                    points = State.SkillOps.points() or points
                else
                    local innate = name == "Double Jump" or name == "Wall Climb"
                    State.SkillOps.Cooldown[name] = os.clock() + (innate and 600 or 60)
                end
            end
        end
    end
    return unlocked
end

State.SkillOps.text = function()
    local points = State.SkillOps.points()
    return string.format("Skill points: %s | %s", points and tostring(math.floor(points)) or "?", State.SkillOps.Status)
end

State.Runtime.buildSkillTreeGroup = function(Tab)
    local box = Tab:AddGroupbox({ Side = "Right", Name = "Auto Skill Tree", IconName = "git-branch" })
    State.Runtime.toggle(box, "AutoSkillTree", {
        Text = "Auto Skill Tree",
        Default = false,
        Callback = function(v)
            State.Flags.AutoSkillTree = v
            State.SkillOps.Cooldown = {}
            State.SkillOps.Status = v and "Running" or "Idle"
        end,
    })
    box:AddDropdown("SkillTreeNodes", {
        Text = "Nodes to unlock",
        Values = State.SkillOps.Order,
        Default = State.SkillOps.Order,
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Callback = function(value)
            local selected = {}
            for name, on in pairs(value or {}) do
                if on == true then selected[name] = true end
            end
            State.SkillOps.Selected = selected
            State.SkillOps.Cooldown = {}
        end,
    })
    State.Runtime.button(box, {
        Text = "Unlock everything possible now",
        Func = function()
            State.SkillOps.Cooldown = {}
            local total = 0
            for _ = 1, 80 do
                local count = State.SkillOps.pass(4)
                if count == 0 then break end
                total = total + count
            end
            setStatus("Skill Tree: " .. total .. " node(s) unlocked")
        end,
    })
    local info = State.Runtime.infoLabel(box, "Skill points: ?")
    State.Runtime.infoLabel(box, "Spends your skill points on the selected nodes in list order, as soon as a node is affordable.")
    State.Runtime.logicLoop(2, function()
        if State.Flags.AutoSkillTree then State.SkillOps.pass(3) end
        State.Runtime.setText(info, State.SkillOps.text())
    end)
end

State.Runtime.buildProgressTab = function(Tab)
    local progress = Tab:AddGroupbox({ Side = "Left", Name = "Auto Progress", IconName = "trending-up" })
    State.Runtime.toggle(progress, "AutoProgress", {
        Text = "Auto Progress (best quest for my level)",
        Default = false,
        Callback = function(v)
            State.Flags.AutoQuestProgression = v
            State.ProgressionQuestName = ""
            State.ProgressionQuestTarget = ""
            State.LastProgressionScan = 0
            State.CurrentTarget = nil
            State.QuestUnavailableUntil = {}
            State.QuestUnavailableReason = {}
            QuestFarm.resetPrep(v and "Auto Progress enabled" or "Auto Progress disabled")
            if v then
                State.Flags.AutoFarmQuest = true
                State.Flags.StrictFarmQuest = true
                State.Flags.QuestMobsOnly = true
                State.Runtime.syncToggle("AutoFarm", true)
                State.Flags.AutoFarm = true
                State.FarmPlannerForce = true
                setStatus("Auto Progress enabled")
            else
                State.Runtime.syncToggle("AutoFarm", false)
                State.Flags.AutoFarm = false
                State.Flags.AutoFarmQuest = false
                State.Flags.StrictFarmQuest = false
                setStatus("Auto Progress disabled")
            end
        end,
    })
    State.Runtime.obsidianInput(progress, "QuestUnavailableCooldown", {
        Text = "Blocked quest retry (sec)",
        Default = Config.QuestUnavailableCooldown,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.QuestUnavailableCooldown = math.clamp(n, 5, 300) end
            State.Runtime.syncInput("QuestUnavailableCooldown", Config.QuestUnavailableCooldown)
        end,
    })
    local info = State.Runtime.infoLabel(progress, "Auto Progress is off")
    local blockedInfo = State.Runtime.infoLabel(progress, "Blocked quests: none")
    State.Runtime.button(progress, {
        Text = "Clear blocked quests",
        Func = function()
            State.QuestUnavailableUntil = {}
            State.QuestUnavailableReason = {}
            State.LastProgressionScan = 0
            setStatus("Blocked quest list cleared")
        end,
    })

    State.Runtime.liveLoop(0.6, function()
        local quest = State.ProgressionQuestName ~= "" and State.ProgressionQuestName or "none"
        State.Runtime.setText(info, string.format(
            "Level: %d\nQuest: %s\nStatus: %s",
            QuestFarm.playerLevel(),
            quest,
            tostring(State.FarmQuestStatus)
        ))

        local now = os.clock()
        local lines = {}
        for name, untilAt in pairs(State.QuestUnavailableUntil) do
            local left = untilAt - now
            if left > 0 then
                table.insert(lines, string.format(
                    "%s (%ds) - %s",
                    name,
                    math.ceil(left),
                    tostring(State.QuestUnavailableReason[name] or "blocked")
                ))
            end
        end
        table.sort(lines)
        State.Runtime.setText(blockedInfo, #lines > 0
            and ("Blocked quests:\n" .. table.concat(lines, "\n"))
            or "Blocked quests: none")
    end)
end

State.YetiOps = State.YetiOps or { Status = "Off" }

State.YetiOps.hearts = function()
    local data = getData()
    local inventory = data and data:FindFirstChild("Inventory")
    inventory = inventory and inventory:FindFirstChild("Inventory")
    local item = inventory and inventory:FindFirstChild("Frozen Heart")
    if not item then return 0 end
    local amount = item:FindFirstChild("Amount")
    return amount and tonumber(amount.Value) or 1
end

State.YetiOps.boss = function()
    for model in pairs(State.NPCRegistry) do
        if model.Parent and string.find(model.Name, "Yeti Demon", 1, true) and aliveModel(model) then
            return model
        end
    end
    local humanoids = workspace:FindFirstChild("Humanoids")
    for _, model in ipairs(humanoids and humanoids:GetChildren() or {}) do
        if string.find(model.Name, "Yeti Demon", 1, true) and aliveModel(model) then return model end
    end
    return nil
end

State.YetiOps.summoner = function()
    for _, model in ipairs(workspace:GetDescendants()) do
        if model:IsA("Model") and model.Name == "Yeti Summon" then return model end
    end
    return nil
end

State.YetiOps.tick = function()
    local ops = State.YetiOps
    if not State.Flags.AutoYeti then
        if ops.Fighting then
            ops.Fighting = false
            State.Flags.AutoBoss = ops.BossWasOn == true
            State.FarmLockTarget = nil
        end
        ops.Status = "Off"
        return
    end
    local yeti = ops.boss()
    if yeti then
        if not ops.Fighting then
            ops.Fighting = true
            ops.BossWasOn = State.Flags.AutoBoss == true
        end
        State.Flags.AutoBoss = true
        State.FarmLockTarget = yeti
        State.FarmLockSource = "Boss"
        local hum = yeti:FindFirstChildOfClass("Humanoid")
        ops.Status = string.format("Fighting the Yeti Demon (%d HP)", hum and math.floor(hum.Health) or 0)
        return
    end
    if ops.Fighting then
        ops.Fighting = false
        State.Flags.AutoBoss = ops.BossWasOn == true
        State.FarmLockTarget = nil
    end
    local hearts = ops.hearts()
    if hearts <= 0 then
        ops.Status = "No Frozen Heart - buy one at the Black Marketer"
        return
    end
    if os.clock() - (ops.LastSummonAt or 0) < 20 then return end
    ops.LastSummonAt = os.clock()
    local summoner = ops.summoner()
    if not summoner then
        ops.Status = "Yeti Summon not found (event not active?) | hearts " .. hearts
        return
    end
    ops.Status = "Summoning the Yeti | hearts " .. hearts
    local ok, message = State.GameOps.verifiedNpcAction("Yeti Summon")
    if not ok then ops.Status = "Yeti summon: " .. tostring(message) end
end

local function buildBossTab(Tab)
    local yetiBox = Tab:AddGroupbox({ Side = "Left", Name = "Auto Yeti", IconName = "snowflake" })
    State.Runtime.toggle(yetiBox, "AutoYeti", {
        Text = "Auto Yeti (needs Frozen Heart)",
        Default = false,
        Callback = function(v) State.Flags.AutoYeti = v end,
    })
    local yetiInfo = State.Runtime.infoLabel(yetiBox, "Yeti: Off")
    State.Runtime.logicLoop(1, function() State.YetiOps.tick() end)
    State.Runtime.liveLoop(2, function()
        State.Runtime.setText(yetiInfo, "Yeti: " .. State.YetiOps.Status)
    end)
    local farm = Tab:AddGroupbox({ Side = "Left", Name = "Boss Farm", IconName = "skull" })

    State.Runtime.toggle(farm, "AutoBoss", {
        Text = "Auto Boss",
        Default = false,
        Callback = function(v)
            State.Flags.AutoBoss = v
            State.FarmLockTarget = nil
            State.FarmPlannerForce = true
            State.FarmPlannerLastTick = 0
            if v then
                State.Flags.AutoAttack = true
                State.Runtime.syncToggle("AutoAttack", true)
                State.BossOps.reset("Auto Boss scanning")
                State.BossOps.acquire(true)
            else
                State.BossOps.reset("Auto Boss disabled")
            end
        end,
    })

    State.Runtime.toggle(farm, "WaitBossDrops", {
        Text = "Wait for boss drops before leaving",
        Default = true,
        Callback = function(v)
            State.Flags.WaitBossDrops = v
            if not v then State.BossLootUntil = 0 end
        end,
    })

    local bossLabels = {}
    local labelToEntry = {}
    local function bossChoices()
        local entries, seen = {}, {}
        local ok, tags = pcall(CollectionService.GetTagged, CollectionService, "BossTag")
        if ok and tags then
            for _, tag in ipairs(tags) do
                local holder = tag.Parent
                local name = (holder and holder ~= workspace) and holder.Name or tag.Name
                local title = tostring(tag:GetAttribute("Title") or "")
                if name ~= "" and not seen[name] then
                    seen[name] = true
                    table.insert(entries, {
                        Name = name,
                        Chest = tostring(tag:GetAttribute("Chest") or ""),
                        Mini = string.find(lower(title), "mini", 1, true) ~= nil,
                        Label = name .. (title ~= "" and (" - " .. title) or ""),
                    })
                end
            end
        end
        table.sort(entries, function(a, b)
            if a.Mini ~= b.Mini then return not a.Mini end
            return lower(a.Name) < lower(b.Name)
        end)
        local labels = {}
        local byLabel = {}
        for _, entry in ipairs(entries) do
            table.insert(labels, entry.Label)
            byLabel[entry.Label] = entry
        end
        bossLabels = labels
        labelToEntry = byLabel
        return labels
    end

    local function applyQueue(names)
        local queue = State.BossOps.setQueue(names)
        if State.Flags.AutoBoss then State.BossOps.acquire(true) end
        return queue
    end

    local bossDropdown = farm:AddDropdown("BossSelect", {
        Text = "Bosses to kill",
        Values = bossChoices(),
        SelectAllButtons = true,
        Multi = true,
        Searchable = true,
        Callback = function(value)
            local names = {}
            for _, label in ipairs(bossLabels) do
                if value and value[label] == true and labelToEntry[label] then
                    table.insert(names, labelToEntry[label].Name)
                end
            end
            applyQueue(names)
        end,
    })
    State.Runtime.dynamicChoices(bossDropdown, bossChoices, 15)

    State.Runtime.infoLabel(farm, "Nothing selected = farms the nearest boss. Selected bosses are killed one after another in list order; bosses that are not spawned are skipped.")

    State.Runtime.weaponDropdown(farm, "BossWeapon", "Boss")

    local endGameSaved
    State.Runtime.toggle(farm, "EndGameFarm", {
        Text = "End Game Farm",
        Default = false,
        Callback = function(v)
            if v then
                endGameSaved = {}
                for _, idx in ipairs({"AutoBoss", "AutoChestLoot", "AutoLootDrops", "ChestInterruptFarm"}) do
                    local toggle = State.Library.Toggles[idx]
                    endGameSaved[idx] = toggle and toggle.Value == true
                end
                State.EndGameActive = true
                local names = State.BossOps.endGameNames()
                State.ChestOnlyType = State.WorldChestName
                State.ChestAttempts = setmetatable({}, { __mode = "k" })
                applyQueue(names)
                for idx in pairs(endGameSaved) do
                    State.Runtime.syncToggle(idx, true)
                end
                setStatus("End Game Farm: " .. #names .. " world chest bosses")
            else
                State.EndGameActive = nil
                State.ChestOnlyType = nil
                State.ChestAttempts = setmetatable({}, { __mode = "k" })
                applyQueue({})
                for idx, wasOn in pairs(endGameSaved or {}) do
                    if not wasOn then State.Runtime.syncToggle(idx, false) end
                end
                endGameSaved = nil
                setStatus("End Game Farm disabled")
            end
        end,
    })

    State.Runtime.infoLabel(farm, "End Game Farm: only kills bosses that drop World Events Chests and only loots those chests. Mini bosses and other bosses are ignored.")

    State.Runtime.toggle(farm, "BossTabESP", {
        Text = "Boss ESP",
        Default = false,
        Callback = function(v)
            State.Flags.BossESP = v
            if not v then updateESP() end
        end,
    })

    State.Runtime.button(farm, {
        Text = "Go to boss",
        Func = function()
            local boss = State.BossOps.acquire(true)
            if boss then
                moveToTarget(boss)
                setStatus("Boss TP: " .. boss.Name)
            else
                setStatus("No selected boss is spawned")
            end
        end,
    })

    local status = Tab:AddGroupbox({ Side = "Right", Name = "Status", IconName = "radar" })
    local statusInfo = State.Runtime.infoLabel(status, "Auto Boss: Idle")
    local queueInfo = State.Runtime.infoLabel(status, "Queue is empty")
    State.Runtime.liveLoop(1, function()
        State.Runtime.setText(statusInfo, "Auto Boss: " .. tostring(State.BossStatus or "Idle"))
        State.Runtime.setText(queueInfo, #State.BossQueue > 0 and State.BossOps.queueLines() or "Queue is empty")
    end)

    local help = Tab:AddGroupbox({ Side = "Right", Name = "How it works", IconName = "info" })
    State.Runtime.infoLabel(help, "Auto Boss: kills bosses automatically.")
    State.Runtime.infoLabel(help, "End Game Farm: farms only the bosses that drop World Events Chests, one after another, and opens only World Events Chests (no common, rare or ice chests). It also collects drops and lets loot interrupt the fight. Turn it off to go back to your own settings.")
end

local function buildQuestTab(Tab)
    local assist = Tab:AddGroupbox({ Side = "Left", Name = "Quest Assist", IconName = "scroll-text" })
    State.Runtime.toggle(assist, "AutoActivateQuest", {
        Text = "Auto Activate Selected Quest",
        Default = false,
        Callback = function(v)
            State.Flags.AutoActivateQuest = v
            State.LastQuestActivateTick = 0
        end,
    })
    State.Runtime.toggle(assist, "ReplaceFarmQuest", {
        Text = "Replace other active quest",
        Default = false,
        Callback = function(v) State.Flags.ReplaceFarmQuest = v end,
    })
    local questLabelToName = {}
    local function questChoices()
        questLabelToName = {}
        local entries = {}
        if Native.Quests and type(Native.Quests.Holder) == "table" then
            for questName, info in pairs(Native.Quests.Holder) do
                if type(questName) == "string" and type(info) == "table"
                    and QuestFarm.isMobKillQuest(questName, info) then
                    table.insert(entries, {
                        name = questName,
                        level = QuestFarm.requiredLevel(questName, info),
                    })
                end
            end
        end
        table.sort(entries, function(a, b)
            if a.level ~= b.level then return a.level < b.level end
            return a.name < b.name
        end)
        local labels = {}
        for _, entry in ipairs(entries) do
            local label = string.format("[Lv %d] %s", entry.level, entry.name)
            questLabelToName[label] = entry.name
            table.insert(labels, label)
        end
        return labels
    end
    local refreshQuests
    local questDropdown = assist:AddDropdown("QuestsToActivate", {
        Text = "Quests to activate",
        Values = {},
        SelectAllButtons = true,
        RefreshValues = function()
            if refreshQuests then refreshQuests() end
        end,
        Multi = true,
        Searchable = true,
        Callback = function(value)
            local selected = {}
            for label, on in pairs(value or {}) do
                local name = on == true and questLabelToName[label]
                if name then selected[name] = true end
            end
            State.QuestSelected = selected
            State.LastQuestActivateTick = 0
        end,
    })
    refreshQuests = State.Runtime.dynamicChoices(questDropdown, questChoices, 3600)
    State.Runtime.toggle(assist, "QuestAutoPrompt", {
        Text = "Auto Interact Nearby",
        Default = false,
        Callback = function(v) State.Flags.AutoPrompt = v end,
    })
    State.Runtime.toggle(assist, "QuestAutoAccept", {
        Text = "Auto accept a quest when interacting",
        Default = true,
        Callback = function(v) State.QuestOps.AutoAccept = v end,
    })
    assist:AddDropdown("QuestAutoMode", {
        Text = "Quest choice (NPCs with 2+ quests)",
        Values = {"Smart", "Lowest level first", "Highest level first"},
        Default = 1,
        Multi = false,
        Searchable = true,
        Callback = function(value) State.QuestOps.Mode = value or "Smart" end,
    })
    local preferredLabelToName = {}
    local function preferredChoices()
        preferredLabelToName = {}
        local entries = {}
        local holder = Native.Quests and Native.Quests.Holder
        if type(holder) == "table" then
            for questName, info in pairs(holder) do
                local giver = type(questName) == "string" and type(info) == "table"
                    and QuestFarm.giverName(questName, info) or nil
                if giver and #State.QuestOps.questsOfGiver(giver) >= 2 then
                    table.insert(entries, {
                        name = questName,
                        giver = giver,
                        level = QuestFarm.requiredLevel(questName, info),
                    })
                end
            end
        end
        table.sort(entries, function(a, b)
            if a.giver ~= b.giver then return a.giver < b.giver end
            if a.level ~= b.level then return a.level < b.level end
            return a.name < b.name
        end)
        local labels = {}
        for _, entry in ipairs(entries) do
            local label = string.format("%s: [Lv %d] %s", entry.giver, entry.level, entry.name)
            preferredLabelToName[label] = entry.name
            table.insert(labels, label)
        end
        return labels
    end
    local preferredDropdown = assist:AddDropdown("QuestAutoPreferred", {
        Text = "Always pick these quests first",
        Values = {},
        Multi = true,
        Searchable = true,
        Callback = function(value)
            local preferred = {}
            for label, on in pairs(value or {}) do
                local name = on == true and preferredLabelToName[label]
                if name then preferred[name] = true end
            end
            State.QuestOps.Preferred = preferred
        end,
    })
    State.Runtime.dynamicChoices(preferredDropdown, preferredChoices, 3600)
    State.Runtime.infoLabel(assist, "Smart = the hardest quest your level allows. Quests you picked above always win. Quests you cannot take right now are skipped.")
    local questInfo = State.Runtime.infoLabel(assist, "Loading quest objective...")
    State.Runtime.button(assist, {
        Text = "Go to current objective",
        Func = function()
            local objective = activeQuestObjective()
            if not objective then
                setStatus("No active quest objective")
                return
            end
            local target = QuestFarm.taskTarget()
            local targetRoot = target and modelRoot(target)
            if targetRoot then
                teleportToPosition(targetRoot, 4)
                setStatus("Quest TP: " .. target.Name)
                return
            end
            local marker = objective.Marker
            local npcName = marker and (marker.Npc or marker.npc or marker.useName)
            if npcName then
                npcName = string.gsub(tostring(npcName), "%-AddedByAreaLocator$", "")
                local npc = findNPCByName(npcName, true)
                local npcRoot = npc and modelRoot(npc)
                if npcRoot then
                    teleportToPosition(npcRoot, 3)
                    setStatus("Quest TP: " .. npcName)
                    return
                end
            end
            local pos = objectivePosition(marker)
            if not pos and objective.Info and typeof(objective.Info.Position) == "Vector3" then
                pos = objective.Info.Position
            end
            if not pos then
                pos = rememberedNPCPosition(npcName or objective.TaskName)
            end
            if pos then
                teleportToPosition(pos, 4)
                setStatus("Quest TP: " .. objective.TaskName)
            else
                setStatus("Objective has no known position")
            end
        end,
    })

    local giverBox = Tab:AddGroupbox({ Side = "Right", Name = "Quest Giver", IconName = "user-round" })
    local selected = { Giver = nil, Quest = nil }
    local function collectQuests()
        local byGiver, givers, levels = {}, {}, {}
        local function add(questName, giver)
            if type(giver) ~= "string" or giver == "" then return end
            if not byGiver[giver] then
                byGiver[giver] = {}
                table.insert(givers, giver)
            end
            if not table.find(byGiver[giver], questName) then
                table.insert(byGiver[giver], questName)
            end
        end
        for questName, giver in pairs(QuestFarm.Givers) do
            add(questName, giver)
        end
        if Native.Quests and type(Native.Quests.Holder) == "table" then
            for questName, info in pairs(Native.Quests.Holder) do
                if type(questName) == "string" and type(info) == "table" then
                    add(questName, QuestFarm.giverName(questName, info))
                    levels[questName] = QuestFarm.requiredLevel(questName, info)
                end
            end
        end
        table.sort(givers)
        for _, list in pairs(byGiver) do
            table.sort(list, function(a, b)
                local la, lb = levels[a] or 0, levels[b] or 0
                if la ~= lb then return la < lb end
                return a < b
            end)
        end
        return byGiver, givers
    end
    local byGiver, givers = collectQuests()
    giverBox:AddDropdown("QuestGiverSelect", {
        Text = "Quest giver NPC",
        Values = givers,
        RefreshValues = function()
            byGiver, givers = collectQuests()
            State.Runtime.uiSafe(function()
                State.Library.Options.QuestGiverSelect:SetValues(givers)
            end)
        end,
        Default = givers[1] and 1 or nil,
        Multi = false,
        Searchable = true,
        Callback = function(value)
            selected.Giver = value
            local list = value and byGiver[value] or {}
            State.Runtime.uiSafe(function()
                State.Library.Options.QuestGiverQuest:SetValues(list)
                State.Library.Options.QuestGiverQuest:SetValue(list[1])
            end)
        end,
    })
    giverBox:AddDropdown("QuestGiverQuest", {
        Text = "Quest",
        Values = givers[1] and byGiver[givers[1]] or {},
        Default = givers[1] and 1 or nil,
        Multi = false,
        Searchable = true,
        Callback = function(value)
            selected.Quest = value
        end,
    })
    State.Runtime.button(giverBox, {
        Text = "Go to giver",
        Func = function()
            if not selected.Giver then
                setStatus("Select a quest giver first")
                return
            end
            local ok, msg = State.GameOps.verifiedNpcAction(selected.Giver)
            setStatus(ok and msg or ("Quest giver: " .. msg))
        end,
    })
    State.Runtime.button(giverBox, {
        Text = "Accept selected quest",
        Func = function()
            if not selected.Quest then
                setStatus("Select a quest first")
                return
            end
            local _, msg = acceptQuest(selected.Quest)
            setStatus(msg)
        end,
    })
    State.Runtime.button(giverBox, {
        Text = "Go to giver + accept",
        Func = function()
            if not selected.Giver or not selected.Quest then
                setStatus("Select a giver and a quest first")
                return
            end
            local ok, msg = State.GameOps.verifiedNpcAction(selected.Giver)
            if not ok then
                setStatus("Quest giver: " .. msg)
                return
            end
            task.wait(0.4)
            local _, acceptMsg = acceptQuest(selected.Quest)
            setStatus(acceptMsg)
        end,
    })

    State.Runtime.liveLoop(0.6, function()
        State.Runtime.setText(questInfo, currentQuestText())
    end)
end

local function buildTeleportTab(Tab)
    local shrines = Tab:AddGroupbox({ Side = "Left", Name = "Fast Travel Shrines", IconName = "zap" })
    local shrineSelected
    local shrineDropdown = shrines:AddDropdown("ShrineSelect", {
        Text = "Shrine",
        Values = State.ShrineOps.names(),
        Default = nil,
        Multi = false,
        Searchable = true,
        Callback = function(value)
            shrineSelected = value and string.match(value, "^(.-) | ") or value
        end,
    })
    State.Runtime.dynamicChoices(shrineDropdown, State.ShrineOps.names, 30)
    State.Runtime.toggle(shrines, "ShrineTravel", {
        Text = "Use shrines for long trips",
        Default = true,
        Callback = function(v) State.Flags.ShrineTravel = v end,
    })
    State.Runtime.toggle(shrines, "AutoUnlockShrines", {
        Text = "Auto unlock useful shrines (costs Wen)",
        Default = true,
        Callback = function(v) State.Flags.AutoUnlockShrines = v end,
    })
    State.Runtime.button(shrines, {
        Text = "Travel to shrine",
        Func = function()
            if not shrineSelected then setStatus("Pick a shrine first") return end
            local ok, message = State.ShrineOps.travel(shrineSelected)
            setStatus(message)
        end,
    })
    State.Runtime.button(shrines, {
        Text = "Unlock shrine (costs Wen)",
        Func = function()
            if not shrineSelected then setStatus("Pick a shrine first") return end
            local ok, message = State.ShrineOps.unlock(shrineSelected)
            setStatus(message)
        end,
    })

    local coords = Tab:AddGroupbox({ Side = "Right", Name = "Coordinates", IconName = "crosshair" })
    local coordValues = { X = 0, Y = 0, Z = 0 }
    for _, axis in ipairs({ "X", "Y", "Z" }) do
        State.Runtime.obsidianInput(coords, "Coord" .. axis, {
            Text = axis,
            Default = "0",
            Numeric = true,
            Callback = function(text) coordValues[axis] = tonumber(text) or 0 end,
        })
    end
    State.Runtime.button(coords, {
        Text = "Use current position",
        Func = function()
            local _, _, root = getCharacter()
            if not root then return end
            for _, axis in ipairs({ "X", "Y", "Z" }) do
                local value = math.floor(root.Position[axis] + 0.5)
                coordValues[axis] = value
                State.Runtime.syncInput("Coord" .. axis, value)
            end
        end,
    })
    State.Runtime.button(coords, {
        Text = "Go to coordinates",
        Func = function()
            local target = Vector3.new(coordValues.X, coordValues.Y, coordValues.Z)
            local ok, message = manualTeleportToPosition(target, 3, "coordinates")
            setStatus(ok and "Arrived at coordinates" or ("Coordinates: " .. tostring(message)))
        end,
    })
    State.Runtime.button(coords, {
        Text = "Save position",
        Func = function()
            local _, _, root = getCharacter()
            if not root then return end
            State.SavedPosition = root.Position
            setStatus(string.format("Saved position %d, %d, %d", root.Position.X, root.Position.Y, root.Position.Z))
        end,
    })
    State.Runtime.button(coords, {
        Text = "Go back to saved position",
        Func = function()
            if not State.SavedPosition then
                setStatus("No position saved yet")
                return
            end
            local ok, message = manualTeleportToPosition(State.SavedPosition, 3, "saved position")
            setStatus(ok and "Back at saved position" or ("Saved position: " .. tostring(message)))
        end,
    })

    local crystals = Tab:AddGroupbox({ Side = "Left", Name = "Spawn Crystal", IconName = "gem" })
    local crystalSelected
    local crystalDropdown = crystals:AddDropdown("SpawnCrystalSelect", {
        Text = "Spawn crystal",
        Values = State.SpawnOps.names(),
        Default = nil,
        Multi = false,
        Searchable = true,
        Callback = function(value) crystalSelected = value end,
    })
    State.Runtime.dynamicChoices(crystalDropdown, State.SpawnOps.names, 60)
    State.Runtime.toggle(crystals, "SpawnCrystalReturn", {
        Text = "Teleport back after setting",
        Default = true,
        Callback = function(v) State.SpawnOps.ReturnBack = v end,
    })
    local crystalInfo = State.Runtime.infoLabel(crystals, "Current spawn: ?")
    State.Runtime.button(crystals, {
        Text = "Set spawn at crystal",
        Func = function()
            if not crystalSelected then
                setStatus("Pick a spawn crystal first")
                return
            end
            setStatus("Spawn crystal: travelling to " .. crystalSelected)
            local ok, message = State.SpawnOps.set(crystalSelected)
            setStatus(ok and message or ("Spawn crystal: " .. tostring(message)))
            State.Runtime.setText(crystalInfo, "Current spawn: " .. State.SpawnOps.current())
        end,
    })
    State.Runtime.button(crystals, {
        Text = "Reset character (respawn)",
        Func = function()
            local _, hum = getCharacter()
            if hum then hum.Health = 0 end
        end,
    })
    State.Runtime.liveLoop(3, function()
        State.Runtime.setText(crystalInfo, "Current spawn: " .. State.SpawnOps.current())
    end)

    local regions = Tab:AddGroupbox({ Side = "Left", Name = "Regions", IconName = "map" })
    local function regionChoices()
        return regionNames()
    end
    local regionDropdown = regions:AddDropdown("TeleportRegionSelect", {
        Text = "Area",
        Values = regionChoices(),
        Default = nil,
        Multi = false,
        Searchable = true,
        Callback = function(value)
            if value then State.Runtime.syncInput("TeleportRegion", value) end
        end,
    })
    State.Runtime.dynamicChoices(regionDropdown, regionChoices, 10)
    State.Runtime.obsidianInput(regions, "TeleportRegion", {
        Text = "Region",
        Default = "",
        Placeholder = "Bamboo Grove...",
        Callback = function(text)
            State.SelectedRegion = trim(text)
        end,
    })
    State.Runtime.button(regions, {
        Text = "Go to selected region",
        Func = function()
            local ok, msg = teleportRegionByName(State.Runtime.inputValue("TeleportRegion"))
            setStatus(ok and ("Region: " .. msg) or msg)
        end,
    })
    State.Runtime.button(regions, {
        Text = "Next region + go",
        Func = function()
            local list = regionNames()
            if #list == 0 then
                setStatus("No regions found")
                return
            end
            State.RegionIndex = State.RegionIndex + 1
            if State.RegionIndex > #list then State.RegionIndex = 1 end
            State.Runtime.syncInput("TeleportRegion", list[State.RegionIndex])
            local ok, msg = teleportRegionByName(State.Runtime.inputValue("TeleportRegion"))
            setStatus(ok and ("Region: " .. msg) or msg)
        end,
    })
    State.Runtime.button(regions, {
        Text = "Previous region + go",
        Func = function()
            local list = regionNames()
            if #list == 0 then
                setStatus("No regions found")
                return
            end
            State.RegionIndex = State.RegionIndex - 1
            if State.RegionIndex < 1 then State.RegionIndex = #list end
            State.Runtime.syncInput("TeleportRegion", list[State.RegionIndex])
            local ok, msg = teleportRegionByName(State.Runtime.inputValue("TeleportRegion"))
            setStatus(ok and ("Region: " .. msg) or msg)
        end,
    })

    local npc = Tab:AddGroupbox({ Side = "Right", Name = "NPC / Trainer", IconName = "user-round" })
    local fixedNpcNames = {
        "Dock Master", "Blacksmith Togane", "Alchemist Meku", "Muzan", "Ginzo", "Rem", "Fujiko",
        "Dr. Higoshima", "Flame Trainer", "Thunder Trainer", "Water Trainer", "Wind Trainer",
    }
    local function npcChoices()
        local names, seen = {}, {}
        local function add(name)
            local key = lower(tostring(name or ""))
            if key ~= "" and not seen[key] then
                seen[key] = true
                table.insert(names, tostring(name))
            end
        end
        for _, name in ipairs(fixedNpcNames) do add(name) end
        for _, giver in pairs(QuestFarm.Givers) do add(giver) end
        local debree = workspace:FindFirstChild("Debree")
        local regionsFolder = debree and debree:FindFirstChild("Regions")
        if regionsFolder then
            for index, folder in ipairs(regionsFolder:GetDescendants()) do
                if index % 150 == 0 then task.wait() end
                if folder.Name == "StationaryNpcs" then
                    for _, model in ipairs(folder:GetChildren()) do
                        if model:IsA("Model") then add(model.Name) end
                    end
                end
            end
        end
        table.sort(names, function(a, b) return lower(a) < lower(b) end)
        return names
    end
    local function resolveNpcName(query)
        query = trim(query)
        if query == "" then return query end
        local names = npcChoices()
        local wanted = lower(query)
        for _, name in ipairs(names) do
            if lower(name) == wanted then return name end
        end
        for _, name in ipairs(names) do
            if contains(name, wanted) then return name end
        end
        return query
    end

    local npcDropdown = npc:AddDropdown("TeleportNPCSelect", {
        Text = "NPC",
        Values = npcChoices(),
        Default = nil,
        Multi = false,
        Searchable = true,
        Callback = function(value)
            if value then State.Runtime.syncInput("TeleportNPCName", value) end
        end,
    })
    State.Runtime.dynamicChoices(npcDropdown, npcChoices, 90)
    State.Runtime.obsidianInput(npc, "TeleportNPCName", {
        Text = "NPC name",
        Default = "",
        Placeholder = "Ginzo...",
        Callback = function(text)
            State.NPCFilter = trim(text)
        end,
    })
    State.Runtime.button(npc, {
        Text = "Go to NPC",
        Func = function()
            local name = resolveNpcName(State.Runtime.inputValue("TeleportNPCName"))
            local ok, msg = State.GameOps.verifiedNpcAction(name)
            setStatus(ok and ("NPC: " .. msg) or msg)
        end,
    })
    State.Runtime.button(npc, {
        Text = "Black Market",
        Func = function()
            local ok, msg = State.GameOps.teleportBlackMarket()
            setStatus(ok and ("Black Market: " .. msg) or msg)
        end,
    })
    local blackMarketInfo = State.Runtime.infoLabel(npc, "Black Market: checking...")
    State.Runtime.liveLoop(5, function()
        State.Runtime.setText(blackMarketInfo, State.GameOps.blackMarketText())
    end)
    for _, trainerName in ipairs({"Flame Trainer", "Thunder Trainer", "Water Trainer", "Wind Trainer"}) do
        State.Runtime.button(npc, {
            Text = trainerName,
            Func = function()
                State.Runtime.syncInput("TeleportNPCName", trainerName)
                local ok, msg = State.GameOps.verifiedNpcAction(trainerName)
                setStatus(ok and msg or (trainerName .. ": " .. msg))
            end,
        })
    end

    local gameSystems = Tab:AddGroupbox({ Side = "Right", Name = "Game Systems", IconName = "building" })
    State.Runtime.button(gameSystems, {
        Text = "Dock Master / Fishing",
        Func = function()
            local ok,msg=State.GameOps.verifiedNpcAction("Dock Master")
            setStatus(ok and msg or ("Fishing: "..msg))
        end,
    })
    State.Runtime.button(gameSystems, {
        Text = "Blacksmith Togane / Crafting",
        Func = function()
            local ok,msg=State.GameOps.verifiedNpcAction("Blacksmith Togane")
            setStatus(ok and msg or ("Crafting: "..msg))
        end,
    })
    State.Runtime.button(gameSystems, {
        Text = "Alchemist Meku",
        Func = function()
            local ok,msg=State.GameOps.verifiedNpcAction("Alchemist Meku")
            setStatus(ok and msg or ("Alchemy: "..msg))
        end,
    })
    State.Runtime.button(gameSystems, {
        Text = "Muzan",
        Func = function()
            local ok,msg=State.GameOps.verifiedNpcAction("Muzan")
            State.MuzanStatus=State.GameOps.verifiedMuzanStatus()
            setStatus(ok and msg or ("Muzan: "..msg))
        end,
    })

    local activities = Tab:AddGroupbox({ Side = "Right", Name = "Activities", IconName = "flag" })
    State.Runtime.button(activities, {
        Text = "Parkour Dungeon",
        Func = function()
            local ok,msg=State.GameOps.verifiedTeleportActivity("Parkour Dungeon")
            setStatus(ok and ("Activity: "..msg) or msg)
        end,
    })
    State.Runtime.button(activities, {
        Text = "Grove Raid",
        Func = function()
            local ok,msg=State.GameOps.verifiedTeleportActivity("Grove Raid")
            setStatus(ok and ("Activity: "..msg) or msg)
        end,
    })
    State.Runtime.button(activities, {
        Text = "Muzan's Lair",
        Func = function()
            local ok,msg=State.GameOps.verifiedTeleportActivity("Muzan's Lair")
            setStatus(ok and ("Muzan: "..msg) or msg)
        end,
    })
end

local function buildPlayerTab(Tab)
    local Toggles = State.Library.Toggles

    local movement = Tab:AddGroupbox({ Side = "Left", Name = "Movement", IconName = "footprints" })
    State.Runtime.toggle(movement, "Noclip", {
        Text = "Noclip",
        Default = false,
        Callback = function(v)
            State.Flags.Noclip = v
            if not v and not State.Flags.FarmNoclip then restoreNoclip() end
        end,
    })
    State.Runtime.toggle(movement, "SpeedLock", {
        Text = "Sprint Lock (game sprint speed)",
        Default = false,
        Callback = function(v) State.Flags.SpeedLock = v end,
    })
    State.Runtime.obsidianInput(movement, "WalkSpeed", {
        Text = "Sprint speed (max = game sprint)",
        Default = Config.WalkSpeed,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.WalkSpeed = math.clamp(n, 8, 100) end
            State.Runtime.syncInput("WalkSpeed", Config.WalkSpeed)
        end,
    })
    State.Runtime.toggle(movement, "InfiniteJump", {
        Text = "Infinite Jump",
        Default = false,
        Callback = function(v) State.Flags.InfiniteJump = v end,
    })
    State.Runtime.toggle(movement, "WalkTravel", {
        Text = "Walk to targets (instead of horse)",
        Default = true,
        Callback = function(v)
            State.Flags.WalkTravel = v
            if not v then State.WalkOps.finish() end
        end,
    })
    movement:AddDropdown("TravelMode", {
        Text = "Travel mode",
        Values = { "Safe", "Blink" },
        Default = "Safe",
        Multi = false,
        Callback = function(value)
            State.TravelOps.Mode = value == "Blink" and "Blink" or "Safe"
            State.TweenOps.stop()
            if value == "Blink" then
                notify("Blink travel", "Blink teleports you instantly - this is the main ban cause", 6)
            end
        end,
    })
    local accountLabel = State.Runtime.infoLabel(movement, "Account: checking...")
    State.Runtime.liveLoop(5, function()
        local flagged, text = State.FlagOps.status()
        State.Runtime.setText(accountLabel, flagged and ("Account flagged: " .. text) or "Account: not flagged")
    end)
    State.Runtime.toggle(movement, "AntiVoid", {
        Text = "Anti Void (catch falls, climb out from under the map)",
        Default = true,
        Callback = function(v) State.Flags.AntiVoid = v end,
    })
    State.Runtime.toggle(movement, "InfiniteBreath", {
        Text = "Infinite Breath (never drown)",
        Default = false,
        Callback = function(v)
            State.Flags.InfiniteBreath = v
            State.WorldOps.syncMinigame()
        end,
    })
    State.Runtime.toggle(movement, "InfiniteClimb", {
        Text = "Infinite Climb Stamina",
        Default = false,
        Callback = function(v)
            State.Flags.InfiniteClimb = v
            State.WorldOps.ClimbScans = 0
            State.WorldOps.ClimbTables = {}
        end,
    })
    State.Runtime.toggle(movement, "AntiSunDamage", {
        Text = "Anti Sun Damage (demon)",
        Default = false,
        Callback = function(v)
            State.Flags.AntiSunDamage = v
            State.WorldOps.syncMinigame()
        end,
    })
    State.Runtime.toggle(movement, "SunProtection", {
        Text = "Sun protection (wear sun gear, fight from below by day)",
        Default = false,
        Callback = function(v)
            State.Flags.SunProtection = v
            if not v then pcall(State.SunOps.tick) end
        end,
    })
    State.Runtime.toggle(movement, "InfiniteHorseStamina", {
        Text = "Infinite Horse Stamina",
        Default = false,
        Callback = function(v) State.Flags.InfiniteHorseStamina = v end,
    })
    State.Runtime.toggle(movement, "AntiFling", {
        Text = "Anti Fling",
        Default = false,
        Callback = function(v) State.Flags.AntiFling = v end,
    })
    State.Runtime.toggle(movement, "InfiniteStamina", {
        Text = "Infinite Stamina",
        Default = false,
        Callback = function(v) State.Flags.InfiniteStamina = v end,
    })
    State.Runtime.toggle(movement, "NoDashCooldown", {
        Text = "No Dash Cooldown",
        Default = false,
        Callback = function(v) State.Flags.NoDashCooldown = v end,
    })

    local visual = Tab:AddGroupbox({ Side = "Right", Name = "Performance & Visual", IconName = "eye" })
    State.Runtime.toggle(visual, "NoCameraShake", {
        Text = "No Camera Shake",
        Default = false,
        Callback = function(v)
            State.Flags.NoCameraShake = v
            State.VisualOps.apply()
        end,
    })
    State.Runtime.toggle(visual, "NoHitFlash", {
        Text = "No Hit Flash (red highlight)",
        Default = false,
        Callback = function(v)
            State.Flags.NoHitFlash = v
            State.Runtime.syncDescendantHook()
        end,
    })
    State.Runtime.toggle(visual, "NoBreathingVfx", {
        Text = "No Breathing / Demon VFX",
        Default = false,
        Callback = function(v)
            State.Flags.NoBreathingVfx = v
            State.VisualOps.apply()
        end,
    })
    State.Runtime.toggle(visual, "FullBright", {
        Text = "Full Bright (no fog)",
        Default = false,
        Callback = function(v)
            State.Flags.FullBright = v
            State.VisualOps.apply()
        end,
    })
    State.Runtime.toggle(visual, "UltraFpsBoost", {
        Text = "Ultra FPS Boost",
        Default = false,
        Callback = function(v)
            State.Flags.UltraFpsBoost = v
            State.VisualOps.apply()
        end,
    })

    State.Runtime.toggle(visual, "HidePausedPopup", {
        Text = "Hide 'Gameplay Paused' popup",
        Default = false,
        Callback = function(v)
            pcall(function() game:GetService("GuiService"):SetGameplayPausedNotificationEnabled(not v) end)
        end,
    })
    visual:AddDropdown("FpsCap", {
        Text = "FPS cap",
        Values = { "30", "60", "90", "120", "144", "165", "240", "Unlimited" },
        Default = "Unlimited",
        Multi = false,
        Callback = function(value)
            if type(setfpscap) ~= "function" then return end
            pcall(setfpscap, value == "Unlimited" and 0 or tonumber(value))
        end,
    })
    State.Runtime.toggle(visual, "DisableAnimations", {
        Text = "Disable Animations (other players and mobs)",
        Default = false,
        Callback = function(v)
            State.Flags.DisableAnimations = v
            State.Runtime.syncDescendantHook()
            if v then task.spawn(pcall, State.AnimOps.scan) end
        end,
    })

    local defense = Tab:AddGroupbox({ Side = "Right", Name = "Defense", IconName = "shield" })
    State.Runtime.toggle(defense, "AntiRagdoll", {
        Text = "Anti Ragdoll",
        Default = false,
        Callback = function(v) State.Flags.AntiRagdoll = v end,
    })
    State.Runtime.toggle(defense, "AntiKnockback", {
        Text = "Anti Knockback",
        Default = false,
        Callback = function(v) State.Flags.AntiKnockback = v end,
    })
    State.Runtime.toggle(defense, "NoAttackSlowdown", {
        Text = "No Attack Slowdown",
        Default = false,
        Callback = function(v) State.Flags.NoAttackSlowdown = v end,
    })
    State.Runtime.toggle(defense, "StaffDetector", {
        Text = "Staff Detector (server hop)",
        Default = false,
        Callback = function(v)
            State.Flags.StaffDetector = v
            State.StaffOps.Cache = {}
        end,
    })
    local staffInfo = State.Runtime.infoLabel(defense, "Staff: off")
    State.Runtime.logicLoop(5, function()
        State.StaffOps.scan()
        State.Runtime.setText(staffInfo, "Staff: " .. State.StaffOps.Status)
    end)

    local inventory = Tab:AddGroupbox({ Side = "Left", Name = "Inventory Helper", IconName = "backpack" })
    local function inventoryNames()
        local names = {}
        for name in pairs(State.WeaponOps.ownedSet()) do table.insert(names, name) end
        table.sort(names, function(a, b) return lower(a) < lower(b) end)
        return names
    end
    local function equipFromInventory(name)
        local data
        if Native.Utility and type(Native.Utility.GetData) == "function" then
            local ok, result = pcall(Native.Utility.GetData, LocalPlayer)
            if ok then data = result end
        end
        local root = data and data:FindFirstChild("Inventory")
        local items = root and root:FindFirstChild("Inventory")
        local item = items and items:FindFirstChild(name)
        local idObj = item and (item:FindFirstChild("Id") or item:FindFirstChild("ID") or item:FindFirstChild("ItemId"))
        local itemId = idObj and idObj:IsA("ValueBase") and tonumber(idObj.Value) or nil
        return itemId ~= nil and equipInventoryItemById(itemId)
    end
    local selectedItem
    local itemDropdown = inventory:AddDropdown("InventoryItemSelect", {
        Text = "Item",
        Values = {},
        Multi = false,
        Searchable = true,
        Callback = function(value) selectedItem = value end,
    })
    State.Runtime.dynamicChoices(itemDropdown, inventoryNames, 5)
    State.Runtime.button(inventory, {
        Text = "Equip selected item",
        Func = function()
            if not selectedItem then
                setStatus("Select an item first")
                return
            end
            local tool = State.GameOps.verifiedFindTool(selectedItem)
            if tool and State.GameOps.verifiedEquipTool(tool) then
                setStatus("Equipped: " .. tool.Name)
            elseif equipFromInventory(selectedItem) then
                setStatus("Equipped: " .. selectedItem)
            else
                setStatus("Could not equip: " .. selectedItem)
            end
        end,
    })
    State.Runtime.button(inventory, {
        Text = "Equip best Fishing Rod",
        Func = function()
            local ok,message=State.GameOps.fishingEquipRod()
            State.FishingStatus=ok and ("Equipped: "..tostring(message)) or message
            setStatus(State.FishingStatus)
        end,
    })
    State.Runtime.button(inventory, {
        Text = "Unequip tools",
        Func = function()
            local char, hum = getCharacter()
            if not hum then
                setStatus("No character")
                return
            end
            pcall(function() hum:UnequipTools() end)
            local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
            if char and backpack then
                for _, child in ipairs(char:GetChildren()) do
                    if child:IsA("Tool") then pcall(function() child.Parent = backpack end) end
                end
            end
            State.UnequipUntil = os.clock() + 8
            setStatus("Tools unequipped")
        end,
    })

    local horse = Tab:AddGroupbox({ Side = "Left", Name = "Horse", IconName = "rabbit" })
    local horseInfo = State.Runtime.infoLabel(horse, "Horse: Idle")
    State.Runtime.button(horse, {
        Text = "Get my horse (buys one if needed)",
        Func = function()
            task.spawn(function()
                local ok = State.HorseOps.mount()
                setStatus(ok and "Riding your horse" or tostring(State.HorseStatus))
            end)
        end,
    })
    State.Runtime.button(horse, {
        Text = "Go to nearest RidingHorse",
        Func = function()
            State.GameOps.verifiedHorseAction(false)
            setStatus(State.HorseStatus)
        end,
    })
    State.Runtime.button(horse, {
        Text = "Interact nearest RidingHorse",
        Func = function()
            State.GameOps.verifiedHorseAction(true)
            setStatus(State.HorseStatus)
        end,
    })
    State.Runtime.toggle(horse, "AutoHorse", {
        Text = "Auto Horse Taming (plays the minigame)",
        Default = false,
        Callback = function(v)
            State.Flags.AutoHorse = v
            if v then
                State.HorseOps.start()
            else
                State.HorseOps.stop()
            end
        end,
    })
    State.Runtime.liveLoop(0.75, function()
        State.Runtime.setText(horseInfo, "Horse: "..tostring(State.HorseStatus).." | OnHorse="..(State.GameOps.verifiedOnHorse() and "YES" or "NO"))
    end)

    local trainSection = Tab:AddGroupbox({ Side = "Right", Name = "Auto Training", IconName = "dumbbell" })
    local trainInfo = State.Runtime.infoLabel(trainSection, "Training: Idle")
    trainSection:AddDropdown("BreathQuestChoice", {
        Text = "Breathing quest",
        Values = State.BreathOps.Choices,
        Default = State.BreathOps.Breathing,
        Multi = false,
        Callback = function(value)
            if value then State.BreathOps.Breathing = value end
            State.BreathOps.PickupIndex = 1
        end,
    })
    State.Runtime.toggle(trainSection, "AutoBreathQuest", {
        Text = "Auto Breathing Quest (pickups, minigames, trainee)",
        Default = false,
        Callback = function(v)
            State.Flags.AutoBreathQuest = v
            if v and State.Flags.AutoForgeQuest then
                State.Flags.AutoForgeQuest = false
                State.Runtime.syncToggle("AutoForgeQuest", false)
            end
            State.BreathOps.TurnedInAt = nil
            if not v then
                State.BreathOps.stopHelpers()
                State.BreathOps.Status = "Off"
            end
        end,
    })
    State.Runtime.toggle(trainSection, "AutoForgeQuest", {
        Text = "Auto Forge Above quest (Lv 65)",
        Default = false,
        Callback = function(v)
            State.Flags.AutoForgeQuest = v
            State.ForgeOps.TurnedInAt = nil
            if v and State.Flags.AutoBreathQuest then
                State.Flags.AutoBreathQuest = false
                State.Runtime.syncToggle("AutoBreathQuest", false)
            end
            if not v then State.ForgeOps.Status = "Off" end
        end,
    })
    local forgeInfo = State.Runtime.infoLabel(trainSection, "Forge quest: Off")
    State.Runtime.liveLoop(1, function()
        State.Runtime.setText(forgeInfo, "Forge quest: " .. tostring(State.ForgeOps.Status))
    end)
    local breathInfo = State.Runtime.infoLabel(trainSection, "Breathing quest: Off")
    State.Runtime.liveLoop(1, function()
        State.Runtime.setText(breathInfo, "Breathing quest: " .. tostring(State.BreathOps.Status))
    end)
    local trainOrder = {"AutoPushups", "AutoMeditation", "AutoSquat", "AutoCupGame", "AutoAimTraining"}
    for _, flagName in ipairs(trainOrder) do
        local mode = State.TrainOps.modes[flagName]
        State.Runtime.toggle(trainSection, flagName, {
            Text = "Auto " .. mode.Label,
            Default = false,
            Callback = function(v)
                State.Flags[flagName] = v
                if not v then
                    if State.TrainActive == flagName then State.TrainOps.stop() end
                    return
                end
                for _, other in ipairs(trainOrder) do
                    if other ~= flagName and State.Flags[other] then
                        State.Flags[other] = false
                        State.Runtime.syncToggle(other, false)
                    end
                end
                State.TrainOps.start(flagName)
            end,
        })
    end
    State.Runtime.liveLoop(0.5, function()
        State.Runtime.setText(trainInfo, string.format(
            "Training: %s | sessions done: %d",
            tostring(State.TrainStatus or "Idle"),
            State.TrainSessions or 0
        ))
    end)

    local raceSection = Tab:AddGroupbox({ Side = "Right", Name = "Race Automation", IconName = "dna" })
    local raceInfo = State.Runtime.infoLabel(raceSection, "Race: loading...")
    State.Runtime.toggle(raceSection, "AutoBecomeSlayer", {
        Text = "Auto Become Slayer",
        Default = State.Flags.AutoBecomeSlayer == true,
        Callback = function(v)
            State.Flags.AutoBecomeSlayer = v
            State.LastRaceAction = 0
            RaceOps.setRaceResume("Slayer", v)
            if v then
                State.Flags.AutoBecomeDemon = false
                RaceOps.setRaceResume("Demon", false)
                if Toggles.AutoBecomeDemon then Toggles.AutoBecomeDemon:SetValue(false) end
                State.RaceStage = "Slayer"
                State.RaceStatus = "Auto Slayer started"
                task.spawn(RaceOps.tryBecomeSlayer)
            else
                RaceOps.raceRestoreFarm()
                if State.Flags.AutoBecomeDemon ~= true then
                    State.RaceStage = "Idle"
                    State.RaceStatus = "Race automation idle"
                end
            end
        end,
    })
    State.Runtime.toggle(raceSection, "AutoBecomeDemon", {
        Text = "Auto Become Demon",
        Default = State.Flags.AutoBecomeDemon == true,
        Callback = function(v)
            State.Flags.AutoBecomeDemon = v
            State.LastRaceAction = 0
            RaceOps.setRaceResume("Demon", v)
            if v then
                State.Flags.AutoBecomeSlayer = false
                RaceOps.setRaceResume("Slayer", false)
                if Toggles.AutoBecomeSlayer then Toggles.AutoBecomeSlayer:SetValue(false) end
                State.RaceStage = "Demon"
                State.RaceStatus = "Auto Demon started"
                task.spawn(RaceOps.tryBecomeDemon)
            else
                RaceOps.restoreDemonToolbar()
                RaceOps.raceRestoreFarm()
                if State.Flags.AutoBecomeSlayer ~= true then
                    State.RaceStage = "Idle"
                    State.RaceStatus = "Race automation idle"
                end
            end
        end,
    })
    State.Runtime.toggle(raceSection, "AutoCollectSouls", {
        Text = "Auto Collect Souls (all drops)",
        Default = false,
        Callback = function(v)
            State.Flags.AutoCollectSouls = v
            State.SoulStatus = v and "Looking for souls" or "Idle"
            if v then RaceOps.watchSouls() end
        end,
    })
    State.Runtime.liveLoop(0.5, function()
        local race = RaceOps.currentRaceName()
        local text = "Race: " .. tostring(race) .. "\n" .. tostring(State.RaceStatus or "Idle")
        if State.Flags.AutoCollectSouls then
            text = text .. "\nSouls: " .. tostring(State.SoulStatus or "Idle")
        end
        State.Runtime.setText(raceInfo, text)
    end)

    local flight = Tab:AddGroupbox({ Side = "Right", Name = "Fly", IconName = "plane" })
    State.Runtime.toggle(flight, "Fly", {
        Text = "Fly (WASD/Space/Ctrl)",
        Default = false,
        Callback = function(v)
            State.Flags.Fly = v
            if v then startFly() else stopFly() end
        end,
    })
    State.Runtime.obsidianInput(flight, "FlySpeed", {
        Text = "Fly speed",
        Default = Config.FlySpeed,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.FlySpeed = math.clamp(n, 10, 40) end
            State.Runtime.syncInput("FlySpeed", Config.FlySpeed)
        end,
    })
    State.Runtime.infoLabel(flight, "No anti-cheat bypass is included. Server correction may still apply.")
end

local function buildPlayerCombatTab(Tab)
    local ops = State.PvPOps

    local function playerNames()
        local names = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then table.insert(names, player.Name) end
        end
        table.sort(names, function(a, b) return lower(a) < lower(b) end)
        return names
    end

    local function setToSet(value)
        local set = {}
        for name, on in pairs(value or {}) do
            if on == true then set[name] = true end
        end
        return set
    end

    local function numberInput(box, idx, text, default, min, max, apply)
        State.Runtime.obsidianInput(box, idx, {
            Text = text,
            Default = default,
            Numeric = true,
            Callback = function(value)
                local n = tonumber(value)
                if n then apply(math.clamp(n, min, max)) end
            end,
        })
    end

    local farm = Tab:AddGroupbox({ Side = "Left", Name = "Player Farm", IconName = "swords" })
    State.Runtime.toggle(farm, "PlayerFarm", {
        Text = "Player Farm (auto attack players)",
        Default = false,
        Callback = function(v)
            State.Flags.PlayerFarm = v
            ops.Target = nil
            ops.LastPick = 0
            State.NextAttackAt = 0
            setStatus(v and "Player Farm enabled" or "Player Farm disabled")
        end,
    })
    State.Runtime.weaponDropdown(farm, "PvPWeapon", "PvP")
    farm:AddDropdown("PvPPriority", {
        Text = "Target priority",
        Values = {"Nearest", "Lowest HP", "Lowest HP %", "Highest HP"},
        Default = 1,
        Multi = false,
        Searchable = true,
        Callback = function(value)
            ops.Priority = value or "Nearest"
            ops.Target = nil
        end,
    })
    numberInput(farm, "PvPMaxDistance", "Max target distance", ops.MaxDistance, 10, 3000, function(n)
        ops.MaxDistance = n
    end)
    State.Runtime.toggle(farm, "PvPStayInPlace", {
        Text = "Stay in place (only hit players in reach)",
        Default = false,
        Callback = function(v)
            ops.StayInPlace = v
            ops.Target = nil
        end,
    })
    local statusLabel = State.Runtime.infoLabel(farm, "Player Farm: Idle")
    local flagLabel = State.Runtime.infoLabel(farm, "PvP: checking...")
    State.Runtime.liveLoop(10, function()
        State.Runtime.setText(statusLabel, "Player Farm: " .. tostring(ops.Status))
        local char = LocalPlayer.Character
        local hittable = 0
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and not ops.gameProtects(char, player.Character) then
                hittable = hittable + 1
            end
        end
        State.Runtime.setText(flagLabel, string.format(
            "Server PvP: %s | hittable players: %d | zone: %s",
            workspace:GetAttribute("ServerPvP") == false and "OFF" or "ON",
            hittable,
            tostring(LocalPlayer:GetAttribute("Situation") or "?")
        ))
    end)

    local filters = Tab:AddGroupbox({ Side = "Left", Name = "Target Filters", IconName = "filter" })
    State.Runtime.toggle(filters, "PvPRespectProtection", {
        Text = "Skip players the game protects",
        Default = true,
        Callback = function(v)
            ops.RespectProtection = v
            ops.Target = nil
        end,
    })
    State.Runtime.toggle(filters, "PvPOnlyFlagged", {
        Text = "Only players tagged in PvP combat",
        Default = false,
        Callback = function(v)
            ops.OnlyFlagged = v
            ops.Target = nil
        end,
    })
    State.Runtime.toggle(filters, "PvPIgnoreFriends", {
        Text = "Ignore Roblox friends",
        Default = true,
        Callback = function(v) ops.IgnoreFriends = v end,
    })
    State.Runtime.toggle(filters, "PvPIgnoreParty", {
        Text = "Ignore my party",
        Default = true,
        Callback = function(v) ops.IgnoreParty = v end,
    })
    State.Runtime.toggle(filters, "PvPIgnoreClan", {
        Text = "Ignore my clan",
        Default = false,
        Callback = function(v) ops.IgnoreClan = v end,
    })
    numberInput(filters, "PvPMinHealthPct", "Min target HP %", ops.MinHealthPct, 0, 100, function(n)
        ops.MinHealthPct = n
    end)
    numberInput(filters, "PvPMaxHealthPct", "Max target HP %", ops.MaxHealthPct, 0, 100, function(n)
        ops.MaxHealthPct = n
    end)
    local onlyDropdown = filters:AddDropdown("PvPOnlyPlayers", {
        Text = "Only attack these players",
        Values = playerNames(),
        Multi = true,
        Searchable = true,
        Callback = function(value)
            ops.OnlyNames = setToSet(value)
            ops.Target = nil
        end,
    })
    State.Runtime.dynamicChoices(onlyDropdown, playerNames, 5)
    local skipDropdown = filters:AddDropdown("PvPSkipPlayers", {
        Text = "Never attack these players",
        Values = playerNames(),
        Multi = true,
        Searchable = true,
        Callback = function(value)
            ops.SkipNames = setToSet(value)
            ops.Target = nil
        end,
    })
    State.Runtime.dynamicChoices(skipDropdown, playerNames, 5)
    State.Runtime.infoLabel(filters, "Nothing selected in Only attack = every player that passes the filters.")

    local tools = Tab:AddGroupbox({ Side = "Right", Name = "Player Tools", IconName = "eye" })
    State.Runtime.toggle(tools, "PlayerSpectate", {
        Text = "Spectate current target",
        Default = false,
        Callback = function(v)
            State.Flags.PlayerSpectate = v
            if not v then ops.stopSpectate() end
        end,
    })
    State.Runtime.logicLoop(0.5, ops.espTick)
    State.Runtime.logicLoop(0.3, ops.spectateTick)

    local selectedPlayer
    local playerDropdown = tools:AddDropdown("PvPTeleportPlayer", {
        Text = "Player",
        Values = playerNames(),
        Multi = false,
        Searchable = true,
        Callback = function(value) selectedPlayer = value end,
    })
    State.Runtime.dynamicChoices(playerDropdown, playerNames, 5)

    local function selectedRoot()
        local player = selectedPlayer and Players:FindFirstChild(selectedPlayer)
        local char = player and player.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    State.Runtime.button(tools, {
        Text = "Go to player",
        Func = function()
            local root = selectedRoot()
            if not root then
                setStatus("Player Combat: select a player first")
                return
            end
            teleportToPosition(root.Position, 4)
            setStatus("Player Combat: went to " .. selectedPlayer)
        end,
    })
    State.Runtime.toggle(tools, "FollowPlayer", {
        Text = "Follow selected player",
        Default = false,
        Callback = function(v)
            State.Flags.FollowPlayer = v
            if not v then State.WalkOps.finish() end
        end,
    })
    State.Runtime.logicLoop(1, function()
        if not State.Flags.FollowPlayer then return end
        local root = selectedRoot()
        local _, _, myRoot = getCharacter()
        if not root or not myRoot then return end
        if (myRoot.Position - root.Position).Magnitude > 8 then
            State.HorseOps.goTo(root.CFrame * CFrame.new(0, 0, 4))
        end
    end)
    State.Runtime.button(tools, {
        Text = "Go behind player",
        Func = function()
            local root = selectedRoot()
            if not root then
                setStatus("Player Combat: select a player first")
                return
            end
            local behind = (root.CFrame * CFrame.new(0, 0, Config.FarmDistance)).Position
            teleportToPosition(behind, 1)
            setStatus("Player Combat: went behind " .. selectedPlayer)
        end,
    })
    State.Runtime.button(tools, {
        Text = "Reset kill counter",
        Func = function()
            ops.Kills = 0
            setStatus("Player Combat: kills reset")
        end,
    })

    local help = Tab:AddGroupbox({ Side = "Right", Name = "How it works", IconName = "info" })
    State.Runtime.infoLabel(help, "Player Farm works like Auto Farm, but the targets are players. The game's own protection rules decide who can be hit, so protected players are skipped automatically.")
    State.Runtime.infoLabel(help, "Friends and your party are skipped by default. Attacks can still be blocked by the server while you or the target stand in a safe zone.")
    State.Runtime.infoLabel(help, "Where you stand around the target uses the Position around enemy setting in the Farm tab. Skills follow the Auto Skills toggle in the Farm tab.")
    State.Runtime.infoLabel(help, "Auto Farm, Auto Boss and Auto Quest must be off while Player Farm runs.")
end

local function buildConfigSection(Tab)
    local library = State.Library
    if not library then return end
    local base = string.match(State.Runtime.ObsidianUrl, "^(.*/)")
    local ok, saveManager = pcall(function()
        return loadstring(game:HttpGet(base .. "addons/SaveManager.lua"))()
    end)
    if not ok or type(saveManager) ~= "table" then
        notify("Configs unavailable", "Config manager could not be downloaded: " .. tostring(saveManager), 8)
        return
    end
    local okBuild, buildError = pcall(function()
        saveManager:SetLibrary(library)
        saveManager:IgnoreThemeSettings()
        saveManager:SetIgnoreIndexes({ "MenuKeybind" })
        saveManager:SetFolder("CrypticHub/Slayers2")
        saveManager:BuildConfigSection(Tab, "folder-cog")
    end)
    if not okBuild then
        notify("Configs unavailable", "Config section failed: " .. tostring(buildError), 8)
        return
    end
    local okLoad, loadError = pcall(saveManager.LoadAutoloadConfig, saveManager)
    if not okLoad then
        notify("Config load failed", "Load on start config could not be loaded: " .. tostring(loadError), 8)
    end
end

State.SellOps = State.SellOps or { Selected = {}, Status = "Idle", Busy = false, LastRun = 0 }

State.SlotData = function()
    local okUtility, utility = pcall(require, ReplicatedStorage.CAM.Global.Utility)
    if not okUtility or type(utility) ~= "table" or type(utility.GetData) ~= "function" then return nil end
    local okData, data = pcall(utility.GetData, LocalPlayer)
    return okData and data or nil
end

State.SellOps.sellables = function()
    local mine = State.SlotData()
    local inventoryRoot = mine and mine:FindFirstChild("Inventory")
    local inventory = inventoryRoot and inventoryRoot:FindFirstChild("Inventory")
    if not inventory then return {} end
    local okItems, items = pcall(require, ReplicatedStorage.CAM.Global.Collectibles.Items)
    local okShop, shop = pcall(require, ReplicatedStorage.CAM.Global.Shop)
    if not okItems or type(items) ~= "table" then return {} end
    local forSale = okShop and type(shop) == "table" and shop.itemsforsale or {}
    local equippedIds = {}
    for _, folderName in ipairs({ "Accessories", "Toolbar" }) do
        local folder = inventoryRoot:FindFirstChild(folderName)
        for _, slot in ipairs(folder and folder:GetDescendants() or {}) do
            if slot:IsA("ValueBase") then
                local id = tonumber(slot.Value)
                if id and id > 0 then equippedIds[id] = true end
            end
        end
    end
    local owned, locked = {}, {}
    for _, child in ipairs(inventory:GetChildren()) do
        local name = child.Name
        local idValue = child:FindFirstChild("Id")
        if child:FindFirstChild("NoSave") or child:FindFirstChild("QuestGrant")
            or (idValue and equippedIds[tonumber(idValue.Value) or -1]) then
            locked[name] = true
        else
            local info = items[name]
            if type(info) == "table" and info.NoDelete ~= true and info.NoSell ~= true and info.Requirements == nil
                and info.NoSaveRequirements == nil and (info.Price ~= nil or forSale[name] ~= nil) then
                local amount = child:FindFirstChild("Amount")
                owned[name] = (owned[name] or 0) + (amount and tonumber(amount.Value) or 1)
            end
        end
    end
    for name in pairs(locked) do owned[name] = nil end
    return owned
end

State.SellOps.choices = function()
    local names = {}
    for name in pairs(State.SellOps.sellables()) do table.insert(names, name) end
    for name in pairs(State.SellOps.Selected) do
        if not table.find(names, name) then table.insert(names, name) end
    end
    table.sort(names)
    return names
end

State.SellOps.ginzo = function()
    local debree = workspace:FindFirstChild("Debree")
    local regions = debree and debree:FindFirstChild("Regions")
    local harbor = regions and regions:FindFirstChild("Mistfall Harbor")
    local stationary = harbor and harbor:FindFirstChild("StationaryNpcs")
    local ginzo = stationary and stationary:FindFirstChild("Ginzo")
    if ginzo then return ginzo:GetPivot().Position end
    return Vector3.new(273.8, 944, 528.2)
end

State.SellOps.run = function()
    local ops = State.SellOps
    if ops.Busy then return false, "Already selling" end
    local owned = ops.sellables()
    local selection, total = {}, 0
    for name in pairs(ops.Selected) do
        local count = owned[name]
        if count and count > 0 then
            selection[name] = math.min(count, 999)
            total = total + selection[name]
        end
    end
    if total == 0 then
        ops.Status = "Nothing selected to sell"
        return false, ops.Status
    end
    ops.Busy = true
    ops.LastRun = os.clock()
    local ok, message = pcall(function()
        local target = ops.ginzo()
        local _, _, root = getCharacter()
        if root and (root.Position - target).Magnitude > 14 then
            ops.Status = "Travelling to Ginzo"
            local okTravel, travelMessage = manualTeleportToPosition(target, 3, "Ginzo")
            if not okTravel then
                return "Could not reach Ginzo: " .. tostring(travelMessage)
            end
        end
        local signal = State.ShrineOps.signal("SignalFunction")
        if type(signal) ~= "table" or type(signal.ToServer) ~= "function" then
            return "Sell signal not found"
        end
        local okSell, result = pcall(signal.ToServer, "SellItems", selection)
        if okSell and typeof(result) == "table" and next(result) ~= nil then
            return string.format("Sold %d items", total)
        end
        return "Ginzo refused the sale"
    end)
    ops.Busy = false
    ops.Status = ok and tostring(message) or ("Sell failed: " .. tostring(message))
    return ok, ops.Status
end

State.SellOps.tick = function()
    local ops = State.SellOps
    if State.Flags.AutoSell ~= true or ops.Busy or State.Destroyed then return end
    if State.KickGuard.paused() or State.ManualTravelBusy or State.BreathOps.Travelling then return end
    local okSafety, unsafe = pcall(lowHPSafetyActive)
    if okSafety and unsafe then return end
    if os.clock() - ops.LastRun < Config.AutoSellInterval then return end
    local owned = ops.sellables()
    local total = 0
    for name in pairs(ops.Selected) do total = total + (owned[name] or 0) end
    if total < Config.AutoSellMinItems then
        ops.LastRun = os.clock()
        ops.Status = string.format("Waiting for items (%d/%d)", total, Config.AutoSellMinItems)
        return
    end
    task.spawn(ops.run)
end

State.SunOps = State.SunOps or { Status = "Off", SavedStyle = nil, LastEquip = 0 }

State.SunOps.isDemon = function()
    local data = State.SlotData()
    local race = data and data:FindFirstChild("Race")
    return race ~= nil and race.Value == "Demon"
end

State.SunOps.immune = function()
    local okResolver, resolver = pcall(require, ReplicatedStorage.CAM.Global.PlayerStatResolver)
    if not okResolver or type(resolver) ~= "table" then return false end
    local ok, value = pcall(resolver.GetStat, LocalPlayer, "Sun Immunity")
    return ok and value ~= nil and value ~= false and value ~= 0
end

State.SunOps.equipGear = function()
    local data = State.SlotData()
    local inventory = data and data:FindFirstChild("Inventory")
    local items = inventory and inventory:FindFirstChild("Inventory")
    local slots = inventory and inventory:FindFirstChild("Accessories")
    local statSlots = slots and slots:FindFirstChild("Stats")
    if not items or not statSlots then return false, "Inventory not loaded" end
    local okInfo, info = pcall(require, ReplicatedStorage.CAM.Global.Collectibles.Items)
    if not okInfo or type(info) ~= "table" then return false, "Item data not found" end
    local gear
    for _, item in ipairs(items:GetChildren()) do
        local itemInfo = info[item.Name]
        local id = item:FindFirstChild("Id")
        if id and type(itemInfo) == "table" and type(itemInfo.Stats) == "table" and itemInfo.Stats["Sun Immunity"] then
            gear = { Name = item.Name, Id = id.Value }
            break
        end
    end
    if not gear then return false, "No sun gear owned (Black Amigasa, straw hats, Sandogasa)" end
    local slotName
    for _, name in ipairs({ "One", "Two", "Three", "Four", "Five" }) do
        local slot = statSlots:FindFirstChild(name)
        if slot and slot.Value == gear.Id then return true, gear.Name .. " already equipped" end
        if slot and slot.Value == 0 and not slotName then slotName = name end
    end
    if not slotName then
        for _, name in ipairs({ "One", "Two", "Three", "Four", "Five" }) do
            local slot = statSlots:FindFirstChild(name)
            for _, item in ipairs(items:GetChildren()) do
                local id = item:FindFirstChild("Id")
                local itemInfo = info[item.Name]
                if slot and id and id.Value == slot.Value and type(itemInfo) == "table" and itemInfo.Category == "Head" then
                    slotName = name
                end
            end
        end
    end
    if not slotName then return false, "No free accessory slot for " .. gear.Name end
    local signal = State.ShrineOps.signal("SignalEvent")
    if type(signal) ~= "table" then return false, "Equip signal not found" end
    pcall(signal.ToServer, "AccessoryEquip", slotName, gear.Id, "Stats")
    return true, "Equipped " .. gear.Name
end

State.SunOps.tick = function()
    local ops = State.SunOps
    if State.Flags.SunProtection ~= true or not ops.isDemon() then
        if ops.SavedStyle then
            State.FarmStyle = ops.SavedStyle
            ops.SavedStyle = nil
        end
        ops.Status = State.Flags.SunProtection == true and "Not a demon" or "Off"
        return
    end
    local day = game:GetService("Lighting"):GetSunDirection().Y > 0
    if ops.immune() then
        ops.Status = "Protected by sun gear"
    elseif os.clock() - ops.LastEquip > 10 then
        ops.LastEquip = os.clock()
        local _, message = ops.equipGear()
        ops.Status = tostring(message)
    end
    local needsCover = day and not ops.immune()
    if needsCover and State.FarmStyle ~= "Under" then
        ops.SavedStyle = State.FarmStyle
        State.FarmStyle = "Under"
        ops.Status = ops.Status .. " | daytime: fighting from below"
    elseif not needsCover and ops.SavedStyle then
        State.FarmStyle = ops.SavedStyle
        ops.SavedStyle = nil
    end
end

State.BreathOps = State.BreathOps or {
    Breathing = "Water",
    Status = "Off",
    Choices = { "Water", "Flame", "Thunder", "Wind", "Stone", "Serpent", "Insect", "Sound" },
    TrainingTasks = {
        ["push ups"] = "AutoPushups", ["pushups"] = "AutoPushups",
        ["aim training"] = "AutoAimTraining", ["target shooting"] = "AutoAimTraining",
        ["meditation"] = "AutoMeditation", ["squat"] = "AutoSquat", ["squat rack"] = "AutoSquat",
        ["cup game"] = "AutoCupGame",
    },
    PickupIndex = 1,
    LastAction = 0,
}

State.BreathOps.questName = function()
    return "Ill learn " .. State.BreathOps.Breathing .. " Breathing(Lv 25)"
end

State.BreathOps.activeQuest = function(name)
    local data = State.SlotData()
    local quests = data and data:FindFirstChild("Quests")
    local holder = quests and quests:FindFirstChild("Holder")
    if not holder then return nil end
    for _, quest in ipairs(holder:GetChildren()) do
        local questString = quest:FindFirstChild("QuestString")
        local questName = (questString and questString.Value ~= "" and questString.Value) or quest.Name
        if questName == name then return quest end
    end
    return nil
end

State.BreathOps.setTraining = function(flagName)
    local ops = State.BreathOps
    if ops.TrainingFlag and ops.TrainingFlag ~= flagName then
        State.Flags[ops.TrainingFlag] = false
        pcall(State.Runtime.syncToggle, ops.TrainingFlag, false)
        if State.TrainActive == ops.TrainingFlag then pcall(State.TrainOps.stop) end
        ops.TrainingFlag = nil
    end
    if flagName and State.Flags[flagName] ~= true then
        ops.TrainingFlag = flagName
        State.Flags[flagName] = true
        local library = State.Library
        local toggle = library and library.Toggles and library.Toggles[flagName]
        if toggle then
            pcall(toggle.SetValue, toggle, true)
        else
            pcall(State.TrainOps.start, flagName)
        end
    end
end

State.BreathOps.setBoss = function(traineeName)
    local ops = State.BreathOps
    if traineeName then
        if not ops.BossSaved then
            ops.BossSaved = {
                Filter = State.BossFilter,
                Queue = table.clone(State.BossQueue or {}),
                Index = State.BossQueueIndex,
            }
        end
        if State.BossFilter ~= traineeName or #(State.BossQueue or {}) > 0 then
            State.BossQueue = {}
            State.BossFilter = traineeName
            State.BossOps.reset("Breathing quest: " .. traineeName)
        end
        if State.Flags.AutoBoss ~= true then
            ops.EnabledBoss = true
            State.Flags.AutoBoss = true
            pcall(State.Runtime.syncToggle, "AutoBoss", true)
        end
        return
    end
    if ops.BossSaved then
        State.BossFilter = ops.BossSaved.Filter or ""
        State.BossQueue = ops.BossSaved.Queue or {}
        State.BossQueueIndex = ops.BossSaved.Index or 1
        ops.BossSaved = nil
        State.BossOps.reset("Breathing quest finished")
    end
    if ops.EnabledBoss then
        ops.EnabledBoss = false
        State.Flags.AutoBoss = false
        pcall(State.Runtime.syncToggle, "AutoBoss", false)
    end
end

State.BreathOps.blocked = function()
    if State.SellOps.Busy or State.KickGuard.paused() then return "Paused (selling or kick guard)" end
    if State.Flags.AutoFarm and State.Flags.AutoFarmQuest then return "Paused: Auto Farm Quest is active" end
    return nil
end

State.BreathOps.finish = function(ops, flagName)
    State.Flags[flagName] = false
    pcall(State.Runtime.syncToggle, flagName, false)
    ops.TurnedInAt = nil
    ops.Status = "Done - quest turned in"
end

State.BreathOps.spawnTick = function(ops)
    if ops.Running then return end
    ops.Running = true
    task.spawn(function()
        pcall(ops.tick)
        ops.Running = false
    end)
end

State.BreathOps.stopHelpers = function()
    State.BreathOps.setTraining(nil)
    State.BreathOps.setBoss(nil)
end

State.BreathOps.travel = function(position, label)
    local ops = State.BreathOps
    if ops.Travelling then return end
    ops.Travelling = true
    task.spawn(function()
        pcall(manualTeleportToPosition, position, 3, label)
        ops.Travelling = false
    end)
end

State.BreathOps.tick = function()
    local ops = State.BreathOps
    if State.Flags.AutoBreathQuest ~= true or State.Destroyed then return end
    if ops.Travelling or os.clock() - ops.LastAction < 1 then return end
    ops.LastAction = os.clock()
    local blockedReason = ops.blocked()
    if blockedReason then
        ops.Status = blockedReason
        return
    end
    local name = ops.questName()
    local info = Native.Quests and Native.Quests.GetQuestInfo and Native.Quests.GetQuestInfo(name)
    if type(info) ~= "table" then
        ops.Status = "Quest data not found: " .. name
        return
    end
    local quest = ops.activeQuest(name)
    if not quest then
        ops.stopHelpers()
        if ops.TurnedInAt and os.clock() - ops.TurnedInAt < 60 then
            State.BreathOps.finish(ops, "AutoBreathQuest")
            return
        end
        local data = State.SlotData()
        local wen = data and data:FindFirstChild("Wen")
        local cost = tonumber(info.WenCostOnAccept) or 0
        if wen and wen.Value < cost then
            ops.Status = string.format("Need %d Wen to start (you have %d)", cost, wen.Value)
            return
        end
        local okAccept = QuestFarm.ensureQuest(name, info, "breathing quest", true)
        ops.Status = okAccept and ("Quest accepted: " .. name) or tostring(State.FarmQuestStatus or "Accepting quest")
        return
    end
    local tasks = quest:FindFirstChild("Tasks")
    local specs = type(info.TaskSpecs) == "table" and info.TaskSpecs or {}
    local skippedDungeon = false
    for _, taskObj in ipairs(tasks and tasks:GetChildren() or {}) do
        local value = taskObj:FindFirstChild("Value")
        local max = taskObj:FindFirstChild("Max")
        if value and max and value.Value < max.Value then
            local spec = specs[taskObj.Name] or {}
            local taskKey = lower(taskObj.Name)
            local trainingFlag = ops.TrainingTasks[taskKey]
            if spec.Type == "Pickup" and type(spec.Positions) == "table" and #spec.Positions > 0 then
                ops.setTraining(nil)
                ops.setBoss(nil)
                local index = ((ops.PickupIndex - 1) % #spec.Positions) + 1
                local position = spec.Positions[index]
                if typeof(position) == "Vector3" then
                    if distanceTo(position) > 6 then
                        ops.Status = string.format("%s: going to spot %d/%d", taskObj.Name, index, #spec.Positions)
                        ops.travel(position, taskObj.Name)
                    else
                        local prompt = nearestPrompt(10)
                        if prompt then firePrompt(prompt) end
                        ops.PickupIndex = ops.PickupIndex + 1
                        ops.Status = string.format("%s %d/%d", taskObj.Name, value.Value, max.Value)
                    end
                end
                return
            elseif trainingFlag then
                ops.setBoss(nil)
                ops.setTraining(trainingFlag)
                ops.Status = string.format("%s %d/%d (auto training)", taskObj.Name, value.Value, max.Value)
                return
            elseif spec.Type == "Dungeon" then
                skippedDungeon = skippedDungeon or taskObj.Name
            elseif string.find(taskKey, "^defeat") then
                ops.setTraining(nil)
                local trainee = taskObj.Name:gsub("^[Dd]efeat%s+the%s+", ""):gsub("^[Dd]efeat%s+", "")
                ops.setBoss(trainee)
                ops.Status = "Defeating " .. trainee
                return
            else
                skippedDungeon = skippedDungeon or taskObj.Name
            end
        end
    end
    ops.setTraining(nil)
    ops.setBoss(nil)
    if skippedDungeon then
        ops.Status = "Manual task left: " .. tostring(skippedDungeon)
        return
    end
    local giver = findNPCByName(tostring(info.OfferNpc or ""), true)
    local giverRoot = giver and modelRoot(giver)
    if not giverRoot then
        ops.Status = "Quest done - giver not found: " .. tostring(info.OfferNpc)
        return
    end
    if distanceTo(giverRoot) > 12 then
        ops.Status = "Quest done - going to " .. tostring(info.OfferNpc)
        ops.travel(giverRoot.Position, tostring(info.OfferNpc))
        return
    end
    if QuestFarm.dialogueParts() then
        QuestFarm.advanceTurnInDialogue()
    else
        local prompt = giver:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then firePrompt(prompt) end
    end
    ops.TurnedInAt = os.clock()
    ops.Status = "Quest done - turning in"
end

State.ForgeOps = State.ForgeOps or { Status = "Off", LastAction = 0, QuestName = "Ill find the forge(Lv 65)" }

State.ForgeOps.tick = function()
    local ops = State.ForgeOps
    if State.Flags.AutoForgeQuest ~= true or State.Destroyed then return end
    if State.DungeonOps.inDungeon() then
        ops.Status = "In Ouwigahara"
        return
    end
    if State.BreathOps.Travelling or os.clock() - ops.LastAction < 1 then return end
    ops.LastAction = os.clock()
    local blockedReason = State.BreathOps.blocked()
    if blockedReason then
        ops.Status = blockedReason
        return
    end
    local info = Native.Quests and Native.Quests.GetQuestInfo and Native.Quests.GetQuestInfo(ops.QuestName)
    if type(info) ~= "table" then
        ops.Status = "Quest data not found"
        return
    end
    local quest = State.BreathOps.activeQuest(ops.QuestName)
    if not quest then
        if ops.TurnedInAt and os.clock() - ops.TurnedInAt < 60 then
            State.BreathOps.finish(ops, "AutoForgeQuest")
            return
        end
        local okAccept = QuestFarm.ensureQuest(ops.QuestName, info, "forge quest", true)
        ops.Status = okAccept and "Quest accepted" or tostring(State.FarmQuestStatus or "Accepting quest (needs Lv 65)")
        return
    end
    local tasks = quest:FindFirstChild("Tasks")
    local pending
    for _, taskObj in ipairs(tasks and tasks:GetChildren() or {}) do
        local value = taskObj:FindFirstChild("Value")
        local max = taskObj:FindFirstChild("Max")
        if value and max and value.Value < max.Value then pending = taskObj break end
    end
    if pending then
        local marker = type(info.Markers) == "table" and info.Markers[pending.Name]
        local position = marker and marker.Position
        if typeof(position) ~= "Vector3" then
            ops.Status = "No marker for " .. pending.Name
            return
        end
        if State.Flags.AutoDungeon then
            ops.Status = "Entering via Auto Dungeon"
            return
        end
        State.DungeonOps.tryEnter(ops)
        return
    end
    local giver = findNPCByName(tostring(info.OfferNpc or ""), true)
    local giverRoot = giver and modelRoot(giver)
    if not giverRoot then
        ops.Status = "Quest done - giver not found"
        return
    end
    if distanceTo(giverRoot) > 12 then
        ops.Status = "Quest done - going to " .. tostring(info.OfferNpc)
        State.BreathOps.travel(giverRoot.Position, tostring(info.OfferNpc))
        return
    end
    if QuestFarm.dialogueParts() then
        QuestFarm.advanceTurnInDialogue()
    else
        local prompt = giver:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then firePrompt(prompt) end
    end
    ops.TurnedInAt = os.clock()
    ops.Status = "Quest done - turning in"
end

State.DungeonOps = State.DungeonOps or { Status = "Off", Mode = "Smart", LastPickAt = 0, LastReadyAt = 0, Runs = 0 }
State.DungeonOps.Picked = setmetatable({}, { __mode = "k" })

State.DungeonOps.inDungeon = function()
    return workspace:GetAttribute("MinigameKey") == "Ouwigahara"
end

State.DungeonOps.portalPrompt = function()
    local map = workspace:FindFirstChild("Map")
    local pad = map and map:FindFirstChild("OuwigaharaPromptPad")
    local prompt = pad and pad:FindFirstChildWhichIsA("ProximityPrompt", true)
    return prompt, pad
end

State.DungeonOps.portalTarget = function()
    local _, pad = State.DungeonOps.portalPrompt()
    if pad then
        local ok, pivot = pcall(pad.GetPivot, pad)
        if ok and pivot then return pivot.Position end
    end
    if game.PlaceId == Config.MainPlaceId and workspace:GetAttribute("MinigameKey") == nil and workspace:FindFirstChild("Map") then
        return Config.OuwigaharaPadFallback
    end
    return nil
end

State.DungeonOps.tryEnter = function(ops)
    local dungeon = State.DungeonOps
    local now = os.clock()
    if now < (dungeon.EnterRetryAt or 0) or now - (dungeon.LastEnterAt or 0) < 3 then return end
    local prompt, pad = dungeon.portalPrompt()
    local target = dungeon.portalTarget()
    local _, _, root = getCharacter()
    if not root then return end
    if not target then
        ops.Status = "Ouwigahara portal not found here"
        dungeon.LastEnterAt = now
        return
    end
    local flat = Vector3.new(root.Position.X - target.X, 0, root.Position.Z - target.Z).Magnitude
    if flat > 6 then
        ops.Status = "Going to the Ouwigahara portal"
        State.BreathOps.travel(target, "Ouwigahara portal")
        return
    end
    dungeon.LastEnterAt = now
    if not prompt or not prompt:IsDescendantOf(pad) then
        ops.Status = "Portal prompt not loaded yet"
        return
    end
    dungeon.EnterAttempts = (dungeon.EnterAttempts or 0) + 1
    if dungeon.EnterAttempts > 5 then
        dungeon.EnterAttempts = 0
        dungeon.EnterRetryAt = now + 30
        ops.Status = "Entering failed - retrying in 30s"
        return
    end
    State.KickGuard.allowJump(10)
    firePrompt(prompt)
    ops.Status = "Entering Ouwigahara"
end

State.DungeonOps.enterTick = function()
    local ops = State.DungeonOps
    if State.BreathOps.Travelling then return end
    local blockedReason = State.BreathOps.blocked()
    if blockedReason then
        ops.Status = blockedReason
        return
    end
    if State.Flags.AutoFarm and not ops.EnabledFarm then
        ops.Status = "Paused: turn off Auto Farm / Auto Progress to go to the dungeon"
        return
    end
    ops.tryEnter(ops)
end

State.DungeonOps.send = function(payload)
    local signal = State.ShrineOps.signal("SignalEvent")
    if type(signal) ~= "table" or type(signal.ToServer) ~= "function" then return false end
    return pcall(signal.ToServer, "OuwigaharaRequest", payload)
end

State.DungeonOps.cardScore = function(card)
    local ops = State.DungeonOps
    local kind = tostring(card:GetAttribute("Type") or "")
    local rarity = tonumber(card:GetAttribute("Rarity")) or 1
    local points = tonumber(card:GetAttribute("Points")) or 0
    if ops.Mode == "Points" then
        if kind == "Points" or kind == "Fortune" then return 1000 + points end
        if kind == "Event" and string.find(lower(tostring(card:GetAttribute("Description") or "")), "point", 1, true) then return 600 + rarity end
        if (kind == "ExtraLife" or kind == "Potion") and (tonumber(LocalPlayer:GetAttribute("Hearts")) or 3) <= 1 then return 5000 + rarity end
        return rarity
    end
    local hearts = tonumber(LocalPlayer:GetAttribute("Hearts")) or 3
    local _, hum = getCharacter()
    local hpPct = hum and hum.Health / math.max(hum.MaxHealth, 1) or 1
    if kind == "ExtraLife" or kind == "Potion" or kind == "Life" or kind == "Heart" then
        return (hearts < 3 and 1000 or 40) + rarity
    end
    if kind == "Heal" then
        return (hpPct < 0.5 and 900 or 15) + rarity
    end
    if kind == "Stat" then
        local stat = lower(tostring(card:GetAttribute("Stat") or ""))
        local weight = 120
        if string.find(stat, "damage", 1, true) or string.find(stat, "attack", 1, true) or string.find(stat, "strength", 1, true) then
            weight = 320
        elseif string.find(stat, "defen", 1, true) or string.find(stat, "health", 1, true) or string.find(stat, "resist", 1, true) or string.find(stat, "armor", 1, true) then
            weight = 280
        end
        return weight + rarity * 10
    end
    if kind == "Forge" then return 220 + rarity end
    if kind == "Points" or kind == "Fortune" then return 100 + points / 10 end
    if kind == "Event" then return -100 + rarity end
    if kind == "Weapon" or kind == "SkillSwap" or kind == "Clan" then return 5 + rarity end
    return 30 + rarity
end

State.DungeonOps.pickTick = function()
    local ops = State.DungeonOps
    local offers = LocalPlayer:FindFirstChild("OuwigaharaOffers")
    if not offers then
        ops.PickedFolder = nil
        return false
    end
    if ops.PickedFolder ~= offers then
        ops.PickedFolder = offers
        ops.Picked = setmetatable({}, { __mode = "k" })
    end
    local now = os.clock()
    if now - ops.LastPickAt < 0.9 then return true end
    local best, bestScore
    for _, card in ipairs(offers:GetChildren()) do
        local triedAt = ops.Picked[card]
        if card:GetAttribute("Picked") ~= true and (not triedAt or now - triedAt > 3) then
            local score = ops.cardScore(card)
            if not bestScore or score > bestScore then best, bestScore = card, score end
        end
    end
    if not best then
        return now - ops.LastPickAt < 3
    end
    if ops.send({ action = "Pick", id = best.Name }) then
        ops.LastPickAt = now
        ops.Picked[best] = now
        ops.Status = "Picked: " .. tostring(best:GetAttribute("Title") or best.Name)
    end
    return true
end

State.DungeonOps.readyTick = function()
    local ops = State.DungeonOps
    if LocalPlayer:GetAttribute("Readied") == true then
        ops.Status = "Ready - waiting for the run to start"
        return
    end
    local map = workspace:FindFirstChild("Map")
    local minigameMap = map and map:FindFirstChild("Minigame Map")
    local prompt = minigameMap and minigameMap:FindFirstChild("ReadyUp", true)
    if not prompt or not prompt:IsA("ProximityPrompt") then
        ops.Status = "Lobby - ready pad not found"
        return
    end
    if not prompt.Enabled then
        ops.Status = "Lobby - ready pad disabled"
        return
    end
    local holder = prompt.Parent
    local position = (holder:IsA("BasePart") and holder.Position)
        or (holder:IsA("Attachment") and holder.WorldPosition)
        or (holder:IsA("Model") and holder:GetPivot().Position)
    if not position then
        ops.Status = "Lobby - ready pad has no position"
        return
    end
    if distanceTo(position) > math.max(prompt.MaxActivationDistance - 2, 4) then
        ops.Status = "Lobby - going to the ready pad"
        teleportToPosition(position, 3)
        return
    end
    if os.clock() - ops.LastReadyAt > 2 then
        ops.LastReadyAt = os.clock()
        firePrompt(prompt)
        ops.Status = "Lobby - readying up"
    end
end

State.DungeonOps.tick = function()
    local ops = State.DungeonOps
    if State.Flags.AutoDungeon ~= true or State.Destroyed then return end
    if ops.inDungeon() then ops.EnterAttempts = 0 end
    if not ops.inDungeon() then
        if ops.EnabledFarm and State.Flags.AutoFarm then
            ops.EnabledFarm = false
            State.Flags.AutoFarm = false
            pcall(State.Runtime.syncToggle, "AutoFarm", false)
        end
        ops.enterTick()
        return
    end
    if not ops.FloorConnected then
        ops.FloorConnected = true
        local function allow() State.KickGuard.allowJump(3) end
        track(workspace:GetAttributeChangedSignal("MinigameFloor"):Connect(allow))
        track(workspace:GetAttributeChangedSignal("MinigameState"):Connect(allow))
        track(workspace:GetAttributeChangedSignal("MinigameMap"):Connect(allow))
    end
    local state = workspace:GetAttribute("MinigameState")
    if ops.pickTick() then return end
    if state == "Lobby" then
        if State.Flags.AutoFarm then
            State.Flags.AutoFarm = false
            pcall(State.Runtime.syncToggle, "AutoFarm", false)
        end
        ops.readyTick()
        return
    end
    if state == "Climbing" then
        if State.Flags.AutoFarm ~= true then
            ops.EnabledFarm = true
            State.Flags.AutoFarm = true
            pcall(State.Runtime.syncToggle, "AutoFarm", true)
        end
        State.Flags.AutoFarmQuest = false
        local breakAt = workspace:GetAttribute("MinigameWaveBreak")
        if not breakAt then
            ops.SkippedBreak = nil
        elseif State.Flags.DungeonSkipBreaks ~= false and ops.SkippedBreak ~= breakAt then
            ops.SkippedBreak = breakAt
            task.delay(1.5, function()
                if State.Destroyed or State.Flags.AutoDungeon ~= true then return end
                if workspace:GetAttribute("MinigameWaveBreak") ~= breakAt then return end
                ops.send({ action = "Skip" })
            end)
        end
        ops.Status = string.format("Floor %s | enemies %s | hearts %s | points %s",
            tostring(workspace:GetAttribute("MinigameFloor") or "?"),
            tostring(workspace:GetAttribute("MinigameEnemiesLeft") or 0),
            tostring(LocalPlayer:GetAttribute("Hearts") or "?"),
            tostring(LocalPlayer:GetAttribute("RunPoints") or 0))
        return
    end
    ops.Status = "Dungeon state: " .. tostring(state)
end

local function buildMiscTab(Tab)
    local esp = Tab:AddGroupbox({ Side = "Left", Name = "Visuals", IconName = "eye" })
    State.Runtime.toggle(esp, "NPCESP", {
        Text = "NPC ESP",
        Default = false,
        Callback = function(v)
            State.Flags.NPCESP = v
            if not v then updateESP() end
        end,
    })
    State.Runtime.toggle(esp, "MiscBossESP", {
        Text = "Boss ESP",
        Default = false,
        Callback = function(v)
            State.Flags.BossESP = v
            if not v then updateESP() end
        end,
    })
    State.Runtime.toggle(esp, "CivilianESP", {
        Text = "Civilian ESP",
        Default = false,
        Callback = function(v)
            State.Flags.CivilianESP = v
            if not v then updateESP() end
        end,
    })
    State.Runtime.toggle(esp, "ChestESP", {
        Text = "Chest ESP",
        Default = false,
        Callback = function(v)
            State.Flags.ChestESP = v
            if not v then updateESP() end
        end,
    })
    State.Runtime.toggle(esp, "FlowerESP", {
        Text = "Spider Lily ESP",
        Default = false,
        Callback = function(v)
            State.Flags.FlowerESP = v
            if not v then updateESP() end
        end,
    })
    State.Runtime.toggle(esp, "PlayerESP", {
        Text = "Player ESP (red = PvP on)",
        Default = false,
        Callback = function(v)
            State.Flags.PlayerESP = v
            if not v then State.PvPOps.clearEsp() end
        end,
    })

    local survival = Tab:AddGroupbox({ Side = "Left", Name = "Survival", IconName = "flame" })
    State.Runtime.toggle(survival, "WinterImmunity", {
        Text = "Winter Immunity",
        Default = false,
        Callback = function(v)
            State.Flags.WinterImmunity = v
            State.WinterImmunityStatus = v and "Watching for cold zones" or "Idle"
        end,
    })
    local winterInfo = State.Runtime.infoLabel(survival, "Winter Immunity: Idle")
    State.Runtime.liveLoop(1, function()
        State.Runtime.setText(winterInfo, "Winter Immunity: " .. tostring(State.WinterImmunityStatus or "Idle"))
    end)

    local dungeon = Tab:AddGroupbox({ Side = "Left", Name = "Ouwigahara Dungeon", IconName = "castle" })
    State.Runtime.toggle(dungeon, "AutoDungeon", {
        Text = "Auto Dungeon (ready, clear floors, pick cards)",
        Default = false,
        Callback = function(v)
            State.Flags.AutoDungeon = v
            if not v then
                State.DungeonOps.Status = "Off"
                if State.DungeonOps.EnabledFarm then
                    State.DungeonOps.EnabledFarm = false
                    State.Flags.AutoFarm = false
                    pcall(State.Runtime.syncToggle, "AutoFarm", false)
                end
            end
        end,
    })
    dungeon:AddDropdown("DungeonPickMode", {
        Text = "Card picks",
        Values = { "Smart", "Points" },
        Default = "Smart",
        Multi = false,
        Callback = function(value) State.DungeonOps.Mode = value == "Points" and "Points" or "Smart" end,
    })
    State.Runtime.toggle(dungeon, "DungeonSkipBreaks", {
        Text = "Skip breaks between floors",
        Default = true,
        Callback = function(v) State.Flags.DungeonSkipBreaks = v end,
    })
    local dungeonInfo = State.Runtime.infoLabel(dungeon, "Dungeon: Off")
    State.Runtime.liveLoop(1, function()
        State.Runtime.setText(dungeonInfo, "Dungeon: " .. tostring(State.DungeonOps.Status))
    end)

    local sell = Tab:AddGroupbox({ Side = "Right", Name = "Auto Sell", IconName = "coins" })
    local sellDropdown = sell:AddDropdown("SellItems", {
        Text = "Items to sell (Ginzo)",
        Values = {},
        Default = {},
        Multi = true,
        Searchable = true,
        Callback = function(value)
            local selected = {}
            for name, on in pairs(type(value) == "table" and value or {}) do
                if on then selected[name] = true end
            end
            State.SellOps.Selected = selected
        end,
    })
    State.Runtime.dynamicChoices(sellDropdown, State.SellOps.choices, 30)
    State.Runtime.toggle(sell, "AutoSell", {
        Text = "Auto Sell selected items",
        Default = false,
        Callback = function(v) State.Flags.AutoSell = v end,
    })
    State.Runtime.obsidianInput(sell, "AutoSellMinItems", {
        Text = "Sell when you have at least",
        Default = Config.AutoSellMinItems,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.AutoSellMinItems = math.clamp(math.floor(n), 1, 999) end
            State.Runtime.syncInput("AutoSellMinItems", Config.AutoSellMinItems)
        end,
    })
    State.Runtime.button(sell, {
        Text = "Sell selected now",
        Func = function()
            task.spawn(function()
                local _, message = State.SellOps.run()
                notify("Auto Sell", tostring(message), 5)
            end)
        end,
    })
    local sellStatus = State.Runtime.infoLabel(sell, "Status: Idle")
    State.Runtime.liveLoop(3, function()
        State.Runtime.setText(sellStatus, "Status: " .. tostring(State.SellOps.Status))
    end)

    local interaction = Tab:AddGroupbox({ Side = "Left", Name = "Native Actions", IconName = "hand" })
    State.Runtime.obsidianInput(interaction, "PromptRadius", {
        Text = "Prompt radius",
        Default = Config.PromptRadius,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.PromptRadius = math.clamp(n, 3, 35) end
            State.Runtime.syncInput("PromptRadius", Config.PromptRadius)
        end,
    })
    State.Runtime.toggle(interaction, "MiscAutoPrompt", {
        Text = "Auto Prompt",
        Default = false,
        Callback = function(v) State.Flags.AutoPrompt = v end,
    })
    State.Runtime.toggle(interaction, "SkipSpiderLilies", {
        Text = "Skip Spider Lilies (auto prompt ignores them)",
        Default = false,
        Callback = function(v) State.Flags.SkipSpiderLilies = v end,
    })
    State.Runtime.button(interaction, {
        Text = "Take Foxfire",
        Func = function()
            if signalToServer("FoxfireTake") then
                setStatus("FoxfireTake sent")
            else
                setStatus("FoxfireTake failed")
            end
        end,
    })
end

local function buildLootTab(Tab)
    local lilies = Tab:AddGroupbox({ Side = "Right", Name = "Spider Lily", IconName = "flower" })
    State.Runtime.toggle(lilies, "AutoLily", {
        Text = "Auto Lily Farm",
        Default = false,
        Callback = function(v) State.Flags.AutoLily = v end,
    })
    local lilyInfo = State.Runtime.infoLabel(lilies, "Lily: Off")
    State.Runtime.logicLoop(2, function()
        if State.Flags.AutoLily then State.LilyOps.tick() end
    end)
    State.Runtime.liveLoop(2, function()
        State.Runtime.setText(lilyInfo, "Lily: " .. State.LilyOps.Status)
    end)
    local chestLoot = Tab:AddGroupbox({ Side = "Left", Name = "Chest + Loot", IconName = "package-open" })
    State.Runtime.toggle(chestLoot, "AutoChestLoot", {
        Text = "Auto Chest Loot",
        Default = false,
        Callback = function(v)
            State.Flags.AutoChestLoot = v
            State.CurrentChest = nil
            State.ChestStatus = v and "Chest scanner enabled" or (State.Flags.AutoLootDrops and "Watching loot drops" or "Disabled")
            if v then
                setStatus("Chest loot enabled")
            end
        end,
    })
    State.Runtime.toggle(chestLoot, "AutoLootDrops", {
        Text = "Auto Loot Drops",
        Default = false,
        Callback = function(v)
            State.Flags.AutoLootDrops = v
            State.ChestStatus = v and "Watching loot drops" or (State.Flags.AutoChestLoot and "Chest scanner enabled" or "Disabled")
            if v then
                setStatus("Loot drop collector enabled")
            end
        end,
    })
    State.Runtime.toggle(chestLoot, "AutoSchematics", {
        Text = "Auto Schematics",
        Default = false,
        Callback = function(v)
            State.Flags.AutoSchematics = v
            State.SchematicsStatus = v and "Watching for schematics" or "Idle"
        end,
    })
    local schematicsInfo = State.Runtime.infoLabel(chestLoot, "Auto Schematics: Idle")
    State.Runtime.liveLoop(1, function()
        State.Runtime.setText(schematicsInfo, "Auto Schematics: " .. tostring(State.SchematicsStatus or "Idle"))
    end)
    State.Runtime.toggle(chestLoot, "ChestInterruptFarm", {
        Text = "Allow loot/chest route to interrupt farm",
        Default = false,
        Callback = function(v)
            State.Flags.ChestInterruptFarm = v
            if not v then
                State.ChestRouteUntil = 0
                State.ChestRoutePhase = "Idle"
            end
            setStatus(v and "Loot route may interrupt farm" or "Farm protected from loot routing")
        end,
    })
    State.Runtime.toggle(chestLoot, "IncludeLockedChests", {
        Text = "Include locked chests",
        Default = false,
        Callback = function(v)
            State.Flags.IncludeLockedChests = v
            State.ChestAttempts = setmetatable({}, { __mode = "k" })
        end,
    })
    State.Runtime.obsidianInput(chestLoot, "ChestMaxDistance", {
        Text = "Max chest distance",
        Default = Config.ChestMaxDistance,
        Numeric = true,
        Placeholder = "0 = unlimited",
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.ChestMaxDistance = math.clamp(n, 0, 10000) end
            State.Runtime.syncInput("ChestMaxDistance", Config.ChestMaxDistance)
        end,
    })
    State.Runtime.obsidianInput(chestLoot, "NearbyLootRadius", {
        Text = "Nearby loot radius",
        Default = Config.NearbyLootRadius,
        Numeric = true,
        Callback = function(text)
            local n = tonumber(text)
            if n then Config.NearbyLootRadius = math.clamp(n, 5, 250) end
            State.Runtime.syncInput("NearbyLootRadius", Config.NearbyLootRadius)
        end,
    })
    State.Runtime.obsidianInput(chestLoot, "LootWhitelist", {
        Text = "Loot whitelist",
        Default = "",
        Placeholder = "empty = all drops",
        Callback = function(text)
            State.LootWhitelist = trim(text)
            State.LootAttempts = setmetatable({}, { __mode = "k" })
        end,
    })
    State.Runtime.obsidianInput(chestLoot, "LootBlacklist", {
        Text = "Loot blacklist",
        Default = "",
        Placeholder = "item1, item2",
        Callback = function(text)
            State.LootBlacklist = trim(text)
            State.LootAttempts = setmetatable({}, { __mode = "k" })
        end,
    })
    State.Runtime.obsidianInput(chestLoot, "ChestBlacklist", {
        Text = "Chest blacklist",
        Default = "",
        Placeholder = "sealed, event...",
        Callback = function(text)
            State.ChestBlacklist = trim(text)
            State.ChestAttempts = setmetatable({}, { __mode = "k" })
        end,
    })
    local chestInfo = State.Runtime.infoLabel(chestLoot, "Chest: Idle")
    State.Runtime.button(chestLoot, {
        Text = "Loot nearest chest now",
        Func = function()
            local oldInterrupt = State.Flags.ChestInterruptFarm
            local oldAuto = State.Flags.AutoChestLoot
            State.Flags.ChestInterruptFarm = true
            State.Flags.AutoChestLoot = true
            State.LastChestScan = 0
            chestLootTick()
            State.Flags.ChestInterruptFarm = oldInterrupt
            State.Flags.AutoChestLoot = oldAuto
        end,
    })
    State.Runtime.button(chestLoot, {
        Text = "Scan chests + drops",
        Func = function()
            local chests = collectSpawnedChests()
            local drops = {}
            pcall(function() drops = CollectionService:GetTagged("LootDrop") end)
            local eligible = 0
            for _, drop in ipairs(drops) do
                local ok = lootDropEligible(drop)
                if ok then eligible = eligible + 1 end
            end
            State.ChestStatus = string.format("%d chest(s) | %d eligible drop(s)", #chests, eligible)
            setStatus(State.ChestStatus)
        end,
    })
    State.Runtime.liveLoop(0.4, function()
        local chest = State.CurrentChest
        local chestName = chest and chest.Parent and tostring(chest:GetAttribute("ChestId") or chest.Name) or "none"
        State.Runtime.setText(chestInfo, string.format(
            "Chest: %s | Route: %s\n%s | Opened: %d | Loot: %d",
            chestName,
            State.ChestRoutePhase or "Idle",
            State.ChestStatus or "Idle",
            State.ChestOpened or 0,
            State.LootCollected or 0
        ))
    end)

end

local function buildActivitiesTab(Tab)
    local blackMarketBuy = Tab:AddGroupbox({ Side = "Right", Name = "Black Market Auto Buy", IconName = "shopping-cart" })
    local blackMarketDropdown = blackMarketBuy:AddDropdown("BlackMarketItems", {
        Text = "Items to auto buy",
        Values = {},
        SelectAllButtons = true,
        Multi = true,
        Searchable = true,
        Callback = function(value)
            local selected = {}
            for name, on in pairs(value or {}) do
                if on == true then selected[name] = true end
            end
            State.BlackMarketSelected = selected
        end,
    })
    State.Runtime.dynamicChoices(blackMarketDropdown, State.GameOps.blackMarketAllNames, 60)
    State.Runtime.toggle(blackMarketBuy, "AutoBuyBlackMarket", {
        Text = "Auto Buy",
        Default = false,
        Callback = function(v)
            State.Flags.AutoBuyBlackMarket = v
            if v then
                State.BlackMarketAttempted = {}
                State.BlackMarketCycle = nil
            end
        end,
    })
    blackMarketBuy:AddSlider("BlackMarketBuyDelay", {
        Text = "Delay between buys (s)",
        Default = Config.BlackMarketBuyDelay,
        Min = 0.5,
        Max = 10,
        Rounding = 1,
        Callback = function(value)
            Config.BlackMarketBuyDelay = value
        end,
    })
    local blackMarketBuyInfo = State.Runtime.infoLabel(blackMarketBuy, "Black Market Auto Buy: Idle")
    State.Runtime.liveLoop(1, function()
        State.Runtime.setText(blackMarketBuyInfo, "Auto Buy: " .. tostring(State.BlackMarketStatus or "Idle"))
    end)

    local spins = Tab:AddGroupbox({ Side = "Left", Name = "Clan Spins", IconName = "dices" })
    local spinInfo = State.Runtime.infoLabel(spins, "Clan: loading...")
    local clanDropdown = spins:AddDropdown("SpinTargetClans", {
        Text = "Stop on clan",
        Values = {},
        Multi = true,
        Searchable = true,
        Callback = function(value)
            local picked = {}
            for name, on in pairs(value or {}) do
                if on == true then table.insert(picked, name) end
            end
            table.sort(picked)
            State.SpinTargetClans = table.concat(picked, ", ")
        end,
    })
    State.Runtime.dynamicChoices(clanDropdown, function()
        local names = {}
        local list = Native.Clans and Native.Clans.Clans
        if type(list) == "table" then
            for name in pairs(list) do
                if type(name) == "string" and not string.find(lower(name), "^test") then
                    table.insert(names, name)
                end
            end
        end
        table.sort(names)
        return names
    end, 30)
    spins:AddDropdown("SpinStopRarity", {
        Text = "Stop rarity",
        Values = {"Common", "Uncommon", "Rare", "Legendary", "Mythic", "Supreme"},
        Default = "Legendary",
        Multi = false,
        Callback = function(value)
            State.SpinStopRarity = value or "Legendary"
        end,
    })
    State.Runtime.infoLabel(spins, "Safety: Auto Spin ALWAYS stops on Legendary or higher")
    State.Runtime.infoLabel(spins, "Backend: SignalFunction -> ClanSpin")
    State.Runtime.button(spins, {
        Text = "Spin Clan Once (direct)",
        Func = function()
            State.SpinOps.spinClanOnce()
            setStatus(State.SpinStatus)
        end,
    })
    State.Runtime.toggle(spins, "AutoClanSpin", {
        Text = "Auto Clan Spin",
        Default = false,
        Callback = function(v)
            State.Flags.AutoClanSpin = v
            State.SpinLastAction = 0
            State.SpinStatus = v and "Auto Clan Spin enabled" or "Auto Clan Spin disabled"
            setStatus(State.SpinStatus)
        end,
    })
    State.Runtime.liveLoop(0.5, function()
        local clan = State.SpinOps.currentClan()
        local rarity = State.SpinOps.currentClanRarity(clan)
        local balance = State.SpinOps.spinBalance()
        State.Runtime.setText(spinInfo, string.format(
            "Clan: %s | Rarity: %s\nSpins: %s | Cost: %d | Session: %d\n%s",
            tostring(clan),
            tostring(rarity),
            balance ~= nil and tostring(balance) or "?",
            State.SpinOps.clanSpinCost(),
            State.SpinSessionCount or 0,
            State.SpinStatus or "Idle"
        ))
    end)

    local fishing = Tab:AddGroupbox({ Side = "Right", Name = "Fishing", IconName = "fish" })
    local fishingInfo = State.Runtime.infoLabel(fishing, "Fishing: Idle")
    State.Runtime.button(fishing, {
        Text = "Equip best Fishing Rod",
        Func = function()
            local ok,message=State.GameOps.fishingEquipRod()
            State.FishingStatus=ok and ("Equipped: "..tostring(message)) or message
            setStatus(State.FishingStatus)
        end,
    })
    State.Runtime.button(fishing, {
        Text = "Cast / Reel",
        Func = function()
            State.GameOps.verifiedActivateFishingRod()
            setStatus(State.FishingStatus)
        end,
    })
    State.Runtime.toggle(fishing, "AutoFishing", {
        Text = "Auto Fish (cast, reel, collect)",
        Default = false,
        Callback = function(v)
            State.Flags.AutoFishing=v
            State.LastFishingCheck=0
            State.FishingCastAt=0
            State.FishingCatchWaitUntil=0
            State.FishingStatus=v and "Auto Fish started - stand near the water" or "Auto Fish disabled"
            if not v then State.GameOps.fishingRestoreSlot() end
            setStatus(State.FishingStatus)
        end,
    })
    State.Runtime.button(fishing, {
        Text = "Get Fishing Permit (auto quest)",
        Func = function()
            if State.GameOps.permitStart() then
                setStatus("Fishing Permit quest started")
            else
                setStatus("Fishing Permit quest already running")
            end
        end,
    })
    State.Runtime.button(fishing, {
        Text = "Go Dock Master",
        Func = function()
            local ok,msg=State.GameOps.verifiedNpcAction("Dock Master")
            setStatus(ok and msg or ("Fishing: "..msg))
        end,
    })
    State.Runtime.liveLoop(0.45, function()
        State.Runtime.setText(fishingInfo, "Fishing: "..tostring(State.FishingStatus).." | Bite="..(State.GameOps.verifiedFishingBite() and "YES" or "NO"))
    end)
    local rodSelected = State.GameOps.RodNames[1]
    local rodInfo = State.Runtime.infoLabel(fishing, "Rod: " .. rodSelected)
    local function refreshRodInfo()
        local owned = State.GameOps.rodOwned(rodSelected) and "OWNED" or "not owned"
        State.Runtime.setText(rodInfo, string.format("%s (%s)\n%s", rodSelected, owned, State.GameOps.rodPriceText(rodSelected)))
    end
    fishing:AddDropdown("FishingRodSelect", {
        Text = "Rod shop",
        Values = State.GameOps.RodNames,
        Default = 1,
        Multi = false,
        Searchable = true,
        Callback = function(value)
            rodSelected = value or State.GameOps.RodNames[1]
            refreshRodInfo()
        end,
    })
    State.Runtime.button(fishing, {
        Text = "Go to selected rod seller",
        Func = function()
            local ok, message = State.GameOps.rodGoToSeller(rodSelected)
            setStatus(ok and message or ("Rod seller: " .. tostring(message)))
        end,
    })
    State.Runtime.button(fishing, {
        Text = "Buy selected rod",
        Func = function()
            if not State.GameOps.rodBuyAsync(rodSelected) then
                setStatus("Rod shop is busy")
            end
        end,
    })
    State.Runtime.liveLoop(1.5, refreshRodInfo)

    local crafting = Tab:AddGroupbox({ Side = "Left", Name = "Crafting / Alchemy", IconName = "hammer" })
    local craftingInfo = State.Runtime.infoLabel(crafting, "Crafting: Types.Crafting linked")
    State.Runtime.button(crafting, {
        Text = "Open Blacksmith Togane",
        Func = function()
            local ok,msg=State.GameOps.verifiedNpcAction("Blacksmith Togane")
            setStatus(ok and msg or ("Crafting: "..msg))
        end,
    })
    State.Runtime.button(crafting, {
        Text = "Open Alchemist Meku",
        Func = function()
            local ok,msg=State.GameOps.verifiedNpcAction("Alchemist Meku")
            setStatus(ok and msg or ("Alchemy: "..msg))
        end,
    })
    State.Runtime.button(crafting, {
        Text = "Print Crafting recipes",
        Func = function()
            local names=State.GameOps.verifiedCraftingRecipes()
            if #names==0 then
                State.Runtime.setText(craftingInfo, "Crafting: no readable recipe table")
                setStatus("Crafting recipes unavailable")
            else
                State.Runtime.setText(craftingInfo, string.format("Crafting: %d entries",#names))
                setStatus(string.format("%d crafting entries printed",#names))
            end
        end,
    })

    local muzan = Tab:AddGroupbox({ Side = "Right", Name = "Muzan", IconName = "moon" })
    local muzanInfo = State.Runtime.infoLabel(muzan, "Muzan: Unknown")
    State.Runtime.button(muzan, {
        Text = "Refresh Muzan status",
        Func = function()
            State.MuzanStatus=State.GameOps.verifiedMuzanStatus()
            State.Runtime.setText(muzanInfo, State.MuzanStatus)
            setStatus(State.MuzanStatus)
        end,
    })
    State.Runtime.button(muzan, {
        Text = "Go to / interact Muzan",
        Func = function()
            local ok,msg=State.GameOps.verifiedNpcAction("Muzan")
            State.MuzanStatus=State.GameOps.verifiedMuzanStatus()
            State.Runtime.setText(muzanInfo, State.MuzanStatus)
            setStatus(ok and msg or ("Muzan: "..msg))
        end,
    })
    State.Runtime.button(muzan, {
        Text = "Go to Muzan's Lair",
        Func = function()
            local ok,msg=State.GameOps.verifiedTeleportActivity("Muzan's Lair")
            State.MuzanStatus=State.GameOps.verifiedMuzanStatus()
            State.Runtime.setText(muzanInfo, State.MuzanStatus)
            setStatus(ok and msg or ("Muzan: "..msg))
        end,
    })
    State.Runtime.liveLoop(10, function()
        local flag=State.GameOps.verifiedMuzanFlag()
        State.Runtime.setText(muzanInfo, string.format(
            "MuzanIsHere123=%s | press Refresh for NPC/Boss",
            flag==nil and "?" or tostring(flag)
        ))
    end)
end

State.ServerOps = State.ServerOps or {}

State.ServerOps.modeNames = {
    "Lowest players",
    "Most players (not full)",
    "Random",
    "Best ping",
    "Best FPS",
    "Half full",
    "Almost empty (1-3 players)",
    "Almost full (80%+)",
}

State.ServerOps.httpJson = function(url)
    local body
    if type(request) == "function" then
        local ok, response = pcall(request, {Url = url, Method = "GET"})
        if ok and type(response) == "table" then
            if response.StatusCode == 429 then return nil, "rate limited" end
            if response.StatusCode == 200 then body = response.Body end
        end
    end
    if not body then
        local ok, result = pcall(game.HttpGet, game, url)
        if ok then body = result end
    end
    if type(body) ~= "string" then return nil, "request failed" end
    local ok, decoded = pcall(HttpService.JSONDecode, HttpService, body)
    if not ok then return nil, "bad response" end
    return decoded
end

State.ServerOps.fetch = function(sortOrder, pageLimit)
    local cached = State.ServerCache[sortOrder]
    local raw = cached and os.clock() - cached.At < 45 and cached.Servers or nil
    if not raw then
        raw = {}
        local cursor
        for _ = 1, pageLimit or 3 do
            local url = string.format(
                "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&excludeFullGames=true&limit=100",
                game.PlaceId, sortOrder
            )
            if cursor then url = url .. "&cursor=" .. HttpService:UrlEncode(cursor) end
            local data, reason = State.ServerOps.httpJson(url)
            if not data and reason == "rate limited" then
                task.wait(3)
                data, reason = State.ServerOps.httpJson(url)
            end
            if not data then
                if #raw == 0 then return nil, reason end
                break
            end
            for _, server in ipairs(data.data or {}) do
                table.insert(raw, server)
            end
            cursor = data.nextPageCursor
            if not cursor then break end
            task.wait(0.4)
        end
        State.ServerCache[sortOrder] = {At = os.clock(), Servers = raw}
    end

    local servers = {}
    for _, server in ipairs(raw) do
        local playing = tonumber(server.playing) or 0
        local maxPlayers = tonumber(server.maxPlayers) or 0
        if server.id ~= game.JobId and playing < maxPlayers and playing >= 1
            and not State.ServerFailed[server.id] then
            table.insert(servers, server)
        end
    end
    return servers
end

State.ServerOps.pickBy = function(servers, better)
    local best
    for _, server in ipairs(servers) do
        if not best or better(server, best) then best = server end
    end
    return best
end

State.ServerOps.choose = function(mode)
    local descending = mode == "Most players (not full)" or mode == "Almost full (80%+)"
    local servers, reason = State.ServerOps.fetch(descending and "Desc" or "Asc", 3)
    if not servers and descending then
        servers, reason = State.ServerOps.fetch("Asc", 3)
    end
    if not servers then return nil, reason end
    if #servers == 0 then return nil, "no free server found" end

    local function randomFrom(list)
        return list[math.random(1, #list)]
    end
    local function filtered(check)
        local out = {}
        for _, server in ipairs(servers) do
            if check(server) then table.insert(out, server) end
        end
        return out
    end

    if mode == "Lowest players" then
        return State.ServerOps.pickBy(servers, function(a, b) return a.playing < b.playing end)
    elseif mode == "Most players (not full)" then
        return State.ServerOps.pickBy(servers, function(a, b) return a.playing > b.playing end)
    elseif mode == "Best ping" then
        local withPing = filtered(function(s) return tonumber(s.ping) ~= nil end)
        if #withPing == 0 then return randomFrom(servers) end
        return State.ServerOps.pickBy(withPing, function(a, b) return a.ping < b.ping end)
    elseif mode == "Best FPS" then
        local withFps = filtered(function(s) return tonumber(s.fps) ~= nil end)
        if #withFps == 0 then return randomFrom(servers) end
        return State.ServerOps.pickBy(withFps, function(a, b) return a.fps > b.fps end)
    elseif mode == "Half full" then
        return State.ServerOps.pickBy(servers, function(a, b)
            return math.abs(a.playing - a.maxPlayers / 2) < math.abs(b.playing - b.maxPlayers / 2)
        end)
    elseif mode == "Almost empty (1-3 players)" then
        local small = filtered(function(s) return s.playing <= 3 end)
        if #small > 0 then return randomFrom(small) end
        return State.ServerOps.pickBy(servers, function(a, b) return a.playing < b.playing end)
    elseif mode == "Almost full (80%+)" then
        local crowded = filtered(function(s) return s.playing >= s.maxPlayers * 0.8 end)
        if #crowded > 0 then return randomFrom(crowded) end
        return State.ServerOps.pickBy(servers, function(a, b) return a.playing > b.playing end)
    end
    return randomFrom(servers)
end

State.ServerOps.teleportTo = function(jobId, allowFallback)
    if Native.SignalFunction and type(Native.SignalFunction.ToServer) == "function" then
        local ok, accepted, reason = pcall(Native.SignalFunction.ToServer, "TeleportServer", {
            placeId = game.PlaceId,
            jobId = jobId,
            allowFallback = allowFallback == true,
        })
        if ok and accepted == true then return true end
        return false, reason or (ok and "rejected by server" or accepted)
    end
    local ok, err = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, jobId, LocalPlayer)
    return ok, err
end

State.ServerOps.hop = function(mode)
    if State.ServerBusy then return end
    State.ServerBusy = true
    task.spawn(function()
        for attempt = 1, 3 do
            State.ServerStatus = string.format("Searching servers (%s)...", mode)
            local server, reason = State.ServerOps.choose(mode)
            if not server then
                State.ServerStatus = "Hop failed: " .. tostring(reason)
                break
            end
            State.ServerStatus = string.format("Joining %d/%d players | ping %s", server.playing, server.maxPlayers, tostring(server.ping or "?"))
            State.ServerFailed[server.id] = true
            local ok, err = State.ServerOps.teleportTo(server.id)
            if ok then
                task.wait(8)
            else
                State.ServerStatus = "Teleport failed: " .. tostring(err)
                task.wait(1)
            end
        end
        State.ServerBusy = falses
    end)
end

State.ServerOps.rejoin = function()
    if State.ServerBusy then return end
    State.ServerBusy = true
    State.ServerStatus = "Rejoining..."
    task.spawn(function()
        local alone = #Players:GetPlayers() <= 1
        local ok, err = State.ServerOps.teleportTo(not alone and game.JobId or nil, true)
        if not ok then State.ServerStatus = "Rejoin failed: " .. tostring(err) end
        task.wait(8)
        State.ServerBusy = false
    end)
end

State.ServerFailed = State.ServerFailed or {}
State.ServerCache = State.ServerCache or {}
State.ServerHopMode = State.ServerHopMode or State.ServerOps.modeNames[1]
State.ServerStatus = State.ServerStatus or "Idle"

local function buildServerTab(Tab)
    local join = Tab:AddGroupbox({ Side = "Left", Name = "Private Server / Follow", IconName = "key-round" })
    State.Runtime.obsidianInput(join, "PrivateOwner", {
        Text = "Private server owner",
        Default = "",
        Placeholder = "username",
        Callback = function(text) State.JoinOps.Owner = text end,
    })
    State.Runtime.button(join, {
        Text = "Join private server now",
        Func = function()
            local ok, message = State.JoinOps.privateServer(State.JoinOps.Owner)
            State.JoinOps.Status = message
            setStatus(message)
        end,
    })
    State.Runtime.toggle(join, "AutoJoinPrivate", {
        Text = "Auto join private server on load",
        Default = false,
        Callback = function(v)
            if v and State.JoinOps.Owner and game.PrivateServerId == "" then
                task.delay(3, function()
                    if State.Library and State.Library.Toggles.AutoJoinPrivate and State.Library.Toggles.AutoJoinPrivate.Value then
                        local _, message = State.JoinOps.privateServer(State.JoinOps.Owner)
                        setStatus(message)
                    end
                end)
            end
        end,
    })
    State.Runtime.obsidianInput(join, "FollowName", {
        Text = "Follow player (any server)",
        Default = "",
        Placeholder = "username",
        Callback = function(text) State.JoinOps.FollowName = text end,
    })
    State.Runtime.button(join, {
        Text = "Join that player's server",
        Func = function()
            local ok, message = State.JoinOps.follow(State.JoinOps.FollowName)
            setStatus(message)
        end,
    })

    local rejoinBox = Tab:AddGroupbox({ Side = "Left", Name = "Current Server", IconName = "server" })
    local serverInfo = State.Runtime.infoLabel(rejoinBox, "Server: loading...")
    State.Runtime.button(rejoinBox, {
        Text = "Rejoin same server",
        Func = function()
            State.ServerOps.rejoin()
            setStatus("Rejoining same server")
        end,
    })
    State.Runtime.button(rejoinBox, {
        Text = "Copy Job ID",
        Func = function()
            if type(setclipboard) == "function" then
                pcall(setclipboard, game.JobId)
                setStatus("Job ID copied")
            else
                setStatus("Clipboard unavailable")
            end
        end,
    })

    local hopBox = Tab:AddGroupbox({ Side = "Right", Name = "Server Hop", IconName = "shuffle" })
    hopBox:AddDropdown("ServerHopMode", {
        Text = "Hop mode",
        Values = State.ServerOps.modeNames,
        Default = 1,
        Multi = false,
        Searchable = true,
        Callback = function(value)
            State.ServerHopMode = value
        end,
    })
    State.Runtime.button(hopBox, {
        Text = "Server Hop",
        Func = function()
            State.ServerOps.hop(State.ServerHopMode)
            setStatus("Server hop: " .. tostring(State.ServerHopMode))
        end,
    })
    local hopInfo = State.Runtime.infoLabel(hopBox, "Hop: Idle")

    local jobBox = Tab:AddGroupbox({ Side = "Right", Name = "Join by Job ID", IconName = "hash" })
    State.Runtime.obsidianInput(jobBox, "ServerJobId", {
        Text = "Job ID",
        Default = "",
        Placeholder = "paste a server Job ID",
        Callback = function(text)
            State.ServerJobInput = trim(text)
        end,
    })
    State.Runtime.button(jobBox, {
        Text = "Join Job ID",
        Func = function()
            local jobId = State.ServerJobInput or ""
            if jobId == "" then
                setStatus("Enter a Job ID first")
                return
            end
            State.ServerStatus = "Joining Job ID..."
            local ok, err = State.ServerOps.teleportTo(jobId)
            if not ok then State.ServerStatus = "Join failed: " .. tostring(err) end
        end,
    })

    State.Runtime.liveLoop(10, function()
        local count = #Players:GetPlayers()
        local ping = "?"
        local okPing, pingValue = pcall(function()
            return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if okPing and pingValue then ping = string.format("%d ms", pingValue) end
        State.Runtime.setText(serverInfo, string.format(
            "Players: %d/%d | Ping: %s\nJob ID: %s",
            count, Players.MaxPlayers, ping, string.sub(game.JobId, 1, 18)
        ))
        State.Runtime.setText(hopInfo, "Hop: " .. tostring(State.ServerStatus))
    end)
end

local function buildHub()
    if State.Destroyed then
        return
    end

    local old = PlayerGui:FindFirstChild("Cryptic_Slayers2")
    if old then
        old:Destroy()
    end

    initNative()
    startNPCRegistry()

    local Library, loadError = State.Runtime.loadObsidian()
    if not Library then
        notify("Cryptic x Slayers 2", "UI failed to load: " .. tostring(loadError or "unknown error"), 10)
        warn("[Cryptic x Slayers 2] UI failed to load: " .. tostring(loadError))
        State.Runtime.destroyAll()
        return
    end
    if State.Destroyed then
        pcall(function()
            Library:Unload()
        end)
        return
    end

    State.Library = Library
    ENV.CRYPTIC_SLAYERS_2_LIBRARY = Library
    Library.ForceCheckbox = false

    local Window = Library:CreateWindow({
        Title = "Cryptic x Slayers 2",
        Footer = ".gg/XDpsSW7Ybs",
        Icon = 120217226033572,
        NotifySide = "Right",
        Center = true,
        AutoShow = true,
        UnlockMouseWhileOpen = false,
        ToggleKeybind = Enum.KeyCode.RightControl,
        Folder = "Cryptic/Slayers2",
        ConfigIgnoreIndexes = { "AutoBecomeSlayer", "AutoBecomeDemon", "QuestGiverSelect", "QuestGiverQuest" },
    })
    State.Window = Window

    Library:OnUnload(function()
        if ENV.CRYPTIC_SLAYERS_2_LIBRARY == Library then
            ENV.CRYPTIC_SLAYERS_2_LIBRARY = nil
        end
        State.Runtime.destroyAll()
    end)

    buildReadThisTab(Window:AddTab("READ THIS", "info"))
    buildFarmTab(Window:AddTab("Farm", "swords"))
    local progressTab = Window:AddTab("Progress", "trending-up")
    State.Runtime.buildProgressTab(progressTab)
    State.Runtime.buildSkillTreeGroup(progressTab)
    buildBossTab(Window:AddTab("Boss", "skull"))
    buildDungeonsTab(Window:AddTab("Dungeons", "door-open"))
    buildQuestTab(Window:AddTab("Quest", "scroll-text"))
    buildTeleportTab(Window:AddTab("Go To", "map-pin"))
    buildPlayerTab(Window:AddTab("Player", "user"))
    buildPlayerCombatTab(Window:AddTab("Player Combat", "swords"))
    buildLootTab(Window:AddTab("Loot", "package-open"))
    buildActivitiesTab(Window:AddTab("Activities", "fish"))
    local miscTab = Window:AddTab("Misc", "settings")
    buildMiscTab(miscTab)
    task.defer(buildConfigSection, miscTab)
    buildServerTab(Window:AddTab("Server", "server"))

    track(UserInputService.JumpRequest:Connect(function()
        if State.Flags.InfiniteJump then
            local _, hum = getCharacter()
            if hum then
                pcall(function()
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end)
            end
        end
    end))

    track(LocalPlayer.CharacterAdded:Connect(function()
        State.NoclipCache = {}
        State.LastNoclipRefresh = 0
        State.CurrentTarget = nil
        State.CurrentBoss = aliveModel(State.BossLock) and State.BossLock or nil
        if not State.CurrentBoss then State.BossLock = nil end
        State.LowHPPaused = false
        State.LockedQuestTarget = nil
        State.LockedQuestTask = ""
        State.QuestWatchdogSignature = ""
        State.QuestWatchdogSince = os.clock()
        State.ChestRouteUntil = 0
        State.ChestRoutePhase = "Idle"
        safeDisconnect(State.TargetDeathConn)
        State.TargetDeathConn = nil
        State.TargetDeathModel = nil
        State.SmartFarmTarget = nil
        State.SmartFarmTargetSince = 0
        State.SmartFarmHealthTarget = nil
        State.SmartFarmLastHealth = nil
        State.SmartFarmLastDamageAt = 0
        State.FarmPlanTarget = nil
        State.FarmPlanSource = nil
        State.FarmPlannerForce = true
        State.FarmPlannerLastTick = 0
        State.FarmCombatLastTick = 0
        State.FarmQuestAttackCheckAt = 0
        State.FarmQuestAttackCheckName = ""
        State.FarmQuestAttackConfirmed = false
        State.Flags.AutoClanSpin = false
        State.SpinLastAction = 0
        State.SpinStatus = "Idle"
        State.Flags.AutoFishing = false
        State.LastFishingAction = 0
        State.LastFishingCheck = 0
        State.FishingStatus = "Idle"
        State.HorseStatus = "Idle"
        State.MuzanStatus = "Unknown"
        State.LastFarmMove=0
        State.FarmMoveTarget=nil
        State.FarmMoveOffsetTarget=nil
        State.FarmMoveOffsetDir=nil
        if State.MobLockOps then State.MobLockOps.clear() end
        State.MobLockCache=setmetatable({}, {__mode="k"})
        State.MobLockAnchors=setmetatable({}, {__mode="k"})
        State.MobLockCandidates={}
        State.LastMobLockTick=0
        State.LastMobLockScan=0
        State.LastMobLockNetworkPrep=0
        State.MobLockStatus=State.Flags.BringFreeze and "Waiting for matching mob" or "Idle"
        State.BossLock=nil
        State.LastBossScan = 0
        State.DemonTransformTriggeredAt = 0
        requestNPCRegistryScan(false)
        if State.Flags.Fly then
            task.delay(1, startFly)
        end
    end))

    track(LocalPlayer.Idled:Connect(function()
        if State.Flags.AntiAFK ~= true then return end
        local virtualUser = game:GetService("VirtualUser")
        pcall(function()
            virtualUser:CaptureController()
            virtualUser:ClickButton2(Vector2.new())
        end)
    end))

    track(RunService.Heartbeat:Connect(function()
        if State.Destroyed then return end

        local now=os.clock()
        if now-(State.Runtime.lastMainTick or 0)<Config.RuntimeMainInterval then return end
        State.Runtime.lastMainTick=now

        if State.Flags.BringFreeze and State.MobLockOps then
            pcall(State.MobLockOps.tick)
        end

        if aliveModel(State.FarmPlanTarget) then State.FarmNoclipUntil=now+3 end
        local farmNoclip=(State.Flags.AutoFarm or State.Flags.AutoBoss or State.Flags.AutoQuest or State.Flags.PlayerFarm)
            and State.Flags.FarmNoclip and now<(State.FarmNoclipUntil or 0)
        if State.Flags.Noclip or farmNoclip or State.WalkOps.Active or State.VoidOps.Rising or State.TweenOps.Connection then
            pcall(applyNoclip)
        elseif next(State.NoclipCache)~=nil then
            pcall(restoreNoclip)
        end

        if State.Flags.SpeedLock then
            local _,hum=getCharacter()
            if hum then hum.WalkSpeed=math.min(Config.WalkSpeed,State.SprintOps.runSpeed()) end
            State.SprintOps.sprint(true)
            State.SpeedLockActive=true
        elseif State.SpeedLockActive then
            State.SpeedLockActive=false
            State.SprintOps.sprint(false)
        end

        local okRespawn,respawning=pcall(lowHPRespawnTick)
        if okRespawn and respawning then return end
        local okSafety,paused=pcall(lowHPSafetyActive)
        if okSafety and paused then
            State.FarmProgressAt=now
            return
        end

        pcall(QuestFarm.activateSelectedTick)
        pcall(State.Runtime.autoAttackTick, now)
        pcall(State.PvPOps.tick, now)

        local active=State.Flags.AutoFarm or State.Flags.AutoBoss or State.Flags.AutoQuest
        if not active then
            State.HoverOps.release()
        end
        if State.SellOps.Busy then
            setStatus("Auto Sell: "..tostring(State.SellOps.Status))
            State.FarmProgressAt=now
            return
        end
        if State.BreathOps.Travelling or ((State.Flags.AutoBreathQuest or State.Flags.AutoForgeQuest) and State.TrainActive) then
            setStatus("Quest helper: "..tostring(State.Flags.AutoForgeQuest and State.ForgeOps.Status or State.BreathOps.Status))
            State.FarmProgressAt=now
            return
        end
        if active and State.KickGuard.paused() then
            setStatus(string.format("Kick guard: paused for %ds", math.ceil(State.KickGuard.PausedUntil-now)))
            State.FarmProgressAt=now
            return
        end
        if not active then
            State.FarmPlanTarget=nil
            State.FarmPlanSource=nil
            State.FarmProgressAt=nil
            return
        end

        if chestRouteBusy() then
            State.FarmProgressAt=now
            setStatus("Loot route: "..tostring(State.ChestRoutePhase or "active"))
            return
        end

        pcall(State.Runtime.farmReturnTick,now)

        local okPlanner,plannerErr=pcall(State.Runtime.farmPlannerTick,now)
        if not okPlanner then State.Runtime.reportFarmError(plannerErr) end

        if now-(State.FarmCombatLastTick or 0)>=Config.FarmCombatInterval then
            State.FarmCombatLastTick=now
            local okCombat,engaged=pcall(State.Runtime.farmCombatTick,now)
            if not okCombat then
                State.Runtime.reportFarmError(engaged)
            elseif engaged then
                State.FarmProgressAt=now
                return
            end
        end

        pcall(State.Runtime.farmWatchdogTick,now)

        local source=State.FarmPlanSource
        if source=="QuestPrep" and State.Flags.StrictFarmQuest==true then
            setStatus(State.FarmQuestStatus or "Preparing quest...")
            return
        end

        if State.Flags.AutoFarm and State.FarmSelectActive and not State.FarmSelectHasMobs then
            setStatus(State.FarmQuestStatus or "Waiting for an active quest...")
            return
        end

        if State.Flags.AutoFarm then
            if State.Flags.AutoFarmQuest then
                setStatus(State.FarmQuestStatus or "Preparing quest...")
                return
            end

            pcall(refreshNPCRegistry)
            local okSweep,swept=pcall(smartFarmDiscoverySweep)
            if not (okSweep and swept) then
                setStatus("Scanning NPCs ("..tostring(State.NPCRegistryCount or 0)..")...")
            end
        elseif source=="BossLoot" then
            setStatus(State.BossStatus or "Waiting for boss drops")
        elseif source=="QuestPrep" then
            setStatus(State.FarmQuestStatus or "Preparing quest...")
        else
            setStatus("Scanning targets...")
        end
    end))

    track(RunService.Heartbeat:Connect(function()
        if State.Destroyed then return end

        local now=os.clock()
        if now-(State.Runtime.lastMiscTick or 0)<Config.RuntimeMiscInterval then return end
        State.Runtime.lastMiscTick=now

        pcall(State.Runtime.cameraGuardTick,now)
        RaceOps.autoHealTick()
        chestLootTick()
        State.SpinOps.autoClanSpinTick()
        State.GameOps.verifiedAutoFishingTick()
        State.GameOps.blackMarketAutoBuyTick()
        State.GameOps.winterImmunityTick()
        State.GameOps.autoSchematicsTick()
        pcall(State.SellOps.tick)
        if State.Flags.AutoBreathQuest then State.BreathOps.spawnTick(State.BreathOps) end
        if State.Flags.AutoForgeQuest then State.BreathOps.spawnTick(State.ForgeOps) end
        pcall(State.DungeonOps.tick)
        if now-(State.SunOps.LastTick or 0)>3 then
            State.SunOps.LastTick=now
            pcall(State.SunOps.tick)
        end
        RaceOps.raceAutomationTick()

        if (State.Flags.NPCESP or State.Flags.BossESP or State.Flags.CivilianESP or State.Flags.ChestESP or State.Flags.FlowerESP) and now-State.Runtime.lastEspTick>2 then
            State.Runtime.lastEspTick=now
            updateESP()
        end

        if State.Flags.AutoPrompt and now-State.LastPrompt>0.8 then
            State.LastPrompt=now
            local prompt = nearestPrompt(Config.PromptRadius, State.Flags.SkipSpiderLilies == true)
            if prompt then
                firePrompt(prompt)
                pcall(State.QuestOps.autoAccept, prompt)
            end
        end
    end))

    local lastSupportTick = 0
    track(RunService.Heartbeat:Connect(function(dt)
        if State.Destroyed then return end
        pcall(State.KickGuard.watch, dt)
        if State.WalkOps.Active then pcall(State.WalkOps.step) end
        if State.Flags.AntiKnockback then
            local character = LocalPlayer.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local mover = root and root:FindFirstChild("combat_knockback")
            if mover then mover:Destroy() end
        end
        local now = os.clock()
        if now - lastSupportTick < 0.1 then return end
        lastSupportTick = now
        if State.Flags.InfiniteStamina or State.WalkOps.Active then
            local playerService = ReplicatedStorage:FindFirstChild("Player_Service")
            local values = playerService and playerService:FindFirstChild("Values")
            local mine = values and values:FindFirstChild(LocalPlayer.Name)
            local stamina = mine and mine:FindFirstChild("Stamina")
            if stamina and stamina.Value < stamina.MaxValue then
                stamina.Value = stamina.MaxValue
            end
        end
        if State.Flags.NoDashCooldown or State.WalkOps.Active then
            local character = LocalPlayer.Character
            local shc = character and character:FindFirstChild("SHC")
            local cooldown = shc and shc:FindFirstChild("Dash")
            if cooldown and cooldown.Value ~= 0 then
                cooldown.Value = 0
            end
        end
        State.VisualOps.tick()
        State.DefenseOps.tick()
        State.VoidOps.tick()
        State.WorldOps.tick()
        State.StuckOps.tick()
    end))

    State.Runtime.syncDescendantHook()
    pcall(State.FlagOps.watch)

    State.Flags.AutoAttack = true
    State.Flags.AntiVoid = true
    State.SpawnOps.ReturnBack = true
    State.Flags.AutoFarmQuest = false
    State.Flags.AutoQuestProgression = false
    State.Flags.AutoTurnInFarmQuest = true
    State.Flags.StrictFarmQuest = false
    State.Flags.ReplaceFarmQuest = false
    State.Flags.FarmNoclip = true
    State.Flags.QuestWatchdog = true
    State.Flags.LockQuestTarget = true
    State.Flags.AutoChestLoot = false
    State.Flags.AutoLootDrops = false
    State.Flags.ChestInterruptFarm = false
    State.Flags.IncludeLockedChests = false
    State.Flags.AutoClanSpin = false
    State.Flags.AutoFishing = false
    State.Flags.AutoBecomeSlayer = State.Flags.AutoBecomeSlayer == true
    State.Flags.AutoBecomeDemon = State.Flags.AutoBecomeDemon == true
    State.Flags.AutoBoss = false
    State.Flags.BringFreeze = false

    setStatus(State.CombatReady and "Ready | native combat linked" or "Ready | native combat not found")
end

local okStart, startError = pcall(buildHub)
if not okStart then
    warn("[Cryptic x Slayers 2] Start failed: " .. tostring(startError))
    notify("Cryptic x Slayers 2", "Script could not start: " .. tostring(startError), 15)
end
