if getgenv().FishAnimeRNGLibrary then
    pcall(function() getgenv().FishAnimeRNGLibrary:Unload() end)
    getgenv().FishAnimeRNGLibrary = nil
end

local libraryBase = "https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/"
local Library = loadstring(game:HttpGet(libraryBase .. "Obsidian_UI.lua"))()
getgenv().FishAnimeRNGLibrary = Library
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldPlotESP = PlayerGui:FindFirstChild("PlotESPFolder")
if oldPlotESP then oldPlotESP:Destroy() end

local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Constants = nil
pcall(function() Constants = require(ReplicatedStorage:WaitForChild("Constants")) end)

local State = {
    AutoCastEnabled = false,
    AutoCastOriginCFrame = nil,
    FreezePositionEnabled = false,
    AutoEquipRodEnabled = false,
    SelectedRodToEquip = "Best Rod",
    SelectedTargetPond = "Auto Raycast / Nearest",
    AutoReelEnabled = true,
    CastDistance = 2.0,
    ClickSpeed = 0.01,
    RecastDelay = 0.05,
    FishCaughtCount = 0,
    IsFishingActive = false,
    IsReeling = false,
    CurrentPond = nil,
    LastCastTime = 0,
    LastFishEventTime = 0,
    LastCompletedTime = 0,
    CachedOwnedRodsList = {},
    isEquippingRod = false,
    LastRodCheckTime = 0,

    AutoBuyRodEnabled = false,
    RodBuyDelay = 1.0,
    LastRodBuyTime = 0,
    SelectedRodOffer = "",
    CachedRodStoreState = nil,
    CachedRodStoreStateFetchedAt = 0,

    AutoUseAbilityEnabled = false,
    AbilityInterval = 5.0,
    LastAbilityUseTime = 0,

    AutoBaseUpgradeEnabled = false,
    BaseUpgradeInterval = 1.0,
    LastBaseUpgradeTime = 0,
    SelectedBaseUpgradeTargets = {},
    PlotESPEnabled = false,

    AutoBuyUnlockButtonsEnabled = false,
    UnlockButtonsBuyDelay = 1.0,
    LastUnlockButtonsBuyTime = 0,

    PerfLowGraphics = false,
    PerfHideParticles = false,
    PerfHideOtherPlayers = false,
    PerfHideOtherPlots = false,
    PerfDisableShadows = false,
    PerfHideDecorations = false,
    PerfLowRenderDistance = false,

    WebhookEnabled = false,
    WebhookURL = "",
    WebhookSelectedRarities = {},
    WebhookUnitNameInput = "",
    WebhookUnitNames = {},

    AutoCollectCashEnabled = false,
    CollectInterval = 0.5,
    LastCollectTime = 0,

    AutoCollectFruitsEnabled = false,
    FruitCollectInterval = 0.5,
    LastFruitCollectTime = 0,
    FruitCollectOriginCFrame = nil,

    AutoRebirthEnabled = false,
    RebirthInterval = 1.0,
    LastRebirthCheck = 0,
    NextRebirthCost = 0,
    NextRebirthCostText = "0",
    CurrentRebirthLevel = 0,
    CurrentMultiplier = 1.0,

    AutoSellEnabled = false,
    SellInterval = 10.0,
    LastSellTime = 0,
    SellExcludedRarities = {},

    AutoBuyBoostsEnabled = false,
    BoostBuyInterval = 2.0,
    LastBoostBuyTime = 0,
    SelectedBoostOffers = {},
    OnlyBuyIfInStock = true,
    CachedBoostState = nil,
    CachedBoostStateFetchedAt = 0,

    AutoBuyHalloweenEnabled = false,
    HalloweenBuyInterval = 3.0,
    LastHalloweenBuyTime = 0,
    SelectedHalloweenOffers = {},
    HalloweenOnlyInStock = true,
    CachedHalloweenState = nil,
    CachedHalloweenStateFetchedAt = 0,

    AutoHalloweenCandyEnabled = false,
    HalloweenCandyInterval = 1.0,
    LastHalloweenCandyTime = 0,
    AutoHalloweenClaimEnabled = false,
    AutoHalloweenPickupsEnabled = false,
    HalloweenQuestInterval = 5.0,
    LastHalloweenClaimTime = 0,
    LastHalloweenPickupTime = 0,
    HalloweenBusy = false,

    AutoBuyUpgradesEnabled = false,
    UpgradeBuyInterval = 10.0,
    LastUpgradeBuyTime = 0,
    SelectedUpgrades = {},
    CachedUpgradeState = nil,
    CachedUpgradeStateFetchedAt = 0,

    AutoUsePotionsEnabled = false,
    PotionUseInterval = 1.0,
    LastPotionUseTime = 0,
    SelectedPotionsToUse = {},
    ReEquipRodAfterPotion = true,

    AutoResearchEnabled = false,
    ResearchCheckInterval = 2.0,
    LastResearchCheckTime = 0,
    ResearchPriorityMode = "Shortest Time First",
    SelectedSpecificResearch = "Auto Best Priority",
    CachedResearchOverview = nil,
    CachedResearchFetchedAt = 0,

    AutoPlaceBestEnabled = false,
    PlaceBestInterval = 10.0,
    LastPlaceBestTime = 0,

    AutoClaimIndexEnabled = false,
    IndexClaimInterval = 15.0,
    LastIndexClaimTime = 0,

    AutoClaimQuestsEnabled = false,
    QuestClaimInterval = 10.0,
    LastQuestClaimTime = 0,

    AutoClaimPlaytimeEnabled = false,
    PlaytimeClaimInterval = 10.0,
    LastPlaytimeClaimTime = 0,

    AutoSpinWheelEnabled = false,
    SpinWheelInterval = 10.0,
    LastSpinWheelTime = 0,

    AutoClaimDailyEnabled = false,
    DailyClaimInterval = 30.0,
    LastDailyClaimTime = 0,

    AutoEventHoldEnabled = false,
    EventHoldEvents = {},
    EventHoldCharacterLabel = "",
    EventHoldReleaseAfter = true,
    EventHoldActive = false,
    EventNotifyEnabled = false,
    EventWasActive = false,
    CurrentEventName = ""
}

local UI = {}
local Features = {}
local sendCatchWebhook

pcall(function()
    LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

UI.Window = Library:CreateWindow({
    Title = "Cryptic x Fish an Anime RNG",
    Footer = ".gg/XDpsSW7Ybs",
    Icon = 105780021535198,
    NotifySide = "Right",
    Center = true,
    AutoShow = true,
    Size = UDim2.fromOffset(720, 560),
    ToggleKeybind = Enum.KeyCode.RightControl,
    Folder = "CrypticFishAnimeRNG"
})

UI.Tabs = {
    Fish = UI.Window:AddTab("Fish", "fish"),
    Farming = UI.Window:AddTab("Farming", "wheat"),
    Plots = UI.Window:AddTab("Plots", "map"),
    UnitUpgrades = UI.Window:AddTab("Unit Upgrades", "arrow-up"),
    Boosts = UI.Window:AddTab("Boosts", "zap"),
    ShopUpgrades = UI.Window:AddTab("Upgrades", "trending-up"),
    Research = UI.Window:AddTab("Research", "flask-conical"),
    Rods = UI.Window:AddTab("Rods", "shopping-cart"),
    Claimable = UI.Window:AddTab("Claimable", "gift"),
    Potions = UI.Window:AddTab("Potions", "flask-round"),
    Events = UI.Window:AddTab("Events", "calendar"),
    Halloween = UI.Window:AddTab("Halloween Event", "ghost"),
    Performance = UI.Window:AddTab("Performance", "gauge"),
    Webhooks = UI.Window:AddTab("Webhooks", "webhook")
}

local function selectedToList(selected)
    local list = {}
    if type(selected) == "table" then
        for name, active in pairs(selected) do
            if active == true then
                table.insert(list, name)
            end
        end
    end
    table.sort(list)
    return list
end

local function unwrapSelected(val, default)
    if type(val) == "table" then
        return val[1] or default
    elseif type(val) == "string" and val ~= "" then
        return val
    end
    return default
end

local function getCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function getRootPart()
    local char = getCharacter()
    return char:WaitForChild("HumanoidRootPart")
end

local function getHumanoid()
    local char = getCharacter()
    return char:WaitForChild("Humanoid")
end

local function formatNumber(num)
    if not num or type(num) ~= "number" then return tostring(num or "0") end
    if num >= 1e18 then
        return string.format("%.2fQi", num / 1e18)
    elseif num >= 1e15 then
        return string.format("%.2fQa", num / 1e15)
    elseif num >= 1e12 then
        return string.format("%.2fT", num / 1e12)
    elseif num >= 1e9 then
        return string.format("%.2fB", num / 1e9)
    elseif num >= 1e6 then
        return string.format("%.2fM", num / 1e6)
    elseif num >= 1e3 then
        return string.format("%.1fK", num / 1e3)
    else
        return string.format("%.0f", num)
    end
end

local function formatTime(seconds)
    local s = math.max(0, math.floor(seconds or 0))
    if s >= 3600 then
        return string.format("%dh %02dm", math.floor(s / 3600), math.floor((s % 3600) / 60))
    elseif s >= 60 then
        return string.format("%02dm %02ds", math.floor(s / 60), s % 60)
    else
        return string.format("%02ds", s)
    end
end

local function getRodStrength(toolOrName)
    local name = typeof(toolOrName) == "Instance" and toolOrName.Name or tostring(toolOrName or "")
    if Constants and Constants.Fishing and Constants.Fishing.Rods and Constants.Fishing.Rods[name] then
        local str = tonumber(Constants.Fishing.Rods[name].Strength)
        if str then return str end
    end
    if typeof(toolOrName) == "Instance" then
        local attrStr = tonumber(toolOrName:GetAttribute("RodStrength"))
        if attrStr then return attrStr end
    end
    local rodStrengthMap = {
        ["Fishing Rod"] = 5,
        ["Steel Rod"] = 15,
        ["Iron Rod"] = 75,
        ["Ice Rod"] = 180,
        ["Amethyst Rod"] = 300,
        ["Ruby Rod"] = 920,
        ["Astral Rod"] = 1700,
        ["Void Rod"] = 7850,
        ["Rod of Hell"] = 10000,
        ["Complexity Rod"] = 13000,
        ["Rod of the Heavens"] = 27500,
        ["Forgotten Rod"] = 32500,
        ["Admin Rod"] = 999999999
    }
    return rodStrengthMap[name] or 0
end

local function getEquippedRod()
    local char = LocalPlayer.Character
    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool and (tool:GetAttribute("IsFishingRod") == true or string.find(tool.Name:lower(), "rod")) then
        return tool
    end
    return tool
end

local function getOwnedRods()
    local rods = {}
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local char = LocalPlayer.Character
    if backpack then
        for _, t in pairs(backpack:GetChildren()) do
            if t:IsA("Tool") and (t:GetAttribute("IsFishingRod") == true or string.find(t.Name:lower(), "rod")) then
                if not table.find(rods, t.Name) then
                    table.insert(rods, t.Name)
                end
            end
        end
    end
    if char then
        for _, t in pairs(char:GetChildren()) do
            if t:IsA("Tool") and (t:GetAttribute("IsFishingRod") == true or string.find(t.Name:lower(), "rod")) then
                if not table.find(rods, t.Name) then
                    table.insert(rods, t.Name)
                end
            end
        end
    end
    table.sort(rods)
    return rods
end

local function getRodDropdownList()
    local list = {"Best Rod"}
    local owned = getOwnedRods()
    for _, rodName in ipairs(owned) do
        table.insert(list, rodName)
    end
    return list
end

local function refreshRodDropdownList()
    if not UI.RodDropdown then return end
    local currentOwned = getOwnedRods()
    local changed = false
    if #currentOwned ~= #State.CachedOwnedRodsList then
        changed = true
    else
        for i, name in ipairs(currentOwned) do
            if name ~= State.CachedOwnedRodsList[i] then
                changed = true
                break
            end
        end
    end
    if not changed then return end
    State.CachedOwnedRodsList = currentOwned
    pcall(function()
        local list = {"Best Rod"}
        for _, name in ipairs(currentOwned) do
            table.insert(list, name)
        end
        UI.RodDropdown:SetValues(list)
    end)
end

local function equipSelectedOrBestRod()
    if State.isEquippingRod then return nil end
    if State.EventHoldActive then return getEquippedRod() end
    State.isEquippingRod = true
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then
        State.isEquippingRod = false
        return nil
    end

    local targetRod = unwrapSelected(State.SelectedRodToEquip, "Best Rod")
    local current = getEquippedRod()

    if targetRod == "Best Rod" then
        local bestTool = nil
        local bestStr = -1

        if current then
            bestTool = current
            bestStr = getRodStrength(current)
        end

        for _, tool in pairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and (tool:GetAttribute("IsFishingRod") == true or string.find(tool.Name:lower(), "rod")) then
                local s = getRodStrength(tool)
                if s > bestStr then
                    bestStr = s
                    bestTool = tool
                end
            end
        end

        if bestTool and bestTool.Parent ~= char then
            bestTool.Parent = char
        end
        State.isEquippingRod = false
        return bestTool or current
    else
        if current and current.Name == targetRod then
            State.isEquippingRod = false
            return current
        end
        local tool = backpack:FindFirstChild(targetRod) or char:FindFirstChild(targetRod)
        if tool and tool.Parent ~= char then
            tool.Parent = char
        end
        State.isEquippingRod = false
        return tool or current
    end
end

local function updateFreezeState()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        if State.FreezePositionEnabled and State.AutoCastEnabled then
            hrp.Anchored = true
        else
            hrp.Anchored = false
        end
    end
end

local castLine

local function teleportToPond(pondKey)
    local targetKey = unwrapSelected(pondKey, "PONDAREA1")
    if targetKey == "Auto Raycast / Nearest" or targetKey == "Auto Raycast" then
        targetKey = "PONDAREA1"
    end
    local tpRemote = Remotes:FindFirstChild("TeleportRequest")
    if not tpRemote then return end

    State.AutoCastOriginCFrame = nil
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and hrp.Anchored then
        hrp.Anchored = false
    end

    pcall(function()
        tpRemote:FireServer("AreaPond:" .. targetKey)
    end)

    State.LastCastTime = tick() + 1.5
    task.delay(1.0, function()
        local curHrp = getRootPart()
        if curHrp and State.AutoCastEnabled then
            State.AutoCastOriginCFrame = curHrp.CFrame
            updateFreezeState()
            if not State.IsFishingActive then
                castLine()
            end
        end
    end)
end

local function getTargetPondAndCastPosition()
    local pondAreas = workspace:FindFirstChild("Scripted") and workspace.Scripted:FindFirstChild("PondAreas")
    if not pondAreas then return nil, nil end

    local hrp = getRootPart()
    local hrpPos = hrp.Position
    local lookVec = hrp.CFrame.LookVector
    local targetPondName = unwrapSelected(State.SelectedTargetPond, "Auto Raycast / Nearest")

    if targetPondName ~= "Auto Raycast / Nearest" and targetPondName ~= "Auto Raycast" then
        local specificPond = pondAreas:FindFirstChild(targetPondName)
        if specificPond and specificPond:IsA("BasePart") then
            local dist = (specificPond.Position - hrpPos).Magnitude
            if dist > 20 then
                teleportToPond(targetPondName)
                if UI.FishStatusLabel then
                    UI.FishStatusLabel:SetText("Status: Teleporting to pond...")
                end
                State.LastCastTime = tick() + 1.2
                return nil, nil
            end
            local min = specificPond.Position - (specificPond.Size / 2)
            local max = specificPond.Position + (specificPond.Size / 2)
            local targetForward = hrpPos + (lookVec * State.CastDistance)
            local cX = math.clamp(targetForward.X, min.X, max.X)
            local cY = specificPond.Position.Y
            local cZ = math.clamp(targetForward.Z, min.Z, max.Z)
            return specificPond, Vector3.new(cX, cY, cZ)
        end
    end

    local rayOrigin = hrpPos + Vector3.new(0, 2, 0)
    local rayDirection = (lookVec * (State.CastDistance + 8)) + Vector3.new(0, -15, 0)

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Include
    rayParams.FilterDescendantsInstances = {pondAreas}

    local rayResult = workspace:Raycast(rayOrigin, rayDirection, rayParams)
    if rayResult and rayResult.Instance:IsA("BasePart") then
        return rayResult.Instance, rayResult.Position
    end

    local targetForward = hrpPos + (lookVec * State.CastDistance)
    local bestPond = nil
    local bestPoint = nil
    local minDistance = math.huge

    for _, pond in pairs(pondAreas:GetChildren()) do
        if pond:IsA("BasePart") then
            local min = pond.Position - (pond.Size / 2)
            local max = pond.Position + (pond.Size / 2)
            local cX = math.clamp(targetForward.X, min.X, max.X)
            local cY = pond.Position.Y
            local cZ = math.clamp(targetForward.Z, min.Z, max.Z)
            local pt = Vector3.new(cX, cY, cZ)
            local dist = (pt - targetForward).Magnitude
            if dist < minDistance then
                minDistance = dist
                bestPond = pond
                bestPoint = pt
            end
        end
    end

    if minDistance > 20 or not bestPond then
        teleportToPond("PONDAREA1")
        if UI.FishStatusLabel then
            UI.FishStatusLabel:SetText("Status: Teleporting to pond...")
        end
        State.LastCastTime = tick() + 1.2
        return nil, nil
    end

    return bestPond, bestPoint
end

function castLine()
    State.LastCastTime = tick()
    if State.AutoEquipRodEnabled then
        equipSelectedOrBestRod()
    end

    local rod = getEquippedRod()
    if not rod then
        if UI.FishStatusLabel then
            UI.FishStatusLabel:SetText("Status: Please hold a rod in hand")
        end
        return
    end

    local pond, castPos = getTargetPondAndCastPosition()
    if not pond or not castPos then
        return
    end

    updateFreezeState()
    State.CurrentPond = pond
    State.IsFishingActive = true
    State.LastCastTime = tick()
    State.LastFishEventTime = tick()
    if UI.FishStatusLabel then
        UI.FishStatusLabel:SetText("Status: Casting line in front...")
    end
    local reqStart = Remotes:FindFirstChild("FishingRequestStart")
    if reqStart then
        reqStart:FireServer(pond, castPos)
    end
end

local function getMyPlot()
    local plots = workspace:FindFirstChild("PlayerPlots")
    if not plots then return nil end
    local plotName = LocalPlayer:GetAttribute("PlotName")
    if plotName and plots:FindFirstChild(tostring(plotName)) then
        return plots:FindFirstChild(tostring(plotName))
    end
    local pName = LocalPlayer.Name
    local pUserId = LocalPlayer.UserId
    for _, plot in ipairs(plots:GetChildren()) do
        local ownerName = plot:GetAttribute("OwnerName")
        local ownerId = plot:GetAttribute("OwnerUserId")
        if ownerName == pName or (ownerId and ownerId == pUserId) then
            return plot
        end
    end
    for _, plot in ipairs(plots:GetChildren()) do
        local po = plot:FindFirstChild("PlotOwner")
        if po then
            local bb = po:FindFirstChild("PlayerBillboard")
            local tl = bb and bb:FindFirstChildOfClass("TextLabel")
            if tl and tl.Text == pName then
                return plot
            end
        end
    end
    return nil
end

local function parseCostString(str)
    if not str then return 0 end
    str = tostring(str):gsub("%s+", "")
    if str == "" then return 0 end
    local num, suffix = str:match("^([%d%.]+)([KkMmBbTt]?)$")
    if not num then
        return tonumber(str) or 0
    end
    local n = tonumber(num) or 0
    local mult = 1
    local s = suffix:upper()
    if s == "K" then
        mult = 1e3
    elseif s == "M" then
        mult = 1e6
    elseif s == "B" then
        mult = 1e9
    elseif s == "T" then
        mult = 1e12
    end
    return n * mult
end

local function getUnlockButtonTargets()
    local myPlot = getMyPlot()
    if not myPlot then return {} end
    local unlockButtons = myPlot:FindFirstChild("UnlockButtons")
    if not unlockButtons then return {} end

    local pending = {}
    for _, btn in ipairs(unlockButtons:GetChildren()) do
        local isPaid = btn:FindFirstChild("IsPaid")
        if not (isPaid and isPaid.Value == true) then
            local costVal = btn:FindFirstChild("Cost")
            local touchPart = btn:FindFirstChild("Touch") or btn:FindFirstChild("Part")
            if costVal and touchPart then
                local structDepend = btn:FindFirstChild("StructureDepend")
                local purchaseStructure = btn:FindFirstChild("PurchaseStructure")
                local rebirthNeeded = btn:FindFirstChild("RebirthNeeded")
                local rebirthCost = btn:FindFirstChild("RebirthCost")
                table.insert(pending, {
                    model = btn,
                    touchPart = touchPart,
                    cost = parseCostString(costVal.Value),
                    dependName = structDepend and structDepend.Value or "",
                    structureName = purchaseStructure and purchaseStructure.Value or "",
                    rebirthNeeded = rebirthNeeded and rebirthNeeded.Value == true,
                    rebirthCost = tonumber(rebirthCost and rebirthCost.Value) or 0
                })
            end
        end
    end

    local ready = {}
    for _, p in ipairs(pending) do
        local blocked = false
        if p.dependName ~= "" then
            for _, other in ipairs(pending) do
                if other.structureName == p.dependName then
                    blocked = true
                    break
                end
            end
        end
        if p.rebirthNeeded and State.CurrentRebirthLevel < p.rebirthCost then
            blocked = true
        end
        if not blocked then
            table.insert(ready, p)
        end
    end

    table.sort(ready, function(a, b) return a.cost < b.cost end)
    return ready
end

local function buyCheapestUnlockButton()
    local hrp = getRootPart()
    if not hrp then return nil end

    local targets = getUnlockButtonTargets()
    if #targets == 0 then return nil end

    local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)
    for _, target in ipairs(targets) do
        if currentCash >= target.cost then
            local bought = pcall(function()
                firetouchinterest(hrp, target.touchPart, 0)
                task.wait(0.05)
                firetouchinterest(hrp, target.touchPart, 1)
            end)
            if bought then
                return target.model.Name
            end
        end
    end
    return nil
end

local function collectAllPlotCash()
    local myPlot = getMyPlot()
    if not myPlot then return 0 end
    
    local hrp = getRootPart()
    local count = 0
    
    for _, desc in pairs(myPlot:GetDescendants()) do
        if desc:IsA("BasePart") and desc.Name == "Collect" then
            if desc:FindFirstChildOfClass("TouchTransmitter") or desc:FindFirstChild("TouchInterest") then
                if firetouchinterest then
                    firetouchinterest(hrp, desc, 0)
                    firetouchinterest(hrp, desc, 1)
                    count = count + 1
                end
            end
        end
    end
    return count
end

local function triggerPrompt(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return false end
    return pcall(function()
        prompt.MaxActivationDistance = 999999
        prompt.RequiresLineOfSight = false
        prompt.Enabled = true
        prompt:InputHoldBegin()
        task.wait(prompt.HoldDuration + 0.05)
        prompt:InputHoldEnd()
    end)
end

local function getReadyFruitFields()
    local myPlot = getMyPlot()
    if not myPlot then return {} end
    local purchases = myPlot:FindFirstChild("Purchases")
    if not purchases then return {} end

    local fields = {}
    for _, field in ipairs(purchases:GetChildren()) do
        local prompts = {}
        for _, desc in ipairs(field:GetDescendants()) do
            if desc:IsA("ProximityPrompt") and desc.ActionText == "Collect" and desc.Enabled and desc.Parent then
                table.insert(prompts, desc)
            end
        end
        if #prompts > 0 then
            local sumPos = Vector3.new()
            local partCount = 0
            for _, desc in ipairs(field:GetDescendants()) do
                if desc:IsA("BasePart") then
                    sumPos = sumPos + desc.Position
                    partCount = partCount + 1
                end
            end
            if partCount > 0 then
                table.insert(fields, {
                    name = field.Name,
                    center = sumPos / partCount,
                    prompts = prompts
                })
            end
        end
    end

    return fields
end

local function collectAllFruits()
    local hrp = getRootPart()
    if not hrp then return 0 end

    local fields = getReadyFruitFields()
    if #fields == 0 then return 0 end

    local count = 0
    for _, field in ipairs(fields) do
        hrp.CFrame = CFrame.new(field.center) + Vector3.new(0, 3, 0)
        task.wait(0.08)

        local pending = 0
        for _, prompt in ipairs(field.prompts) do
            if prompt.Enabled and prompt.Parent then
                pending = pending + 1
                task.spawn(function()
                    if triggerPrompt(prompt) then
                        count = count + 1
                    end
                    pending = pending - 1
                end)
            end
        end

        while pending > 0 do
            task.wait()
        end
    end

    return count
end

local function getAllSlotContainers(plot)
    local containers = {}
    if not plot then return containers end
    local function checkSlot(container)
        local hasPrompt = container:FindFirstChild("PromptNode_Pickup", true) or container:FindFirstChild("PromptPart", true)
        if hasPrompt then
            table.insert(containers, container)
        end
    end
    for _, child in ipairs(plot:GetChildren()) do
        if child.Name ~= "Purchases" then
            checkSlot(child)
        end
    end
    if plot:FindFirstChild("Purchases") then
        for _, child in ipairs(plot.Purchases:GetChildren()) do
            checkSlot(child)
        end
    end
    return containers
end

local function getBaseUpgradeDropdownList()
    return {
        "Level Up Weakest Pets First (Recommended)",
        "Max Level Up - Spend All Food At Once",
        "Level Up +10 Levels In One Go",
        "Level Up +1 Level Only",
        "Buy New Plot Slot"
    }
end

local function isBaseUpgradeTargetSelected(targetName)
    if not State.SelectedBaseUpgradeTargets then return false end
    if type(State.SelectedBaseUpgradeTargets) == "table" then
        for k, v in pairs(State.SelectedBaseUpgradeTargets) do
            local selStr = nil
            if type(v) == "string" then
                selStr = v
            elseif type(v) == "table" and v.Name then
                selStr = v.Name
            elseif type(k) == "string" and (v == true or v == 1) then
                selStr = k
            end
            if selStr and (selStr == targetName or string.find(selStr, targetName, 1, true)) then
                return true
            end
        end
    elseif type(State.SelectedBaseUpgradeTargets) == "string" then
        if State.SelectedBaseUpgradeTargets == targetName or string.find(State.SelectedBaseUpgradeTargets, targetName, 1, true) then
            return true
        end
    end
    return false
end

local function executeBaseUpgrades()
    local myPlot = getMyPlot()
    if not myPlot then return 0 end

    local containers = getAllSlotContainers(myPlot)
    if #containers == 0 then return 0 end

    local hrp = getRootPart()
    if not hrp then return 0 end

    local doLowest = isBaseUpgradeTargetSelected("Level Up Weakest Pets First (Recommended)")
    local doMax = isBaseUpgradeTargetSelected("Max Level Up - Spend All Food At Once")
    local do10 = isBaseUpgradeTargetSelected("Level Up +10 Levels In One Go")
    local do1 = isBaseUpgradeTargetSelected("Level Up +1 Level Only")
    local doPurchase = isBaseUpgradeTargetSelected("Buy New Plot Slot")
    local hasSelection = doLowest or doMax or do10 or do1 or doPurchase

    local origCF = hrp.CFrame
    local upgradedCount = 0

    if doLowest or not hasSelection then
        local upList = {}
        for _, c in ipairs(containers) do
            local pNode = c:FindFirstChild("PromptNode_Pickup")
            if pNode and c:GetAttribute("HasCharacter") == true then
                local p = pNode:FindFirstChild("LevelUpPrompt")
                if p and p:GetAttribute("ServerEnabled") == true then
                    table.insert(upList, {
                        node = pNode,
                        prompt = p,
                        level = c:GetAttribute("Level") or 1
                    })
                end
            end
        end
        table.sort(upList, function(a, b)
            return a.level < b.level
        end)
        for i = 1, math.min(3, #upList) do
            local target = upList[i]
            hrp.CFrame = target.node.CFrame + Vector3.new(0, 2, 0)
            task.wait(0.2)
            if triggerPrompt(target.prompt) then
                upgradedCount = upgradedCount + 1
            end
            task.wait(0.12)
        end
    end

    if doMax then
        local maxList = {}
        for _, c in ipairs(containers) do
            local pNode = c:FindFirstChild("PromptNode_Pickup")
            if pNode and c:GetAttribute("HasCharacter") == true then
                local p = pNode:FindFirstChild("MaxLevelUpPrompt")
                if p and p:GetAttribute("ServerEnabled") == true then
                    table.insert(maxList, {
                        node = pNode,
                        prompt = p,
                        level = c:GetAttribute("Level") or 1
                    })
                end
            end
        end
        table.sort(maxList, function(a, b)
            return a.level < b.level
        end)
        for i = 1, math.min(2, #maxList) do
            local target = maxList[i]
            hrp.CFrame = target.node.CFrame + Vector3.new(0, 2, 0)
            task.wait(0.2)
            if triggerPrompt(target.prompt) then
                upgradedCount = upgradedCount + 1
            end
            task.wait(0.12)
        end
    end

    if do10 then
        for _, c in ipairs(containers) do
            local pNode = c:FindFirstChild("PromptNode_Pickup")
            if pNode and c:GetAttribute("HasCharacter") == true then
                local p = pNode:FindFirstChild("LevelUp10Prompt")
                if p and p:GetAttribute("ServerEnabled") == true then
                    hrp.CFrame = pNode.CFrame + Vector3.new(0, 2, 0)
                    task.wait(0.2)
                    if triggerPrompt(p) then
                        upgradedCount = upgradedCount + 1
                    end
                    task.wait(0.12)
                    break
                end
            end
        end
    end

    if do1 and not doLowest then
        for _, c in ipairs(containers) do
            local pNode = c:FindFirstChild("PromptNode_Pickup")
            if pNode and c:GetAttribute("HasCharacter") == true then
                local p = pNode:FindFirstChild("LevelUpPrompt")
                if p and p:GetAttribute("ServerEnabled") == true then
                    hrp.CFrame = pNode.CFrame + Vector3.new(0, 2, 0)
                    task.wait(0.2)
                    if triggerPrompt(p) then
                        upgradedCount = upgradedCount + 1
                    end
                    task.wait(0.12)
                    break
                end
            end
        end
    end

    if doPurchase then
        for _, c in ipairs(containers) do
            local promptPart = c:FindFirstChild("PromptPart")
            local p = promptPart and promptPart:FindFirstChild("PurchasePrompt")
            if p and p:GetAttribute("ServerEnabled") == true then
                hrp.CFrame = promptPart.CFrame + Vector3.new(0, 2, 0)
                task.wait(0.2)
                if triggerPrompt(p) then
                    upgradedCount = upgradedCount + 1
                end
                task.wait(0.12)
                break
            end
        end
    end

    if upgradedCount > 0 then
        hrp.CFrame = origCF
    end

    if UI.BaseUpgradeStatusLabel then
        UI.BaseUpgradeStatusLabel:SetText(string.format("Last Upgraded: %d Units or Slots", upgradedCount))
    end

    return upgradedCount
end

local Lighting = game:GetService("Lighting")

local function applyLowGraphics(enabled)
    for _, inst in ipairs(Lighting:GetChildren()) do
        if inst:IsA("BloomEffect") or inst:IsA("SunRaysEffect") or inst:IsA("ColorCorrectionEffect") or inst:IsA("DepthOfFieldEffect") or inst:IsA("BlurEffect") then
            pcall(function() inst.Enabled = not enabled end)
        end
    end
end

local function applyHideParticles(enabled)
    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") then
            pcall(function() inst.Enabled = not enabled end)
        end
    end

    if enabled and not getgenv().PerfParticleConn then
        getgenv().PerfParticleConn = workspace.DescendantAdded:Connect(function(inst)
            if State.PerfHideParticles and (inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles")) then
                pcall(function() inst.Enabled = false end)
            end
        end)
        if getgenv().FishSuiteConnections then
            table.insert(getgenv().FishSuiteConnections, getgenv().PerfParticleConn)
        end
    elseif not enabled and getgenv().PerfParticleConn then
        getgenv().PerfParticleConn:Disconnect()
        getgenv().PerfParticleConn = nil
    end
end

local function setCharacterHidden(char, hidden)
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            pcall(function() part.LocalTransparencyModifier = hidden and 1 or 0 end)
        end
    end
end

local function applyHideOtherPlayers(enabled)
    local PlayersService = game:GetService("Players")
    for _, plr in ipairs(PlayersService:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            setCharacterHidden(plr.Character, enabled)
        end
    end

    if enabled and not getgenv().PerfPlayerConn then
        getgenv().PerfPlayerConn = PlayersService.PlayerAdded:Connect(function(plr)
            local charConn
            charConn = plr.CharacterAdded:Connect(function(char)
                if State.PerfHideOtherPlayers then
                    setCharacterHidden(char, true)
                end
            end)
            if getgenv().FishSuiteConnections then
                table.insert(getgenv().FishSuiteConnections, charConn)
            end
        end)
        if getgenv().FishSuiteConnections then
            table.insert(getgenv().FishSuiteConnections, getgenv().PerfPlayerConn)
        end
    elseif not enabled and getgenv().PerfPlayerConn then
        getgenv().PerfPlayerConn:Disconnect()
        getgenv().PerfPlayerConn = nil
    end
end

local hiddenPlots = {}
local function applyHideOtherPlots(enabled)
    local plots = workspace:FindFirstChild("PlayerPlots")
    if not plots then return end
    local myPlot = getMyPlot()

    if enabled then
        for _, plot in ipairs(plots:GetChildren()) do
            if plot ~= myPlot and not hiddenPlots[plot] then
                for _, desc in ipairs(plot:GetDescendants()) do
                    if desc:IsA("BasePart") then
                        pcall(function() desc.LocalTransparencyModifier = 1 end)
                    end
                end
                hiddenPlots[plot] = true
            end
        end
    else
        for plot in pairs(hiddenPlots) do
            if plot.Parent then
                for _, desc in ipairs(plot:GetDescendants()) do
                    if desc:IsA("BasePart") then
                        pcall(function() desc.LocalTransparencyModifier = 0 end)
                    end
                end
            end
        end
        hiddenPlots = {}
    end
end

local function applyDisableShadows(enabled)
    pcall(function() Lighting.GlobalShadows = not enabled end)
    for _, inst in ipairs(Lighting:GetDescendants()) do
        if inst:IsA("Light") then
            pcall(function() inst.Shadows = not enabled end)
        end
    end
end

local function applyHideDecorations(enabled)
    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("Texture") or inst:IsA("Decal") then
            pcall(function() inst.Transparency = enabled and 1 or 0 end)
        elseif inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
            pcall(function() inst.Enabled = not enabled end)
        end
    end
end

local function applyLowRenderDistance(enabled)
    pcall(function()
        workspace.StreamingEnabled = true
        if enabled then
            workspace.StreamingTargetRadius = 128
            workspace.StreamingMinRadius = 64
        else
            workspace.StreamingTargetRadius = 1024
            workspace.StreamingMinRadius = 128
        end
    end)
end

local plotESPFolder = nil
local function updatePlotESP(enabled)
    if plotESPFolder then
        plotESPFolder:Destroy()
        plotESPFolder = nil
    end
    if not enabled then return end
    local plots = workspace:FindFirstChild("PlayerPlots")
    if not plots then return end
    plotESPFolder = Instance.new("Folder")
    plotESPFolder.Name = "PlotESPFolder"
    plotESPFolder.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or workspace
    for _, plot in ipairs(plots:GetChildren()) do
        local adornee = plot:FindFirstChild("PlotOwner") or plot:FindFirstChild("Home") or plot:FindFirstChildOfClass("BasePart")
        if adornee then
            local bb = Instance.new("BillboardGui")
            bb.Name = "PlotESP_" .. plot.Name
            bb.Adornee = adornee
            bb.AlwaysOnTop = true
            bb.Size = UDim2.new(0, 160, 0, 45)
            bb.StudsOffset = Vector3.new(0, 14, 0)
            bb.Parent = plotESPFolder

            local ownerName = plot:GetAttribute("OwnerName") or ""
            local ownerUserId = plot:GetAttribute("OwnerUserId") or 0
            local isMe = (ownerName == LocalPlayer.Name) or (ownerUserId == LocalPlayer.UserId)

            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, 0, 1, 0)
            frame.BackgroundColor3 = Color3.fromRGB(15, 20, 28)
            frame.BackgroundTransparency = 0.2
            frame.BorderSizePixel = 0
            frame.Parent = bb

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 6)
            corner.Parent = frame

            local stroke = Instance.new("UIStroke")
            stroke.Thickness = 1.5
            stroke.Color = isMe and Color3.fromRGB(60, 220, 100) or (ownerName ~= "" and Color3.fromRGB(240, 180, 50) or Color3.fromRGB(100, 140, 200))
            stroke.Parent = frame

            local title = Instance.new("TextLabel")
            title.Size = UDim2.new(1, 0, 0.55, 0)
            title.BackgroundTransparency = 1
            title.Text = plot.Name
            title.TextColor3 = Color3.fromRGB(255, 255, 255)
            title.TextSize = 14
            title.Font = Enum.Font.GothamBold
            title.Parent = frame

            local sub = Instance.new("TextLabel")
            sub.Position = UDim2.new(0, 0, 0.5, 0)
            sub.Size = UDim2.new(1, 0, 0.45, 0)
            sub.BackgroundTransparency = 1
            sub.Text = isMe and "Your Base" or (ownerName ~= "" and ownerName or "Unclaimed")
            sub.TextColor3 = isMe and Color3.fromRGB(60, 220, 100) or (ownerName ~= "" and Color3.fromRGB(240, 180, 50) or Color3.fromRGB(160, 160, 160))
            sub.TextSize = 11
            sub.Font = Enum.Font.Gotham
            sub.Parent = frame
        end
    end
end

local function updateRebirthInfo()
    local rebGetState = Remotes:FindFirstChild("RebirthGetState")
    if rebGetState then
        pcall(function()
            local data = rebGetState:InvokeServer()
            if type(data) == "table" then
                State.CurrentRebirthLevel = data.rebirths or data.rebirthLevel or 0
                State.NextRebirthCost = data.nextCost or 0
                State.NextRebirthCostText = data.nextCostText or formatNumber(State.NextRebirthCost)
                State.CurrentMultiplier = data.currentMultiplier or (1 + (State.CurrentRebirthLevel * 0.1))
                
                if UI.RebirthInfoLabel then
                    UI.RebirthInfoLabel:SetText(string.format("Rebirths: %d - Multiplier: %.1fx", State.CurrentRebirthLevel, State.CurrentMultiplier))
                end
                if UI.RebirthCostLabel then
                    UI.RebirthCostLabel:SetText(string.format("Next Cost: %s", tostring(State.NextRebirthCostText)))
                end
                if UI.RebirthProgressLabel then
                    local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)
                    local pct = State.NextRebirthCost > 0 and math.clamp((currentCash / State.NextRebirthCost) * 100, 0, 100) or 100
                    UI.RebirthProgressLabel:SetText(string.format("Cash: %s / %s - %.1f%%", formatNumber(currentCash), tostring(State.NextRebirthCostText), pct))
                end
            end
        end)
    end
end

local function tryRebirth()
    local rebPurch = Remotes:FindFirstChild("RebirthPurchase")
    if rebPurch then
        local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)
        if State.NextRebirthCost > 0 and currentCash < State.NextRebirthCost then
            return
        end

        local mainGui = PlayerGui:FindFirstChild("MainGui")
        local rebirthGui = mainGui and mainGui:FindFirstChild("RebirthGUI")
        local wasVisible = rebirthGui and rebirthGui.Visible

        if rebirthGui and not wasVisible then
            rebirthGui.Visible = true
            task.wait(0.25)
        end

        pcall(function()
            local success = rebPurch:InvokeServer()
            if success then
                updateRebirthInfo()
            end
        end)

        if rebirthGui and not wasVisible then
            rebirthGui.Visible = false
        end
    end
end

local function getBoostOffers(forceFetch)
    local now = os.time()
    if forceFetch or not State.CachedBoostState or (now - State.CachedBoostStateFetchedAt >= 4) then
        local bGetState = Remotes:FindFirstChild("BoostsStoreGetState")
        if bGetState then
            pcall(function()
                local state = bGetState:InvokeServer()
                if type(state) == "table" then
                    State.CachedBoostState = state
                    State.CachedBoostStateFetchedAt = now
                end
            end)
        end
    end

    local stockTable = (State.CachedBoostState and type(State.CachedBoostState) == "table" and State.CachedBoostState.stock) or {}
    local offersDef = (Constants and Constants.BoostsStore and Constants.BoostsStore.Offers) or {}
    local offers = {}

    for id, off in pairs(offersDef) do
        local title = off.Title or off.Label or off.Name or id
        local cashCost = tonumber(off.CashCost) or 0
        local cashPrice = "$" .. formatNumber(cashCost)
        local currentStock = stockTable[id] or 0
        local cleanName = string.format("%s - %s", title, cashPrice)

        table.insert(offers, {
            id = id,
            title = title,
            cashCost = cashCost,
            cashPrice = cashPrice,
            stock = currentStock,
            displayName = cleanName
        })
    end

    if #offers == 0 then
        local boostGui = PlayerGui:FindFirstChild("BoostsStore") or PlayerGui:FindFirstChild("MainGui")
        if boostGui then
            for _, desc in pairs(boostGui:GetDescendants()) do
                if string.match(desc.Name, "^Offer%d+$") and desc:IsA("Frame") then
                    local offerId = desc.Name
                    local titleLabel = desc:FindFirstChild("Title")
                    local title = titleLabel and titleLabel.Text or offerId

                    local cashBtn = desc:FindFirstChild("Cash")
                    local cashLabel = cashBtn and cashBtn:FindFirstChild("TextLabel")
                    local cashPrice = cashLabel and cashLabel.Text or "N/A"

                    local currentStock = stockTable[offerId] or 0
                    local cleanName = string.format("%s - %s", title, cashPrice)

                    table.insert(offers, {
                        id = offerId,
                        title = title,
                        cashPrice = cashPrice,
                        stock = currentStock,
                        displayName = cleanName
                    })
                end
            end
        end
    end

    table.sort(offers, function(a, b)
        local numA = tonumber(string.match(a.id, "%d+")) or 0
        local numB = tonumber(string.match(b.id, "%d+")) or 0
        return numA < numB
    end)

    return offers, State.CachedBoostState
end

local function getFishingStoreOffers(forceFetch)
    local now = os.time()
    if forceFetch or not State.CachedRodStoreState or (now - State.CachedRodStoreStateFetchedAt >= 4) then
        local getState = Remotes:FindFirstChild("FishingStoreGetState")
        if getState then
            pcall(function()
                local state = getState:InvokeServer()
                if type(state) == "table" then
                    State.CachedRodStoreState = state
                    State.CachedRodStoreStateFetchedAt = now
                end
            end)
        end
    end

    local cache = State.CachedRodStoreState
    local owned = (cache and cache.owned) or {}
    local offersDef = (cache and cache.offers) or (Constants and Constants.FishingStore and Constants.FishingStore.Offers) or {}
    local rebirths = tonumber(cache and cache.rebirths) or 0
    local sacrifices = tonumber(cache and cache.sacrifices) or 0

    local offers = {}
    for id, off in pairs(offersDef) do
        local rodName = off.RodName or id
        local cashCost = tonumber(off.CashCost) or 0
        local rebirthReq = tonumber(off.RebirthRequired) or 0
        local sacrificeReq = tonumber(off.SacrificeRequired) or 0
        local isOwned = owned[rodName] == true
        local meetsReq = rebirths >= rebirthReq and sacrifices >= sacrificeReq

        table.insert(offers, {
            id = id,
            rodName = rodName,
            cashCost = cashCost,
            rebirthReq = rebirthReq,
            sacrificeReq = sacrificeReq,
            isOwned = isOwned,
            meetsReq = meetsReq,
            displayName = string.format("%s - $%s%s", rodName, formatNumber(cashCost), isOwned and " (Owned)" or "")
        })
    end

    table.sort(offers, function(a, b) return a.cashCost < b.cashCost end)
    return offers, cache
end

local function getRodStoreDropdownList()
    local list = {}
    local offers = getFishingStoreOffers(false)
    for _, off in ipairs(offers) do
        table.insert(list, off.displayName)
    end
    return list
end

local function buyRodOffer(offerId)
    local purch = Remotes:FindFirstChild("FishingStorePurchase")
    if not purch then return false end
    local success, res = pcall(function()
        return purch:InvokeServer(offerId, "Cash")
    end)
    return success and res == true
end

local function buyCheapestNextRod()
    local offers = getFishingStoreOffers(false)
    local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)

    for _, off in ipairs(offers) do
        if not off.isOwned and off.meetsReq and currentCash >= off.cashCost then
            if buyRodOffer(off.id) then
                getFishingStoreOffers(true)
                return off.rodName
            end
            break
        end
    end
    return nil
end

local function getBoostOfferDropdownList()
    local list = {}
    local offers = getBoostOffers(true)
    for _, off in ipairs(offers) do
        table.insert(list, off.displayName)
    end
    return list
end

local function buyBoostOffer(offerId)
    local bPurch = Remotes:FindFirstChild("BoostsStorePurchase")
    if not bPurch then return false end
    local success, res = pcall(function()
        return bPurch:InvokeServer(offerId, "Cash")
    end)
    return success and res == true
end

local function executeBoostPurchases()
    local offers = getBoostOffers(false)
    local boughtCount = 0

    for _, off in ipairs(offers) do
        local isSelected = false
        if type(State.SelectedBoostOffers) == "table" then
            for k, sel in pairs(State.SelectedBoostOffers) do
                local selStr = nil
                if type(sel) == "string" then
                    selStr = sel
                elseif type(sel) == "table" and sel.Name then
                    selStr = sel.Name
                elseif type(k) == "string" and (sel == true or sel == 1) then
                    selStr = k
                end
                if selStr and (selStr == off.displayName or string.find(selStr, off.title, 1, true) or string.find(off.displayName, selStr, 1, true)) then
                    isSelected = true
                    break
                end
            end
        elseif type(State.SelectedBoostOffers) == "string" and (State.SelectedBoostOffers == off.displayName or string.find(State.SelectedBoostOffers, off.title, 1, true)) then
            isSelected = true
        end

        if isSelected then
            if not State.OnlyBuyIfInStock or off.stock > 0 then
                local res = buyBoostOffer(off.id)
                if res then
                    boughtCount = boughtCount + 1
                    if UI.BoostLastPurchaseLabel then
                        UI.BoostLastPurchaseLabel:SetText("Last Purchase: " .. off.title)
                    end
                end
            end
        end
    end

    return boughtCount
end

local HalloweenShopModule = nil
pcall(function()
    HalloweenShopModule = require(ReplicatedStorage:WaitForChild("Modules", 5):WaitForChild("HalloweenShop", 5))
end)

local halloweenItemNames = {
    PackI = "Halloween Pack I",
    PackII = "Halloween Pack II",
    PackIII = "Halloween Pack III",
    Box = "Halloween Box",
    Potion = "Hallow Potion"
}

local function getHalloweenOffers(forceFetch)
    local now = os.time()
    if forceFetch or not State.CachedHalloweenState or (now - State.CachedHalloweenStateFetchedAt >= 3) then
        local getState = Remotes:FindFirstChild("HalloweenShopGetState")
        if getState then
            pcall(function()
                local state = getState:InvokeServer()
                if type(state) == "table" and state.ok then
                    State.CachedHalloweenState = state
                    State.CachedHalloweenStateFetchedAt = now
                end
            end)
        end
    end

    local cache = State.CachedHalloweenState or {}
    local stockTable = cache.stock or {}
    local items = (HalloweenShopModule and HalloweenShopModule.Items) or {}
    local offers = {}

    for _, item in ipairs(items) do
        local title = item.Label or halloweenItemNames[item.Key] or item.Key
        local price = tonumber(item.Price) or 0
        table.insert(offers, {
            key = item.Key,
            title = title,
            price = price,
            stock = tonumber(stockTable[item.Key]) or 0,
            available = not item.LimitedBox or cache.boxLive == true,
            displayName = string.format("%s - %s Candy", title, formatNumber(price))
        })
    end

    return offers, cache
end

local function getHalloweenDropdownList()
    local list = {}
    for _, off in ipairs(getHalloweenOffers(true)) do
        table.insert(list, off.displayName)
    end
    return list
end

local function buyHalloweenItem(key)
    local buy = Remotes:FindFirstChild("HalloweenShopBuy")
    if not buy then return false end
    local success, res = pcall(function()
        return buy:InvokeServer(key)
    end)
    State.CachedHalloweenStateFetchedAt = 0
    return success and type(res) == "table" and res.ok == true
end

local function executeHalloweenPurchases(buyEverything, forceFetch)
    local offers, cache = getHalloweenOffers(forceFetch)
    local candy = tonumber(cache.candy) or 0
    local selected = {}
    for _, name in ipairs(selectedToList(State.SelectedHalloweenOffers)) do
        selected[name] = true
    end

    local boughtCount = 0
    for _, off in ipairs(offers) do
        if (buyEverything or selected[off.displayName]) and off.available then
            local attempts = State.HalloweenOnlyInStock and off.stock or 1
            for _ = 1, attempts do
                if candy < off.price or not buyHalloweenItem(off.key) then break end
                candy = candy - off.price
                boughtCount = boughtCount + 1
                if UI.HalloweenLastPurchaseLabel then
                    UI.HalloweenLastPurchaseLabel:SetText("Last Purchase: " .. off.title)
                end
            end
        end
    end

    return boughtCount
end

local function updateHalloweenUI()
    if not UI.HalloweenCandyLabel then return end
    local _, cache = getHalloweenOffers(false)
    if not cache.loaded then
        UI.HalloweenCandyLabel:SetText("Candy: Shop not available")
        UI.HalloweenRestockLabel:SetText("Restock In: N/A")
        return
    end

    UI.HalloweenCandyLabel:SetText("Candy: " .. formatNumber(tonumber(cache.candy) or 0))
    local elapsed = os.time() - State.CachedHalloweenStateFetchedAt
    local remaining = math.max(0, (tonumber(cache.nextAt) or 0) - ((tonumber(cache.now) or os.time()) + elapsed))
    if remaining > 0 then
        UI.HalloweenRestockLabel:SetText("Restock In: " .. formatTime(remaining))
    else
        UI.HalloweenRestockLabel:SetText("Restock In: Ready - Restocked!")
        getHalloweenOffers(true)
    end
end

local CollectionService = game:GetService("CollectionService")

local HalloweenQuestModule = nil
pcall(function()
    HalloweenQuestModule = require(ReplicatedStorage:WaitForChild("Modules", 5):WaitForChild("NpcQuests", 5))
end)

local function getHalloweenStage()
    return tonumber(LocalPlayer:GetAttribute("QuestStage_Halloween"))
end

local function collectHalloweenCandy()
    if not firetouchinterest then return 0 end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return 0 end

    local collected = 0
    for _, candy in ipairs(CollectionService:GetTagged("HalloweenCandy")) do
        if candy:IsA("BasePart") and candy:IsDescendantOf(workspace) then
            pcall(function()
                firetouchinterest(root, candy, 0)
                task.wait()
                firetouchinterest(root, candy, 1)
            end)
            collected = collected + 1
        end
    end
    return collected
end

local function claimHalloweenQuest()
    local stage = getHalloweenStage()
    local claim = Remotes:FindFirstChild("NpcQuestClaim")
    local getState = Remotes:FindFirstChild("NpcQuestGetState")
    if not stage or not claim or not getState then return false end

    local questId = "Halloween" .. stage
    local okState, state = pcall(function()
        return getState:InvokeServer(questId)
    end)
    if not okState or type(state) ~= "table" or state.claimed or state.locked then return false end

    local def = HalloweenQuestModule and HalloweenQuestModule.Quests and HalloweenQuestModule.Quests[questId]
    for _, questTask in ipairs(def and def.Tasks or {}) do
        local progress = tonumber(state.progress and state.progress[questTask.Id])
        if progress and progress < (questTask.Goal or 0) then
            return false
        end
    end

    local okClaim, res = pcall(function()
        return claim:InvokeServer(questId)
    end)
    if okClaim and type(res) == "table" and res.claimed == true then
        if UI.HalloweenQuestLabel then
            UI.HalloweenQuestLabel:SetText("Last Claimed: " .. questId)
        end
        return true
    end
    return false
end

local function getHalloweenPickupTarget(kind, assetName)
    if kind == "Horseman" then
        local npc = CollectionService:GetTagged("HorsemanNpc")[1]
        return npc and npc:GetPivot()
    end
    local assets = ReplicatedStorage:FindFirstChild("Assets")
    local halloweenAssets = assets and assets:FindFirstChild("HalloweenAssets")
    local asset = halloweenAssets and halloweenAssets:FindFirstChild(assetName)
    return asset and asset:IsA("BasePart") and asset.CFrame
end

local function invokeHalloweenAction(kind, index)
    local action = Remotes:FindFirstChild("HalloweenAction")
    if not action then return nil end
    local success, res = pcall(function()
        return action:InvokeServer(kind, index)
    end)
    return success and type(res) == "table" and res or nil
end

local function runHalloweenAction(kind, index, assetName)
    local res = invokeHalloweenAction(kind, index)
    if res and res.ok then return true end
    if not res or res.reason == "RATE" or res.reason == "NOT_ELIGIBLE" then return false end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local target = getHalloweenPickupTarget(kind, assetName)
    if not root or not target then return false end

    local origin = root.CFrame
    root.CFrame = target + Vector3.new(0, 3, 0)
    task.wait(1.2)
    res = invokeHalloweenAction(kind, index)
    root.CFrame = origin
    return res ~= nil and res.ok == true
end

local function collectHalloweenQuestPickup()
    local stage = getHalloweenStage()
    if not stage then return false end

    if stage == 3 and LocalPlayer:GetAttribute("HalloweenHeadReturned") ~= true then
        if LocalPlayer:GetAttribute("HalloweenHeadFound") ~= true then
            return runHalloweenAction("LostHead", nil, "Lost Head")
        end
        return runHalloweenAction("Horseman", nil, nil)
    end

    local maskAttribute, prefix, total
    if stage == 5 then
        maskAttribute, prefix, total = "HalloweenCrystalMask", "Crystal", 3
    elseif stage == 6 then
        maskAttribute, prefix, total = "HalloweenCatMask", "Cat", 5
    else
        return false
    end

    local mask = math.floor(tonumber(LocalPlayer:GetAttribute(maskAttribute)) or 0)
    for i = 1, total do
        if bit32.band(mask, bit32.lshift(1, i - 1)) == 0 then
            return runHalloweenAction(prefix, i, prefix .. i)
        end
    end
    return false
end

local function runHalloweenJob(job)
    if State.HalloweenBusy then return end
    State.HalloweenBusy = true
    pcall(job)
    State.HalloweenBusy = false
end

local function updateHalloweenQuestUI()
    if not UI.HalloweenStageLabel then return end
    local stage = getHalloweenStage()
    if not stage then
        UI.HalloweenStageLabel:SetText("Quest Stage: Not available")
    elseif stage > 6 then
        UI.HalloweenStageLabel:SetText("Quest Stage: Completed")
    else
        UI.HalloweenStageLabel:SetText(string.format("Quest Stage: %d / 6", stage))
    end
end

local function getUpgradeCost(offerDef, level)
    if not offerDef then return 0 end
    if offerDef.Costs and offerDef.Costs[level] then
        return offerDef.Costs[level]
    end
    if type(offerDef.CostAnchors) == "table" and #offerDef.CostAnchors >= 2 then
        local costAnchors = offerDef.CostAnchors
        local idx = 1
        while idx < #costAnchors - 1 and costAnchors[idx + 1][1] < level do
            idx = idx + 1
        end
        local k1 = costAnchors[idx][1]
        local v1 = costAnchors[idx][2]
        local k2 = costAnchors[idx + 1][1]
        local v2 = costAnchors[idx + 1][2]
        if k1 < k2 and v1 > 0 then
            return math.floor(v1 * ((v2 / v1) ^ (1 / (k2 - k1))) ^ (level - k1))
        end
    end
    if offerDef.CostBase and offerDef.CostScale then
        return math.floor(offerDef.CostBase * (offerDef.CostScale ^ (level - 1)))
    end
    return 0
end

local function getUpgradeOffers(forceFetch)
    local now = os.time()
    if forceFetch or not State.CachedUpgradeState or (now - State.CachedUpgradeStateFetchedAt >= 4) then
        local upgGetState = Remotes:FindFirstChild("UpgradesStoreGetState")
        if upgGetState then
            pcall(function()
                local state = upgGetState:InvokeServer()
                if type(state) == "table" then
                    State.CachedUpgradeState = state
                    State.CachedUpgradeStateFetchedAt = now
                end
            end)
        end
    end

    local levels = (State.CachedUpgradeState and type(State.CachedUpgradeState) == "table" and State.CachedUpgradeState.levels) or {}
    local offersDef = (Constants and Constants.UpgradesStore and Constants.UpgradesStore.Offers) or {}
    local offers = {}

    for id, off in pairs(offersDef) do
        local curLvl = tonumber(levels[id]) or 0
        local maxLvl = tonumber(off.MaxLevels) or 0
        local isMax = curLvl >= maxLvl
        local nextCost = getUpgradeCost(off, curLvl + 1)
        local title = off.Label or id
        local cleanName = string.format("%s - %s", id, title)

        table.insert(offers, {
            id = id,
            title = title,
            currentLevel = curLvl,
            maxLevel = maxLvl,
            isMax = isMax,
            nextCost = nextCost,
            displayName = cleanName
        })
    end

    table.sort(offers, function(a, b)
        local tA, oA = string.match(a.id, "T(%d+)O(%d+)")
        local tB, oB = string.match(b.id, "T(%d+)O(%d+)")
        tA = tonumber(tA) or 0
        tB = tonumber(tB) or 0
        oA = tonumber(oA) or 0
        oB = tonumber(oB) or 0
        if tA ~= tB then return tA < tB end
        return oA < oB
    end)

    return offers, State.CachedUpgradeState
end

local function getUpgradeDropdownList()
    local list = {}
    local offers = getUpgradeOffers(false)
    for _, off in ipairs(offers) do
        table.insert(list, off.displayName)
    end
    return list
end

local function buyUpgradeOffer(offerId)
    local upgPurch = Remotes:FindFirstChild("UpgradesStorePurchase")
    if not upgPurch then return false end
    local success, res = pcall(function()
        return upgPurch:InvokeServer(offerId)
    end)
    return success and res == true
end

local function isUpgradeSelected(off)
    if not State.SelectedUpgrades then return false end
    if type(State.SelectedUpgrades) == "table" then
        for k, v in pairs(State.SelectedUpgrades) do
            local selStr = nil
            if type(v) == "string" then
                selStr = v
            elseif type(v) == "table" and v.Name then
                selStr = v.Name
            elseif type(k) == "string" and (v == true or v == 1) then
                selStr = k
            end
            if selStr and (selStr == off.displayName or string.find(selStr, off.id, 1, true) or (off.title and string.find(selStr, off.title, 1, true))) then
                return true
            end
        end
    elseif type(State.SelectedUpgrades) == "string" then
        if State.SelectedUpgrades == off.displayName or string.find(State.SelectedUpgrades, off.id, 1, true) or (off.title and string.find(State.SelectedUpgrades, off.title, 1, true)) then
            return true
        end
    end
    return false
end

local function executeUpgradePurchases()
    local offers = getUpgradeOffers(false)
    local boughtCount = 0
    local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)

    for _, off in ipairs(offers) do
        if not off.isMax and isUpgradeSelected(off) then
            if currentCash >= off.nextCost then
                local res = buyUpgradeOffer(off.id)
                if res then
                    boughtCount = boughtCount + 1
                    currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)
                    if UI.UpgradeLastPurchaseLabel then
                        UI.UpgradeLastPurchaseLabel:SetText("Last Purchased: " .. off.title)
                    end
                end
            end
        end
    end

    return boughtCount
end

local function getExcludedRaritySet()
    local excluded = {}
    local sel = State.SellExcludedRarities
    if type(sel) == "table" then
        for k, v in pairs(sel) do
            local rarityStr = nil
            if type(v) == "string" then
                rarityStr = v
            elseif type(v) == "table" and v.Name then
                rarityStr = v.Name
            elseif type(k) == "string" and (v == true or v == 1) then
                rarityStr = k
            end
            if rarityStr then
                excluded[rarityStr] = true
            end
        end
    elseif type(sel) == "string" and sel ~= "" then
        excluded[sel] = true
    end
    return excluded
end

local function executeAutoSell()
    local excluded = getExcludedRaritySet()

    if not next(excluded) then
        local sellAllReq = Remotes:FindFirstChild("BackpackSellAllRequest")
        if sellAllReq then
            pcall(function() sellAllReq:InvokeServer() end)
        end
        return
    end

    local sellSelected = Remotes:FindFirstChild("BackpackSellSelectedRequest")
    local getSummary = Remotes:FindFirstChild("BackpackCharSummaryGet")
    if not sellSelected or not getSummary then
        return
    end

    local ok, summary = pcall(function() return getSummary:InvokeServer() end)
    if not ok or type(summary) ~= "table" then
        return
    end

    local pending = 0
    for groupKey, info in pairs(summary) do
        local rarity = type(info) == "table" and info.ra or nil
        if not rarity or not excluded[rarity] then
            pending = pending + 1
            task.spawn(function()
                pcall(function() sellSelected:InvokeServer(groupKey) end)
                pending = pending - 1
            end)
        end
    end

    while pending > 0 do
        task.wait()
    end
end

local function buyAllAffordableUpgrades()
    local offers = getUpgradeOffers(true)
    local boughtCount = 0
    local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)

    for _, off in ipairs(offers) do
        if not off.isMax and currentCash >= off.nextCost then
            local res = buyUpgradeOffer(off.id)
            if res then
                boughtCount = boughtCount + 1
                currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)
                if UI.UpgradeLastPurchaseLabel then
                    UI.UpgradeLastPurchaseLabel:SetText("Last Purchased: " .. off.title)
                end
            end
        end
    end

    getUpgradeOffers(true)
    return boughtCount
end

local function updateUpgradesUI()
    local offers = getUpgradeOffers(false)
    if UI.UpgradeStatusLabel then
        local selCount = 0
        for _, off in ipairs(offers) do
            if isUpgradeSelected(off) then
                selCount = selCount + 1
            end
        end
        UI.UpgradeStatusLabel:SetText(string.format("Selected Upgrades: %d / %d", selCount, #offers))
    end
    if UI.UpgradeAffordableLabel then
        local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)
        local affCount = 0
        for _, off in ipairs(offers) do
            if not off.isMax and currentCash >= off.nextCost then
                affCount = affCount + 1
            end
        end
        UI.UpgradeAffordableLabel:SetText(string.format("Affordable Upgrades: %d / %d", affCount, #offers))
    end
end

local function getResearchOverview(forceFetch)
    local now = os.time()
    if forceFetch or not State.CachedResearchOverview or (now - State.CachedResearchFetchedAt >= 4) then
        local resGetData = Remotes:FindFirstChild("ResearchGetData")
        if resGetData then
            pcall(function()
                local data = resGetData:InvokeServer()
                if type(data) == "table" then
                    local ownedMap = {}
                    for _, id in ipairs(data.owned or {}) do
                        ownedMap[id] = true
                    end
                    
                    local activeMap = {}
                    local activeList = {}
                    for _, act in ipairs(data.active or {}) do
                        if act.id then
                            activeMap[act.id] = act
                            table.insert(activeList, act)
                        end
                    end
                    
                    local slots = tonumber(data.slots) or 1
                    
                    local nodesFolder = workspace:FindFirstChild("WorldsFolder")
                    if nodesFolder then nodesFolder = nodesFolder:FindFirstChild("Research") end
                    if nodesFolder then nodesFolder = nodesFolder:FindFirstChild("Nodes") end
                    
                    local availableNodes = {}
                    local allNodes = {}
                    
                    local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)
                    local currentGems = tonumber(LocalPlayer:GetAttribute("GemsNumber") or 0)
                    
                    if nodesFolder then
                        for _, child in pairs(nodesFolder:GetChildren()) do
                            if child:IsA("BasePart") and child.Name ~= "Center" then
                                local id = child.Name
                                local snapTo = tostring(child:GetAttribute("SnapTo") or "")
                                local name = tostring(child:GetAttribute("DisplayName") or id)
                                local desc = tostring(child:GetAttribute("Description") or "")
                                local timeSec = tonumber(child:GetAttribute("TimeSeconds")) or 0
                                local costCash = tonumber(child:GetAttribute("CostCash")) or 0
                                local costGems = tonumber(child:GetAttribute("CostGems")) or 0
                                
                                local isOwned = ownedMap[id] == true
                                local isActive = activeMap[id] ~= nil
                                local reqMet = (snapTo == "" or snapTo == "Center" or ownedMap[snapTo] == true or not nodesFolder:FindFirstChild(snapTo))
                                local isAvailable = (not isOwned) and (not isActive) and reqMet
                                local canAfford = isAvailable and (currentCash >= costCash) and (currentGems >= costGems)
                                
                                local nodeInfo = {
                                    id = id,
                                    name = name,
                                    desc = desc,
                                    snapTo = snapTo,
                                    timeSec = timeSec,
                                    costCash = costCash,
                                    costGems = costGems,
                                    isOwned = isOwned,
                                    isActive = isActive,
                                    isAvailable = isAvailable,
                                    canAfford = canAfford,
                                    displayName = string.format("%s - %s - $%s - Gems: %s", id, name, formatNumber(costCash), formatNumber(costGems))
                                }
                                table.insert(allNodes, nodeInfo)
                                if isAvailable then
                                    table.insert(availableNodes, nodeInfo)
                                end
                            end
                        end
                    end
                    
                    State.CachedResearchOverview = {
                        slots = slots,
                        activeList = activeList,
                        activeMap = activeMap,
                        ownedMap = ownedMap,
                        availableNodes = availableNodes,
                        allNodes = allNodes
                    }
                    State.CachedResearchFetchedAt = now
                end
            end)
        end
    end
    return State.CachedResearchOverview
end

local function getResearchDropdownList()
    local list = {"Auto Best Priority"}
    local overview = getResearchOverview(true)
    if overview and overview.availableNodes then
        for _, n in ipairs(overview.availableNodes) do
            table.insert(list, n.displayName)
        end
    end
    return list
end

local function startResearchNode(nodeId)
    local resStart = Remotes:FindFirstChild("ResearchStart")
    if not resStart then return false end
    local success, res = pcall(function()
        return resStart:InvokeServer(nodeId)
    end)
    if success and type(res) == "table" and res.ok then
        getResearchOverview(true)
        return true
    end
    return false
end

local function updateResearchUI()
    local overview = getResearchOverview(false)
    if not overview then return end
    
    local activeCount = #overview.activeList
    local maxSlots = overview.slots
    
    if UI.ResearchSlotsLabel then
        UI.ResearchSlotsLabel:SetText(string.format("Researchers: %d/%d %s", activeCount, maxSlots, (activeCount >= maxSlots and "Busy" or "Available")))
    end
    
    if UI.ResearchActiveLabel then
        if activeCount > 0 then
            local activeTexts = {}
            for _, act in ipairs(overview.activeList) do
                local rem = math.max(0, (act.e or 0) - os.time())
                table.insert(activeTexts, string.format("%s - %s left", tostring(act.id), formatTime(rem)))
            end
            UI.ResearchActiveLabel:SetText("Active: " .. table.concat(activeTexts, ", "))
        else
            UI.ResearchActiveLabel:SetText("Active: None - Idle")
        end
    end
    
    if UI.ResearchNextReadyLabel then
        local affordableList = {}
        for _, node in ipairs(overview.availableNodes) do
            if node.canAfford then
                table.insert(affordableList, node)
            end
        end
        if #affordableList > 0 then
            local first = affordableList[1]
            UI.ResearchNextReadyLabel:SetText(string.format("Affordable: %s - %s", first.name, formatTime(first.timeSec)))
        else
            UI.ResearchNextReadyLabel:SetText("Affordable: None - Need Cash or Gems")
        end
    end
end

local function executeAutoResearch()
    local overview = getResearchOverview()
    if not overview then return end
    
    updateResearchUI()
    
    if #overview.activeList >= overview.slots then
        return
    end
    
    local candidate = nil
    
    if State.SelectedSpecificResearch ~= "Auto Best Priority" then
        for _, node in ipairs(overview.availableNodes) do
            if node.displayName == State.SelectedSpecificResearch or string.find(State.SelectedSpecificResearch, node.id) then
                if node.canAfford then
                    candidate = node
                end
                break
            end
        end
    end
    
    if not candidate then
        local candidates = {}
        for _, node in ipairs(overview.availableNodes) do
            if node.canAfford then
                table.insert(candidates, node)
            end
        end
        
        if #candidates > 0 then
            if State.ResearchPriorityMode == "Shortest Time First" then
                table.sort(candidates, function(a, b) return a.timeSec < b.timeSec end)
            elseif State.ResearchPriorityMode == "Lowest Cash First" then
                table.sort(candidates, function(a, b) return a.costCash < b.costCash end)
            elseif State.ResearchPriorityMode == "Lowest Gems First" then
                table.sort(candidates, function(a, b) return a.costGems < b.costGems end)
            end
            candidate = candidates[1]
        end
    end
    
    if candidate then
        startResearchNode(candidate.id)
        updateResearchUI()
    end
end

local function getAllGamePotions()
    local list = {}
    local potionsFolder = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Potions")
    if potionsFolder then
        for _, child in pairs(potionsFolder:GetChildren()) do
            if child:IsA("Tool") and not table.find(list, child.Name) then
                table.insert(list, child.Name)
            end
        end
    end
    
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, tool in pairs(backpack:GetChildren()) do
            if string.find(tool.Name:lower(), "potion") and not table.find(list, tool.Name) then
                table.insert(list, tool.Name)
            end
        end
    end
    
    table.sort(list)
    return list
end

local function getRarityDropdownList()
    local order = (Constants and Constants.RarityOrder) or {
        "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Cosmic",
        "Secret", "Rainbow", "Ascended", "Divine", "Supreme", "Celestial",
        "Ancient", "God", "Omniscient", "Transcendent", "Exclusive"
    }
    local list = {}
    for _, r in ipairs(order) do
        table.insert(list, r)
    end
    return list
end

local function getPotionDropdownList()
    local list = {}
    local allPots = getAllGamePotions()
    for _, potName in ipairs(allPots) do
        table.insert(list, potName)
    end
    return list
end

local function getInventoryPotionsCount()
    local count = 0
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local char = LocalPlayer.Character
    if backpack then
        for _, tool in pairs(backpack:GetChildren()) do
            if string.find(tool.Name:lower(), "potion") then
                count = count + 1
            end
        end
    end
    if char then
        for _, tool in pairs(char:GetChildren()) do
            if tool:IsA("Tool") and string.find(tool.Name:lower(), "potion") then
                count = count + 1
            end
        end
    end
    return count
end

local function usePotionByName(potionName)
    local char = getCharacter()
    local backpack = LocalPlayer:WaitForChild("Backpack")
    
    local tool = char:FindFirstChild(potionName) or backpack:FindFirstChild(potionName)
    if tool then
        local previousTool = char:FindFirstChildOfClass("Tool")
        if tool.Parent ~= char then
            tool.Parent = char
            task.wait(0.05)
        end
        local potUseRemote = Remotes:FindFirstChild("PotionUse")
        if potUseRemote then
            local success, res = pcall(function()
                return potUseRemote:InvokeServer(tool)
            end)
            if success and res == true then
                if UI.PotionLastUsedLabel then
                    UI.PotionLastUsedLabel:SetText("Last Used: " .. potionName)
                end
            end
        end
        if State.ReEquipRodAfterPotion and previousTool and previousTool.Parent and previousTool ~= tool then
            task.wait(0.05)
            previousTool.Parent = char
        end
        return true
    end
    return false
end

local function executePotionUses()
    local usedCount = 0
    if type(State.SelectedPotionsToUse) == "table" then
        for _, potName in ipairs(State.SelectedPotionsToUse) do
            if usePotionByName(potName) then
                usedCount = usedCount + 1
                task.wait(0.1)
            end
        end
    elseif type(State.SelectedPotionsToUse) == "string" and State.SelectedPotionsToUse ~= "" then
        if usePotionByName(State.SelectedPotionsToUse) then
            usedCount = usedCount + 1
        end
    end
    
    if UI.PotionInventoryLabel then
        UI.PotionInventoryLabel:SetText("Potions in Inventory: " .. tostring(getInventoryPotionsCount()))
    end
    
    return usedCount
end

local function placeBestPlot()
    collectAllPlotCash()
    local bpEquip = Remotes:FindFirstChild("BackpackEquipBest")
    if bpEquip then
        pcall(function()
            bpEquip:FireServer()
        end)
        return true
    end
    return false
end

local function updatePlotInfo()
    local myPlot = getMyPlot()
    if not myPlot then
        if UI.PlotNameLabel then UI.PlotNameLabel:SetText("Plot: Not Found") end
        if UI.PlotStatusLabel then UI.PlotStatusLabel:SetText("Your Plot: Not Found") end
        return
    end

    local placedCount = 0
    local standCount = 0
    local fruitCount = 0

    for _, child in pairs(myPlot:GetChildren()) do
        if string.find(child.Name, "^Placed_") or (child:IsA("Model") and child.Name ~= "WikiPage" and child.Name ~= "ArrowPlot") then
            placedCount = placedCount + 1
        end
    end

    for _, desc in pairs(myPlot:GetDescendants()) do
        if desc.Name == "Collect" and desc:IsA("BasePart") then
            standCount = standCount + 1
        end
        if desc:IsA("ProximityPrompt") and desc.ActionText == "Collect" then
            fruitCount = fruitCount + 1
        end
    end

    if UI.PlotNameLabel then
        UI.PlotNameLabel:SetText("Plot: " .. myPlot.Name)
    end
    if UI.PlotStatusLabel then
        UI.PlotStatusLabel:SetText("Your Plot: " .. myPlot.Name)
    end
    if UI.PlotPlacedLabel then
        UI.PlotPlacedLabel:SetText("Placed Stands: " .. tostring(placedCount))
    end
    if UI.PlotCollectorsLabel then
        UI.PlotCollectorsLabel:SetText("Stand Collectors: " .. tostring(standCount))
    end
    if UI.PlotFruitsLabel then
        UI.PlotFruitsLabel:SetText("Garden Fruits: " .. tostring(fruitCount))
    end
end

local function claimIndexRewards()
    local idxRemote = Remotes:FindFirstChild("IndexClaimAllRewards")
    if idxRemote then
        local success, res = pcall(function()
            return idxRemote:InvokeServer()
        end)
        return success
    end
    return false
end

local function claimAllQuests()
    local claimedAny = false
    local qClaimAll = Remotes:FindFirstChild("QuestClaimAll")
    local qGetState = Remotes:FindFirstChild("QuestGetState")
    local qClaim = Remotes:FindFirstChild("QuestClaim")

    if qClaimAll then
        local success, res = pcall(function()
            return qClaimAll:InvokeServer()
        end)
        if success and type(res) == "table" and res.ok then
            claimedAny = true
        end
    end
    if not claimedAny and qGetState and qClaim then
        local success, state = pcall(function()
            return qGetState:InvokeServer()
        end)
        if success and type(state) == "table" and state.quests then
            for _, q in ipairs(state.quests) do
                if q.claimable and q.id then
                    pcall(function()
                        qClaim:InvokeServer(q.id)
                    end)
                    claimedAny = true
                end
            end
        end
    end
    return claimedAny
end

local function claimAllPlaytimeRewards()
    local claimRemote = Remotes:FindFirstChild("ClaimPlaytimeReward")
    local getStateRemote = Remotes:FindFirstChild("GetPlaytimeRewardsState")
    if not claimRemote then return 0 end
    local claimedCount = 0
    if getStateRemote then
        local success, state = pcall(function()
            return getStateRemote:InvokeServer()
        end)
        if success and type(state) == "table" and state.rewardStates then
            for i = 1, (state.totalRewards or #state.rewardStates) do
                local r = state.rewardStates[i]
                if r and not r.claimed and (r.ready or (tonumber(r.remaining) or 0) <= 0) then
                    local ok, res = pcall(function()
                        return claimRemote:InvokeServer(i)
                    end)
                    if ok and res and res.ok then
                        claimedCount = claimedCount + 1
                    end
                end
            end
        end
    end
    return claimedCount
end

local function spinWheel()
    local spinRemote = Remotes:FindFirstChild("Spin")
    if spinRemote then
        pcall(function()
            spinRemote:FireServer()
        end)
    end
end

local function claimDailyRewards()
    local getState = Remotes:FindFirstChild("GetDailyRewardsState")
    local claim = Remotes:FindFirstChild("ClaimDailyReward")
    if not getState or not claim then return 0 end
    local ok, state = pcall(function()
        return getState:InvokeServer()
    end)
    if not ok or type(state) ~= "table" then return 0 end

    local unlocked = tonumber(state.unlockedDay) or 0
    local mask = tonumber(state.claimedMask) or 0
    local lastDay = math.min(unlocked, tonumber(state.totalDays) or 7)
    local claimed = 0
    for day = 1, lastDay do
        if bit32.band(mask, bit32.lshift(1, day - 1)) == 0 then
            local success, res = pcall(function()
                return claim:InvokeServer(day)
            end)
            if success and type(res) == "table" and res.ok then
                claimed = claimed + 1
            end
        end
    end
    return claimed
end

function Features.getEventNames()
    local list = {}
    local folder = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("TypeEvents")
    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            if string.sub(child.Name, 1, 2) ~= "A=" then
                table.insert(list, child.Name)
            end
        end
    end
    table.sort(list)
    return list
end

function Features.getHoldCharacterOptions()
    local labels = {}
    local keysByLabel = {}
    local getSummary = Remotes:FindFirstChild("BackpackCharSummaryGet")
    if not getSummary then return labels, keysByLabel end
    local ok, summary = pcall(function()
        return getSummary:InvokeServer()
    end)
    if not ok or type(summary) ~= "table" then return labels, keysByLabel end

    for key, info in pairs(summary) do
        if type(key) == "string" and string.sub(key, 1, 2) == "C|" and type(info) == "table" then
            local label = string.format("%s [%s]", tostring(info.n or key), tostring(info.ra or "?"))
            if type(info.ty) == "string" and info.ty ~= "" then
                label = label .. " - " .. info.ty
            end
            if keysByLabel[label] then
                label = label .. " (" .. key .. ")"
            end
            keysByLabel[label] = key
            table.insert(labels, label)
        end
    end
    table.sort(labels)
    return labels, keysByLabel
end

function Features.fireHold(key)
    local remote = Remotes:FindFirstChild("BackpackHoldCharacter")
    if not remote then return false end
    return pcall(function()
        remote:FireServer(key)
    end)
end

function Features.resolveEventNames(state)
    local names = {}
    for _, candidate in pairs({state.eventName, state.gradientName, state.eventTitle, state.name}) do
        if tostring(candidate) ~= "" then
            table.insert(names, tostring(candidate))
        end
    end
    return names
end

function Features.isEventSelected(state)
    if #State.EventHoldEvents == 0 then return true end
    for _, candidate in ipairs(Features.resolveEventNames(state)) do
        if table.find(State.EventHoldEvents, candidate) then
            return true
        end
    end
    return false
end

function Features.setEventStatus(text)
    if UI.EventStatusLabel then
        UI.EventStatusLabel:SetText(text)
    end
end

function Features.applyEventState(state)
    state = type(state) == "table" and state or {}
    local active = state.active == true
    local names = Features.resolveEventNames(state)
    local name = names[1] or "Unknown"
    State.CurrentEventName = active and name or ""

    if active and not State.EventWasActive and State.EventNotifyEnabled then
        pcall(function()
            Library:Notify({
                Title = "Event Started",
                Description = tostring(state.eventTitle or name),
                Time = 6
            })
        end)
    end
    State.EventWasActive = active

    local selected = Features.isEventSelected(state) or (State.EventHoldActive and #names == 0)
    local wantsHold = active and State.AutoEventHoldEnabled and State.EventHoldCharacterLabel ~= "" and selected

    if wantsHold then
        State.EventInactiveSince = nil
        if not State.EventHoldActive then
            local _, keysByLabel = Features.getHoldCharacterOptions()
            local key = keysByLabel[State.EventHoldCharacterLabel]
            if key and Features.fireHold(key) then
                State.EventHoldActive = true
            else
                Features.setEventStatus("Status: Selected character not found")
                return
            end
        end
        Features.setEventStatus("Status: Holding " .. State.EventHoldCharacterLabel .. " during " .. name)
        return
    end

    if State.EventHoldActive then
        local now = os.clock()
        State.EventInactiveSince = State.EventInactiveSince or now
        if now - State.EventInactiveSince < 3 and State.AutoEventHoldEnabled then
            return
        end
        State.EventInactiveSince = nil
        State.EventHoldActive = false
        if State.EventHoldReleaseAfter then
            Features.fireHold("")
        end
    end

    if active then
        Features.setEventStatus("Status: Event " .. name .. " running - not holding")
    else
        Features.setEventStatus("Status: Waiting for event")
    end
end

function Features.pollEventState()
    local remote = Remotes:FindFirstChild("GetTypeEventState")
    if not remote then return end
    local ok, state = pcall(function()
        return remote:InvokeServer()
    end)
    if ok then
        Features.applyEventState(state)
    end
end

if getgenv().FishSuiteConnections then
    for _, conn in ipairs(getgenv().FishSuiteConnections) do
        pcall(function() conn:Disconnect() end)
    end
end
getgenv().FishSuiteConnections = {}

local rebUpdatedRemote = Remotes:FindFirstChild("RebirthStateUpdated")
if rebUpdatedRemote then
    local rebConn = rebUpdatedRemote.OnClientEvent:Connect(function()
        updateRebirthInfo()
    end)
    table.insert(getgenv().FishSuiteConnections, rebConn)
end

local rebNotifyRemote = Remotes:FindFirstChild("RebirthClientNotify")
if rebNotifyRemote then
    local notifyConn = rebNotifyRemote.OnClientEvent:Connect(function(...)
        updateRebirthInfo()
    end)
    table.insert(getgenv().FishSuiteConnections, notifyConn)
end

local boostUpdatedRemote = Remotes:FindFirstChild("BoostsStoreUpdated")
if boostUpdatedRemote then
    local boostConn = boostUpdatedRemote.OnClientEvent:Connect(function()
        getBoostOffers(true)
        if UI.BoostStatusLabel then
            UI.BoostStatusLabel:SetText("Shop Restocked / Updated!")
        end
        if State.AutoBuyBoostsEnabled then
            executeBoostPurchases()
        end
    end)
    table.insert(getgenv().FishSuiteConnections, boostConn)
end

local upgUpdatedRemote = Remotes:FindFirstChild("UpgradesStoreUpdated")
if upgUpdatedRemote then
    local upgConn = upgUpdatedRemote.OnClientEvent:Connect(function()
        getUpgradeOffers(true)
        updateUpgradesUI()
        if State.AutoBuyUpgradesEnabled then
            executeUpgradePurchases()
        end
    end)
    table.insert(getgenv().FishSuiteConnections, upgConn)
end

local resUpdatedRemote = Remotes:FindFirstChild("ResearchUpdate")
if resUpdatedRemote then
    local resConn = resUpdatedRemote.OnClientEvent:Connect(function()
        getResearchOverview(true)
        updateResearchUI()
        if State.AutoResearchEnabled then
            executeAutoResearch()
        end
    end)
    table.insert(getgenv().FishSuiteConnections, resConn)
end

local questChangedRemote = Remotes:FindFirstChild("QuestStateChanged")
if questChangedRemote then
    local qConn = questChangedRemote.OnClientEvent:Connect(function(state)
        if State.AutoClaimQuestsEnabled and state and type(state) == "table" and ((state.claimableCount and state.claimableCount > 0) or state.quests) then
            claimAllQuests()
        end
    end)
    table.insert(getgenv().FishSuiteConnections, qConn)
end

local playChangedRemote = Remotes:FindFirstChild("PlaytimeRewardsStateChanged")
if playChangedRemote then
    local pConn = playChangedRemote.OnClientEvent:Connect(function(state)
        if State.AutoClaimPlaytimeEnabled then
            claimAllPlaytimeRewards()
        end
    end)
    table.insert(getgenv().FishSuiteConnections, pConn)
end

local typeEventConnRemote = Remotes:FindFirstChild("TypeEventState")
if typeEventConnRemote then
    local typeEventConn = typeEventConnRemote.OnClientEvent:Connect(function(state)
        Features.applyEventState(state)
    end)
    table.insert(getgenv().FishSuiteConnections, typeEventConn)
end

local cashAttrConn = LocalPlayer:GetAttributeChangedSignal("CashNumber"):Connect(function()
    if UI.RebirthProgressLabel and State.NextRebirthCost > 0 then
        local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)
        local pct = math.clamp((currentCash / State.NextRebirthCost) * 100, 0, 100)
        UI.RebirthProgressLabel:SetText(string.format("Cash: %s / %s - %.1f%%", formatNumber(currentCash), tostring(State.NextRebirthCostText), pct))
        if State.AutoRebirthEnabled and currentCash >= State.NextRebirthCost then
            tryRebirth()
        end
    end
end)
table.insert(getgenv().FishSuiteConnections, cashAttrConn)

local function updateRodUI()
    if UI.CurrentRodLabel then
        local rod = getEquippedRod()
        UI.CurrentRodLabel:SetText("Current Rod: " .. (rod and rod.Name or "None"))
    end
end

local backpackObj = LocalPlayer:WaitForChild("Backpack")
local bpAddConn = backpackObj.ChildAdded:Connect(function(child)
    if UI.PotionInventoryLabel then
        UI.PotionInventoryLabel:SetText("Potions in Inventory: " .. tostring(getInventoryPotionsCount()))
    end
    updateRodUI()
    refreshRodDropdownList()
    if State.AutoEquipRodEnabled and child:IsA("Tool") then
        task.defer(function()
            equipSelectedOrBestRod()
            updateRodUI()
        end)
    end
end)
local bpRemConn = backpackObj.ChildRemoved:Connect(function()
    if UI.PotionInventoryLabel then
        UI.PotionInventoryLabel:SetText("Potions in Inventory: " .. tostring(getInventoryPotionsCount()))
    end
    updateRodUI()
    refreshRodDropdownList()
end)
table.insert(getgenv().FishSuiteConnections, bpAddConn)
table.insert(getgenv().FishSuiteConnections, bpRemConn)

local function setupCharRodTracking(char)
    if not char then return end
    local cAdd = char.ChildAdded:Connect(function(c)
        if c:IsA("Tool") then
            updateRodUI()
            refreshRodDropdownList()
        end
    end)
    local cRem = char.ChildRemoved:Connect(function(c)
        if c:IsA("Tool") then
            updateRodUI()
            refreshRodDropdownList()
            if State.AutoEquipRodEnabled then
                task.defer(function()
                    equipSelectedOrBestRod()
                    updateRodUI()
                end)
            end
        end
    end)
    table.insert(getgenv().FishSuiteConnections, cAdd)
    table.insert(getgenv().FishSuiteConnections, cRem)
end

if LocalPlayer.Character then
    setupCharRodTracking(LocalPlayer.Character)
end
local charConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
    setupCharRodTracking(newChar)
    updateFreezeState()
end)
table.insert(getgenv().FishSuiteConnections, charConn)

local fishStateRemote = Remotes:FindFirstChild("FishingState")
if fishStateRemote then
    local stateConnection = fishStateRemote.OnClientEvent:Connect(function(data)
        if type(data) ~= "table" then return end
        
        State.LastFishEventTime = tick()

        if data.kind == "Completed" or data.kind == "Catch" then
            State.IsFishingActive = false
            State.LastCompletedTime = tick()
            State.LastCastTime = tick() - 1
            State.FishCaughtCount = State.FishCaughtCount + 1
            if type(data.rewards) == "table" and sendCatchWebhook then
                for _, reward in ipairs(data.rewards) do
                    task.spawn(sendCatchWebhook, reward)
                end
            end
            if UI.FishCaughtLabel then
                UI.FishCaughtLabel:SetText("Fishes Caught: " .. tostring(State.FishCaughtCount))
            end
            if UI.FishStatusLabel then
                UI.FishStatusLabel:SetText("Status: Fish Caught!")
            end
        elseif data.kind == "Denied" or data.kind == "Failed" or data.kind == "Cancelled" then
            State.IsFishingActive = false
            State.LastCastTime = data.reason == "BUSY" and tick() + 1 or tick() - 1
            if UI.FishStatusLabel then
                UI.FishStatusLabel:SetText("Status: Idle - " .. tostring(data.reason or "Ready"))
            end
        elseif data.kind == "Started" then
            State.IsFishingActive = true
            if UI.FishStatusLabel then
                UI.FishStatusLabel:SetText("Status: Waiting for bite...")
            end
        elseif data.kind == "Progress" or (data.requiredClicks and data.requiredClicks > 0) then
            if tick() - State.LastCompletedTime < 0.4 then return end
            State.IsFishingActive = true
            if UI.FishStatusLabel then
                local req = data.requiredClicks or 1
                local cur = math.floor(data.clicks or 0)
                UI.FishStatusLabel:SetText(string.format("Status: Reeling in - %d/%d", cur, req))
            end

            if State.AutoReelEnabled and not State.IsReeling then
                State.IsReeling = true
                local fishClickRemote = Remotes:FindFirstChild("FishingClick")

                task.spawn(function()
                    while State.AutoReelEnabled and State.IsFishingActive do
                        if fishClickRemote then
                            fishClickRemote:FireServer()
                        end
                        if State.ClickSpeed > 0 then
                            task.wait(State.ClickSpeed)
                        else
                            task.wait()
                        end
                    end
                    State.IsReeling = false
                end)
            end
        end
    end)
    table.insert(getgenv().FishSuiteConnections, stateConnection)
end

local loopConnection = RunService.Heartbeat:Connect(function()
    local now = tick()
    
    if State.AutoEquipRodEnabled and (now - State.LastRodCheckTime >= 0.5) then
        State.LastRodCheckTime = now
        equipSelectedOrBestRod()
        updateRodUI()
    end

    if State.AutoCastEnabled and State.AutoCastOriginCFrame then
        local hrp = getRootPart()
        if hrp then
            local dist = (hrp.Position - State.AutoCastOriginCFrame.Position).Magnitude
            if dist >= 8.0 then
                local wasAnchored = hrp.Anchored
                if wasAnchored then
                    hrp.Anchored = false
                end
                hrp.CFrame = State.AutoCastOriginCFrame
                if wasAnchored or (State.FreezePositionEnabled and State.AutoCastEnabled) then
                    task.defer(function()
                        if State.FreezePositionEnabled and State.AutoCastEnabled and hrp then
                            hrp.Anchored = true
                        end
                    end)
                end
            end
        end
    end

    if State.FreezePositionEnabled and State.AutoCastEnabled then
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp and not hrp.Anchored then
            hrp.Anchored = true
        end
    end

    if State.AutoCastEnabled and State.IsFishingActive and (now - State.LastFishEventTime > 20) then
        State.IsFishingActive = false
    end

    if State.AutoCastEnabled and not State.IsFishingActive and (now - State.LastCastTime >= math.max(State.RecastDelay, 0.05)) then
        castLine()
    end
    
    if State.AutoCollectCashEnabled and (now - State.LastCollectTime >= State.CollectInterval) then
        State.LastCollectTime = now
        local count = collectAllPlotCash()
        if UI.CollectorCountLabel then
            UI.CollectorCountLabel:SetText("Active Stand Collectors: " .. tostring(count))
        end
    end

    if State.AutoCollectFruitsEnabled and (now - State.LastFruitCollectTime >= State.FruitCollectInterval) then
        State.LastFruitCollectTime = now
        collectAllFruits()
    end

    if State.AutoPlaceBestEnabled and (now - State.LastPlaceBestTime >= State.PlaceBestInterval) then
        State.LastPlaceBestTime = now
        placeBestPlot()
    end

    if State.AutoClaimIndexEnabled and (now - State.LastIndexClaimTime >= State.IndexClaimInterval) then
        State.LastIndexClaimTime = now
        claimIndexRewards()
    end

    if State.AutoClaimQuestsEnabled and (now - State.LastQuestClaimTime >= State.QuestClaimInterval) then
        State.LastQuestClaimTime = now
        claimAllQuests()
    end

    if State.AutoClaimPlaytimeEnabled and (now - State.LastPlaytimeClaimTime >= State.PlaytimeClaimInterval) then
        State.LastPlaytimeClaimTime = now
        claimAllPlaytimeRewards()
    end

    if State.AutoSpinWheelEnabled and (now - State.LastSpinWheelTime >= State.SpinWheelInterval) then
        State.LastSpinWheelTime = now
        spinWheel()
    end
    
    if State.AutoClaimDailyEnabled and (now - State.LastDailyClaimTime >= State.DailyClaimInterval) then
        State.LastDailyClaimTime = now
        task.spawn(claimDailyRewards)
    end

    if State.AutoUseAbilityEnabled and (now - State.LastAbilityUseTime >= State.AbilityInterval) then
        State.LastAbilityUseTime = now
        local rodAbility = Remotes:FindFirstChild("RodAbility")
        if rodAbility then
            pcall(function()
                rodAbility:FireServer()
            end)
        end
    end

    if State.AutoBaseUpgradeEnabled and (now - State.LastBaseUpgradeTime >= State.BaseUpgradeInterval) then
        State.LastBaseUpgradeTime = now
        executeBaseUpgrades()
    end

    if State.AutoBuyUnlockButtonsEnabled and (now - State.LastUnlockButtonsBuyTime >= State.UnlockButtonsBuyDelay) then
        State.LastUnlockButtonsBuyTime = now
        local bought = buyCheapestUnlockButton()
        if bought and UI.BaseUnlockButtonsStatusLabel then
            UI.BaseUnlockButtonsStatusLabel:SetText("Last Bought: " .. bought)
        end
    end

    if State.AutoRebirthEnabled and (now - State.LastRebirthCheck >= State.RebirthInterval) then
        State.LastRebirthCheck = now
        tryRebirth()
    end

    if State.AutoBuyRodEnabled and (now - State.LastRodBuyTime >= State.RodBuyDelay) then
        State.LastRodBuyTime = now
        local bought = buyCheapestNextRod()
        if bought and UI.RodBuyStatusLabel then
            UI.RodBuyStatusLabel:SetText("Last Bought: " .. bought)
        end
    end

    if State.AutoBuyBoostsEnabled and (now - State.LastBoostBuyTime >= State.BoostBuyInterval) then
        State.LastBoostBuyTime = now
        executeBoostPurchases()
    end

    if State.AutoBuyHalloweenEnabled and (now - State.LastHalloweenBuyTime >= State.HalloweenBuyInterval) then
        State.LastHalloweenBuyTime = now
        executeHalloweenPurchases(false, false)
    end

    if State.AutoHalloweenCandyEnabled and (now - State.LastHalloweenCandyTime >= State.HalloweenCandyInterval) then
        State.LastHalloweenCandyTime = now
        task.spawn(runHalloweenJob, collectHalloweenCandy)
    end

    if State.AutoHalloweenClaimEnabled and (now - State.LastHalloweenClaimTime >= State.HalloweenQuestInterval) then
        State.LastHalloweenClaimTime = now
        task.spawn(runHalloweenJob, claimHalloweenQuest)
    end

    if State.AutoHalloweenPickupsEnabled and (now - State.LastHalloweenPickupTime >= State.HalloweenQuestInterval) then
        State.LastHalloweenPickupTime = now
        task.spawn(runHalloweenJob, collectHalloweenQuestPickup)
    end

    if State.AutoBuyUpgradesEnabled and (now - State.LastUpgradeBuyTime >= State.UpgradeBuyInterval) then
        State.LastUpgradeBuyTime = now
        executeUpgradePurchases()
    end

    if State.AutoResearchEnabled and (now - State.LastResearchCheckTime >= State.ResearchCheckInterval) then
        State.LastResearchCheckTime = now
        executeAutoResearch()
    end

    if State.AutoUsePotionsEnabled and (now - State.LastPotionUseTime >= State.PotionUseInterval) then
        State.LastPotionUseTime = now
        executePotionUses()
    end
    
    if State.AutoSellEnabled and (now - State.LastSellTime >= State.SellInterval) then
        State.LastSellTime = now
        executeAutoSell()
    end
end)
table.insert(getgenv().FishSuiteConnections, loopConnection)

local loopSession = getgenv().FishSuiteConnections

task.spawn(function()
    local pollTicks = 0
    while task.wait(1) and getgenv().FishSuiteConnections == loopSession do
        pollTicks = pollTicks + 1
        if pollTicks % 2 == 0 then
            pcall(Features.pollEventState)
        end
        pcall(function()
            updatePlotInfo()
            updateRebirthInfo()
            
            local _, bState = getBoostOffers(false)
            if UI.BoostStatusLabel and bState and bState.restockEndTime and bState.serverTime then
                local elapsed = os.time() - State.CachedBoostStateFetchedAt
                local currentServer = (bState.serverTime or os.time()) + elapsed
                local remaining = math.max(0, (bState.restockEndTime or 0) - currentServer)
                if remaining > 0 then
                    UI.BoostStatusLabel:SetText(string.format("Restock In: %s", formatTime(remaining)))
                else
                    UI.BoostStatusLabel:SetText("Restock In: Ready - Restocked!")
                    getBoostOffers(true)
                end
            end
            
            updateUpgradesUI()
            updateResearchUI()
            updateHalloweenUI()
            updateHalloweenQuestUI()

            if UI.PotionInventoryLabel then
                UI.PotionInventoryLabel:SetText("Potions in Inventory: " .. tostring(getInventoryPotionsCount()))
            end
        end)
    end
end)

local pondList = {
    "Auto Raycast / Nearest",
    "PONDAREA1",
    "PONDAREA2",
    "PONDAREA7",
    "PONDAREA8",
    "PONDAREA9",
    "PONDAREA10",
    "PONDAREA11",
    "PONDAREA12"
}

local researchPriorityList = {"Shortest Time First", "Lowest Cash First", "Lowest Gems First"}

local function teleportToMyPlot()
    local plot = getMyPlot()
    if not plot then return end
    local home = plot:FindFirstChild("Home") or plot:FindFirstChild("PlotOwner") or plot:FindFirstChildOfClass("BasePart")
    if home then
        local hrp = getRootPart()
        hrp.CFrame = CFrame.new(home.Position + Vector3.new(0, 4, 0))
    end
end

local function buildFishTab(Tab)
    local controls = Tab:AddGroupbox({ Side = "Left", Name = "Auto Fishing Controls" })
    local stats = Tab:AddGroupbox({ Side = "Right", Name = "Fishing Statistics" })
    local actions = Tab:AddGroupbox({ Side = "Right", Name = "Manual Actions" })

    controls:AddToggle("Fish_AutoCast", {
        Text = "Auto Cast Line",
        Default = false,
        Callback = function(toggleState)
            State.AutoCastEnabled = toggleState
            if toggleState then
                State.AutoCastOriginCFrame = nil
                updateFreezeState()
                if not State.IsFishingActive then
                    castLine()
                end
            else
                State.AutoCastOriginCFrame = nil
                updateFreezeState()
                if UI.FishStatusLabel then
                    UI.FishStatusLabel:SetText("Status: Stopped")
                end
            end
        end
    })

    controls:AddToggle("Fish_FreezePosition", {
        Text = "Freeze Position while Fishing",
        Default = false,
        Callback = function(toggleState)
            State.FreezePositionEnabled = toggleState
            updateFreezeState()
        end
    })

    controls:AddToggle("Fish_AutoAbility", {
        Text = "Auto Use Ability",
        Default = false,
        Callback = function(toggleState)
            State.AutoUseAbilityEnabled = toggleState
            if toggleState then
                local rodAbility = Remotes:FindFirstChild("RodAbility")
                if rodAbility then
                    pcall(function()
                        rodAbility:FireServer()
                    end)
                end
            end
        end
    })

    controls:AddSlider("Fish_AbilityInterval", {
        Text = "Ability Interval",
        Min = 1,
        Max = 60,
        Default = 5,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.AbilityInterval = Value
        end
    })

    controls:AddToggle("Fish_AutoEquipRod", {
        Text = "Auto Equip Rod",
        Default = false,
        Callback = function(toggleState)
            State.AutoEquipRodEnabled = toggleState
            if toggleState then
                equipSelectedOrBestRod()
                updateRodUI()
            end
        end
    })

    UI.RodDropdown = controls:AddDropdown("Fish_SelectedRod", {
        Text = "Select Rod",
        Values = getRodDropdownList(),
        Default = "Best Rod",
        Callback = function(Selected)
            State.SelectedRodToEquip = unwrapSelected(Selected, "Best Rod")
            if State.AutoEquipRodEnabled then
                equipSelectedOrBestRod()
                updateRodUI()
            end
        end
    })

    controls:AddButton({
        Text = "Refresh Rod List",
        Func = function()
            if not UI.RodDropdown then return end
            State.CachedOwnedRodsList = {}
            pcall(function()
                UI.RodDropdown:SetValues(getRodDropdownList())
            end)
            State.CachedOwnedRodsList = getOwnedRods()
        end
    })

    UI.TargetPondDropdown = controls:AddDropdown("Fish_TargetPond", {
        Text = "Target Pond",
        Values = pondList,
        Default = "Auto Raycast / Nearest",
        Callback = function(Selected)
            State.SelectedTargetPond = unwrapSelected(Selected, "Auto Raycast / Nearest")
        end
    })

    controls:AddButton({
        Text = "Refresh Target Pond List",
        Func = function()
            if not UI.TargetPondDropdown then return end
            pcall(function()
                UI.TargetPondDropdown:SetValues(pondList)
            end)
        end
    })

    controls:AddToggle("Fish_AutoReel", {
        Text = "Auto Reel / Click",
        Default = true,
        Callback = function(toggleState)
            State.AutoReelEnabled = toggleState
        end
    })

    controls:AddSlider("Fish_CastDistance", {
        Text = "Cast Distance In Front",
        Min = 1.0,
        Max = 10.0,
        Default = 2.0,
        Rounding = 1,
        Suffix = " studs",
        Callback = function(Value)
            State.CastDistance = Value
        end
    })

    controls:AddSlider("Fish_ClickSpeed", {
        Text = "Reel Click Delay",
        Min = 0,
        Max = 0.1,
        Default = 0.01,
        Rounding = 3,
        Suffix = "s",
        Callback = function(Value)
            State.ClickSpeed = Value
        end
    })

    controls:AddSlider("Fish_RecastDelay", {
        Text = "Recast Delay",
        Min = 0,
        Max = 2.0,
        Default = 0.05,
        Rounding = 2,
        Suffix = "s",
        Callback = function(Value)
            State.RecastDelay = Value
        end
    })

    UI.FishStatusLabel = stats:AddLabel({ Text = "Status: Idle", DoesWrap = true })
    UI.FishCaughtLabel = stats:AddLabel({ Text = "Fishes Caught: 0", DoesWrap = true })
    local heldRod = getEquippedRod()
    UI.CurrentRodLabel = stats:AddLabel({ Text = "Current Rod: " .. (heldRod and heldRod.Name or "None"), DoesWrap = true })

    actions:AddButton({
        Text = "Manual Cast In Front",
        Func = function()
            castLine()
        end
    })

    actions:AddButton({
        Text = "Teleport to Selected Pond",
        Func = function()
            teleportToPond(State.SelectedTargetPond)
        end
    })

    actions:AddButton({
        Text = "Equip Selected Rod Now",
        Func = function()
            equipSelectedOrBestRod()
            updateRodUI()
        end
    })
end

local function buildFarmingTab(Tab)
    local cash = Tab:AddGroupbox({ Side = "Left", Name = "Plot Cash Collector" })
    local fruits = Tab:AddGroupbox({ Side = "Left", Name = "Garden Fruit Collector" })
    local navigation = Tab:AddGroupbox({ Side = "Left", Name = "Plot Navigation" })
    local rebirth = Tab:AddGroupbox({ Side = "Right", Name = "Auto Rebirth" })
    local sell = Tab:AddGroupbox({ Side = "Right", Name = "Inventory Selling" })

    cash:AddToggle("Farming_AutoCollect", {
        Text = "Auto Collect Cash",
        Default = false,
        Callback = function(toggleState)
            State.AutoCollectCashEnabled = toggleState
            if toggleState then
                collectAllPlotCash()
            end
        end
    })

    cash:AddSlider("Farming_CollectInterval", {
        Text = "Cash Interval",
        Min = 0.1,
        Max = 10.0,
        Default = 0.5,
        Rounding = 2,
        Suffix = "s",
        Callback = function(Value)
            State.CollectInterval = Value
        end
    })

    local myPlot = getMyPlot()
    UI.PlotStatusLabel = cash:AddLabel({ Text = "Your Plot: " .. (myPlot and myPlot.Name or "Not Found"), DoesWrap = true })
    UI.CollectorCountLabel = cash:AddLabel({ Text = "Active Stand Collectors: Ready", DoesWrap = true })

    cash:AddButton({
        Text = "Collect Stand Cash Now",
        Func = function()
            local count = collectAllPlotCash()
            if UI.CollectorCountLabel then
                UI.CollectorCountLabel:SetText("Active Stand Collectors: " .. tostring(count))
            end
        end
    })

    fruits:AddToggle("Farming_AutoFruits", {
        Text = "Auto Collect Fruits",
        Default = false,
        Tooltip = "While on, only teleports to a garden when fruit is actually ready, harvests everything there, then waits for more to grow. Returns you to where you started only when you turn this off.",
        Callback = function(toggleState)
            if toggleState then
                local hrp = getRootPart()
                State.FruitCollectOriginCFrame = hrp and hrp.CFrame or nil
                State.AutoCollectFruitsEnabled = true
                collectAllFruits()
            else
                State.AutoCollectFruitsEnabled = false
                local hrp = getRootPart()
                if hrp and State.FruitCollectOriginCFrame then
                    hrp.CFrame = State.FruitCollectOriginCFrame
                end
                State.FruitCollectOriginCFrame = nil
            end
        end
    })

    fruits:AddSlider("Farming_FruitInterval", {
        Text = "Check Interval",
        Min = 0.2,
        Max = 3.0,
        Default = 0.5,
        Rounding = 2,
        Suffix = "s",
        Tooltip = "How often (in seconds) the script checks whether any garden has fruit ready to harvest.",
        Callback = function(Value)
            State.FruitCollectInterval = Value
        end
    })

    fruits:AddLabel({ Text = "Note: Teleports to each garden's center to collect, then returns you to your spot", DoesWrap = true })

    fruits:AddButton({
        Text = "Collect All Fruits Now",
        Tooltip = "One-time harvest: visits every garden that currently has fruit ready, then brings you straight back.",
        Func = function()
            local hrp = getRootPart()
            local origCF = hrp and hrp.CFrame
            collectAllFruits()
            if hrp and origCF then
                hrp.CFrame = origCF
            end
        end
    })

    navigation:AddButton({
        Text = "Teleport to My Plot",
        Func = teleportToMyPlot
    })

    rebirth:AddToggle("Farming_AutoRebirth", {
        Text = "Auto Rebirth",
        Default = false,
        Callback = function(toggleState)
            State.AutoRebirthEnabled = toggleState
            if toggleState then
                tryRebirth()
            end
        end
    })

    rebirth:AddSlider("Farming_RebirthInterval", {
        Text = "Rebirth Check Interval",
        Min = 0.5,
        Max = 10.0,
        Default = 1.5,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.RebirthInterval = Value
        end
    })

    UI.RebirthInfoLabel = rebirth:AddLabel({ Text = "Rebirths: Loading...", DoesWrap = true })
    UI.RebirthCostLabel = rebirth:AddLabel({ Text = "Next Cost: Loading...", DoesWrap = true })
    UI.RebirthProgressLabel = rebirth:AddLabel({ Text = "Cash: Loading...", DoesWrap = true })

    rebirth:AddButton({
        Text = "Manual Rebirth Now",
        Func = function()
            local currentCash = tonumber(LocalPlayer:GetAttribute("CashNumber") or 0)
            if State.NextRebirthCost > 0 and currentCash < State.NextRebirthCost then
                updateRebirthInfo()
                return
            end
            tryRebirth()
        end
    })

    sell:AddToggle("Farming_AutoSell", {
        Text = "Auto Sell All Fish",
        Default = false,
        Callback = function(toggleState)
            State.AutoSellEnabled = toggleState
            if toggleState then
                executeAutoSell()
            end
        end
    })

    sell:AddDropdown("Farming_SellExcludedRarities", {
        Text = "Never Sell These Rarities",
        Values = getRarityDropdownList(),
        Default = {},
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Callback = function(Selected)
            State.SellExcludedRarities = Selected
        end
    })

    sell:AddLabel({ Text = "Fish of the rarities picked above are kept and skipped when selling. Leave empty to sell everything.", DoesWrap = true })

    sell:AddButton({
        Text = "Sell All Inventory Now",
        Func = function()
            executeAutoSell()
        end
    })
end

local function buildPlotsTab(Tab)
    local setup = Tab:AddGroupbox({ Side = "Left", Name = "Plot Base Setup" })
    local info = Tab:AddGroupbox({ Side = "Right", Name = "Base Information" })

    setup:AddToggle("Plots_AutoPlaceBest", {
        Text = "Auto Place Best",
        Default = false,
        Callback = function(toggleState)
            State.AutoPlaceBestEnabled = toggleState
            if toggleState then
                placeBestPlot()
            end
        end
    })

    setup:AddSlider("Plots_PlaceInterval", {
        Text = "Place Interval",
        Min = 5,
        Max = 60,
        Default = 10,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.PlaceBestInterval = Value
        end
    })

    setup:AddButton({
        Text = "Place Best Now",
        Func = function()
            placeBestPlot()
            updatePlotInfo()
        end
    })

    setup:AddLabel({ Text = "Note: Game automatically collects stand cash before placing", DoesWrap = true })

    UI.PlotNameLabel = info:AddLabel({ Text = "Plot: Checking...", DoesWrap = true })
    UI.PlotPlacedLabel = info:AddLabel({ Text = "Placed Stands: 0", DoesWrap = true })
    UI.PlotCollectorsLabel = info:AddLabel({ Text = "Stand Collectors: 0", DoesWrap = true })
    UI.PlotFruitsLabel = info:AddLabel({ Text = "Garden Fruits: 0", DoesWrap = true })

    info:AddButton({
        Text = "Teleport to My Plot",
        Func = teleportToMyPlot
    })
end

local function buildUnitUpgradesTab(Tab)
    local controls = Tab:AddGroupbox({ Side = "Left", Name = "Auto Unit Upgrades" })
    local unlock = Tab:AddGroupbox({ Side = "Left", Name = "Base Unlock Buttons" })
    local info = Tab:AddGroupbox({ Side = "Right", Name = "Unit Upgrade Status & Actions" })

    controls:AddToggle("Base_AutoUpgrade", {
        Text = "Enable Auto Unit Upgrades",
        Default = false,
        Tooltip = "Automatically levels up your placed pets/units in the background using the strategy picked below.",
        Callback = function(toggleState)
            State.AutoBaseUpgradeEnabled = toggleState
            if toggleState then
                executeBaseUpgrades()
            end
        end
    })

    controls:AddSlider("Base_UpgradeInterval", {
        Text = "Upgrade Check Interval",
        Min = 0.1,
        Max = 60.0,
        Default = 1.0,
        Rounding = 1,
        Suffix = "s",
        Tooltip = "How often (in seconds) the script checks for pets ready to level up while Auto Unit Upgrades is enabled.",
        Callback = function(Value)
            State.BaseUpgradeInterval = Value
        end
    })

    UI.BaseUpgradeDropdown = controls:AddDropdown("Base_SelectedTargets", {
        Text = "Upgrade Strategy (pick one or more)",
        Values = getBaseUpgradeDropdownList(),
        Default = {},
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Callback = function(Selected)
            State.SelectedBaseUpgradeTargets = Selected
        end
    })

    controls:AddLabel({ Text = "Weakest First = 1 level on your 3 lowest pets. Max Level Up = dumps all Food into 2 lowest pets. +10/+1 = bulk-levels the first eligible pet. Buy Plot Slot = unlocks a new pet slot. Nothing picked = defaults to Weakest First.", DoesWrap = true })

    controls:AddToggle("Base_PlotESP", {
        Text = "Show Plot Owner Labels (ESP)",
        Default = false,
        Tooltip = "Shows a floating name tag above every plot in the server so you can see who owns which base.",
        Callback = function(toggleState)
            State.PlotESPEnabled = toggleState
            updatePlotESP(toggleState)
        end
    })

    UI.BaseUpgradeStatusLabel = info:AddLabel({ Text = "Last Upgraded: None", DoesWrap = true })

    info:AddButton({
        Text = "Upgrade Units Now",
        Tooltip = "Runs one upgrade pass immediately using the strategy picked above, without waiting for Auto Unit Upgrades.",
        Func = function()
            executeBaseUpgrades()
        end
    })

    UI.BaseUnlockButtonsStatusLabel = unlock:AddLabel({ Text = "Last Bought: None", DoesWrap = true })

    unlock:AddToggle("Base_AutoBuyUnlockButtons", {
        Text = "Auto Buy Cheapest",
        Default = false,
        Callback = function(toggleState)
            State.AutoBuyUnlockButtonsEnabled = toggleState
        end
    })

    unlock:AddSlider("Base_UnlockButtonsBuyDelay", {
        Text = "Buy Delay",
        Min = 0.1,
        Max = 10.0,
        Default = 1.0,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.UnlockButtonsBuyDelay = Value
        end
    })

    unlock:AddButton({
        Text = "Buy Cheapest Once",
        Func = function()
            local bought = buyCheapestUnlockButton()
            if UI.BaseUnlockButtonsStatusLabel then
                UI.BaseUnlockButtonsStatusLabel:SetText("Last Bought: " .. (bought or "None affordable"))
            end
        end
    })
end

local function buildBoostsTab(Tab)
    local buy = Tab:AddGroupbox({ Side = "Left", Name = "Auto Buy Boosts" })
    local info = Tab:AddGroupbox({ Side = "Right", Name = "Shop Info & Actions" })

    buy:AddToggle("Boosts_AutoBuy", {
        Text = "Auto Buy Boosts",
        Default = false,
        Callback = function(toggleState)
            State.AutoBuyBoostsEnabled = toggleState
            if toggleState then
                executeBoostPurchases()
            end
        end
    })

    buy:AddSlider("Boosts_BuyInterval", {
        Text = "Buy Interval",
        Min = 1.0,
        Max = 10.0,
        Default = 2.0,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.BoostBuyInterval = Value
        end
    })

    UI.BoostsDropdown = buy:AddDropdown("Boosts_SelectedOffers", {
        Text = "Select Boosts",
        Values = getBoostOfferDropdownList(),
        Default = {},
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Callback = function(Selected)
            State.SelectedBoostOffers = Selected
        end
    })

    buy:AddButton({
        Text = "Refresh Boosts List",
        Func = function()
            if not UI.BoostsDropdown then return end
            pcall(function()
                UI.BoostsDropdown:SetValues(getBoostOfferDropdownList())
            end)
        end
    })

    buy:AddToggle("Boosts_StockCheck", {
        Text = "Only Buy If In Stock",
        Default = true,
        Callback = function(toggleState)
            State.OnlyBuyIfInStock = toggleState
        end
    })

    UI.BoostStatusLabel = info:AddLabel({ Text = "Restock In: Checking...", DoesWrap = true })
    UI.BoostLastPurchaseLabel = info:AddLabel({ Text = "Last Purchase: None", DoesWrap = true })

    info:AddButton({
        Text = "Buy Selected Boosts Now",
        Func = function()
            executeBoostPurchases()
        end
    })
end

local function buildShopUpgradesTab(Tab)
    local buy = Tab:AddGroupbox({ Side = "Left", Name = "Auto Buy Upgrades" })
    local info = Tab:AddGroupbox({ Side = "Right", Name = "Upgrade Status & Actions" })

    buy:AddToggle("Upgrades_AutoBuy", {
        Text = "Auto Buy Upgrades",
        Default = false,
        Callback = function(toggleState)
            State.AutoBuyUpgradesEnabled = toggleState
            if toggleState then
                executeUpgradePurchases()
            end
        end
    })

    buy:AddSlider("Upgrades_BuyInterval", {
        Text = "Upgrade Interval",
        Min = 5,
        Max = 60,
        Default = 10,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.UpgradeBuyInterval = Value
        end
    })

    UI.UpgradesDropdown = buy:AddDropdown("Upgrades_SelectedOffers", {
        Text = "Select Upgrades",
        Values = getUpgradeDropdownList(),
        Default = {},
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Callback = function(Selected)
            State.SelectedUpgrades = Selected
            updateUpgradesUI()
        end
    })

    buy:AddButton({
        Text = "Refresh Upgrades List",
        Func = function()
            if not UI.UpgradesDropdown then return end
            pcall(function()
                UI.UpgradesDropdown:SetValues(getUpgradeDropdownList())
            end)
        end
    })

    UI.UpgradeStatusLabel = info:AddLabel({ Text = "Selected Upgrades: 0 / 14", DoesWrap = true })
    UI.UpgradeAffordableLabel = info:AddLabel({ Text = "Affordable Upgrades: Checking...", DoesWrap = true })
    UI.UpgradeLastPurchaseLabel = info:AddLabel({ Text = "Last Purchased: None", DoesWrap = true })

    info:AddButton({
        Text = "Buy Selected Upgrades Now",
        Func = function()
            executeUpgradePurchases()
            updateUpgradesUI()
        end
    })

    info:AddButton({
        Text = "Buy All Affordable Upgrades Now",
        Func = function()
            buyAllAffordableUpgrades()
            updateUpgradesUI()
        end
    })
end

local function buildResearchTab(Tab)
    local controls = Tab:AddGroupbox({ Side = "Left", Name = "Auto Research Controls" })
    local status = Tab:AddGroupbox({ Side = "Right", Name = "Live Research Status" })

    controls:AddToggle("Research_AutoResearch", {
        Text = "Auto Research",
        Default = false,
        Callback = function(toggleState)
            State.AutoResearchEnabled = toggleState
            if toggleState then
                executeAutoResearch()
            end
        end
    })

    controls:AddSlider("Research_CheckInterval", {
        Text = "Check Interval",
        Min = 1.0,
        Max = 10.0,
        Default = 2.0,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.ResearchCheckInterval = Value
        end
    })

    UI.ResearchPriorityDropdown = controls:AddDropdown("Research_PriorityMode", {
        Text = "Research Priority",
        Values = researchPriorityList,
        Default = "Shortest Time First",
        Callback = function(Selected)
            State.ResearchPriorityMode = unwrapSelected(Selected, "Shortest Time First")
        end
    })

    controls:AddButton({
        Text = "Refresh Research Priority List",
        Func = function()
            if not UI.ResearchPriorityDropdown then return end
            pcall(function()
                UI.ResearchPriorityDropdown:SetValues(researchPriorityList)
            end)
        end
    })

    UI.ResearchNodeDropdown = controls:AddDropdown("Research_TargetNode", {
        Text = "Target Specific Node",
        Values = getResearchDropdownList(),
        Default = "Auto Best Priority",
        Callback = function(Selected)
            State.SelectedSpecificResearch = unwrapSelected(Selected, "Auto Best Priority")
        end
    })

    controls:AddButton({
        Text = "Refresh Research Node List",
        Func = function()
            if not UI.ResearchNodeDropdown then return end
            pcall(function()
                UI.ResearchNodeDropdown:SetValues(getResearchDropdownList())
            end)
        end
    })

    UI.ResearchSlotsLabel = status:AddLabel({ Text = "Researchers: Checking...", DoesWrap = true })
    UI.ResearchActiveLabel = status:AddLabel({ Text = "Active: None", DoesWrap = true })
    UI.ResearchNextReadyLabel = status:AddLabel({ Text = "Affordable: Checking...", DoesWrap = true })

    status:AddButton({
        Text = "Start Best Research Now",
        Func = function()
            executeAutoResearch()
        end
    })
end

local function buildRodsTab(Tab)
    local buy = Tab:AddGroupbox({ Side = "Left", Name = "Auto Buy Rods" })
    local manual = Tab:AddGroupbox({ Side = "Right", Name = "Manual Purchase" })

    buy:AddToggle("Rods_AutoBuy", {
        Text = "Auto Buy Next Rod",
        Default = false,
        Tooltip = "Buys the cheapest rod you don't own yet, as soon as you can afford it and meet its rebirth/sacrifice requirement.",
        Callback = function(toggleState)
            State.AutoBuyRodEnabled = toggleState
        end
    })

    buy:AddSlider("Rods_BuyDelay", {
        Text = "Buy Delay",
        Min = 0.1,
        Max = 10.0,
        Default = 1.0,
        Rounding = 1,
        Suffix = "s",
        Tooltip = "How often (in seconds) the script checks whether the next rod can be bought.",
        Callback = function(Value)
            State.RodBuyDelay = Value
        end
    })

    UI.RodBuyStatusLabel = buy:AddLabel({ Text = "Last Bought: None", DoesWrap = true })

    UI.RodStoreDropdown = manual:AddDropdown("Rods_SelectedOffer", {
        Text = "Select Rod",
        Values = getRodStoreDropdownList(),
        Callback = function(Selected)
            State.SelectedRodOffer = unwrapSelected(Selected, "")
        end
    })

    manual:AddButton({
        Text = "Refresh Rod Shop List",
        Func = function()
            if not UI.RodStoreDropdown then return end
            pcall(function()
                UI.RodStoreDropdown:SetValues(getRodStoreDropdownList())
            end)
        end
    })

    manual:AddButton({
        Text = "Buy Selected Rod Now",
        Func = function()
            local offers = getFishingStoreOffers(true)
            for _, off in ipairs(offers) do
                if off.displayName == State.SelectedRodOffer then
                    local bought = buyRodOffer(off.id)
                    if bought and UI.RodBuyStatusLabel then
                        UI.RodBuyStatusLabel:SetText("Last Bought: " .. off.rodName)
                    end
                    break
                end
            end
        end
    })
end

local function buildClaimableTab(Tab)
    local index = Tab:AddGroupbox({ Side = "Left", Name = "Index Rewards" })
    local quests = Tab:AddGroupbox({ Side = "Left", Name = "Quest Rewards" })
    local playtime = Tab:AddGroupbox({ Side = "Right", Name = "Playtime Rewards" })
    local wheel = Tab:AddGroupbox({ Side = "Right", Name = "Wheel Spin" })
    local daily = Tab:AddGroupbox({ Side = "Left", Name = "Daily Rewards" })

    daily:AddToggle("Claimable_AutoDaily", {
        Text = "Auto Claim Daily Rewards",
        Default = false,
        Callback = function(toggleState)
            State.AutoClaimDailyEnabled = toggleState
            if toggleState then
                task.spawn(claimDailyRewards)
            end
        end
    })

    daily:AddSlider("Claimable_DailyInterval", {
        Text = "Daily Claim Interval",
        Min = 10,
        Max = 300,
        Default = 30,
        Rounding = 0,
        Suffix = "s",
        Callback = function(Value)
            State.DailyClaimInterval = Value
        end
    })

    daily:AddButton({
        Text = "Claim Daily Rewards Now",
        Func = function()
            task.spawn(claimDailyRewards)
        end
    })

    index:AddToggle("Claimable_AutoIndex", {
        Text = "Auto Claim Index",
        Default = false,
        Callback = function(toggleState)
            State.AutoClaimIndexEnabled = toggleState
            if toggleState then
                claimIndexRewards()
            end
        end
    })

    index:AddSlider("Claimable_IndexInterval", {
        Text = "Index Claim Interval",
        Min = 5,
        Max = 60,
        Default = 15,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.IndexClaimInterval = Value
        end
    })

    index:AddButton({
        Text = "Claim All Index Now",
        Func = function()
            claimIndexRewards()
        end
    })

    quests:AddToggle("Claimable_AutoQuests", {
        Text = "Auto Claim Quests",
        Default = false,
        Callback = function(toggleState)
            State.AutoClaimQuestsEnabled = toggleState
            if toggleState then
                claimAllQuests()
            end
        end
    })

    quests:AddSlider("Claimable_QuestInterval", {
        Text = "Quest Claim Interval",
        Min = 5,
        Max = 60,
        Default = 10,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.QuestClaimInterval = Value
        end
    })

    quests:AddButton({
        Text = "Claim All Quests Now",
        Func = function()
            claimAllQuests()
        end
    })

    playtime:AddToggle("Claimable_AutoPlaytime", {
        Text = "Auto Claim Playtime Rewards",
        Default = false,
        Callback = function(toggleState)
            State.AutoClaimPlaytimeEnabled = toggleState
            if toggleState then
                claimAllPlaytimeRewards()
            end
        end
    })

    playtime:AddSlider("Claimable_PlaytimeInterval", {
        Text = "Playtime Claim Interval",
        Min = 5,
        Max = 60,
        Default = 10,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.PlaytimeClaimInterval = Value
        end
    })

    playtime:AddButton({
        Text = "Claim Ready Playtime Rewards Now",
        Func = function()
            claimAllPlaytimeRewards()
        end
    })

    wheel:AddToggle("Claimable_AutoSpinWheel", {
        Text = "Auto Spin Wheel",
        Default = false,
        Callback = function(toggleState)
            State.AutoSpinWheelEnabled = toggleState
            if toggleState then
                spinWheel()
            end
        end
    })

    wheel:AddSlider("Claimable_SpinInterval", {
        Text = "Spin Interval",
        Min = 5,
        Max = 60,
        Default = 10,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.SpinWheelInterval = Value
        end
    })

    wheel:AddButton({
        Text = "Spin Wheel Now",
        Func = function()
            spinWheel()
        end
    })
end

local function buildPotionsTab(Tab)
    local use = Tab:AddGroupbox({ Side = "Left", Name = "Auto Use Potions" })
    local info = Tab:AddGroupbox({ Side = "Right", Name = "Inventory & Actions" })

    use:AddToggle("Potions_AutoUse", {
        Text = "Auto Use Potions",
        Default = false,
        Callback = function(toggleState)
            State.AutoUsePotionsEnabled = toggleState
            if toggleState then
                executePotionUses()
            end
        end
    })

    use:AddSlider("Potions_UseDelay", {
        Text = "Use Delay",
        Min = 0.1,
        Max = 10.0,
        Default = 1.0,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.PotionUseInterval = Value
        end
    })

    UI.PotionsDropdown = use:AddDropdown("Potions_SelectedPotions", {
        Text = "Select Potions",
        Values = getPotionDropdownList(),
        Default = {},
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Callback = function(Selected)
            State.SelectedPotionsToUse = selectedToList(Selected)
        end
    })

    use:AddButton({
        Text = "Refresh Potions List",
        Func = function()
            if not UI.PotionsDropdown then return end
            pcall(function()
                UI.PotionsDropdown:SetValues(getPotionDropdownList())
            end)
        end
    })

    use:AddToggle("Potions_ReEquipRod", {
        Text = "Re-equip Fishing Rod After Use",
        Default = true,
        Callback = function(toggleState)
            State.ReEquipRodAfterPotion = toggleState
        end
    })

    UI.PotionInventoryLabel = info:AddLabel({ Text = "Potions in Inventory: " .. tostring(getInventoryPotionsCount()), DoesWrap = true })
    UI.PotionLastUsedLabel = info:AddLabel({ Text = "Last Used: None", DoesWrap = true })

    info:AddButton({
        Text = "Use Selected Potions Now",
        Func = function()
            executePotionUses()
        end
    })

    info:AddButton({
        Text = "Use All Inventory Potions Now",
        Func = function()
            local allPots = getAllGamePotions()
            for _, potName in ipairs(allPots) do
                if usePotionByName(potName) then
                    task.wait(0.1)
                end
            end
            if UI.PotionInventoryLabel then
                UI.PotionInventoryLabel:SetText("Potions in Inventory: " .. tostring(getInventoryPotionsCount()))
            end
        end
    })
end

local function buildEventsTab(Tab)
    local hold = Tab:AddGroupbox({ Side = "Left", Name = "Auto Hold Character" })
    local info = Tab:AddGroupbox({ Side = "Right", Name = "Event Status" })

    hold:AddToggle("Events_AutoHold", {
        Text = "Auto Hold Character During Event",
        Default = false,
        Tooltip = "Holds the selected character while a chosen event is running.",
        Callback = function(toggleState)
            State.AutoEventHoldEnabled = toggleState
            task.spawn(Features.pollEventState)
        end
    })

    hold:AddDropdown("Events_HoldEvents", {
        Text = "Events",
        Values = Features.getEventNames(),
        Default = {},
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Tooltip = "Leave empty to hold during every event.",
        Callback = function(Selected)
            State.EventHoldEvents = selectedToList(Selected)
        end
    })

    local initialLabels = Features.getHoldCharacterOptions()
    UI.EventHoldCharacterDropdown = hold:AddDropdown("Events_HoldCharacter", {
        Text = "Character To Hold",
        Values = initialLabels,
        Default = nil,
        Searchable = true,
        Callback = function(Selected)
            State.EventHoldCharacterLabel = unwrapSelected(Selected, "")
        end
    })

    hold:AddButton({
        Text = "Refresh Character List",
        Func = function()
            local labels = Features.getHoldCharacterOptions()
            pcall(function()
                UI.EventHoldCharacterDropdown:SetValues(labels)
            end)
        end
    })

    hold:AddToggle("Events_ReleaseAfter", {
        Text = "Release Character After Event",
        Default = true,
        Callback = function(toggleState)
            State.EventHoldReleaseAfter = toggleState
        end
    })

    hold:AddToggle("Events_Notify", {
        Text = "Notify When Event Starts",
        Default = false,
        Callback = function(toggleState)
            State.EventNotifyEnabled = toggleState
        end
    })

    UI.EventStatusLabel = info:AddLabel({ Text = "Status: Waiting for event", DoesWrap = true })

    info:AddButton({
        Text = "Hold Selected Character Now",
        Func = function()
            local _, keysByLabel = Features.getHoldCharacterOptions()
            local key = keysByLabel[State.EventHoldCharacterLabel]
            if key then
                Features.fireHold(key)
            end
        end
    })

    info:AddButton({
        Text = "Release Held Character",
        Func = function()
            Features.fireHold("")
        end
    })
end

local function buildHalloweenTab(Tab)
    local buy = Tab:AddGroupbox({ Side = "Left", Name = "Auto Buy Halloween Shop" })
    local info = Tab:AddGroupbox({ Side = "Right", Name = "Shop Info & Actions" })

    buy:AddToggle("Halloween_AutoBuy", {
        Text = "Auto Buy Halloween Shop",
        Default = false,
        Callback = function(toggleState)
            State.AutoBuyHalloweenEnabled = toggleState
            if toggleState then
                task.spawn(executeHalloweenPurchases, false, true)
            end
        end
    })

    buy:AddSlider("Halloween_BuyInterval", {
        Text = "Buy Interval",
        Min = 3.0,
        Max = 30.0,
        Default = 3.0,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.HalloweenBuyInterval = Value
        end
    })

    UI.HalloweenDropdown = buy:AddDropdown("Halloween_SelectedOffers", {
        Text = "Select Items",
        Values = getHalloweenDropdownList(),
        Default = {},
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Callback = function(Selected)
            State.SelectedHalloweenOffers = Selected
        end
    })

    buy:AddButton({
        Text = "Refresh Items List",
        Func = function()
            if not UI.HalloweenDropdown then return end
            pcall(function()
                UI.HalloweenDropdown:SetValues(getHalloweenDropdownList())
            end)
        end
    })

    buy:AddToggle("Halloween_StockCheck", {
        Text = "Only Buy If In Stock",
        Default = true,
        Callback = function(toggleState)
            State.HalloweenOnlyInStock = toggleState
        end
    })

    local quest = Tab:AddGroupbox({ Side = "Left", Name = "Candy & Quest Automation" })

    quest:AddToggle("Halloween_AutoCandy", {
        Text = "Auto Collect Candy",
        Default = false,
        Tooltip = "Collects every Halloween candy on the map without walking to it.",
        Callback = function(toggleState)
            State.AutoHalloweenCandyEnabled = toggleState
        end
    })

    quest:AddSlider("Halloween_CandyInterval", {
        Text = "Candy Interval",
        Min = 0.5,
        Max = 10.0,
        Default = 1.0,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.HalloweenCandyInterval = Value
        end
    })

    quest:AddToggle("Halloween_AutoClaim", {
        Text = "Auto Claim Quest",
        Default = false,
        Tooltip = "Claims the current Halloween quest as soon as its tasks are done.",
        Callback = function(toggleState)
            State.AutoHalloweenClaimEnabled = toggleState
        end
    })

    quest:AddToggle("Halloween_AutoPickups", {
        Text = "Auto Quest Pickups",
        Default = false,
        Tooltip = "Finds the Lost Head and the Horseman (quest 3), the Crystals (quest 5) and the Cats (quest 6).",
        Callback = function(toggleState)
            State.AutoHalloweenPickupsEnabled = toggleState
        end
    })

    quest:AddSlider("Halloween_QuestInterval", {
        Text = "Quest Interval",
        Min = 2.0,
        Max = 30.0,
        Default = 5.0,
        Rounding = 1,
        Suffix = "s",
        Callback = function(Value)
            State.HalloweenQuestInterval = Value
        end
    })

    UI.HalloweenStageLabel = info:AddLabel({ Text = "Quest Stage: Checking...", DoesWrap = true })
    UI.HalloweenQuestLabel = info:AddLabel({ Text = "Last Claimed: None", DoesWrap = true })
    UI.HalloweenCandyLabel = info:AddLabel({ Text = "Candy: Checking...", DoesWrap = true })
    UI.HalloweenRestockLabel = info:AddLabel({ Text = "Restock In: Checking...", DoesWrap = true })
    UI.HalloweenLastPurchaseLabel = info:AddLabel({ Text = "Last Purchase: None", DoesWrap = true })

    info:AddButton({
        Text = "Buy Selected Items Now",
        Func = function()
            executeHalloweenPurchases(false, true)
        end
    })

    info:AddButton({
        Text = "Buy All Affordable Now",
        Func = function()
            executeHalloweenPurchases(true, true)
        end
    })

    info:AddButton({
        Text = "Collect Candy Now",
        Func = function()
            task.spawn(runHalloweenJob, collectHalloweenCandy)
        end
    })

    info:AddButton({
        Text = "Claim Quest Now",
        Func = function()
            task.spawn(runHalloweenJob, claimHalloweenQuest)
        end
    })

    info:AddButton({
        Text = "Collect Quest Pickup Now",
        Func = function()
            task.spawn(runHalloweenJob, collectHalloweenQuestPickup)
        end
    })
end

local function buildPerformanceTab(Tab)
    local graphics = Tab:AddGroupbox({ Side = "Left", Name = "Graphics & Effects" })
    local world = Tab:AddGroupbox({ Side = "Right", Name = "World & Players" })

    graphics:AddToggle("Performance_LowGraphics", {
        Text = "Low Graphics Mode",
        Default = false,
        Callback = function(toggleState)
            State.PerfLowGraphics = toggleState
            applyLowGraphics(toggleState)
        end
    })

    graphics:AddToggle("Performance_HideParticles", {
        Text = "Hide Particles & Effects",
        Default = false,
        Callback = function(toggleState)
            State.PerfHideParticles = toggleState
            applyHideParticles(toggleState)
        end
    })

    graphics:AddToggle("Performance_DisableShadows", {
        Text = "Disable Shadows",
        Default = false,
        Callback = function(toggleState)
            State.PerfDisableShadows = toggleState
            applyDisableShadows(toggleState)
        end
    })

    graphics:AddToggle("Performance_HideDecorations", {
        Text = "Hide Decorations & Lights",
        Default = false,
        Callback = function(toggleState)
            State.PerfHideDecorations = toggleState
            applyHideDecorations(toggleState)
        end
    })

    world:AddToggle("Performance_HideOtherPlayers", {
        Text = "Hide Other Players",
        Default = false,
        Callback = function(toggleState)
            State.PerfHideOtherPlayers = toggleState
            applyHideOtherPlayers(toggleState)
        end
    })

    world:AddToggle("Performance_HideOtherPlots", {
        Text = "Hide Other Plots",
        Default = false,
        Callback = function(toggleState)
            State.PerfHideOtherPlots = toggleState
            applyHideOtherPlots(toggleState)
        end
    })

    world:AddToggle("Performance_LowRenderDistance", {
        Text = "Low Render Distance",
        Default = false,
        Callback = function(toggleState)
            State.PerfLowRenderDistance = toggleState
            applyLowRenderDistance(toggleState)
        end
    })

    world:AddLabel({ Text = "To reset, you have to turn everything off and rejoin.", DoesWrap = true })
end

local function buildWebhooksTab(Tab)
    local config = Tab:AddGroupbox({ Side = "Left", Name = "Webhook Settings" })
    local units = Tab:AddGroupbox({ Side = "Right", Name = "Tracked Units (click to remove)" })

    config:AddToggle("Webhooks_Enable", {
        Text = "Enable Webhook",
        Default = false,
        Tooltip = "Turns on sending a Discord notification whenever you catch a unit matching the rarities or exact names picked below.",
        Callback = function(toggleState)
            State.WebhookEnabled = toggleState
        end
    })

    config:AddInput("Webhooks_URL", {
        Text = "Discord Webhook URL",
        Default = "",
        Placeholder = "https://discord.com/api/webhooks/...",
        ClearTextOnFocus = false,
        Tooltip = "Paste your Discord channel's webhook URL here.",
        Callback = function(Text)
            State.WebhookURL = Text
        end
    })

    UI.WebhookRarityDropdown = config:AddDropdown("Webhooks_SelectedRarities", {
        Text = "Notify On Rarities",
        Values = getRarityDropdownList(),
        Default = {},
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Callback = function(Selected)
            State.WebhookSelectedRarities = Selected
        end
    })

    config:AddInput("Webhooks_UnitName", {
        Text = "Exact Unit Name",
        Default = "",
        Placeholder = "e.g. Golden Blue Berry",
        ClearTextOnFocus = false,
        Tooltip = "Type the exact in-game name of a specific unit you want a notification for.",
        Callback = function(Text)
            State.WebhookUnitNameInput = Text
        end
    })

    UI.WebhookUnitButtons = {}

    local function addTrackedUnitButton(name)
        if UI.WebhookUnitButtons[name] then return end
        UI.WebhookUnitButtons[name] = units:AddButton({
            Text = name,
            Tooltip = "Click to stop tracking \"" .. name .. "\"",
            Func = function()
                for i, n in ipairs(State.WebhookUnitNames) do
                    if n == name then
                        table.remove(State.WebhookUnitNames, i)
                        break
                    end
                end
                local btn = UI.WebhookUnitButtons[name]
                UI.WebhookUnitButtons[name] = nil
                if btn then
                    pcall(function() btn:Destroy() end)
                end
            end
        })
    end

    config:AddButton({
        Text = "Add",
        Tooltip = "Adds the exact unit name typed above to the tracked list on the right.",
        Func = function()
            local name = tostring(State.WebhookUnitNameInput or ""):gsub("^%s+", ""):gsub("%s+$", "")
            if name == "" then return end
            if table.find(State.WebhookUnitNames, name) then return end
            table.insert(State.WebhookUnitNames, name)
            addTrackedUnitButton(name)
        end
    })
end

buildFishTab(UI.Tabs.Fish)
buildFarmingTab(UI.Tabs.Farming)
buildPlotsTab(UI.Tabs.Plots)
buildUnitUpgradesTab(UI.Tabs.UnitUpgrades)
buildBoostsTab(UI.Tabs.Boosts)
buildShopUpgradesTab(UI.Tabs.ShopUpgrades)
buildResearchTab(UI.Tabs.Research)
buildRodsTab(UI.Tabs.Rods)
buildClaimableTab(UI.Tabs.Claimable)
buildPotionsTab(UI.Tabs.Potions)
buildEventsTab(UI.Tabs.Events)
buildHalloweenTab(UI.Tabs.Halloween)
buildPerformanceTab(UI.Tabs.Performance)
buildWebhooksTab(UI.Tabs.Webhooks)

updatePlotInfo()
updateRebirthInfo()
executeBoostPurchases()
updateUpgradesUI()
updateResearchUI()
updateRodUI()
if UI.PotionInventoryLabel then
    UI.PotionInventoryLabel:SetText("Potions in Inventory: " .. tostring(getInventoryPotionsCount()))
end

local HttpService = game:GetService("HttpService")

local function getFishHttpRequestFunction()
    return syn and syn.request or http_request or request
end

function sendCatchWebhook(reward)
    if not State.WebhookEnabled or type(reward) ~= "table" then return end
    local url = tostring(State.WebhookURL or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if url == "" then return end

    local name = tostring(reward.name or "Unknown")
    local rarity = tostring(reward.rarity or "Unknown")
    local rarityMatch = table.find(selectedToList(State.WebhookSelectedRarities), rarity) ~= nil
    local nameMatch = table.find(State.WebhookUnitNames, name) ~= nil
    if not (rarityMatch or nameMatch) then return end

    local requestFn = getFishHttpRequestFunction()
    if not requestFn then return end

    local mutation = tostring(reward.typeName or "")
    pcall(function()
        requestFn({
            Url = url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({
                username = "Cryptic x Fish an Anime RNG",
                embeds = {{
                    title = name,
                    color = 5793266,
                    fields = {
                        { name = "Rarity", value = rarity, inline = true },
                        { name = "Mutation", value = mutation ~= "" and mutation or "None", inline = true },
                        { name = "Chance", value = string.format("%.4f%%", tonumber(reward.chancePercent) or 0), inline = true },
                        { name = "Cash / sec", value = formatNumber(tonumber(reward.cps) or 0), inline = true },
                        { name = "Fishes Caught", value = tostring(State.FishCaughtCount), inline = true }
                    },
                    footer = { text = LocalPlayer.Name },
                    timestamp = DateTime.now():ToIsoDate()
                }}
            })
        })
    end)
end
