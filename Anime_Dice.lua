if getgenv().AnimeDiceLibrary then
    pcall(function()
        getgenv().AnimeDiceLibrary:Unload()
    end)
    getgenv().AnimeDiceLibrary = nil
end

getgenv().AnimeDiceAutoRolling = false
getgenv().AnimeDiceAutoCollectingMoney = false
getgenv().AnimeDiceAutoEquippingBest = false
getgenv().AnimeDiceAutoUpgrading = false
getgenv().AnimeDiceAutoBuyingDice = false
getgenv().AnimeDiceAutoClaimingDaily = false
getgenv().AnimeDiceAutoRebirthing = false
getgenv().AnimeDiceAutoUpgradingUnits = false
getgenv().AnimeDiceAutoRollingTraits = false
getgenv().AnimeDiceAutoRollingGrades = false
getgenv().AnimeDiceAutoBuyingShopItems = false
getgenv().AnimeDiceAutoClaimingQuests = false
getgenv().AnimeDiceAutoFarmingTower = false
getgenv().AnimeDiceAutoEquippingBestTowerTeam = false

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RollDiceRemote = ReplicatedStorage.Network.RollService.RF.RollDice
local CollectBalanceRemote = ReplicatedStorage.Network.PlotService.RE.CollectBalance
local EquipBestRemote = ReplicatedStorage.Network.PlotService.RE.EquipBest
local BuyUpgradeRemote = ReplicatedStorage.Network.RE.BuyUpgrade
local BuyDiceRemote = ReplicatedStorage.Network.DiceShopService.RE.BuyDice
local ClaimDailyRemote = ReplicatedStorage.Network.DailyRewardService.RE.Claim
local RebirthRemote = ReplicatedStorage.Network.RebirthService.RE.Rebirth
local LevelUpSlotRemote = ReplicatedStorage.Network.PlotService.RE.LevelUpSlot
local UpdateAutoSellRemote = ReplicatedStorage.Network.SellService.RE.UpdateAutoSell
local RollTraitRemote = ReplicatedStorage.Network.TraitService.RE.Roll
local RollGradeRemote = ReplicatedStorage.Network.GradeService.RE.Roll
local BuyShopItemRemote = ReplicatedStorage.Network.QuestService.RE.Buy
local ClaimQuestRemote = ReplicatedStorage.Network.QuestService.RE.Claim
local UpdateTowerTeamRemote = ReplicatedStorage.Network.Towers.RE.UpdateTowerTeam
local EquipBestTowerTeamRemote = ReplicatedStorage.Network.Towers.RE.EquipBestTowerTeam
local PlayTowerFunction = ReplicatedStorage.Network.Towers.RF.PlayTower
local CompleteTowerFloorFunction = ReplicatedStorage.Network.Towers.RF.CompleteTowerFloor
local CancelTowerFunction = ReplicatedStorage.Network.Towers.RF.CancelTower

local UpgradesConfig = require(ReplicatedStorage.Framework.Features.Upgrades.Upgrades)
local TreeStructure = require(ReplicatedStorage.Framework.Features.Upgrades.TreeStructure)
local DataController = require(ReplicatedStorage.Framework.Features.Data.DataController)
local DiceConfig = require(ReplicatedStorage.Framework.Features.Rolling.Dice)
local DailyRewardConfig = require(ReplicatedStorage.Framework.Features.Rewards.DailyRewardConfig)
local Rebirths = require(ReplicatedStorage.Framework.Features.Rebirth.Rebirths)
local SettingsConfig = require(ReplicatedStorage.Framework.Features.Settings.SettingsConfig)
local TraitsConfig = require(ReplicatedStorage.Framework.Features.Traits.Traits)
local GradesConfig = require(ReplicatedStorage.Framework.Features.Grades.Grades)
local EntryRegistry = require(ReplicatedStorage.Framework.Features.Inventory.EntryRegistry)
local QuestConfig = require(ReplicatedStorage.Framework.Features.Quests.QuestConfig)
local TowersConfig = require(ReplicatedStorage.Framework.Features.Towers.Towers)
local TowerRefs = require(ReplicatedStorage.Framework.Features.Towers.TowerRefs)

local LocalPlayer = Players.LocalPlayer

local function getOwnPlotSlotCount()
    local claimedPlots = workspace:FindFirstChild("Plots")
    claimedPlots = claimedPlots and claimedPlots:FindFirstChild("Claimed")

    if not claimedPlots then
        return 0
    end

    for _, plot in ipairs(claimedPlots:GetChildren()) do
        local playerName = plot:FindFirstChild("Label")
            and plot.Label:FindFirstChild("BillboardGui")
            and plot.Label.BillboardGui:FindFirstChild("PlayerName")

        if playerName and playerName.Text == LocalPlayer.Name then
            local slots = plot:FindFirstChild("Slots")
            return slots and #slots:GetChildren() or 0
        end
    end

    return 0
end

local libraryUrl = "https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/Obsidian_UI.lua"

local success, Library = pcall(function()
    return loadstring(game:HttpGet(libraryUrl))()
end)

if not success or not Library then
    warn("Failed to load Obsidian Library")
    return
end

getgenv().AnimeDiceLibrary = Library

local Window = Library:CreateWindow({
    Title = "Cryptic x Anime Dice",
    Icon = 120217226033572,
    Footer = ".gg/XDpsSW7Ybs",
    NotifySide = "Right",
    Center = true,
    AutoShow = true,
    ToggleKeybind = Enum.KeyCode.RightControl,
    Folder = "AnimeDice",
})

local Tabs = {
    Main = Window:AddTab("Main", "layout-grid"),
    Base = Window:AddTab("Base", "house"),
    Upgrades = Window:AddTab("Upgrades", "trending-up"),
    Machines = Window:AddTab("Machines", "shopping-cart"),
    Tower = Window:AddTab("Tower", "tower-control"),
    Misc = Window:AddTab("Misc", "sparkles"),
}

local Toggles = Library.Toggles
local Options = Library.Options
local Labels = Library.Labels

local function doRebirth()
    local nextRebirth = Rebirths.GetNext(DataController.Rebirth())

    if not nextRebirth or DataController.Money() < nextRebirth.cost then
        return false
    end

    pcall(function()
        RebirthRemote:FireServer()
    end)

    return true
end

local function collectMoneyOnce()
    local slotCount = getOwnPlotSlotCount()

    for slotIndex = 1, slotCount do
        CollectBalanceRemote:FireServer(slotIndex)
    end
end

local function buildMainTab(Tab)
    local RollingGroupBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Rolling",
        IconName = "dices",
    })

    RollingGroupBox:AddToggle("AutoRoll", {
        Text = "Auto Roll",
        Default = false,
        Tooltip = "Spams RollDice on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoRolling = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoRolling do
                    pcall(function()
                        RollDiceRemote:InvokeServer()
                    end)
                    task.wait(Options.AutoRollDelay.Value)
                end
            end)
        end,
    })

    RollingGroupBox:AddSlider("AutoRollDelay", {
        Text = "Auto Roll Delay",
        Default = 0.01,
        Min = 0.01,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    RollingGroupBox:AddButton({
        Text = "Roll Once",
        Func = function()
            pcall(function()
                RollDiceRemote:InvokeServer()
            end)
        end,
    })

    local CollectMoneyGroupBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Collect Money",
        IconName = "coins",
    })

    CollectMoneyGroupBox:AddToggle("AutoCollectMoney", {
        Text = "Auto Collect Money",
        Default = false,
        Tooltip = "Spams CollectBalance on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoCollectingMoney = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoCollectingMoney do
                    pcall(collectMoneyOnce)
                    task.wait(Options.AutoCollectMoneyDelay.Value)
                end
            end)
        end,
    })

    CollectMoneyGroupBox:AddSlider("AutoCollectMoneyDelay", {
        Text = "Auto Collect Money Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    CollectMoneyGroupBox:AddButton({
        Text = "Collect Once",
        Func = function()
            pcall(collectMoneyOnce)
        end,
    })

    local RebirthGroupBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Rebirth",
        IconName = "refresh-cw",
    })

    RebirthGroupBox:AddToggle("AutoRebirth", {
        Text = "Auto Rebirth",
        Default = false,
        Tooltip = "Automatically rebirths as soon as it's affordable, on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoRebirthing = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoRebirthing do
                    pcall(doRebirth)
                    task.wait(Options.AutoRebirthDelay.Value)
                end
            end)
        end,
    })

    RebirthGroupBox:AddSlider("AutoRebirthDelay", {
        Text = "Auto Rebirth Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    RebirthGroupBox:AddButton({
        Text = "Rebirth Once",
        Func = function()
            pcall(doRebirth)
        end,
    })
end

local function buildBaseTab(Tab)
    local UnitsGroupBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Units",
        IconName = "swords",
    })

    UnitsGroupBox:AddToggle("AutoEquipBest", {
        Text = "Auto Equip Best",
        Default = false,
        Tooltip = "Spams EquipBest on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoEquippingBest = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoEquippingBest do
                    pcall(function()
                        EquipBestRemote:FireServer()
                    end)
                    task.wait(Options.AutoEquipBestDelay.Value)
                end
            end)
        end,
    })

    UnitsGroupBox:AddSlider("AutoEquipBestDelay", {
        Text = "Auto Equip Best Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 20,
        Rounding = 2,
        Suffix = "s",
    })
end

local function getCheapestAffordableUpgrade()
    local money = DataController.Money()
    local best, bestPrice = nil, nil

    local function checkChildren(nodeName)
        for _, childName in TreeStructure.GetChildren(nodeName) do
            if DataController.Upgrades[childName]() then
                checkChildren(childName)
            else
                local price = UpgradesConfig[childName].price

                if money >= price and (bestPrice == nil or price < bestPrice) then
                    best, bestPrice = childName, price
                end
            end
        end
    end

    checkChildren("Start")

    return best
end

local function buyNextUpgrade()
    local upgradeName = getCheapestAffordableUpgrade()

    if not upgradeName then
        return false
    end

    pcall(function()
        BuyUpgradeRemote:FireServer(upgradeName)
    end)

    return true
end

local function getSortedUnitNames()
    local slots = DataController.Slots()
    local inventory = DataController.Inventory()
    local seen = {}
    local names = {}

    for _, slotData in pairs(slots) do
        local entry = inventory[slotData.unitId]

        if entry and not seen[entry.name] then
            seen[entry.name] = true
            table.insert(names, entry.name)
        end
    end

    table.sort(names)

    return names
end

local function getUnitSlotsToUpgrade(selectedUnits)
    local slots = DataController.Slots()
    local inventory = DataController.Inventory()
    local eligible = {}

    for slotIndex, slotData in pairs(slots) do
        local entry = inventory[slotData.unitId]
        local level = entry and entry.attributes and entry.attributes.level

        if entry and level and selectedUnits[entry.name] then
            table.insert(eligible, { slotIndex = tonumber(slotIndex), level = level })
        end
    end

    table.sort(eligible, function(a, b)
        return a.level < b.level
    end)

    return eligible
end

local function upgradeNextUnit()
    local selectedUnits = Options.UnitsToUpgrade.Value
    local eligible = getUnitSlotsToUpgrade(selectedUnits)

    if #eligible == 0 then
        return false
    end

    for _, slotInfo in ipairs(eligible) do
        task.spawn(function()
            pcall(function()
                LevelUpSlotRemote:FireServer(slotInfo.slotIndex)
            end)
        end)
    end

    return true
end

local function buildUpgradesTab(Tab)
    local AutoUpgradeGroupBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Auto Upgrade",
        IconName = "trending-up",
    })

    AutoUpgradeGroupBox:AddToggle("AutoBuyNextUpgrade", {
        Text = "Auto Buy Next Upgrade",
        Default = false,
        Tooltip = "Automatically buys the cheapest affordable upgrade on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoUpgrading = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoUpgrading do
                    pcall(buyNextUpgrade)
                    task.wait(Options.AutoUpgradeDelay.Value)
                end
            end)
        end,
    })

    AutoUpgradeGroupBox:AddSlider("AutoUpgradeDelay", {
        Text = "Auto Upgrade Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    AutoUpgradeGroupBox:AddButton({
        Text = "Buy Next Upgrade",
        Func = function()
            pcall(buyNextUpgrade)
        end,
    })

    local UnitsGroupBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Units",
        IconName = "swords",
    })

    local unitNames = getSortedUnitNames()

    UnitsGroupBox:AddToggle("AutoUpgradeUnits", {
        Text = "Auto Upgrade",
        Default = false,
        Tooltip = "Automatically levels up the lowest-level selected unit on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoUpgradingUnits = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoUpgradingUnits do
                    pcall(upgradeNextUnit)
                    task.wait(Options.AutoUpgradeUnitsDelay.Value)
                end
            end)
        end,
    })

    UnitsGroupBox:AddSlider("AutoUpgradeUnitsDelay", {
        Text = "Auto Upgrade Delay",
        Default = 0.01,
        Min = 0.01,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    UnitsGroupBox:AddDropdown("UnitsToUpgrade", {
        Text = "Units",
        Values = unitNames,
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        RefreshValues = getSortedUnitNames,
        Default = {},
    })

    UnitsGroupBox:AddButton({
        Text = "Upgrade",
        Func = function()
            pcall(upgradeNextUnit)
        end,
    })
end

local function getCheapestAffordableDice()
    local money = DataController.Money()
    local ownedDice = DataController.OwnedDice()
    local allDice = DiceConfig.GetAll()
    local best, bestPrice = nil, nil

    for diceName, diceInfo in pairs(allDice) do
        if not ownedDice[diceName] then
            local price = diceInfo.price

            if price and money >= price and (bestPrice == nil or price < bestPrice) then
                best, bestPrice = diceName, price
            end
        end
    end

    return best
end

local function buyNextDice()
    local diceName = getCheapestAffordableDice()

    if not diceName then
        return false
    end

    pcall(function()
        BuyDiceRemote:FireServer(diceName)
    end)

    return true
end

local function setAutoSellThreshold(threshold)
    if not SettingsConfig.IsValid("AutoSell", threshold) then
        return false
    end

    pcall(function()
        UpdateAutoSellRemote:FireServer(threshold)
    end)

    return true
end

local function getSortedTraitNames()
    local names = {}

    for traitName in TraitsConfig do
        table.insert(names, traitName)
    end

    table.sort(names)

    return names
end

local function getSortedGradeNames()
    local names = {}

    for gradeName in GradesConfig do
        table.insert(names, gradeName)
    end

    table.sort(names)

    return names
end

local function isOwnedUnitEntry(entryName)
    local success, config = pcall(function()
        return EntryRegistry.expectEntryConfig(entryName)
    end)

    return success and config ~= nil and config.kind == "Unit"
end

local function getOwnedUnitNames()
    local inventory = DataController.Inventory()
    local seen = {}
    local names = {}

    for _, entry in pairs(inventory) do
        if typeof(entry) == "table" and entry.name and not seen[entry.name] and isOwnedUnitEntry(entry.name) then
            seen[entry.name] = true
            table.insert(names, entry.name)
        end
    end

    table.sort(names)

    return names
end

local function getOwnedSelectedUnits(selectedUnitNames)
    local inventory = DataController.Inventory()
    local units = {}

    for unitId, entry in pairs(inventory) do
        if typeof(entry) == "table" and entry.name and selectedUnitNames[entry.name] then
            table.insert(units, {
                unitId = unitId,
                name = entry.name,
            })
        end
    end

    table.sort(units, function(a, b)
        if a.name == b.name then
            return a.unitId < b.unitId
        end

        return a.name < b.name
    end)

    return units
end

local function findNextUnitToRollTrait(selectedUnitNames, desiredTraits)
    local inventory = DataController.Inventory()
    local protectedTraits = DataController.ProtectedTraits()
    local units = getOwnedSelectedUnits(selectedUnitNames)

    for _, unit in ipairs(units) do
        local entry = inventory[unit.unitId]
        local currentTrait = entry and entry.attributes and entry.attributes.trait

        if not currentTrait or (not desiredTraits[currentTrait] and not protectedTraits[currentTrait]) then
            return unit
        end
    end

    return nil
end

local function rollTraitOnce()
    local selectedUnitNames = Options.TraitUnits.Value
    local desiredTraits = Options.DesiredTraits.Value
    local unit = findNextUnitToRollTrait(selectedUnitNames, desiredTraits)

    if not unit then
        Labels.TraitRollStatus:SetText("Nothing to roll")
        return false
    end

    Labels.TraitRollStatus:SetText("Rolling " .. unit.name .. "...")

    pcall(function()
        RollTraitRemote:FireServer(unit.unitId)
    end)

    return true
end

local function findNextUnitToRollGrade(selectedUnitNames, desiredGrades)
    local inventory = DataController.Inventory()
    local protectedGrades = DataController.ProtectedGrades()
    local units = getOwnedSelectedUnits(selectedUnitNames)

    for _, unit in ipairs(units) do
        local entry = inventory[unit.unitId]
        local currentGrade = entry and entry.attributes and entry.attributes.grade

        if not currentGrade or (not desiredGrades[currentGrade] and not protectedGrades[currentGrade]) then
            return unit
        end
    end

    return nil
end

local function rollGradeOnce()
    local selectedUnitNames = Options.GradeUnits.Value
    local desiredGrades = Options.DesiredGrades.Value
    local unit = findNextUnitToRollGrade(selectedUnitNames, desiredGrades)

    if not unit then
        Labels.GradeRollStatus:SetText("Nothing to roll")
        return false
    end

    Labels.GradeRollStatus:SetText("Rolling " .. unit.name .. "...")

    pcall(function()
        RollGradeRemote:FireServer(unit.unitId)
    end)

    return true
end

local function getShopItemNames()
    local names = {}

    for _, item in ipairs(QuestConfig.Shop) do
        table.insert(names, item.name)
    end

    table.sort(names)

    return names
end

local function getShopItemConfig(itemName)
    for _, item in ipairs(QuestConfig.Shop) do
        if item.name == itemName then
            return item
        end
    end

    return nil
end

local function getTicketCount()
    local tickets = DataController.Inventory().Tickets

    return tickets and tickets.amount or 0
end

local function buySelectedShopItemsOnce()
    local selectedItems = Options.ShopItems.Value
    local ticketCount = getTicketCount()
    local boughtAny = false

    for itemName, isSelected in pairs(selectedItems) do
        if isSelected then
            local config = getShopItemConfig(itemName)

            if config then
                local alreadyOwned = config.gamepass and DataController.OwnedGamepasses[config.name]() == true

                if not alreadyOwned and config.tickets <= ticketCount then
                    pcall(function()
                        BuyShopItemRemote:FireServer(config.name)
                    end)

                    boughtAny = true
                end
            end
        end
    end

    return boughtAny
end

local function buildMachinesTab(Tab)
    local AutoBuyDiceGroupBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Dice Shop",
        IconName = "shopping-cart",
    })

    AutoBuyDiceGroupBox:AddToggle("AutoBuyNextDice", {
        Text = "Auto Buy Next Dice",
        Default = false,
        Tooltip = "Automatically buys the cheapest affordable dice on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoBuyingDice = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoBuyingDice do
                    pcall(buyNextDice)
                    task.wait(Options.AutoBuyDiceDelay.Value)
                end
            end)
        end,
    })

    AutoBuyDiceGroupBox:AddSlider("AutoBuyDiceDelay", {
        Text = "Auto Buy Dice Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    AutoBuyDiceGroupBox:AddButton({
        Text = "Buy Next Dice",
        Func = function()
            pcall(buyNextDice)
        end,
    })

    local SellUnitsGroupBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Sell Units",
        IconName = "coins",
    })

    SellUnitsGroupBox:AddToggle("AutoSellUnits", {
        Text = "Auto Sell",
        Default = false,
        Tooltip = "Uses the game's built-in Auto Sell to sell units below the chosen chance",
        Callback = function(value)
            if value then
                setAutoSellThreshold(tonumber(Options.AutoSellThreshold.Value) or 0)
            else
                setAutoSellThreshold(0)
            end
        end,
    })

    SellUnitsGroupBox:AddInput("AutoSellThreshold", {
        Text = "Sell Below 1 in X Chance",
        Default = "1000",
        Numeric = true,
        Finished = true,
        Placeholder = "1000",
        Callback = function(value)
            if Toggles.AutoSellUnits.Value then
                setAutoSellThreshold(tonumber(value) or 0)
            end
        end,
    })

    local TraitsGroupBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Traits",
        IconName = "sparkle",
    })

    TraitsGroupBox:AddToggle("AutoRollTraits", {
        Text = "Auto Roll",
        Default = false,
        Tooltip = "Rolls traits on the selected units until each one has a desired trait",
        Callback = function(value)
            getgenv().AnimeDiceAutoRollingTraits = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoRollingTraits do
                    pcall(rollTraitOnce)
                    task.wait(Options.AutoRollTraitsDelay.Value)
                end
            end)
        end,
    })

    TraitsGroupBox:AddSlider("AutoRollTraitsDelay", {
        Text = "Auto Roll Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    TraitsGroupBox:AddDropdown("TraitUnits", {
        Text = "Units",
        Values = getOwnedUnitNames(),
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        RefreshValues = getOwnedUnitNames,
        Default = {},
    })

    TraitsGroupBox:AddDropdown("DesiredTraits", {
        Text = "Desired Traits",
        Values = getSortedTraitNames(),
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Default = {},
    })

    TraitsGroupBox:AddButton({
        Text = "Roll Once",
        Func = function()
            pcall(rollTraitOnce)
        end,
    })

    TraitsGroupBox:AddLabel("TraitRollStatus", {
        Text = "Idle",
        DoesWrap = true,
    })

    local GradesGroupBox = Tab:AddGroupbox({
        Side = "Right",
        Name = "Grades",
        IconName = "gem",
    })

    GradesGroupBox:AddToggle("AutoRollGrades", {
        Text = "Auto Roll",
        Default = false,
        Tooltip = "Rolls grades on the selected units until each one has a desired grade",
        Callback = function(value)
            getgenv().AnimeDiceAutoRollingGrades = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoRollingGrades do
                    pcall(rollGradeOnce)
                    task.wait(Options.AutoRollGradesDelay.Value)
                end
            end)
        end,
    })

    GradesGroupBox:AddSlider("AutoRollGradesDelay", {
        Text = "Auto Roll Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    GradesGroupBox:AddDropdown("GradeUnits", {
        Text = "Units",
        Values = getOwnedUnitNames(),
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        RefreshValues = getOwnedUnitNames,
        Default = {},
    })

    GradesGroupBox:AddDropdown("DesiredGrades", {
        Text = "Desired Grades",
        Values = getSortedGradeNames(),
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Default = {},
    })

    GradesGroupBox:AddButton({
        Text = "Roll Once",
        Func = function()
            pcall(rollGradeOnce)
        end,
    })

    GradesGroupBox:AddLabel("GradeRollStatus", {
        Text = "Idle",
        DoesWrap = true,
    })

    local TicketShopGroupBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Ticket Shop",
        IconName = "ticket",
    })

    TicketShopGroupBox:AddToggle("AutoBuyShopItems", {
        Text = "Auto Buy",
        Default = false,
        Tooltip = "Buys the selected shop items whenever you can afford them, on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoBuyingShopItems = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoBuyingShopItems do
                    pcall(buySelectedShopItemsOnce)
                    task.wait(Options.AutoBuyShopItemsDelay.Value)
                end
            end)
        end,
    })

    TicketShopGroupBox:AddSlider("AutoBuyShopItemsDelay", {
        Text = "Auto Buy Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    TicketShopGroupBox:AddDropdown("ShopItems", {
        Text = "Items",
        Values = getShopItemNames(),
        Multi = true,
        Searchable = true,
        SelectAllButtons = true,
        Default = {},
    })

    TicketShopGroupBox:AddButton({
        Text = "Buy Selected",
        Func = function()
            pcall(buySelectedShopItemsOnce)
        end,
    })
end

local towerRunActive = false

local function getSortedTowerNames()
    local names = {}

    for towerName in pairs(TowersConfig.GetAll()) do
        table.insert(names, towerName)
    end

    table.sort(names)

    return names
end

local function getOwnedUnitInstanceOptions()
    local inventory = DataController.Inventory()
    local options = {}

    for unitId, entry in pairs(inventory) do
        if typeof(entry) == "table" and entry.name and isOwnedUnitEntry(entry.name) then
            options[unitId] = entry.name .. " (" .. unitId:sub(1, 8) .. ")"
        end
    end

    return options
end

local towerBusy = false
local towerLastPlayAt = 0
local TOWER_PLAY_DEBOUNCE = 3.2

local function equipBestTowerTeam()
    pcall(function()
        EquipBestTowerTeamRemote:FireServer()
    end)

    Labels.TowerStatus:SetText("Equipped best team")
end

local function cancelTowerRaw()
    local success, result = pcall(function()
        return CancelTowerFunction:InvokeServer()
    end)

    return success and result == true
end

local function flushTowerEnding()
    for _ = 1, 10 do
        local success, events = pcall(function()
            return CompleteTowerFloorFunction:InvokeServer()
        end)

        if success and typeof(events) == "table" then
            for _, event in ipairs(events) do
                if event.action == "ended" then
                    return true
                end
            end
        end

        task.wait(1)
    end

    return false
end

local function endTowerSession()
    if cancelTowerRaw() then
        flushTowerEnding()
    end
end

local function playTowerRaw(towerName)
    local remaining = TOWER_PLAY_DEBOUNCE - (os.clock() - towerLastPlayAt)

    if remaining > 0 then
        task.wait(remaining)
    end

    towerLastPlayAt = os.clock()

    local success, started = pcall(function()
        return PlayTowerFunction:InvokeServer(towerName)
    end)

    return success and started == true
end

local towerStartFailures = 0

local function startSelectedTower()
    if towerBusy then
        return false
    end

    local towerName = Options.TowerSelection.Value

    if not towerName then
        Labels.TowerStatus:SetText("Pick a tower first")
        return false
    end

    towerBusy = true

    if playTowerRaw(towerName) then
        towerRunActive = true
        towerBusy = false
        towerStartFailures = 0
        Labels.TowerStatus:SetText("Started " .. towerName)
        return true
    end

    endTowerSession()

    if playTowerRaw(towerName) then
        towerRunActive = true
        towerBusy = false
        towerStartFailures = 0
        Labels.TowerStatus:SetText("Started " .. towerName)
        return true
    end

    towerRunActive = false
    towerBusy = false
    towerStartFailures = towerStartFailures + 1

    if towerStartFailures >= 3 then
        getgenv().AnimeDiceAutoFarmingTower = false

        if Toggles.AutoFarmTower then
            Toggles.AutoFarmTower:SetValue(false)
        end

        Labels.TowerStatus:SetText("Tower stuck server-side, stopped auto farm. Rejoin the game to reset it")
    else
        Labels.TowerStatus:SetText("Couldn't start " .. towerName)
    end

    return false
end

local function exitTowerRun()
    if towerBusy then
        return false
    end

    towerBusy = true
    Labels.TowerStatus:SetText("Exiting tower")
    endTowerSession()
    towerRunActive = false
    towerBusy = false
    Labels.TowerStatus:SetText("Exited tower")

    return true
end

local function completeTowerFloorOnce()
    if towerBusy then
        return false
    end

    towerBusy = true

    local success, events = pcall(function()
        return CompleteTowerFloorFunction:InvokeServer()
    end)

    towerBusy = false

    if not success or typeof(events) ~= "table" then
        return false
    end

    local exitAtFloor = tonumber(Options.ExitAtFloor.Value) or 0

    for _, event in ipairs(events) do
        if event.action == "floorCompleted" then
            Labels.TowerStatus:SetText("Cleared floor " .. tostring(event.floor))

            if exitAtFloor > 0 and event.floor and event.floor >= exitAtFloor then
                Labels.TowerStatus:SetText("Reached floor " .. tostring(event.floor) .. ", exiting")
                exitTowerRun()
                return true
            end
        elseif event.action == "memberDefeated" then
            Labels.TowerStatus:SetText("Team member defeated")
        elseif event.action == "ended" then
            towerRunActive = false
            Labels.TowerStatus:SetText("Run ended")
        end
    end

    return true
end

local function autoFarmTowerTick()
    if not towerRunActive then
        startSelectedTower()
    else
        completeTowerFloorOnce()
    end
end

local function buildTowerTab(Tab)
    local TowerGroupBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Tower",
        IconName = "tower-control",
    })

    TowerGroupBox:AddDropdown("TowerSelection", {
        Text = "Tower",
        Values = getSortedTowerNames(),
        Multi = false,
        Searchable = true,
        Default = 1,
    })

    TowerGroupBox:AddToggle("AutoFarmTower", {
        Text = "Auto Farm Tower",
        Default = false,
        Tooltip = "Starts the selected tower and clears floors automatically, restarting a new run whenever one ends",
        Callback = function(value)
            getgenv().AnimeDiceAutoFarmingTower = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoFarmingTower do
                    pcall(autoFarmTowerTick)
                    task.wait(Options.AutoFarmTowerDelay.Value)
                end
            end)
        end,
    })

    TowerGroupBox:AddSlider("AutoFarmTowerDelay", {
        Text = "Auto Farm Delay",
        Default = 0.5,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    TowerGroupBox:AddSlider("ExitAtFloor", {
        Text = "Exit At Floor",
        Tooltip = "Automatically exits the run once this floor is cleared. 0 disables this and clears every floor",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,
    })

    TowerGroupBox:AddButton({
        Text = "Start Tower",
        Func = function()
            pcall(startSelectedTower)
        end,
    })

    TowerGroupBox:AddButton({
        Text = "Complete Floor",
        Func = function()
            pcall(completeTowerFloorOnce)
        end,
    })

    TowerGroupBox:AddButton({
        Text = "Exit Tower",
        Func = function()
            pcall(exitTowerRun)
        end,
    })

    TowerGroupBox:AddDivider("Team")

    TowerGroupBox:AddToggle("AutoEquipBestTowerTeam", {
        Text = "Auto Equip Best Team",
        Default = false,
        Tooltip = "Keeps the tower team filled with your best units on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoEquippingBestTowerTeam = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoEquippingBestTowerTeam do
                    pcall(equipBestTowerTeam)
                    task.wait(Options.AutoEquipBestTowerTeamDelay.Value)
                end
            end)
        end,
    })

    TowerGroupBox:AddSlider("AutoEquipBestTowerTeamDelay", {
        Text = "Auto Equip Best Team Delay",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    TowerGroupBox:AddButton({
        Text = "Equip Best Team Once",
        Func = function()
            pcall(equipBestTowerTeam)
        end,
    })

    local currentTeam = DataController.TowerTeam()

    for slotIndex = 1, TowerRefs.MAX_TEAM_SIZE do
        TowerGroupBox:AddDropdown("TowerSlot" .. slotIndex, {
            Text = "Slot " .. slotIndex,
            Values = getOwnedUnitInstanceOptions(),
            Multi = false,
            Searchable = true,
            Default = currentTeam[slotIndex],
            RefreshValues = getOwnedUnitInstanceOptions,
            Callback = function(unitId)
                if not unitId then
                    return
                end

                pcall(function()
                    UpdateTowerTeamRemote:FireServer(slotIndex, unitId)
                end)
            end,
        })
    end

    TowerGroupBox:AddLabel("TowerStatus", {
        Text = "Idle",
        DoesWrap = true,
    })
end

local function getDailyRewardRemaining()
    local lastClaim = DataController.LastDailyRewardClaim()

    if lastClaim == 0 then
        return 0
    end

    return math.max(0, DailyRewardConfig.Cooldown - (os.time() - lastClaim))
end

local function claimDailyIfReady()
    if getDailyRewardRemaining() > 0 then
        return false
    end

    pcall(function()
        ClaimDailyRemote:FireServer()
    end)

    return true
end

local QUEST_PERIODS = { "Daily", "Weekly" }

local function claimReadyQuestsOnce()
    local claimedAny = false
    local serverTime = math.floor(workspace:GetServerTimeNow())

    for _, period in ipairs(QUEST_PERIODS) do
        local periodData = DataController.Quests[period]()
        local expired = periodData.expiresAt == 0 or periodData.expiresAt <= serverTime

        if not expired then
            for _, questInfo in ipairs(QuestConfig.Periods[period].quests) do
                local progress = math.min(questInfo.target, periodData.progress[questInfo.id] or 0)
                local alreadyClaimed = periodData.claimed[questInfo.id] == true
                local isComplete = questInfo.target <= progress

                if isComplete and not alreadyClaimed then
                    pcall(function()
                        ClaimQuestRemote:FireServer(period, questInfo.id, periodData.expiresAt)
                    end)

                    claimedAny = true
                end
            end
        end
    end

    return claimedAny
end

local function buildMiscTab(Tab)
    local ClaimableGroupBox = Tab:AddGroupbox({
        Side = "Left",
        Name = "Claimable",
        IconName = "gift",
    })

    ClaimableGroupBox:AddToggle("AutoClaimDaily", {
        Text = "Auto Claim Daily",
        Default = false,
        Tooltip = "Claims the daily reward as soon as it's available, on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoClaimingDaily = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoClaimingDaily do
                    pcall(claimDailyIfReady)
                    task.wait(Options.AutoClaimDailyDelay.Value)
                end
            end)
        end,
    })

    ClaimableGroupBox:AddSlider("AutoClaimDailyDelay", {
        Text = "Auto Claim Daily Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })

    ClaimableGroupBox:AddToggle("AutoClaimQuests", {
        Text = "Auto Claim Quests",
        Default = false,
        Tooltip = "Claims every completed Daily and Weekly quest on a delay",
        Callback = function(value)
            getgenv().AnimeDiceAutoClaimingQuests = value

            if not value then
                return
            end

            task.spawn(function()
                while getgenv().AnimeDiceAutoClaimingQuests do
                    pcall(claimReadyQuestsOnce)
                    task.wait(Options.AutoClaimQuestsDelay.Value)
                end
            end)
        end,
    })

    ClaimableGroupBox:AddSlider("AutoClaimQuestsDelay", {
        Text = "Auto Claim Quests Delay",
        Default = 0.1,
        Min = 0.1,
        Max = 10,
        Rounding = 2,
        Suffix = "s",
    })
end

buildMainTab(Tabs.Main)
buildBaseTab(Tabs.Base)
buildUpgradesTab(Tabs.Upgrades)
buildMachinesTab(Tabs.Machines)
buildTowerTab(Tabs.Tower)
buildMiscTab(Tabs.Misc)

Library:OnUnload(function()
    getgenv().AnimeDiceAutoRolling = false
    getgenv().AnimeDiceAutoCollectingMoney = false
    getgenv().AnimeDiceAutoEquippingBest = false
    getgenv().AnimeDiceAutoUpgrading = false
    getgenv().AnimeDiceAutoBuyingDice = false
    getgenv().AnimeDiceAutoClaimingDaily = false
    getgenv().AnimeDiceAutoRebirthing = false
    getgenv().AnimeDiceAutoUpgradingUnits = false
    getgenv().AnimeDiceAutoRollingTraits = false
    getgenv().AnimeDiceAutoRollingGrades = false
    getgenv().AnimeDiceAutoBuyingShopItems = false
    getgenv().AnimeDiceAutoClaimingQuests = false
    getgenv().AnimeDiceAutoFarmingTower = false
    getgenv().AnimeDiceAutoEquippingBestTowerTeam = false

    if getgenv().AnimeDiceLibrary == Library then
        getgenv().AnimeDiceLibrary = nil
    end
end)

Library:Notify({
    Title = "AnimeDice",
    Description = "Loaded successfully.",
    Time = 4,
})
