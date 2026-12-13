if getgenv().SnipeForAnimalsCleanup then
    pcall(getgenv().SnipeForAnimalsCleanup)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local Shared = ReplicatedStorage:WaitForChild("Shared", 10)
if not Remotes or not Shared or not Shared:FindFirstChild("Herd") then
    return
end

-- the game's own modules, this way we don't have to guess prices, range or cooldowns
local Herd = require(Shared.Herd)
local Eggs = require(Shared.Eggs)
local Pets = require(Shared.Pets)
local Farm = require(Shared.Farm)
local Clock = require(Shared.Clock)
local Format = require(Shared.Format)
local Quests = require(Shared.Quests)
local GunShop = require(Shared.GunShop)
local Creatures = require(Shared.Creatures)
local ScopeReach = require(Shared.ScopeReach)
local AfkStation = require(Shared.AfkStation)
local WorldEvent = require(Shared.WorldEvent)
local AnimalIndex = require(Shared.AnimalIndex)
local FrostConfig = require(Shared.Events.FrostWeather.Config)

-- how far behind the red line we stand
-- the server still counts the shot from here and the scope doesn't open
local LINE_DISTANCE = 12
local HERD_REFRESH = 3
local MIN_COOLDOWN_TO_TRAIN = 4
local WALK_BACK_SECONDS = 1
local CRYPTIC_ICON = 105780021535198

-- every toggle and slider in the menu writes into this
local settings = {
    autoSnipe = false,
    bestTargets = true,
    autoIndex = false,
    snipeDelay = 0,
    snipeRarities = {},
    snipeAnimals = {},
    snipeMinCash = 0,
    catchNotify = false,
    notifyRarities = {},
    antiAfk = true,
    autoRejoin = false,
    trainBetween = false,
    trainCooldownOnly = true,
    trainAfterKills = 10,
    trainSeconds = 30,
    autoBoost = false,
    upgradeFarm = false,
    upgradeDummy = false,
    equipBest = false,
    equipDelay = 30,
    bestTrail = false,
    claimOffline = false,
    claimIndex = false,
    autoSell = false,
    sellEvery = 30,
    keepRarities = {
        Secret = true,
        Ancient = true,
        Divine = true,
        Ethereal = true,
        Cosmic = true,
        Eternal = true,
        Infinite = true,
        Mystery = true,
    },
    keepMutations = {},
    keepAnimals = {},
    sellBelowCash = 0,
    sellBelowSize = 0,
    buyGun = false,
    equipGun = false,
    completeQuests = false,
    claimQuests = false,
    rerollQuests = false,
    frostOres = false,
    frostTrack = false,
    yetis = false,
    golem = false,
    webhook = false,
    webhookUrl = "",
    webhookRarities = {},
    webhookMutations = {},
    webhookAnimals = {},
    webhookMinCash = 0,
    webhookMinSize = 0,
    speedEnabled = false,
    speed = 40,
    jumpEnabled = false,
    jump = 100,
}

local running = true
local connections = {}
local Window
local inventory = { Pets = {} }
local animals = {}
local indexStages = {}
local animalNames = {}
local nameByLabel = {}
local rarities = {}
local mutations = {}

local function loadGameData()
    -- some game modules only load with the same identity the game uses
    local identity = getthreadidentity()
    setthreadidentity(2)
    local ok, result = pcall(function()
        indexStages = AnimalIndex.stages()
        for _, entry in Creatures.index() do
            if AnimalIndex.hunted(entry) then
                animals[entry.name] = {
                    label = entry.shown,
                    stage = entry.stage,
                    tier = Eggs.tierOf(entry.name),
                    cash = Eggs.petCash(entry.name),
                    odds = Herd.catchOdds(entry.name),
                }
                nameByLabel[entry.shown] = entry.name
                table.insert(animalNames, entry.shown)
            end
        end
    end)
    setthreadidentity(identity)
    if not ok then
        error(result, 0)
    end

    table.sort(animalNames)
    for tier in Eggs.TierRank do
        table.insert(rarities, tier)
    end
    table.sort(rarities, function(a, b)
        return Eggs.TierRank[a] < Eggs.TierRank[b]
    end)
    for mutation in Pets.Mutations do
        table.insert(mutations, mutation)
    end
    table.sort(mutations, function(a, b)
        return Pets.Mutations[a] < Pets.Mutations[b]
    end)
end

loadGameData()

local function connect(signal, callback)
    table.insert(connections, signal:Connect(callback))
end

-- loop that stops by itself when you unload the script
local function every(seconds, step)
    task.spawn(function()
        while running do
            pcall(step)
            task.wait(type(seconds) == "function" and seconds() or seconds)
        end
    end)
end

local function getRoot()
    local character = LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local character = LocalPlayer.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function getAttribute(name)
    return LocalPlayer:GetAttribute(name) or 0
end

local function resetMovement()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed
        humanoid.UseJumpPower = StarterPlayer.CharacterUseJumpPower
        humanoid.JumpPower = StarterPlayer.CharacterJumpPower
    end
end

local function cleanup()
    running = false
    for _, connection in connections do
        connection:Disconnect()
    end
    if settings.speedEnabled or settings.jumpEnabled then
        resetMovement()
    end
    if Window and not Window.unloaded then
        pcall(Window.Unload, Window)
    end
    getgenv().SnipeForAnimalsCleanup = nil
end

getgenv().SnipeForAnimalsCleanup = cleanup

local function teleport(cframe)
    local root = getRoot()
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = cframe
    end
end

local function leaveTraining()
    if not LocalPlayer:GetAttribute("AfkTraining") then
        return
    end
    Remotes.AfkLeave:FireServer()
    local deadline = os.clock() + 2
    while LocalPlayer:GetAttribute("AfkTraining") and os.clock() < deadline do
        task.wait()
    end
end

local function getStation()
    return workspace.AfkStations:FindFirstChild(tostring(LocalPlayer.UserId))
end

-- teleport to your own dummy, the game starts training on its own
local function train()
    local station = getStation()
    local root = getRoot()
    if not station or not root or LocalPlayer:GetAttribute("AfkTraining") then
        return
    end
    if (station:GetAttribute("Level") or 0) < 1 then
        Remotes.AfkUpgrade:FireServer()
        task.wait(1)
        return
    end
    local spot = station:GetAttribute("Origin") + Vector3.new(0, 3, 0)
    -- already standing there? step out and back in, otherwise it won't trigger
    if (root.Position - spot.Position).Magnitude < 10 then
        teleport(spot + Vector3.new(0, 0, 20))
        task.wait(0.5)
    end
    teleport(spot)
    task.wait(1.5)
end

-- go to the shooting spot (only if we aren't there already)
local function standAtLine()
    local line = ScopeReach.lines()[1]
    local root = getRoot()
    if not line or not root then
        return false
    end
    local _, facing = ScopeReach.lineOf(line)
    local position = line.Position - facing * LINE_DISTANCE + Vector3.new(0, 3.5, 0)
    local offset = root.Position - position
    if math.abs(offset.Z) > 2 or math.abs(offset.X) > 35 or math.abs(offset.Y) > 8 then
        leaveTraining()
        teleport(CFrame.lookAlong(position, facing))
        task.wait(0.5)
    end
    return true
end

local function getQuestData()
    local raw = LocalPlayer:GetAttribute(Quests.Attribute)
    if type(raw) ~= "string" or raw == "" then
        return
    end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if ok and type(data) == "table" and type(data.Slots) == "table" then
        return data
    end
end

local function getOpenQuests()
    local hunting, training = {}, false
    local data = getQuestData()
    for _, quest in data and data.Slots or {} do
        if quest.Got < quest.Goal then
            if quest.Id == "Train" then
                training = true
            elseif quest.Id ~= "Earn" then
                table.insert(hunting, quest)
            end
        end
    end
    return hunting, training
end

local function getStageNumbers()
    local numbers = {}
    for _, stage in workspace.Stages:GetChildren() do
        local name = stage:GetAttribute("StageName")
        if name then
            numbers[name] = tonumber(stage.Name:match("%d+"))
        end
    end
    return numbers
end

-- would this animal count for one of your open quests?
local function helpsQuest(quests, name, stageNumbers)
    local stage = animals[name].stage
    for _, quest in quests do
        local kind = Quests.ById[quest.Id]
        if kind and (quest.Size or kind.Size or quest.Mutation or kind.Mutation) then
            return true
        end
        local ok, count = pcall(Quests.counts, quest, {
            animal = name,
            stage = stage,
            stageNumber = stageNumbers[stage],
            stageNumbers = stageNumbers,
            scale = 1,
        })
        if ok and count > 0 then
            return true
        end
    end
    return false
end

local herds = {}
local skipped = {}

local function getReachableStages()
    local edge = ScopeReach.edge(ScopeReach.zoomOf(LocalPlayer))
    local list = {}
    for _, stage in workspace.Stages:GetChildren() do
        local number = tonumber(stage.Name:match("^Stage(%d+)$"))
        local laneZ = stage:GetAttribute("LaneZ")
        if number and laneZ and ScopeReach.isOpen(stage) and (not edge or laneZ - 36 < edge) then
            table.insert(list, number)
        end
    end
    return list
end

local function refreshHerds(stages)
    local pending = 0
    for _, stage in stages do
        if not herds[stage] or os.clock() - herds[stage].time > HERD_REFRESH then
            pending += 1
            task.spawn(function()
                local ok, list = pcall(Remotes.HerdList.InvokeServer, Remotes.HerdList, stage)
                herds[stage] = { time = os.clock(), list = ok and type(list) == "table" and list or {} }
                pending -= 1
            end)
        end
    end
    local deadline = os.clock() + 3
    while pending > 0 and os.clock() < deadline do
        task.wait()
    end
end

-- checks every animal in range and picks one
-- quest animals first, then ones you don't have yet, then the most valuable
local function pickTarget(quests)
    local stages = getReachableStages()
    refreshHerds(stages)

    local unlocked = AnimalIndex.unlocked(LocalPlayer)
    local stageNumbers = getStageNumbers()
    local now = Clock.now() + 0.2
    local target, targetPriority, targetCash, targetOdds

    for _, stage in stages do
        for _, entry in herds[stage] and herds[stage].list or {} do
            local info = animals[entry.Name]
            local pose = info and not skipped[entry.Id] and Herd.pose(entry, now)
            if pose and math.abs(pose.Position.X) < Herd.LeftX and ScopeReach.canShoot(LocalPlayer, pose.Position.Z) then
                local forQuest = #quests > 0 and helpsQuest(quests, entry.Name, stageNumbers)
                local wanted = settings.autoSnipe
                    and (not next(settings.snipeRarities) or settings.snipeRarities[info.tier])
                    and (not next(settings.snipeAnimals) or settings.snipeAnimals[entry.Name])
                    and info.cash >= settings.snipeMinCash
                if forQuest or wanted then
                    local priority = (forQuest and 2 or 0) + (settings.autoIndex and not unlocked[entry.Name] and 1 or 0)
                    local cash = settings.bestTargets and info.cash or 0
                    local odds = settings.bestTargets and info.odds or 0
                    local better = not target
                        or priority > targetPriority
                        or (priority == targetPriority and (cash > targetCash or (cash == targetCash and odds > targetOdds)))
                    if better then
                        target, targetPriority, targetCash, targetOdds = entry, priority, cash, odds
                    end
                end
            end
        end
    end
    return target
end

local pendingShot
local nextShot = 0
local targetMissing = false
local pausedUntil = 0
local killsSinceTraining = 0
local status = "Idle"

-- no aiming needed, we just tell the server which animal and wait for its answer
local function shoot(entry)
    local shot = { id = entry.Id }
    pendingShot = shot
    Remotes.HerdShoot:FireServer(entry.Id, false)
    local deadline = os.clock() + 1.5
    while not shot.result and os.clock() < deadline do
        task.wait()
    end
    pendingShot = nil
    return shot.result, shot.kill
end

-- the wait after a catch, same formula the game uses (bigger animal = longer wait)
local function getCooldown(kill)
    local ok, seconds = pcall(Herd.killLockFor, false, kill.dice, kill.lucky, kill.scale, kill.mutation, kill.mystery)
    return ok and seconds + 0.3 or Herd.KillLock + 4
end

local function snipe(quests)
    if os.clock() < nextShot then
        return
    end
    local target = pickTarget(quests)
    targetMissing = not target
    if not target then
        status = "Waiting for a matching animal"
        nextShot = os.clock() + 1
        return
    end
    if not standAtLine() then
        return
    end

    status = "Sniping " .. animals[target.Name].label
    local result, kill = shoot(target)
    if result == "Caught" then
        killsSinceTraining += 1
        nextShot = os.clock() + getCooldown(kill) + settings.snipeDelay
    elseif result == "Wait" or result == "Loading" or result == "Line" then
        nextShot = os.clock() + 0.8
    elseif result == "Event" then
        nextShot = os.clock() + 5
    else
        skipped[target.Id] = true
        nextShot = os.clock() + 0.3
    end
end

local function findFrostTarget()
    for _, part in CollectionService:GetTagged("ShotTarget") do
        if part:IsA("BasePart") and part:IsDescendantOf(workspace) and ScopeReach.canShoot(LocalPlayer, part.Position.Z) then
            return part
        end
    end
end

local function shootFrostTarget(part)
    if not standAtLine() then
        return
    end
    status = "Shooting frost ore"
    Remotes.ShotTarget:FireServer(part, part.Position)
    task.wait(tonumber(part:GetAttribute("ShotGap")) or Herd.ShotCooldown)
end

local function getNextGun()
    local owned = GunShop.owned(LocalPlayer)
    local current = GunShop.best(LocalPlayer)
    local money = getAttribute("Money")
    local pick
    for id, gun in GunShop.ById do
        if
            not owned[id]
            and gun.Order > current.Order
            and gun.Price > 0
            and GunShop.price(LocalPlayer, gun) <= money
            and (not pick or gun.Order > pick.Order)
        then
            pick = gun
        end
    end
    return pick
end

-- equipping only works near the shop, so we hop over there and back
local function visitGunShop(remote, gunId)
    local pad = CollectionService:GetTagged("GunShopPad")[1]
    local root = getRoot()
    if not pad or not root then
        return
    end
    leaveTraining()
    local home = root.CFrame
    teleport(CFrame.new(pad.Position + Vector3.new(12, 4, 0)))
    task.wait(0.8)
    remote:FireServer(gunId)
    task.wait(1)
    teleport(home)
end

local nextShopVisit = 0

local function handleGuns()
    if os.clock() < nextShopVisit then
        return false
    end
    local gun = settings.buyGun and getNextGun()
    if gun then
        nextShopVisit = os.clock() + 10
        visitGunShop(Remotes.GunShopBuy, gun.Id)
        return true
    end
    local best = settings.equipGun and GunShop.best(LocalPlayer)
    if best and LocalPlayer:GetAttribute("GunId") ~= best.Id then
        nextShopVisit = os.clock() + 10
        visitGunShop(Remotes.GunShopEquip, best.Id)
        return true
    end
    return false
end

local trainUntil = 0
local autoTraining = false

-- main loop
-- only this one moves your character, so the features don't fight each other
every(0.15, function()
    if os.clock() < pausedUntil or WorldEvent.active() or not getRoot() then
        return
    end
    if handleGuns() then
        return
    end

    local frostTarget = settings.frostOres and findFrostTarget()
    if frostTarget then
        shootFrostTarget(frostTarget)
        return
    end

    if trainUntil > 0 then
        local stillHunting = settings.autoSnipe or settings.completeQuests
        if settings.trainBetween and not settings.trainCooldownOnly and stillHunting and os.clock() < trainUntil then
            status = "Training"
            train()
        else
            trainUntil = 0
            leaveTraining()
        end
        return
    end

    local quests, trainQuest = {}, false
    if settings.completeQuests then
        quests, trainQuest = getOpenQuests()
    end

    if settings.autoSnipe or #quests > 0 then
        -- "only during cooldown": train while you can't shoot and be back right on time
        local cooldownTraining = settings.trainBetween and settings.trainCooldownOnly
        if cooldownTraining then
            local remaining = nextShot - os.clock()
            local training = LocalPlayer:GetAttribute("AfkTraining")
            if remaining > (training and WALK_BACK_SECONDS or MIN_COOLDOWN_TO_TRAIN) then
                status = "Training until the next shot"
                autoTraining = true
                train()
                return
            elseif training and not targetMissing then
                standAtLine()
            end
        elseif settings.trainBetween and killsSinceTraining >= settings.trainAfterKills then
            killsSinceTraining = 0
            trainUntil = os.clock() + settings.trainSeconds
            return
        end
        snipe(quests)
        if targetMissing and (trainQuest or cooldownTraining) then
            status = "Training while waiting for a target"
            autoTraining = true
            train()
        end
    elseif trainQuest then
        status = "Training for a quest"
        autoTraining = true
        train()
    else
        status = "Idle"
        if autoTraining then
            autoTraining = false
            leaveTraining()
        end
    end
end)

every(2.55, function()
    if settings.autoBoost and LocalPlayer:GetAttribute("AfkTraining") then
        Remotes.AfkBoost:FireServer()
    end
end)

every(2, function()
    local money = getAttribute("Money")
    if settings.upgradeFarm then
        local plot = Farm.plotOf(LocalPlayer.UserId)
        local level = plot and plot:GetAttribute("Level") or 1
        local price = plot and level < (plot:GetAttribute("MaxLevel") or 1) and Farm.Prices[level + 1]
        if price and money >= price then
            Remotes.FarmUpgrade:FireServer()
            task.wait(1)
        end
    end
    if settings.upgradeDummy then
        local station = getStation()
        local nextLevel = station and AfkStation.after(station:GetAttribute("Level") or 0)
        if nextLevel and getAttribute("Money") >= nextLevel.Price then
            Remotes.AfkUpgrade:FireServer()
        end
    end
end)

local nextEquip = 0
every(1, function()
    if settings.equipBest and os.clock() >= nextEquip then
        nextEquip = os.clock() + settings.equipDelay
        Remotes.EggAction:FireServer("EquipBest")
    end
end)

every(5, function()
    if not settings.claimIndex and not settings.bestTrail then
        return
    end
    local unlocked = AnimalIndex.unlocked(LocalPlayer)
    local claimed = AnimalIndex.claimed(LocalPlayer)
    local bestStage, bestPercent
    for _, stage in indexStages do
        if AnimalIndex.Trails[stage.Name] and AnimalIndex.complete(stage, unlocked) then
            if claimed[stage.Name] then
                local percent = AnimalIndex.reward(stage).Percent
                if not bestPercent or percent > bestPercent then
                    bestStage, bestPercent = stage.Name, percent
                end
            elseif settings.claimIndex then
                Remotes.ClaimTrail:FireServer(stage.Name)
                task.wait(0.5)
            end
        end
    end
    if settings.bestTrail and bestStage and LocalPlayer:GetAttribute(AnimalIndex.EquippedAttribute) ~= bestStage then
        Remotes.EquipTrail:FireServer(bestStage)
    end
end)

local nextOfflineClaim = 0
every(1, function()
    if settings.claimOffline and os.clock() >= nextOfflineClaim then
        nextOfflineClaim = os.clock() + 60
        Remotes.OfflineEarnings:FireServer("claim")
    end
end)

-- quest rewards and free reroll
every(3, function()
    local data = getQuestData()
    if not data then
        return
    end
    if settings.claimQuests then
        local done = 0
        for _, quest in data.Slots do
            if quest.Got >= quest.Goal then
                done += 1
            end
        end
        local reward = (data.Claimed or 0) + 1
        if reward <= done and reward <= #Quests.Rewards then
            Remotes.Bounty:FireServer("Reward", reward)
        end
    end
    if settings.rerollQuests and data.FreeRoll then
        local slot, lowest
        for index, quest in data.Slots do
            local progress = quest.Got / quest.Goal
            if progress < 1 and (not lowest or progress < lowest) then
                slot, lowest = index, progress
            end
        end
        if slot then
            Remotes.Bounty:FireServer("Reroll", slot)
        end
    end
end)

-- frost event rewards
every(3, function()
    if not settings.frostTrack then
        return
    end
    local step = getAttribute("FrostClaimed") + 1
    local reward = FrostConfig.Track.Steps[step]
    if reward and getAttribute("FrostTries") >= reward.Tries then
        ReplicatedStorage.FrostWeatherRemotes.Claim:InvokeServer(step)
    end
end)

local function findYetis()
    local list = {}
    local folder = workspace:FindFirstChild("SnowGlobeLocal")
    for _, model in folder and folder:GetDescendants() or {} do
        if model:IsA("Model") and model:GetAttribute("YetiId") then
            table.insert(list, model:GetAttribute("YetiId"))
        end
    end
    return list
end

-- snow globe event, yetis first then the golem
every(0.17, function()
    local phase = ReplicatedStorage:GetAttribute("SnowGlobeState")
    if phase ~= "Waves" and phase ~= "Boss" then
        return
    end
    if settings.yetis then
        local yetis = findYetis()
        if #yetis > 0 then
            Remotes.SnowGlobeHit:FireServer("Yeti", yetis[math.random(#yetis)])
            return
        end
    end
    if settings.golem and phase == "Boss" then
        Remotes.SnowGlobeHit:FireServer("Boss", ReplicatedStorage:GetAttribute("SnowGlobeCore") == true)
    end
end)

-- all sell filters are in here. equipped and limited animals are never sold
local function shouldSell(pet)
    local info = animals[pet.Animal]
    if not info or pet.Equipped or pet.Limited then
        return false
    end
    if settings.keepRarities[info.tier] or settings.keepAnimals[pet.Animal] then
        return false
    end
    if pet.Mutation and settings.keepMutations[pet.Mutation] then
        return false
    end
    if settings.sellBelowCash > 0 and pet.Cash >= settings.sellBelowCash then
        return false
    end
    return settings.sellBelowSize <= 0 or (pet.Scale or 1) < settings.sellBelowSize
end

local selling = false

local function findPet(id)
    for _, pet in inventory.Pets do
        if pet.Id == id then
            return pet
        end
    end
end

local function sellPets(automatic)
    if selling then
        return
    end
    selling = true
    if settings.equipBest then
        Remotes.EggAction:FireServer("EquipBest")
        task.wait(1)
    end
    local ids = {}
    for _, pet in inventory.Pets do
        if shouldSell(pet) then
            table.insert(ids, pet.Id)
        end
    end
    local sold = 0
    for _, id in ids do
        if not running or (automatic and not settings.autoSell) then
            break
        end
        local pet = findPet(id)
        if pet and shouldSell(pet) then
            Remotes.EggAction:FireServer("Sell", id)
            sold += 1
            -- don't go lower, the server just ignores sells that come in too fast
            task.wait(0.35)
        end
    end
    selling = false
    return sold
end

local nextSell = 0
every(1, function()
    if settings.autoSell and os.clock() >= nextSell then
        nextSell = os.clock() + settings.sellEvery
        sellPets(true)
    end
end)

local function describeCatch(name, scale, mutation)
    local info = animals[name]
    local label = info and info.label or name
    if mutation then
        label = mutation .. " " .. label
    end
    local ok, cash = pcall(Pets.cash, { animal = name, scale = scale, mutation = mutation })
    return label, info and info.tier or "Unknown", ok and cash or 0
end

local function postWebhook(embed)
    if not settings.webhookUrl:match("^https://[%w%.%-]*discord[app]*%.com/api/webhooks/") then
        return false, "Paste a Discord webhook URL first."
    end
    local ok, response = pcall(request, {
        Url = settings.webhookUrl,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = HttpService:JSONEncode({ username = "Cryptic Hub", embeds = { embed } }),
    })
    if not ok then
        return false, tostring(response)
    end
    if response.StatusCode >= 300 then
        return false, "Discord answered with error " .. response.StatusCode
    end
    return true
end

local function passesWebhookFilter(name, tier, cash, scale, mutation)
    if next(settings.webhookRarities) and not settings.webhookRarities[tier] then
        return false
    end
    if next(settings.webhookMutations) and not settings.webhookMutations[mutation or "None"] then
        return false
    end
    if next(settings.webhookAnimals) and not settings.webhookAnimals[name] then
        return false
    end
    return cash >= settings.webhookMinCash and scale >= settings.webhookMinSize
end

local HISTORY_LIMIT = 100
local History
local caughtCount = 0
local bestCatch = "none yet"
local bestCatchCash = 0
local knownAnimals = AnimalIndex.unlocked(LocalPlayer)

local function notifyCatch(label, tier, cash, scale, odds, isNew)
    if next(settings.notifyRarities) and not settings.notifyRarities[tier] then
        return
    end
    local rarity = odds and ("%s (1 in %s)"):format(tier, Format.short(odds)) or tier
    local lines = {
        ("%s, size %s"):format(rarity, tostring(scale)),
        ("$%s per second, sells for $%s"):format(Format.short(cash), Format.short(cash * Eggs.SellSeconds)),
    }
    if isNew then
        table.insert(lines, "New in your Index!")
    end
    Window:Notify({
        title = "Caught " .. label,
        content = table.concat(lines, "\n"),
        icon = CRYPTIC_ICON,
        duration = 5,
    })
end

local function onCatch(name, scale, mutation, odds)
    local label, tier, cash = describeCatch(name, scale, mutation)
    local isNew = not knownAnimals[name]
    knownAnimals[name] = true
    caughtCount += 1
    if settings.catchNotify and Window and not Window.unloaded then
        task.spawn(notifyCatch, label, tier, cash, scale, odds, isNew)
    end
    if cash > bestCatchCash then
        bestCatchCash = cash
        bestCatch = ("%s, $%s/s"):format(label, Format.short(cash))
    end
    if History then
        History:Append(("%s  %s (%s, size %s, $%s/s)"):format(os.date("%H:%M"), label, tier, tostring(scale), Format.short(cash)))
    end
    if settings.webhook and passesWebhookFilter(name, tier, cash, scale, mutation) then
        task.spawn(postWebhook, {
            title = "Caught " .. label,
            color = 16021024,
            fields = {
                { name = "Rarity", value = tier, inline = true },
                { name = "Mutation", value = mutation or "None", inline = true },
                { name = "Size", value = tostring(scale), inline = true },
                { name = "Cash per second", value = "$" .. Format.short(cash), inline = true },
            },
            footer = { text = LocalPlayer.Name },
        })
    end
end

connect(Remotes.HerdRefused.OnClientEvent, function(id, reason)
    if pendingShot and pendingShot.id == id then
        pendingShot.result = reason
    end
end)

-- fires for everyone's catches, we only care about ours
connect(Remotes.HerdKill.OnClientEvent, function(id, userId, name, scale, mutation, mystery, _, dice, lucky, _, odds)
    local mine = userId == LocalPlayer.UserId
    scale = tonumber(scale) or 1
    mutation = type(mutation) == "string" and mutation or nil
    skipped[id] = true
    if pendingShot and pendingShot.id == id then
        pendingShot.kill = {
            scale = scale,
            mutation = mutation,
            mystery = mystery == true,
            dice = type(dice) == "table" and #dice or 0,
            lucky = lucky == true,
        }
        pendingShot.result = mine and "Caught" or "Gone"
    end
    if mine and animals[name] then
        onCatch(name, scale, mutation, tonumber(odds))
    end
end)

connect(LocalPlayer.Idled, function()
    if settings.antiAfk then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

connect(Remotes.EggState.OnClientEvent, function(state)
    if type(state) == "table" and state.Pets then
        inventory = state
    end
end)
Remotes.EggAction:FireServer("Sync")

connect(RunService.Heartbeat, function()
    local humanoid = getHumanoid()
    if not humanoid or humanoid.WalkSpeed == 0 then
        return
    end
    if settings.speedEnabled then
        humanoid.WalkSpeed = settings.speed
    end
    if settings.jumpEnabled then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = settings.jump
    end
end)

-- rayfield only takes images as icons, so we download them once and save them
local ICON_FOLDER = "Cryptic Hub/Icons"
local ICON_SVG_URL = "https://api.iconify.design/lucide/%s.svg?color=%%23ffffff&width=256&height=256"
local ICON_PNG_URL = "https://wsrv.nl/?url=%s&output=png&w=256&h=256"
local ICON_NAMES = {
    "crosshair", "sprout", "coins", "store", "snowflake", "send", "settings", "filter", "history",
    "dumbbell", "circle-arrow-up", "paw-print", "gift", "scroll-text", "globe", "user", "palette", "log-out",
    "server", "refresh-cw", "log-in",
}
local icons = {}

local function isPng(data)
    return type(data) == "string" and #data > 64 and data:sub(2, 4) == "PNG" and data:sub(-8, -5) == "IEND"
end

local function loadIcons()
    if not isfolder("Cryptic Hub") then
        makefolder("Cryptic Hub")
    end
    if not isfolder(ICON_FOLDER) then
        makefolder(ICON_FOLDER)
    end

    local pending = 0
    for _, name in ICON_NAMES do
        local path = ICON_FOLDER .. "/" .. name .. ".png"
        if isfile(path) and isPng(readfile(path)) then
            icons[name] = getcustomasset(path)
        else
            pending += 1
            task.spawn(function()
                local ok, response = pcall(request, {
                    Url = ICON_PNG_URL:format(HttpService:UrlEncode(ICON_SVG_URL:format(name))),
                    Method = "GET",
                })
                if ok and response.StatusCode == 200 and isPng(response.Body) then
                    writefile(path, response.Body)
                    icons[name] = getcustomasset(path)
                end
                pending -= 1
            end)
        end
    end

    local deadline = os.clock() + 6
    while pending > 0 and os.clock() < deadline do
        task.wait(0.05)
    end
end

pcall(loadIcons)

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()
if not running then
    return
end

local orange = ColorSequence.new(Color3.fromRGB(240, 116, 30), Color3.fromRGB(205, 76, 22))
local LODGE_THEME = {
    WindowColor = ColorSequence.new(Color3.fromRGB(14, 20, 16), Color3.fromRGB(21, 29, 23)),
    ShadowColor = Color3.fromRGB(0, 0, 0),
    SurfaceStroke = Color3.fromRGB(43, 57, 46),
    ContentColor = Color3.fromRGB(199, 211, 197),
    TitlingColor = Color3.fromRGB(242, 246, 237),
    ActionColor = Color3.fromRGB(255, 167, 92),
    TabColor = Color3.fromRGB(255, 255, 255),
    TabBackground = orange,
    ElementGradient = ColorSequence.new(Color3.fromRGB(25, 35, 28), Color3.fromRGB(21, 30, 24)),
    ElementStroke = Color3.fromRGB(40, 54, 43),
    ElementStrokeHover = Color3.fromRGB(214, 108, 40),
    AccentColor = Color3.fromRGB(243, 120, 32),
    SliderBackground = Color3.fromRGB(31, 43, 34),
    SliderProgress = orange,
    ToggleTrack = Color3.fromRGB(33, 46, 37),
    FieldBackground = Color3.fromRGB(17, 24, 19),
    DropdownHighlight = Color3.fromRGB(240, 116, 30),
    StatBackground = Color3.fromRGB(17, 24, 19),
}
local hasFont, font = pcall(Font.fromName, "Nunito")
if hasFont then
    LODGE_THEME.Font = font
end

Window = Rayfield:CreateWindow({
    name = "Cryptic x Snipe For Animals",
    subtitle = "Free Open Source - Learn, improve or build your own script",
    icon = CRYPTIC_ICON,
    theme = LODGE_THEME,
    sidebarLayout = true,
    profile = "Runtime 00:00:00",
    showName = "Cryptic Hub",
    showIcon = CRYPTIC_ICON,
    configuration = {
        autoSave = true,
        autoLoad = true,
        fileName = "Snipe For Animals",
        customFolder = "Cryptic Hub",
    },
})

-- helpers so i don't have to write the same stuff for every button
local function toggle(tab, name, key, description, onChange)
    return tab:CreateToggle({
        name = name,
        description = description,
        value = settings[key],
        flag = key,
        callback = function(value)
            settings[key] = value
            if onChange then
                onChange(value)
            end
        end,
    })
end

local function slider(tab, name, key, range, increment, suffix, description)
    return tab:CreateSlider({
        name = name,
        description = description,
        range = range,
        increment = increment,
        value = settings[key],
        suffix = suffix,
        flag = key,
        callback = function(value)
            settings[key] = value
        end,
    })
end

local function multiSelect(tab, name, key, options, placeholder, description, toValue)
    local defaults = {}
    for _, option in options do
        if settings[key][toValue and toValue[option] or option] then
            table.insert(defaults, option)
        end
    end
    return tab:CreateDropdown({
        name = name,
        description = description,
        multiSelect = true,
        options = options,
        value = defaults,
        placeholder = placeholder,
        flag = key,
        callback = function(selected)
            local set = {}
            for _, option in selected do
                set[toValue and toValue[option] or option] = true
            end
            settings[key] = set
        end,
    })
end

local function numberInput(tab, name, key, description)
    return tab:CreateInput({
        name = name,
        description = description,
        numeric = true,
        value = tostring(settings[key]),
        flag = key,
        callback = function(text)
            settings[key] = tonumber(text) or 0
        end,
    })
end

local function buildSnipeTab()
    local Tab = Window:CreateTab({ name = "Snipe", icon = icons.crosshair })

    local Status = Tab:CreateText({ name = "Status", text = "Idle" })
    local openedAt = os.clock()
    every(0.5, function()
        local perHour = math.floor(caughtCount * 3600 / math.max(os.clock() - openedAt, 60))
        local text = ("%s\nCaught this session: %d (%d per hour)\nBest catch: %s"):format(status, caughtCount, perHour, bestCatch)
        if Status.text ~= text then
            Status:Set(text)
        end
    end)

    Tab:CreateSection({ name = "Auto Snipe", icon = icons.crosshair })
    toggle(Tab, "Auto Snipe", "autoSnipe", "Keeps you behind the shooting line and catches every animal in your range")
    local priority = Tab:CreateGroup()
    toggle(priority, "Best Value First", "bestTargets")
    toggle(priority, "New Animals First", "autoIndex")
    slider(Tab, "Extra Delay After Catch", "snipeDelay", { 0, 15 }, 0.5, "s")
    toggle(Tab, "Catch Notifications", "catchNotify")
    multiSelect(Tab, "Notify For Rarities", "notifyRarities", rarities, "All rarities")

    Tab:CreateSection({ name = "Target Filter", icon = icons.filter })
    multiSelect(Tab, "Only These Rarities", "snipeRarities", rarities, "All rarities")
    multiSelect(Tab, "Only These Animals", "snipeAnimals", animalNames, "All animals", nil, nameByLabel)
    numberInput(Tab, "Minimum Cash Per Second", "snipeMinCash", "Skips animals worth less than this")

    Tab:CreateSection({ name = "Catch History", icon = icons.history })
    History = Tab:CreateConsole({ height = 150, follow = true, maxLines = HISTORY_LIMIT })
    Tab:CreateButton({
        name = "Clear History",
        callback = function()
            History:Clear()
        end,
    })
end

local function buildFarmTab()
    local Tab = Window:CreateTab({ name = "Farm", icon = icons.sprout })

    Tab:CreateSection({ name = "Training", icon = icons.dumbbell })
    toggle(Tab, "Train Between Snipes", "trainBetween", "Needs Auto Snipe")

    local timedSliders = {}
    local function lockTimedSliders(locked)
        for _, element in timedSliders do
            if locked then
                element:Lock("Turn off Only During Cooldown to use this")
            else
                element:Unlock()
                element:Set(element.value)
            end
        end
    end

    local trainOptions = Tab:CreateGroup()
    toggle(trainOptions, "Only During Cooldown", "trainCooldownOnly", nil, lockTimedSliders)
    toggle(trainOptions, "Auto Press 2x", "autoBoost")

    table.insert(timedSliders, slider(Tab, "Train After Catches", "trainAfterKills", { 1, 50 }, 1, ""))
    table.insert(timedSliders, slider(Tab, "Training Duration", "trainSeconds", { 10, 300 }, 5, "s"))
    lockTimedSliders(settings.trainCooldownOnly)

    Tab:CreateSection({ name = "Upgrades", icon = icons["circle-arrow-up"] })
    local upgrades = Tab:CreateGroup()
    toggle(upgrades, "Upgrade Farm", "upgradeFarm")
    toggle(upgrades, "Upgrade Dummy", "upgradeDummy")

    Tab:CreateSection({ name = "Pets", icon = icons["paw-print"] })
    local equip = Tab:CreateGroup()
    toggle(equip, "Equip Best Pets", "equipBest", nil, function()
        nextEquip = 0
    end)
    toggle(equip, "Equip Best Trail", "bestTrail")
    slider(Tab, "Equip Delay", "equipDelay", { 5, 300 }, 5, "s")

    Tab:CreateSection({ name = "Rewards", icon = icons.gift })
    local claims = Tab:CreateGroup()
    toggle(claims, "Offline Cash", "claimOffline")
    toggle(claims, "Index Rewards", "claimIndex")
    Tab:CreateButton({
        name = "Claim Free Chest",
        description = "The game may ask you to join its group first",
        callback = function()
            Remotes.FreeChestClaim:FireServer()
        end,
    })
end

local function buildSellTab()
    local Tab = Window:CreateTab({ name = "Sell", icon = icons.coins })

    toggle(Tab, "Auto Sell", "autoSell", "Equipped and limited animals are never sold", function()
        nextSell = os.clock() + 3
    end)
    slider(Tab, "Sell Every", "sellEvery", { 5, 300 }, 5, "s")
    Tab:CreateButton({
        name = "Sell Now",
        callback = function()
            local count = sellPets()
            local title = "Already selling"
            if count then
                title = count == 1 and "Sold 1 animal" or ("Sold %d animals"):format(count)
            end
            Window:Toast({ title = title, icon = icons.coins })
        end,
    })

    Tab:CreateSection({ name = "Never Sell", icon = icons.filter })
    multiSelect(Tab, "Keep Rarities", "keepRarities", rarities, "None")
    multiSelect(Tab, "Keep Mutations", "keepMutations", mutations, "None")
    multiSelect(Tab, "Keep Animals", "keepAnimals", animalNames, "None", nil, nameByLabel)

    Tab:CreateSection({ name = "Only Sell Weak Ones", icon = icons.filter })
    numberInput(Tab, "Sell Below Cash Per Second", "sellBelowCash")
    numberInput(Tab, "Sell Below Size", "sellBelowSize", "Set either one to 0 to turn it off")
end

local function buildShopTab()
    local Tab = Window:CreateTab({ name = "Shop & Quests", icon = icons.store })

    Tab:CreateSection({ name = "Guns", icon = icons.store })
    local guns = Tab:CreateGroup()
    toggle(guns, "Auto Buy Gun", "buyGun")
    toggle(guns, "Equip Best Gun", "equipGun")

    Tab:CreateSection({ name = "Quests", icon = icons["scroll-text"] })
    toggle(Tab, "Auto Complete Quests", "completeQuests", "Hunts or trains whatever your open quests ask for")
    local questExtras = Tab:CreateGroup()
    toggle(questExtras, "Claim Rewards", "claimQuests")
    toggle(questExtras, "Free Reroll", "rerollQuests")
end

local function buildEventsTab()
    local Tab = Window:CreateTab({ name = "Events", icon = icons.snowflake })

    Tab:CreateSection({ name = "Frost", icon = icons.snowflake })
    local frost = Tab:CreateGroup()
    toggle(frost, "Shoot Frost Ores", "frostOres")
    toggle(frost, "Claim Frost Track", "frostTrack")

    Tab:CreateSection({ name = "Snow Globe", icon = icons.globe })
    local globe = Tab:CreateGroup()
    toggle(globe, "Auto Yetis", "yetis")
    toggle(globe, "Auto Golem", "golem")
end

local function buildWebhookTab()
    local Tab = Window:CreateTab({ name = "Webhook", icon = icons.send })

    toggle(Tab, "Animal Notifications", "webhook", "Sends a Discord message for every catch that passes the filters")
    local UrlInput = Tab:CreateInput({
        name = "Webhook URL",
        placeholder = "https://discord.com/api/webhooks/...",
        value = "",
        flag = "webhookUrl",
        callback = function(text)
            settings.webhookUrl = text:match("^%s*(.-)%s*$")
        end,
    })
    local actions = Tab:CreateGroup()
    actions:CreateButton({
        name = "Paste URL",
        callback = function()
            local ok, text = pcall(getclipboard)
            if ok and type(text) == "string" and text ~= "" then
                UrlInput:Set(text)
            else
                Window:Notify({ title = "Clipboard", content = "Could not read the clipboard, paste the URL by hand." })
            end
        end,
    })
    actions:CreateButton({
        name = "Send Test Message",
        callback = function()
            local sent, reason = postWebhook({ title = "Webhook works", description = "Catches will show up here.", color = 16021024 })
            Window:Notify({ title = sent and "Test message sent" or "Webhook failed", content = reason or "Check your Discord channel." })
        end,
    })

    Tab:CreateSection({ name = "Filters", icon = icons.filter })
    multiSelect(Tab, "Rarities", "webhookRarities", rarities, "All rarities")
    multiSelect(Tab, "Mutations", "webhookMutations", { "None", table.unpack(mutations) }, "All mutations")
    multiSelect(Tab, "Animals", "webhookAnimals", animalNames, "All animals", nil, nameByLabel)
    numberInput(Tab, "Minimum Cash Per Second", "webhookMinCash")
    numberInput(Tab, "Minimum Size", "webhookMinSize")
end

local function buildServerTab()
    local Tab = Window:CreateTab({ name = "Server", icon = icons.server })

    local function toast(title, subtitle)
        Window:Toast({ title = title, subtitle = subtitle, icon = icons.server })
    end

    local function copy(text, what)
        toast(pcall(setclipboard, text) and what .. " copied" or "Could not copy")
    end

    local function fetchServers(sortOrder)
        local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100&excludeFullGames=true")
            :format(game.PlaceId, sortOrder)
        local ok, response = pcall(request, { Url = url, Method = "GET" })
        if not ok then
            return nil, tostring(response)
        end
        if response.StatusCode == 429 then
            return nil, "Try again in a minute"
        end
        if response.StatusCode ~= 200 then
            return nil, "Roblox answered with error " .. response.StatusCode
        end
        local decoded, body = pcall(HttpService.JSONDecode, HttpService, response.Body)
        if not decoded or type(body.data) ~= "table" then
            return nil, "The server list could not be read."
        end
        local servers = {}
        for _, server in body.data do
            if server.id ~= game.JobId and server.playing and server.playing < server.maxPlayers then
                table.insert(servers, server)
            end
        end
        if #servers == 0 then
            return nil, "No free server found"
        end
        return servers
    end

    local function joinServer(jobId)
        local ok, reason = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, jobId, LocalPlayer)
        if not ok then
            toast("Could not join", tostring(reason))
        end
    end

    local function joinNewServer()
        local ok, reason = pcall(TeleportService.Teleport, TeleportService, game.PlaceId, LocalPlayer)
        if not ok then
            toast("Could not join", tostring(reason))
        end
    end

    local function rejoin()
        if #Players:GetPlayers() <= 1 then
            joinNewServer()
        else
            joinServer(game.JobId)
        end
    end

    local function hop(sortOrder, pick)
        local servers, reason = fetchServers(sortOrder)
        if not servers then
            toast("Server hop failed", reason)
            return
        end
        joinServer(pick(servers).id)
    end

    local Info = Tab:CreateText({ name = "This Server", text = "Loading" })
    every(2, function()
        local age = math.floor(workspace.DistributedGameTime)
        Info:Set(("Players: %d of %d\nPing: %d ms\nOnline for %dh %02dm\nJob ID: %s"):format(
            #Players:GetPlayers(),
            Players.MaxPlayers,
            math.floor(LocalPlayer:GetNetworkPing() * 1000),
            age // 3600,
            age // 60 % 60,
            game.JobId
        ))
    end)

    local copies = Tab:CreateGroup()
    copies:CreateButton({
        name = "Copy Job ID",
        callback = function()
            copy(game.JobId, "Job ID")
        end,
    })
    copies:CreateButton({
        name = "Copy Join Script",
        callback = function()
            local code = 'game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game:GetService("Players").LocalPlayer)'
            copy(code:format(game.PlaceId, game.JobId), "Join script")
        end,
    })

    Tab:CreateSection({ name = "Switch Server", icon = icons["refresh-cw"] })
    local switches = Tab:CreateGroup()
    switches:CreateButton({
        name = "Rejoin",
        callback = rejoin,
    })
    switches:CreateButton({
        name = "Server Hop",
        callback = function()
            hop("Desc", function(servers)
                return servers[math.random(#servers)]
            end)
        end,
    })
    switches:CreateButton({
        name = "Smallest Server",
        callback = function()
            hop("Asc", function(servers)
                local smallest = servers[1]
                for _, server in servers do
                    if server.playing < smallest.playing then
                        smallest = server
                    end
                end
                return smallest
            end)
        end,
    })
    toggle(Tab, "Auto Rejoin", "autoRejoin", "Joins the game again when you get kicked or lose connection")

    Tab:CreateSection({ name = "Join By Job ID", icon = icons["log-in"] })
    local targetJobId = ""
    Tab:CreateInput({
        name = "Job ID",
        placeholder = "Paste a Job ID or join script",
        forgetState = true,
        callback = function(text)
            targetJobId = text:match("%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x") or ""
        end,
    })
    Tab:CreateButton({
        name = "Join Job ID",
        callback = function()
            if targetJobId == "" then
                toast("Paste a Job ID first")
                return
            end
            joinServer(targetJobId)
        end,
    })

    connect(TeleportService.TeleportInitFailed, function(player, result, message)
        if player == LocalPlayer then
            toast("Teleport failed", message ~= "" and message or result.Name)
        end
    end)

    -- got kicked? keep trying to join again
    local rejoining = false
    connect(GuiService.ErrorMessageChanged, function(message)
        if not settings.autoRejoin or rejoining or message == "" or GuiService:GetErrorCode().Name:find("Teleport") then
            return
        end
        rejoining = true
        while running and settings.autoRejoin do
            task.wait(5)
            if not running or not settings.autoRejoin then
                break
            end
            joinNewServer()
            task.wait(15)
        end
        rejoining = false
    end)
end

local function buildSettingsTab()
    local Tab = Window:CreateTab({ name = "Settings", icon = icons.settings })

    Tab:CreateSection({ name = "Player", icon = icons.user })
    toggle(Tab, "Anti AFK", "antiAfk", "Stops Roblox from kicking you after 20 minutes without input")
    toggle(Tab, "Speed Boost", "speedEnabled", nil, function(value)
        if not value then
            resetMovement()
        end
    end)
    slider(Tab, "Walk Speed", "speed", { 16, 150 }, 1, "")
    toggle(Tab, "High Jump", "jumpEnabled", nil, function(value)
        if not value then
            resetMovement()
        end
    end)
    slider(Tab, "Jump Power", "jump", { 50, 250 }, 5, "")
    Tab:CreateButton({
        name = "Teleport To Spawn",
        callback = function()
            local spawnPoint = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
            if spawnPoint then
                pausedUntil = os.clock() + 8
                leaveTraining()
                teleport(spawnPoint.CFrame + Vector3.new(0, 4, 0))
            end
        end,
    })

    Tab:CreateSection({ name = "Interface", icon = icons.palette })
    local currentTheme = "Hunting Lodge"
    Tab:CreateDropdown({
        name = "Theme",
        options = { "Hunting Lodge", "Default", "Cobalt", "Ember", "Amethyst", "Frost", "Rose" },
        value = currentTheme,
        flag = "theme",
        callback = function(selected)
            local choice = type(selected) == "table" and selected[1] or selected
            if not choice or choice == currentTheme then
                return
            end
            currentTheme = choice
            if choice == "Hunting Lodge" then
                Window:ChangeTheme("default")
                Window:ChangeTheme(LODGE_THEME)
            else
                Window:ChangeTheme(choice:lower())
            end
        end,
    })

    Tab:CreateSection({ name = "Script", icon = icons["log-out"] })
    Tab:CreateButton({
        name = "Unload Script",
        description = "Stops every feature and closes this menu",
        callback = cleanup,
    })
end

buildSnipeTab()
buildFarmTab()
buildSellTab()
buildShopTab()
buildEventsTab()
buildWebhookTab()
buildServerTab()
buildSettingsTab()

local startedAt = os.clock()
every(1, function()
    if Window.unloaded then
        cleanup()
        return
    end
    local elapsed = math.floor(os.clock() - startedAt)
    Window:SetProfile(("Runtime %02d:%02d:%02d"):format(elapsed // 3600, elapsed // 60 % 60, elapsed % 60))
end)
