local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local _rawRequire = require
local function require(target)
    local oldId = (getthreadidentity and getthreadidentity()) or 7
    local ok, res = pcall(_rawRequire, target)
    if setthreadidentity then
        setthreadidentity(oldId)
    end
    if not ok then
        error(res, 0)
    end
    return res
end

if getgenv().ClickerSimulatorCleanup then
    getgenv().ClickerSimulatorCleanup()
end

isRunning = true
getgenv().ClickerSimulatorCleanup = function()
    isRunning = false
end

local function getNetworkModule()
    local success, Network = pcall(function()
        return require(ReplicatedStorage.Library.Client.Network)
    end)
    if success and type(Network) == "table" and type(Network.Channel) == "function" then
        return Network
    end
    return nil
end

local function resolveRemote(channelName, remoteName, remoteType)
    local Network = getNetworkModule()
    if Network then
        local success, channel = pcall(function()
            return Network.Channel(channelName)
        end)
        if success and type(channel) == "table" and channel.list then
            if remoteType and channel.list[remoteType] and channel.list[remoteType][remoteName] then
                local entry = channel.list[remoteType][remoteName]
                if type(entry) == "table" and entry._remote then
                    return entry._remote
                end
            end
            if channel.list.RemoteEvent and channel.list.RemoteEvent[remoteName] then
                local entry = channel.list.RemoteEvent[remoteName]
                if type(entry) == "table" and entry._remote then
                    return entry._remote, "RemoteEvent"
                end
            end
            if channel.list.RemoteFunction and channel.list.RemoteFunction[remoteName] then
                local entry = channel.list.RemoteFunction[remoteName]
                if type(entry) == "table" and entry._remote then
                    return entry._remote, "RemoteFunction"
                end
            end
        end
    end

    local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
    if remotesFolder then
        local named = remotesFolder:FindFirstChild(remoteName)
        if named then
            return named, named.ClassName
        end
    end

    return nil
end

local function createChannelProxy(channelName)
    return setmetatable({}, {
        __index = function(_, remoteName)
            return function(...)
                local remote, rType = resolveRemote(channelName, remoteName)
                if not remote then return nil end
                if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
                    return remote:FireServer(...)
                elseif remote:IsA("RemoteFunction") then
                    return remote:InvokeServer(...)
                end
            end
        end
    })
end

local Remotes = setmetatable({}, {
    __index = function(self, key)
        if key == "Fire" then
            return function(channel, name, ...)
                local remote = resolveRemote(channel, name, "RemoteEvent")
                if remote then
                    return pcall(function(...)
                        remote:FireServer(...)
                    end, ...)
                end
                return false
            end
        elseif key == "Invoke" then
            return function(channel, name, ...)
                local remote = resolveRemote(channel, name, "RemoteFunction")
                if remote then
                    return pcall(function(...)
                        return remote:InvokeServer(...)
                    end, ...)
                end
                return false
            end
        elseif key == "Get" then
            return function(channel, name, rType)
                return resolveRemote(channel, name, rType)
            end
        elseif key == "Click" then
            return function(...)
                local remote = resolveRemote("Click", "Click", "RemoteEvent")
                if remote then
                    return remote:FireServer(...)
                end
            end
        end
        return createChannelProxy(key)
    end
})

getgenv().Remotes = Remotes

local function getRebirthOptions()
    local options = {}
    local success, res = pcall(function()
        local Library = ReplicatedStorage:WaitForChild("Library", 5)
        local Constants = require(Library:WaitForChild("Constants"))
        local Functions = require(Library:WaitForChild("Functions"))
        for i, v in ipairs(Constants.Rebirths) do
            local baseAmt = v.Amount or 0
            local amountStr = Functions.AbbreviateNumber(baseAmt)
            local costStr = v.Cost and (" (" .. Functions.AbbreviateNumber(v.Cost) .. " Clicks)") or ""
            table.insert(options, string.format("%d | +%s Rebirths%s", i, amountStr, costStr))
        end
        return options
    end)
    if success and #res > 0 then
        return res
    end
    for i = 1, 81 do
        table.insert(options, string.format("%d | Button %d", i, i))
    end
    return options
end

local rebirthOptions = getRebirthOptions()

local function getSortedHatchableEggs()
    local list = {}

    pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        local EggsFrontend = require(ReplicatedStorage.Library.Client.EggsFrontend)
        for eggId, eggData in pairs(Directory.Eggs or {}) do
            local isRobux = false
            pcall(function() isRobux = EggsFrontend.IsRobux(eggId) end)
            if not isRobux and not (eggData and eggData.NotHatchable) then
                table.insert(list, {
                    Id = eggId,
                    Order = (eggData and eggData.Order) or math.huge
                })
            end
        end
    end)

    table.sort(list, function(a, b)
        if a.Order == b.Order then return a.Id < b.Id end
        return a.Order < b.Order
    end)

    local options = {}
    for _, item in ipairs(list) do
        table.insert(options, item.Id)
    end

    if #options == 0 then
        table.insert(options, "BasicEgg")
    end

    return options
end

local eggOptions = getSortedHatchableEggs()

local function getNormalPetOptions()
    local options = {}
    local seen = {}
    local success, res = pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local stats = Stats and Stats.Local()
        if stats and stats.Pets then
            for _, pet in pairs(stats.Pets) do
                local petId = pet.id or pet.Id
                local variant = pet.v or pet.Variant
                local isExclusive = Directory and Directory.Pets and Directory.Pets[petId] and Directory.Pets[petId].Rarity == "Exclusive"
                local isNormal = (variant == nil or variant == "Normal" or variant == "" or variant == 0) and not pet.g and not pet.r and not pet.Golden and not pet.Rainbow
                if petId and isNormal and not isExclusive and not seen[petId] then
                    seen[petId] = true
                    table.insert(options, petId)
                end
            end
        end
        table.sort(options)
        table.insert(options, 1, "All Pets")
        return options
    end)
    if success and type(res) == "table" and #res > 0 then
        return res
    end
    return { "All Pets" }
end

local normalPetOptions = getNormalPetOptions()

local function getGoldenPetOptions()
    local options = {}
    local seen = {}
    local success, res = pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local stats = Stats and Stats.Local()
        if stats and stats.Pets then
            for _, pet in pairs(stats.Pets) do
                local petId = pet.id or pet.Id
                local variant = pet.v or pet.Variant
                local isExclusive = Directory and Directory.Pets and Directory.Pets[petId] and Directory.Pets[petId].Rarity == "Exclusive"
                local isGolden = (variant == "Golden" or pet.g == true or pet.Golden == true) and not pet.Rainbow
                if petId and isGolden and not isExclusive and not seen[petId] then
                    seen[petId] = true
                    table.insert(options, petId)
                end
            end
        end
        table.sort(options)
        return options
    end)
    if success and type(res) == "table" and #res > 0 then
        return res
    end
    return {}
end

local goldenPetOptions = getGoldenPetOptions()

local function getIslandOptions()
    local list = {}
    local success, res = pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        local Functions = require(ReplicatedStorage.Library.Functions)
        local items = {}
        for id, data in pairs(Directory.Islands) do
            if id ~= "Spawn" then
                local worldData = Directory.Worlds and Directory.Worlds[data.World]
                local worldNum = worldData and tonumber(worldData.WorldNumber) or 1
                table.insert(items, {
                    Id = id,
                    Name = data.Name or id,
                    Cost = data.Cost or 0,
                    Number = tonumber(data.IslandNumber) or 999,
                    WorldNumber = worldNum
                })
            end
        end
        table.sort(items, function(a, b)
            if a.WorldNumber ~= b.WorldNumber then
                return a.WorldNumber < b.WorldNumber
            end
            return a.Number < b.Number
        end)
        for _, item in ipairs(items) do
            local costStr = Functions.AbbreviateNumber(item.Cost)
            table.insert(list, string.format("%s | %s", item.Id, costStr))
        end
        return list
    end)
    if success and #res > 0 then
        return res
    end
    return { "Winter" }
end

local islandOptions = getIslandOptions()

local function getWorldUpgradeOptions()
    local options = {}
    local success, res = pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        local Functions = require(ReplicatedStorage.Library.Functions)
        local items = {}
        if Directory and Directory.MiniUpgrades then
            for id, data in pairs(Directory.MiniUpgrades) do
                table.insert(items, {
                    Id = id,
                    Name = data.Name or id,
                    Cost = data.Cost or 0,
                    Order = data.Order or 99
                })
            end
            table.sort(items, function(a, b)
                return a.Order < b.Order
            end)
            for _, item in ipairs(items) do
                local costStr = Functions.AbbreviateNumber(item.Cost)
                table.insert(options, string.format("%s | %s (%s)", item.Id, item.Name, costStr))
            end
        end
        return options
    end)
    if success and #res > 0 then
        return res
    end
    return { "AutoClick | Auto Clicker (50)" }
end

local worldUpgradeOptions = getWorldUpgradeOptions()

local function getClickSkinOptions()
    local options = {}
    local success, res = pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        if Directory and Directory.ClickSkins then
            local sorted = {}
            for id, data in pairs(Directory.ClickSkins) do
                table.insert(sorted, {
                    Id = id,
                    Order = data.Order or 999,
                    Price = data.Price or 0
                })
            end
            table.sort(sorted, function(a, b)
                if a.Order == b.Order then return a.Price < b.Price end
                return a.Order < b.Order
            end)
            for _, item in ipairs(sorted) do
                table.insert(options, item.Id)
            end
        end
        return options
    end)
    if success and type(res) == "table" and #res > 0 then
        return res
    end
    return { "Silver", "Golden", "Diamond", "Magma", "Ultimate" }
end

local clickSkinOptions = getClickSkinOptions()

local function getClickSkinEnchantOptions()
    local options = {}
    local seen = {}
    local success, res = pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        local list = {}

        local function scanTable(tbl)
            if type(tbl) ~= "table" then return end
            for id, data in pairs(tbl) do
                if not seen[id] then
                    seen[id] = true
                    local name = (type(data) == "table" and (data.Name or data.Title or data.DisplayName or data.Desc)) or id
                    table.insert(list, {
                        Id = id,
                        Name = name
                    })
                end
            end
        end

        if Directory then
            scanTable(Directory.ClickSkinBoosts)
            scanTable(Directory.ClickSkinPassives)
        end

        pcall(function()
            if Directory and Directory.ClickSkinBoosts then
                scanTable(Directory.ClickSkinBoosts)
            elseif ReplicatedStorage.Library.Directory:FindFirstChild("ClickSkinBoosts") then
                scanTable(require(ReplicatedStorage.Library.Directory.ClickSkinBoosts))
            end
        end)

        pcall(function()
            if Directory and Directory.ClickSkinPassives then
                scanTable(Directory.ClickSkinPassives)
            elseif ReplicatedStorage.Library.Directory:FindFirstChild("ClickSkinPassives") then
                scanTable(require(ReplicatedStorage.Library.Directory.ClickSkinPassives))
            end
        end)

        table.sort(list, function(a, b)
            return tostring(a.Name) < tostring(b.Name)
        end)

        for _, item in ipairs(list) do
            table.insert(options, string.format("%s | %s", item.Id, item.Name))
        end
        return options
    end)
    if success and type(res) == "table" and #res > 0 then
        return res
    end
    return {
        "ClickSpeed | Clicks Speed",
        "Clicks | Clicks",
        "CriticalChance | Critical Click Chance",
        "DoubleJumps | Extra Double Jumps",
        "EggHatch | Egg Hatch",
        "FreeGiftsTime | Free Gifts Time",
        "Gems | Gems",
        "HatchSpeed | Hatch Speed",
        "Luck | Luck",
        "MasteryXP | Mastery XP",
        "MegaEquip | Mega Pet Equip",
        "PetEquip | Pet Equip",
        "PetXP | Pet XP",
        "PotionDuration | Potion Duration",
        "Rebirths | Rebirths"
    }
end

local clickSkinEnchantOptions = getClickSkinEnchantOptions()

local function getMachineSlotsOptions()
    local options = {}
    local success, res = pcall(function()
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local Directory = require(ReplicatedStorage.Library.Directory)
        local stats = Stats and Stats.Local()
        if not (stats and stats.PotionCrafts) then return {} end
        local now = workspace:GetServerTimeNow()
        for i = 1, 6 do
            local craft = stats.PotionCrafts[tostring(i)] or stats.PotionCrafts[i]
            if craft then
                local rId = craft.RecipeId or craft.ItemId or ("Recipe " .. tostring(i))
                local rName = rId
                if Directory and Directory.PotionRecipes and Directory.PotionRecipes[rId] then
                    local data = Directory.PotionRecipes[rId]
                    if data.ItemId and Directory.Items and Directory.Items[data.ItemId] then
                        rName = Directory.Items[data.ItemId].Name
                    end
                end
                local remaining = math.max(0, math.floor((craft.EndTimestamp or 0) - now))
                local statusStr = remaining <= 0 and "Ready" or string.format("%ds left", remaining)
                table.insert(options, string.format("Slot %d | %s (%s)", i, rName, statusStr))
            end
        end
        return options
    end)
    if success and type(res) == "table" and #res > 0 then
        return res
    end
    return { "Slot 1 | Empty" }
end

local machineSlotOptions = getMachineSlotsOptions()

local function getRebirthButtonOptions()
    local options = {}
    local success, res = pcall(function()
        local Library = ReplicatedStorage:WaitForChild("Library", 5)
        local Constants = require(Library:WaitForChild("Constants"))
        local Functions = require(Library:WaitForChild("Functions"))
        if Constants and Constants.Rebirths then
            for i = 4, #Constants.Rebirths do
                local v = Constants.Rebirths[i]
                if v then
                    local amtStr = Functions.AbbreviateNumber(v.Amount or 0)
                    local costStr = Functions.AbbreviateNumber(v.Cost or 0)
                    table.insert(options, string.format("%d | +%s Rebirths (%s Gems)", i, amtStr, costStr))
                end
            end
        end
        return options
    end)
    if success and #res > 0 then
        return res
    end
    for i = 4, 81 do
        table.insert(options, string.format("%d | Button %d", i, i))
    end
    return options
end

local rebirthButtonOptions = getRebirthButtonOptions()

local function getJumpUpgradeOptions()
    local options = {}
    local success, res = pcall(function()
        local Library = ReplicatedStorage:WaitForChild("Library", 5)
        local Directory = require(Library:WaitForChild("Directory"))
        local Functions = require(Library:WaitForChild("Functions"))
        if Directory and Directory.RebirthShop and Directory.RebirthShop.Jumps then
            local jumpList = {}
            for k, v in pairs(Directory.RebirthShop.Jumps) do
                table.insert(jumpList, { Level = tonumber(k) or 0, Cost = v.Cost or 0 })
            end
            table.sort(jumpList, function(a, b)
                return a.Level < b.Level
            end)
            for _, item in ipairs(jumpList) do
                local costStr = Functions.AbbreviateNumber(item.Cost)
                table.insert(options, string.format("Jump %d (%s Gems)", item.Level, costStr))
            end
        end
        return options
    end)
    if success and #res > 0 then
        return res
    end
    for i = 2, 7 do
        table.insert(options, string.format("Jump %d", i))
    end
    return options
end

local jumpUpgradeOptions = getJumpUpgradeOptions()

local function getSkillTreeOptions()
    local options = {}
    local success, res = pcall(function()
        local Library = ReplicatedStorage:WaitForChild("Library", 5)
        local Directory = require(Library:WaitForChild("Directory"))
        local Functions = require(Library:WaitForChild("Functions"))

        local function sortByIndex(tbl)
            if type(tbl) ~= "table" then return {} end
            local sorted = {}
            for i, v in pairs(tbl) do
                if type(v) == "table" then
                    local idx = 0
                    local successIdx, val = pcall(function() return rawget(v, "Index") or v.Index end)
                    if successIdx and type(val) == "number" then
                        idx = val
                    end
                    table.insert(sorted, { Id = i, Data = v, Index = idx })
                end
            end
            table.sort(sorted, function(a, b)
                if a.Index == b.Index then return tostring(a.Id) < tostring(b.Id) end
                return a.Index < b.Index
            end)
            return sorted
        end

        local skillTreeData = (Directory and Directory.SkillTree) and (Directory.SkillTree.Default or Directory.SkillTree) or nil
        if skillTreeData then
            for _, catEntry in ipairs(sortByIndex(skillTreeData)) do
                local catId = catEntry.Id
                local catData = catEntry.Data
                local upgrades = catData.Upgrades and sortByIndex(catData.Upgrades) or {}
                if #upgrades > 0 then
                    if #upgrades == 1 then
                        local upg = upgrades[1]
                        local priceStr = ""
                        if upg.Data.Price then
                            priceStr = string.format(" (%s %s)", Functions.AbbreviateNumber(upg.Data.Price.Amount or 0), upg.Data.Price.Id or "")
                        end
                        table.insert(options, string.format("%s | %s%s", upg.Id, upg.Data.Title or upg.Id, priceStr))
                    else
                        for _, upg in ipairs(upgrades) do
                            local priceStr = ""
                            if upg.Data.Price then
                                priceStr = string.format(" (%s %s)", Functions.AbbreviateNumber(upg.Data.Price.Amount or 0), upg.Data.Price.Id or "")
                            end
                            table.insert(options, string.format("%s | %s - %s%s", upg.Id, catData.Title or catId, upg.Data.Title or upg.Id, priceStr))
                        end
                    end
                else
                    local priceStr = ""
                    if catData.Price then
                        priceStr = string.format(" (%s %s)", Functions.AbbreviateNumber(catData.Price.Amount or 0), catData.Price.Id or "")
                    end
                    table.insert(options, string.format("%s | %s%s", catId, catData.Title or catId, priceStr))
                end
            end
        end
        return options
    end)
    if success and #res > 0 then
        return res
    end
    return { "SmashStrongPets | Strong Pets" }
end

local skillTreeOptions = getSkillTreeOptions()

local function getStatUpgradeOptions()
    local options = {}
    local success, res = pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        local Functions = require(ReplicatedStorage.Library.Functions)
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local stats = Stats and Stats.Local()
        local list = {}
        for id, def in pairs(Directory.Upgrades or {}) do
            local tiers = def.Tiers or {}
            local maxLvl = #tiers
            local currentLvl = (stats and stats.Upgrades and stats.Upgrades[id]) or 0
            local nextTier = tiers[currentLvl + 1]
            local cost = nextTier and nextTier.Cost
            local costStr = cost and Functions.AbbreviateNumber(cost) or "Max"
            local currency = def.Currency or "Gems"
            local entry = string.format("%s | %s (Lvl %d/%d - %s %s)", id, def.Name or id, currentLvl, maxLvl, costStr, currency)
            table.insert(list, {
                id = id,
                order = def.Order or 99,
                text = entry
            })
        end
        table.sort(list, function(a, b)
            return a.order < b.order
        end)
        for _, item in ipairs(list) do
            table.insert(options, item.text)
        end
        return options
    end)
    if success and type(res) == "table" and #res > 0 then
        return res
    end
    return { "Combo | Combo", "AutoClickSpeed | Auto Click Speed", "CritChance | Crit Chance" }
end

local statUpgradeOptions = getStatUpgradeOptions()

local function purchaseStatUpgrade(id)
    if not id or id == "" then return end
    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local success, chan = pcall(function()
                return Network.Channel("Upgrades")
            end)
            if success and type(chan) == "table" and chan.list and chan.list.RemoteEvent then
                for rName, _ in pairs(chan.list.RemoteEvent) do
                    chan:FireServer(rName, id)
                end
            end
        end
    end)
    pcall(function()
        Remotes.Upgrades.Upgrade(id)
    end)
    pcall(function()
        Remotes.Upgrades.Purchase(id)
    end)
    pcall(function()
        Remotes.Upgrades.Buy(id)
    end)
    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[93] and children[93]:IsA("RemoteEvent") then
                children[93]:FireServer(id)
            end
        end
    end)
end

local function buyAvailableStatUpgrades()
    pcall(function()
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local Directory = require(ReplicatedStorage.Library.Directory)
        local Currency = require(ReplicatedStorage.Library.Client.Currency)
        local stats = Stats and Stats.Local()
        if not stats or not Directory or not Directory.Upgrades then return end

        local sorted = {}
        for id, def in pairs(Directory.Upgrades) do
            table.insert(sorted, { id = id, def = def, order = def.Order or 99 })
        end
        table.sort(sorted, function(a, b)
            return a.order < b.order
        end)

        for _, item in ipairs(sorted) do
            local id = item.id
            local def = item.def
            local currentLvl = (stats.Upgrades and stats.Upgrades[id]) or 0
            local tiers = def.Tiers or {}
            local nextTier = tiers[currentLvl + 1]

            if nextTier then
                local cost = nextTier.Cost or 0
                local currency = def.Currency or "Gems"
                local userCurrency = 0
                if Currency and type(Currency.Get) == "function" then
                    userCurrency = Currency.Get(currency) or 0
                elseif stats[currency] then
                    userCurrency = stats[currency]
                elseif stats.Currencies and stats.Currencies[currency] then
                    userCurrency = stats.Currencies[currency]
                end

                if userCurrency >= cost then
                    purchaseStatUpgrade(id)
                end
            end
        end
    end)
end

local function getRecipeCostString(recipeId)
    local cost = "Unknown"
    pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        if not (Directory and Directory.PotionRecipes and Directory.PotionRecipes[recipeId]) then
            cost = "Unknown"
            return
        end
        local data = Directory.PotionRecipes[recipeId]
        local ings = {}
        for _, ing in ipairs(data.Ingredients or {}) do
            local itmName = (Directory.Items and Directory.Items[ing.ItemId] and Directory.Items[ing.ItemId].Name) or ing.ItemId
            local tierStr = ing.Tier and (" " .. tostring(ing.Tier)) or ""
            table.insert(ings, string.format("%dx %s%s", ing.Amount, itmName, tierStr))
        end
        if #ings == 0 then
            cost = "Free"
        else
            cost = table.concat(ings, ", ")
        end
    end)
    return cost
end

local function getRecipeOptions()
    local options = {}
    local success, res = pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        local recipes = {}
        for id, data in pairs(Directory.PotionRecipes or {}) do
            local title = id
            if data.PetId and Directory.Pets and Directory.Pets[data.PetId] then
                title = Directory.Pets[data.PetId].Name
            elseif data.CurrencyId and Directory.Currency and Directory.Currency[data.CurrencyId] then
                title = tostring(data.CurrencyAmount) .. " " .. tostring(Directory.Currency[data.CurrencyId].Title)
            elseif data.ItemId and Directory.Items and Directory.Items[data.ItemId] then
                local itm = Directory.Items[data.ItemId]
                if itm.Category == "Ingredients" or itm.Category == "Snacks" then
                    title = itm.Name
                else
                    title = tostring(itm.Name) .. (data.Tier and (" " .. tostring(data.Tier)) or "")
                end
            end
            table.insert(recipes, {
                id = id,
                title = title,
                order = data.Order or 999
            })
        end
        table.sort(recipes, function(a, b)
            if a.order == b.order then return a.id < b.id end
            return a.order < b.order
        end)
        for _, item in ipairs(recipes) do
            table.insert(options, string.format("%s | %s", item.id, item.title))
        end
        return options
    end)
    if success and type(res) == "table" and #res > 0 then
        return res
    end
    return { "RebirthsEnchantI | Rebirths Enchant I" }
end

local recipeOptions = getRecipeOptions()

local function craftPotionRecipe(recipeId, amount)
    if not recipeId or recipeId == "" then return end
    local count = tonumber(amount) or 1
    if count < 1 then count = 1 end

    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("PotionCrafting")
            if chan and chan.list and chan.list.RemoteFunction and chan.list.RemoteFunction.StartCraft then
                chan:InvokeServer("StartCraft", 1, recipeId, count)
                return
            end
        end
    end)
    pcall(function()
        Remotes.PotionCrafting.StartCraft(1, recipeId, count)
    end)
end

local function claimCompletedCrafts()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    if not (success and Stats) then return end
    local stats = Stats.Local()
    if not (stats and stats.PotionCrafts) then return end

    local now = workspace:GetServerTimeNow()
    for i = 1, 6 do
        local craft = stats.PotionCrafts[tostring(i)] or stats.PotionCrafts[i]
        if craft and craft.EndTimestamp and now >= craft.EndTimestamp then
            pcall(function()
                local Network = getNetworkModule()
                if Network then
                    local chan = Network.Channel("PotionCrafting")
                    if chan and chan.list and chan.list.RemoteFunction and chan.list.RemoteFunction.ClaimCraft then
                        chan:InvokeServer("ClaimCraft", i)
                        return
                    end
                end
            end)
            pcall(function()
                Remotes.PotionCrafting.ClaimCraft(i)
            end)
        end
    end
end

local function claimCraftSlot(slotIndex)
    local idx = tonumber(slotIndex) or 1
    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("PotionCrafting")
            if chan and chan.list and chan.list.RemoteFunction and chan.list.RemoteFunction.ClaimCraft then
                chan:InvokeServer("ClaimCraft", idx)
                return
            end
        end
    end)
    pcall(function()
        Remotes.PotionCrafting.ClaimCraft(idx)
    end)
end

local selectedClickSkinTier = clickSkinOptions[1] or "Silver"
local selectedClickSkinEnchants = {}
local clickSkinsMinValue = nil
local clickSkinsMinStars = 0
local clickSkinsMatchAll = false
local clickSkinEnchantMinValues = {}
local clickSkinLastRollLabel = nil
local clickSkinRollCount = 0
local autoRerollClickSkinsEnabled = false
local clickSkinsRerollDelay = 0.5

local function rollClickSkin(tier, forceReroll)
    local targetTier = tier or selectedClickSkinTier or "Silver"
    local force = forceReroll == true
    local pendingId = nil

    pcall(function()
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local stats = Stats and Stats.Local()
        if stats and stats.ClickSkins and stats.ClickSkins.Pending then
            pendingId = stats.ClickSkins.Pending.Id
        end
    end)

    local success, res = pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("ClickSkins")
            if chan and chan.list and chan.list.RemoteFunction and chan.list.RemoteFunction.Roll then
                return chan:InvokeServer("Roll", targetTier, pendingId, force)
            end
        end
    end)
    if success and res ~= nil then
        return res
    end

    local ok, res2 = pcall(function()
        return Remotes.ClickSkins.Roll(targetTier, pendingId, force)
    end)
    if ok then
        return res2
    end
    return nil
end

local function replaceClickSkin(pendingId)
    local id = pendingId
    if not id then
        pcall(function()
            local Stats = require(ReplicatedStorage.Library.Client.Stats)
            local stats = Stats and Stats.Local()
            if stats and stats.ClickSkins and stats.ClickSkins.Pending then
                id = stats.ClickSkins.Pending.Id
            end
        end)
    end
    if not id then return false end

    local success, res = pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("ClickSkins")
            if chan and chan.list and chan.list.RemoteFunction and chan.list.RemoteFunction.Replace then
                return chan:InvokeServer("Replace", id)
            end
        end
    end)
    if success and res ~= nil then
        return res
    end

    local ok, res2 = pcall(function()
        return Remotes.ClickSkins.Replace(id)
    end)
    if ok then
        return res2
    end
    return false
end

local function getSkinEntryValues(skinData)
    local values = {}
    for _, group in ipairs({ skinData.Passives or {}, skinData.Boosts or {} }) do
        if type(group) == "table" then
            for _, entry in ipairs(group) do
                local id = type(entry) == "table" and (entry.Id or entry.id) or entry
                local value = type(entry) == "table" and (entry.Value or entry.value) or 0
                if type(id) == "string" then
                    local num = tonumber(value) or 0
                    if values[id] == nil or num > values[id] then
                        values[id] = num
                    end
                end
            end
        end
    end
    return values
end

local function getSelectedEnchantIds()
    local ids = {}
    for key, isSelected in pairs(selectedClickSkinEnchants) do
        if isSelected then
            ids[string.match(key, "^([^|%s]+)") or key] = true
        end
    end
    return ids
end

local function formatClickSkin(skinData)
    if not skinData then return "-" end
    local parts = {}
    for _, group in ipairs({ skinData.Passives or {}, skinData.Boosts or {} }) do
        for _, entry in ipairs(group) do
            if type(entry) == "table" then
                table.insert(parts, string.format("%s %s", tostring(entry.Id), tostring(entry.Value)))
            end
        end
    end
    return string.format("%s* %s | %s", tostring(skinData.Stars or 0), tostring(skinData.Tier or "?"), table.concat(parts, ", "))
end

local function checkSkinMatchesSelected(skinData)
    if not skinData then return false end
    if clickSkinsMinStars > 0 and (tonumber(skinData.Stars) or 0) < clickSkinsMinStars then
        return false
    end

    local selectedIds = getSelectedEnchantIds()
    if next(selectedIds) == nil then
        return clickSkinsMinStars > 0
    end

    local values = getSkinEntryValues(skinData)
    local selectedCount = 0
    local matchedCount = 0
    for id in pairs(selectedIds) do
        selectedCount = selectedCount + 1
        local value = values[id]
        local minValue = clickSkinEnchantMinValues[id] or clickSkinsMinValue
        if value ~= nil and (minValue == nil or value >= minValue) then
            matchedCount = matchedCount + 1
        end
    end

    if clickSkinsMatchAll then
        return matchedCount == selectedCount
    end
    return matchedCount > 0
end

local function parseEnchantMinimums(text)
    local minimums = {}
    local invalid = {}
    local lookup = {}
    for _, option in ipairs(clickSkinEnchantOptions) do
        local id, name = string.match(option, "^([^|%s]+)%s*|%s*(.+)$")
        if id then
            lookup[string.lower(id)] = id
            lookup[string.lower(name)] = id
        end
    end
    for token in string.gmatch(text or "", "[^,;\n]+") do
        local key, num = string.match(token, "^%s*(.-)%s*[=:]%s*(%-?%d+%.?%d*)%s*%%?%s*$")
        local id = key and lookup[string.lower(key)]
        if id and tonumber(num) then
            minimums[id] = tonumber(num)
        else
            table.insert(invalid, (string.gsub(token, "^%s*(.-)%s*$", "%1")))
        end
    end
    return minimums, invalid
end

local function updateLastRollLabel(skinData)
    clickSkinRollCount = clickSkinRollCount + 1
    if clickSkinLastRollLabel and clickSkinLastRollLabel.SetText then
        clickSkinLastRollLabel:SetText(string.format("Rolls: %d | Last: %s", clickSkinRollCount, formatClickSkin(skinData)))
    end
end

local function autoRerollClickSkinStep()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    if not (success and Stats) then return false end
    local stats = Stats.Local()
    if not stats then return false end

    local pending = stats.ClickSkins and stats.ClickSkins.Pending
    if pending and checkSkinMatchesSelected(pending) then
        replaceClickSkin(pending.Id)
        return true
    end

    rollClickSkin(selectedClickSkinTier, true)

    task.wait(0.1)
    local updatedStats = Stats.Local()
    local newPending = updatedStats and updatedStats.ClickSkins and updatedStats.ClickSkins.Pending
    if newPending then
        updateLastRollLabel(newPending)
    end
    if newPending and checkSkinMatchesSelected(newPending) then
        replaceClickSkin(newPending.Id)
        return true
    end

    return false
end

local function teleportToMachine(namePattern)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local map = workspace:FindFirstChild("_MAP")
    local interact = map and map:FindFirstChild("Interact")
    local machFolder = interact and interact:FindFirstChild("Machines")

    local candidates = {}
    if machFolder then
        for _, m in ipairs(machFolder:GetChildren()) do
            table.insert(candidates, m)
        end
    end
    if interact then
        for _, m in ipairs(interact:GetChildren()) do
            if m.Name ~= "Machines" then
                table.insert(candidates, m)
            end
        end
    end

    local lowerPattern = string.lower(namePattern)
    local bestMatch = nil
    local shortestDist = math.huge

    for _, machine in ipairs(candidates) do
        local mName = string.lower(machine.Name)
        if string.find(mName, lowerPattern) then
            local cf = machine:GetPivot()
            local dist = (cf.Position - hrp.Position).Magnitude
            if dist < shortestDist then
                shortestDist = dist
                bestMatch = machine
            end
        end
    end

    if bestMatch then
        local pad = nil
        for _, d in ipairs(bestMatch:GetDescendants()) do
            if d:IsA("BasePart") then
                local lname = string.lower(d.Name)
                if lname == "pad" or lname == "plate" or lname == "stand" or lname == "hitbox" or lname == "zone" or lname == "platform" or lname == "interact" or lname == "clickposition" or lname == "trigger" or lname == "touch" then
                    pad = d
                    break
                end
            end
        end
        if not pad then
            for _, d in ipairs(bestMatch:GetDescendants()) do
                if d:IsA("BasePart") and (d:FindFirstChildWhichIsA("TouchTransmitter") or d:FindFirstChild("TouchInterest") or d:FindFirstChildWhichIsA("ProximityPrompt")) then
                    pad = d
                    break
                end
            end
        end
        if not pad then
            for _, d in ipairs(bestMatch:GetDescendants()) do
                if d:IsA("BasePart") and (d.Transparency >= 0.5 or not d.CanCollide) and d.Size.Y < 2.5 then
                    pad = d
                    break
                end
            end
        end

        local targetCf = (pad and pad:IsA("BasePart") and (pad.CFrame + Vector3.new(0, 3, 0))) or ((bestMatch:GetPivot() * CFrame.new(0, 0, 6)) + Vector3.new(0, 3, 0))
        hrp.CFrame = targetCf
    end
end

local function teleportToNearestCraftingMachine()
    teleportToMachine("craft")
end

local merchantModelNames = {
    Overworld = "Merchant",
    Tech = "TechTravellingMerchant"
}

local function getMerchantState()
    local success, state = pcall(function()
        local Network = getNetworkModule()
        local chan = Network and Network.Channel("Merchant")
        return chan and chan:InvokeServer("GetState")
    end)
    if success and type(state) == "table" then
        return state
    end
    return nil
end

local function getActiveMerchantWorld(state)
    if not state or not state.IsActive then return nil end
    local kind = string.lower(tostring(state.Kind or ""))
    if string.find(kind, "tech") or string.find(kind, "travel") then
        return "Tech"
    end
    if kind == "merchant" then
        return "Overworld"
    end
    return nil
end

local function teleportToMerchant(world)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    if not world then
        world = getActiveMerchantWorld(getMerchantState())
    end
    if not world then return false end

    local things = workspace:FindFirstChild("_THINGS")
    local misc = things and things:FindFirstChild("Misc")
    local model = misc and misc:FindFirstChild(merchantModelNames[world])
    if not model then return false end

    local anchor = model:FindFirstChild("Pad") or model
    hrp.CFrame = anchor:GetPivot() + Vector3.new(0, 4, 0)
    return true
end

local function teleportToNearestGoldMachine()
    teleportToMachine("gold")
end

local function teleportToNearestRainbowMachine()
    teleportToMachine("rainbow")
end

local function teleportToNearestClickSkinMachine()
    teleportToMachine("playerenchant")
end

local function teleportToNearestSkillTreeMachine()
    teleportToMachine("skill")
end

local function teleportToNearestRebirthShopMachine()
    teleportToMachine("rebirth")
end

local function teleportToNearestStatUpgradeMachine()
    teleportToMachine("upgrade")
end

local function teleportToNearestFreeGiftsMachine()
    teleportToMachine("gift")
end

local function teleportToNearestPrestigeMachine()
    teleportToMachine("prestige")
end

local function teleportToNearestEnchantPetsMachine()
    teleportToMachine("enchant")
end

local function teleportToRNGRebirthMachine()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local success, machine = pcall(function()
        return workspace._THINGS.Minigames.ServerOwned.RNGEvent.Interact.Machines.RNGRebirth
    end)
    if not success or not machine then return end

    local pad = nil
    for _, d in ipairs(machine:GetDescendants()) do
        if d:IsA("BasePart") then
            local lname = string.lower(d.Name)
            if lname == "pad" or lname == "plate" or lname == "stand" or lname == "hitbox" or lname == "zone" or lname == "platform" or lname == "interact" or lname == "clickposition" or lname == "trigger" or lname == "touch" then
                pad = d
                break
            end
        end
    end

    local targetCf = (pad and (pad.CFrame + Vector3.new(0, 3, 0))) or ((machine:GetPivot() * CFrame.new(0, 0, 6)) + Vector3.new(0, 3, 0))
    hrp.CFrame = targetCf
end

local function joinRNGEvent()
    local joined = false

    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[102] and children[102]:IsA("RemoteFunction") then
                children[102]:InvokeServer("RNGEvent")
                joined = true
            end
        end
    end)

    if not joined then
        pcall(function()
            local Network = getNetworkModule()
            if Network then
                local chan = Network.Channel("Portals")
                if chan and chan.list and chan.list.RemoteFunction then
                    for rName, _ in pairs(chan.list.RemoteFunction) do
                        chan:InvokeServer(rName, "RNGEvent")
                        return
                    end
                end
            end
        end)
    end
end

local function teleportToRNGIsland(islandId)
    if not islandId or islandId == "" then return end

    joinRNGEvent()
    task.wait(0.5)

    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("Portals")
            if chan and chan.list and chan.list.RemoteFunction then
                for rName, _ in pairs(chan.list.RemoteFunction) do
                    chan:InvokeServer(rName, islandId)
                    return
                end
            end
        end
    end)

    pcall(function()
        Remotes.Portals.Teleport(islandId)
    end)
end

local function teleportToRNGEventSpawn()
    teleportToRNGIsland("RNGSpawn")
end

local function teleportToRNGEventVoid()
    teleportToRNGIsland("RNGVoid")
end

local function teleportToRNGEventWinter()
    teleportToRNGIsland("RNGWinter")
end

local function rngRebirthOnce()
    local success, result = pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[63] and children[63]:IsA("RemoteFunction") then
                return children[63]:InvokeServer()
            end
        end
    end)
    return success, result
end

local function getCurrentRNGRebirths()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    if not (success and Stats) then return 0 end
    local stats = Stats.Local()
    return (stats and stats.RNGRebirths) or 0
end

local function equipBestPets()
    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("Pets")
            if chan and chan.list and chan.list.RemoteEvent and chan.list.RemoteEvent.EquipBest then
                chan:FireServer("EquipBest")
                return
            end
        end
    end)
    pcall(function()
        Remotes.Pets.EquipBest()
    end)
    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[154] and children[154]:IsA("RemoteEvent") then
                children[154]:FireServer()
            end
        end
    end)
end

local rngRollNextAvailableTime = 0

local function rollRNGEventOnce()
    local currentTime = workspace:GetServerTimeNow()
    if currentTime < rngRollNextAvailableTime then
        return false, rngRollNextAvailableTime - currentTime
    end
    local success, res1, res2, res3 = pcall(function()
        local Network = getNetworkModule()
        if Network then
            local rngChan = Network.Channel("RNG")
            if rngChan then
                return rngChan:InvokeServer("Roll")
            end
        end
    end)
    if not success or res1 == nil then
        pcall(function()
            local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
            if remotesFolder then
                local children = remotesFolder:GetChildren()
                if children[71] and children[71]:IsA("RemoteFunction") then
                    res1, res2, res3 = children[71]:InvokeServer("Roll")
                    success = true
                end
            end
        end)
    end
    if success then
        if res1 == true then
            return true, 0
        elseif res2 == "Cooldown" and typeof(res3) == "number" then
            rngRollNextAvailableTime = res3
            return false, math.max(0.01, res3 - workspace:GetServerTimeNow())
        end
    end
    return false, 0.1
end

local rngUpgradeIdMap = {
    ["Breakable Health & Pixel Coins"] = "BreakablesIncremental",
    ["Luck Upgrade"] = "LuckMultiplier",
    ["Pixel Coins Multiplier"] = "PixelCoinsMultiplier"
}

local function getRNGUpgradeOptions()
    local options = {
        "Breakable Health & Pixel Coins",
        "Luck Upgrade",
        "Pixel Coins Multiplier"
    }
    pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        if Directory and Directory.RNGUpgrades then
            local found = {}
            for id, data in pairs(Directory.RNGUpgrades) do
                local title = data.Title or id
                rngUpgradeIdMap[title] = id
                table.insert(found, title)
            end
            if #found > 0 then
                table.sort(found)
                options = found
            end
        end
    end)
    return options
end

local function getAffordableRNGUpgradeCount(actualId)
    local resolvedId = rngUpgradeIdMap[actualId] or actualId
    local count = 0
    local success, result = pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local Currency = require(ReplicatedStorage.Library.Client.Currency)
        local upgradeData = Directory.RNGUpgrades and (Directory.RNGUpgrades[resolvedId] or Directory.RNGUpgrades[actualId])
        if not upgradeData then return 1 end
        local maxLevel = upgradeData.MaxLevel or 100
        local localStats = Stats.Local()
        local currentLevel = (localStats and localStats.RNGUpgrades and (localStats.RNGUpgrades[resolvedId] or localStats.RNGUpgrades[actualId])) or 0
        if currentLevel >= maxLevel then return 0 end
        local coins = (Currency and type(Currency.Get) == "function" and (Currency.Get("PixelCoins") or Currency.Get("Pixel Coins") or Currency.Get("Coins"))) or (localStats and (localStats.PixelCoins or (localStats.Currency and localStats.Currency.PixelCoins))) or 0
        local costs = upgradeData.Costs
        if not costs or type(costs) ~= "table" then return 1 end
        local totalCost = 0
        for lvl = currentLevel + 1, maxLevel do
            local rawCost = costs[lvl] or costs[#costs]
            local cost = 0
            if type(rawCost) == "number" then
                cost = rawCost
            elseif type(rawCost) == "table" then
                cost = tonumber(rawCost.Amount) or tonumber(rawCost.Cost) or tonumber(rawCost.Price) or 0
            else
                cost = tonumber(rawCost) or 0
            end
            if cost > 0 and (totalCost + cost <= coins) then
                totalCost = totalCost + cost
                count = count + 1
            else
                break
            end
        end
        return count
    end)
    if success and type(result) == "number" then
        return result
    end
    return 1
end

local function buyRNGUpgradeOnce(upgradeKeyOrId, count)
    local actualId = rngUpgradeIdMap[upgradeKeyOrId] or upgradeKeyOrId
    local amount = count or 1
    if amount <= 0 then return false end
    local success, res = pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("RNGUpgrades")
            if chan then
                return chan:InvokeServer("Purchase", actualId, amount)
            end
        end
    end)
    if success and res ~= nil then
        return res
    end
    local remSuccess, remRes = pcall(function()
        return Remotes.RNGUpgrades.Purchase(actualId, amount)
    end)
    if remSuccess and remRes ~= nil then
        return remRes
    end
    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[203] and children[203]:IsA("RemoteFunction") then
                return children[203]:InvokeServer("Purchase", actualId, amount)
            end
        end
    end)
end

local function purchaseRNGSkillTreeUpgrade(upgradeId)
    if not upgradeId or upgradeId == "" then return end
    pcall(function()
        local SkillTreeFrontend = require(ReplicatedStorage.Library.Client.SkillTreeFrontend)
        SkillTreeFrontend.Purchase(upgradeId, "RNG")
    end)
    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("SkillTree")
            if chan and chan.list and chan.list.RemoteFunction and chan.list.RemoteFunction.Purchase then
                chan:InvokeServer("Purchase", upgradeId, "RNG")
                return
            end
        end
    end)
    pcall(function()
        Remotes.SkillTree.Purchase(upgradeId, "RNG")
    end)
    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[111] and children[111]:IsA("RemoteFunction") then
                children[111]:InvokeServer(upgradeId, "RNG")
            end
        end
    end)
end

local function getRNGSkillTreeOptions()
    local options = {}
    pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        local Functions = require(rs.Library.Functions)
        local rngMod = require(rs.Library.Directory.SkillTree.RNG)
        if rngMod then
            for catId, catData in pairs(rngMod) do
                if type(catData) == "table" and catData.Upgrades then
                    for upgId, upgData in pairs(catData.Upgrades) do
                        local title = upgData.Title or upgId
                        local priceStr = ""
                        if upgData.Price and upgData.Price.Amount then
                            priceStr = string.format(" (%s %s)", Functions.AbbreviateNumber(upgData.Price.Amount), upgData.Price.Id or "PixelCoins")
                        end
                        table.insert(options, string.format("%s | %s%s", upgId, title, priceStr))
                    end
                end
            end
        end
    end)
    if #options == 0 then
        options = {
            "RNGFasterRolls | Roll Speed (350 PixelCoins)",
            "RNGFasterRollsII | Roll Speed II (150 Rolls)",
            "RNGFasterRollsIII | Roll Speed III (450 Rolls)",
            "RNGGoldenRoll | Golden Rolls (1.25K PixelCoins)"
        }
    end
    table.sort(options)
    return options
end

local function buyAvailableRNGSkillTreeUpgrades()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local currSuccess, Currency = pcall(function()
        return require(ReplicatedStorage.Library.Client.Currency)
    end)
    local skillSuccess, SkillTreeFrontend = pcall(function()
        return require(ReplicatedStorage.Library.Client.SkillTreeFrontend)
    end)
    local dirSuccess, rngMod = pcall(function()
        return require(ReplicatedStorage.Library.Directory.SkillTree.RNG)
    end)
    if not (dirSuccess and rngMod) then return end

    local stats = success and Stats and Stats.Local() or {}
    local ownedSkills = stats.SkillTree or {}

    for catId, catData in pairs(rngMod) do
        if type(catData) == "table" and catData.Upgrades then
            for upgId, upgData in pairs(catData.Upgrades) do
                local isOwned = false
                if skillSuccess and SkillTreeFrontend and type(SkillTreeFrontend.Owns) == "function" then
                    isOwned = SkillTreeFrontend.Owns(upgId, "RNG")
                end
                if not isOwned then
                    isOwned = (ownedSkills[upgId .. "_RNG"] == true) or (ownedSkills[upgId] == true)
                end
                if not isOwned then
                    local canBuy = true
                    if skillSuccess and SkillTreeFrontend and type(SkillTreeFrontend.GetRequirementFailure) == "function" then
                        local fail = SkillTreeFrontend.GetRequirementFailure(upgId, "RNG")
                        if fail then canBuy = false end
                    end
                    if canBuy then
                        local priceAmt = upgData.Price and upgData.Price.Amount or 0
                        local priceCurr = upgData.Price and upgData.Price.Id or "PixelCoins"
                        local playerCurr = 0
                        if currSuccess and Currency and type(Currency.Get) == "function" then
                            playerCurr = Currency.Get(priceCurr) or 0
                        elseif stats[priceCurr] then
                            playerCurr = stats[priceCurr]
                        end
                        if playerCurr >= priceAmt then
                            purchaseRNGSkillTreeUpgrade(upgId)
                            task.wait(0.05)
                        end
                    end
                end
            end
        end
    end
end

local merchantOfferKeyMap = {}

local function getMerchantOfferOptions()
    local options = {}
    merchantOfferKeyMap = {}
    local success, offers = pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("Merchant")
            if chan then
                return chan:InvokeServer("GetOffers")
            end
        end
    end)
    if success and type(offers) == "table" and #offers > 0 then
        for _, offer in ipairs(offers) do
            local key = offer.OfferKey or string.format("respect_tier_%s", tostring(offer.RespectTier))
            local itemName = (offer.Candidate and offer.Candidate.ItemId) or "Item"
            local price = offer.PriceGems or 0
            local currency = offer.Currency or "PixelCoins"
            local label = string.format("%s (%s - %s %s)", tostring(key), tostring(itemName), tostring(price), tostring(currency))
            merchantOfferKeyMap[label] = key
            table.insert(options, label)
        end
    end
    if #options == 0 then
        options = {
            "respect_tier_1 (x1KDice - 1000 PixelCoins)",
            "respect_tier_2 (x1KDice - 3000 PixelCoins)",
            "respect_tier_3 (x1KDice - 7500 PixelCoins)",
            "respect_tier_4 (GoldenDice - 15000 PixelCoins)",
            "respect_tier_5 (x1KDice - 30000 PixelCoins)"
        }
        merchantOfferKeyMap["respect_tier_1 (x1KDice - 1000 PixelCoins)"] = "respect_tier_1"
        merchantOfferKeyMap["respect_tier_2 (x1KDice - 3000 PixelCoins)"] = "respect_tier_2"
        merchantOfferKeyMap["respect_tier_3 (x1KDice - 7500 PixelCoins)"] = "respect_tier_3"
        merchantOfferKeyMap["respect_tier_4 (GoldenDice - 15000 PixelCoins)"] = "respect_tier_4"
        merchantOfferKeyMap["respect_tier_5 (x1KDice - 30000 PixelCoins)"] = "respect_tier_5"
    end
    return options
end

local function buyMerchantOfferOnce(offerOptionOrKey)
    local actualKey = merchantOfferKeyMap[offerOptionOrKey] or offerOptionOrKey
    if type(actualKey) == "string" and string.find(actualKey, "%(") then
        actualKey = string.match(actualKey, "^([%w_]+)") or actualKey
    end
    local success, res, reason, stock = pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("Merchant")
            if chan then
                return chan:InvokeServer("Buy", actualKey)
            end
        end
    end)
    if success and res ~= nil then
        return res, reason, stock
    end
    local remSuccess, remRes, remReason, remStock = pcall(function()
        return Remotes.Merchant.Buy(actualKey)
    end)
    if remSuccess and remRes ~= nil then
        return remRes, remReason, remStock
    end
    local fallbackSuccess, fRes = pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[229] and children[229]:IsA("RemoteFunction") then
                return children[229]:InvokeServer(actualKey)
            end
        end
    end)
    if fallbackSuccess and fRes ~= nil then
        return fRes
    end
end

local function useDiceOnce(diceId)
    if not diceId or diceId == "" then return end
    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("Items")
            if chan then
                chan:InvokeServer("Use", diceId, 1, 1)
            end
        end
    end)
    pcall(function()
        Remotes.Items.Use(diceId, 1, 1)
    end)
    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[22] and children[22]:IsA("RemoteFunction") then
                children[22]:InvokeServer(diceId, 1, 1)
            end
        end
    end)
end

local function getDiceCount(diceId)
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    if not (success and Stats) then return 999 end
    local stats = Stats.Local()
    if not (stats and stats.Items) then return 999 end
    for k, v in pairs(stats.Items) do
        if string.find(k, diceId) and type(v) == "number" then
            return v
        end
    end
    return 0
end

local function getDiceOptions()
    local options = {}
    pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        local dir = require(rs.Library.Directory)
        if dir.Items then
            for id, item in pairs(dir.Items) do
                if string.find(string.lower(id), "dice") then
                    local title = item.Title or item.Name or id
                    table.insert(options, string.format("%s | %s", id, title))
                end
            end
        end
    end)
    if #options == 0 then
        options = {
            "x1KDice | 1,000% Luck Dice",
            "x100KDice | 100,000% Luck Dice",
            "x1MDice | 1,000,000% Luck Dice",
            "GoldenDice | Golden Dice",
            "RainbowDice | Rainbow Dice"
        }
    end
    table.sort(options)
    return options
end

local eventCraftMap = {}

local function craftEventRecipeOnce(category, recipeIndex)
    local cat = category or "Dices"
    local idx = tonumber(recipeIndex) or 1
    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("CombinePets")
            if chan then
                chan:InvokeServer("Craft", cat, idx, false)
            end
        end
    end)
    pcall(function()
        Remotes.CombinePets.Craft(cat, idx, false)
    end)
    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[44] and children[44]:IsA("RemoteFunction") then
                children[44]:InvokeServer(cat, idx, false)
            end
        end
    end)
end

local function getEventCraftOptions()
    local options = {}
    eventCraftMap = {}
    pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        if Directory.CombinePets then
            local categories = {"Dices", "PreRNG"}
            for catKey, _ in pairs(Directory.CombinePets) do
                if not table.find(categories, catKey) then
                    table.insert(categories, catKey)
                end
            end
            for _, catId in ipairs(categories) do
                local catData = Directory.CombinePets[catId]
                if catData and catData.Crafts then
                    for idx, craft in ipairs(catData.Crafts) do
                        local resId = craft.Result and craft.Result.Item and craft.Result.Item.id or "Item"
                        local resTitle = resId
                        if Directory.Items and Directory.Items[resId] then
                            resTitle = Directory.Items[resId].Title or Directory.Items[resId].Name or resId
                        elseif Directory.Pets and Directory.Pets[resId] then
                            resTitle = Directory.Pets[resId].Name or resId
                        end
                        local ingStrList = {}
                        if craft.Ingredients then
                            for _, ing in ipairs(craft.Ingredients) do
                                local ingId = ing.Item and ing.Item.id or "Item"
                                local ingAmt = ing.Item and ing.Item.amount or 1
                                local ingTitle = ingId
                                if Directory.Items and Directory.Items[ingId] then
                                    ingTitle = Directory.Items[ingId].Title or Directory.Items[ingId].Name or ingId
                                elseif Directory.Pets and Directory.Pets[ingId] then
                                    ingTitle = Directory.Pets[ingId].Name or ingId
                                end
                                table.insert(ingStrList, string.format("%sx %s", tostring(ingAmt), tostring(ingTitle)))
                            end
                        end
                        local ingSummary = table.concat(ingStrList, ", ")
                        local optLabel = string.format("%s_%d | %s (%s)", catId, idx, resTitle, ingSummary)
                        eventCraftMap[optLabel] = { Category = catId, Index = idx }
                        table.insert(options, optLabel)
                    end
                end
            end
        end
    end)
    if #options == 0 then
        options = {
            "Dices_1 | 100,000% Luck Dice (30x 1,000% Luck Dice)",
            "Dices_2 | Golden Dice (9x 100,000% Luck Dice)",
            "Dices_3 | 1,000,000% Luck Dice (6x Golden Dice)",
            "Dices_4 | Rainbow Dice (6x 1,000,000% Luck Dice)"
        }
        eventCraftMap["Dices_1 | 100,000% Luck Dice (30x 1,000% Luck Dice)"] = { Category = "Dices", Index = 1 }
        eventCraftMap["Dices_2 | Golden Dice (9x 100,000% Luck Dice)"] = { Category = "Dices", Index = 2 }
        eventCraftMap["Dices_3 | 1,000,000% Luck Dice (6x Golden Dice)"] = { Category = "Dices", Index = 3 }
        eventCraftMap["Dices_4 | Rainbow Dice (6x 1,000,000% Luck Dice)"] = { Category = "Dices", Index = 4 }
    end
    return options
end

local function getServerEventOptions()
    local options = {}
    pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        local dir = require(rs.Library.Directory)
        if dir.Events then
            for id, item in pairs(dir.Events) do
                local title = item.Title or item.Name or id
                table.insert(options, string.format("%s | %s", id, title))
            end
        end
    end)
    if #options == 0 then
        options = {
            "AcidRain | Acid Rain",
            "AlienInvasion | Alien Invasion",
            "BeeSwarm | Bee Swarm",
            "Blackhole | Blackhole",
            "Bloodmoon | Bloodmoon",
            "Disco | Disco",
            "Luck | Luck",
            "Night | Night",
            "Rain | Rain",
            "Shiny | Shiny",
            "Thunderstorm | Thunderstorm",
            "Tornado | Tornado",
            "UpsideDown | Upside Down",
            "Volcano | Volcano"
        }
    end
    table.sort(options)
    return options
end

local function isAnySelectedEventActive(selectedEventsMap)
    local success, EventFrontend = pcall(function()
        return require(ReplicatedStorage.Library.Client.EventFrontend)
    end)
    if not (success and EventFrontend and type(EventFrontend.IsActive) == "function") then return false end
    for eventKey, isSelected in pairs(selectedEventsMap) do
        if isSelected then
            local eventId = string.match(eventKey, "^([^|%s]+)") or eventKey
            if EventFrontend.IsActive(eventId) then
                return true
            end
        end
    end
    return false
end

local function equipBestEventPets(statName)
    statName = statName or "Damage"
    local success = pcall(function()
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local Pets = require(ReplicatedStorage.Library.Client.Pets)
        local Directory = require(ReplicatedStorage.Library.Directory)
        local Network = getNetworkModule()
        local petsChan = Network and Network.Channel("Pets")

        local localStats = Stats and Stats.Local()
        local myPets = localStats and localStats.Pets
        if not myPets or not petsChan then return end

        local maxEquipped = 7
        pcall(function()
            maxEquipped = Pets.GetEffectiveMaxEquippedPets() or 7
        end)

        local petList = {}
        for uuid, pet in pairs(myPets) do
            local eventDamage = 0
            pcall(function()
                eventDamage = Pets.GetPetStat(statName, pet.id, pet)
            end)
            if not eventDamage or eventDamage <= 0 then
                local petDir = Directory.Pets and Directory.Pets[pet.id]
                if petDir and petDir.Stats and petDir.Stats[statName] then
                    local baseDmg = petDir.Stats[statName]
                    local varMulti = 1
                    if pet.v and Directory.PetVariants and Directory.PetVariants[pet.v] then
                        varMulti = Directory.PetVariants[pet.v].Multi or 1
                    end
                    local mutMulti = 1
                    if pet.m and type(pet.m) == "table" and Directory.Mutations then
                        for _, mId in ipairs(pet.m) do
                            local mData = Directory.Mutations[mId]
                            if mData and mData.Multi then
                                mutMulti = mutMulti * mData.Multi
                            end
                        end
                    end
                    eventDamage = baseDmg * varMulti * mutMulti
                end
            end
            local clickStat = 0
            pcall(function()
                clickStat = Pets.GetPetStat("Clicks", pet.id, pet) or 0
            end)
            table.insert(petList, {
                uuid = uuid,
                id = pet.id,
                damage = eventDamage or 0,
                clicks = clickStat or 0
            })
        end

        table.sort(petList, function(a, b)
            if a.damage ~= b.damage then
                return a.damage > b.damage
            end
            return a.clicks > b.clicks
        end)

        local targetEquippedSet = {}
        local targetCount = math.min(#petList, maxEquipped)
        for i = 1, targetCount do
            targetEquippedSet[petList[i].uuid] = true
        end

        local currentEquipped = {}
        pcall(function()
            currentEquipped = Pets.GetEquippedPets() or {}
        end)

        for equippedUuid in pairs(currentEquipped) do
            if not targetEquippedSet[equippedUuid] then
                pcall(function()
                    petsChan:InvokeServer("Unequip", equippedUuid)
                end)
                task.wait(0.05)
            end
        end

        for i = 1, targetCount do
            local targetPet = petList[i]
            if not currentEquipped[targetPet.uuid] then
                pcall(function()
                    petsChan:InvokeServer("Equip", targetPet.uuid)
                end)
                task.wait(0.05)
            end
        end
    end)
    return success
end





local function performPrestige()
    local success, res = pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("Prestige")
            if chan and chan.list and chan.list.RemoteFunction and chan.list.RemoteFunction.Prestige then
                return chan:InvokeServer("Prestige")
            end
        end
    end)
    if success and res ~= nil then
        return res
    end
    local ok, res2 = pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[139] and children[139]:IsA("RemoteFunction") then
                return children[139]:InvokeServer()
            end
        end
    end)
    if ok and res2 ~= nil then
        return res2
    end
    pcall(function()
        return Remotes.Prestige.Prestige()
    end)
end

local function getPrestigeData()
    if setthreadidentity then setthreadidentity(7) end
    local currentLevel = 0
    local nextLevel = 1
    local reqRebirths = 0
    local reqRebirthsStr = "0"
    local descText = "Prestige resets your Rebirths and Clicks in exchange for permanent multipliers!"

    pcall(function()
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local Balancing = require(ReplicatedStorage.Library.Balancing)
        local Functions = require(ReplicatedStorage.Library.Functions)
        local stats = Stats and Stats.Local()

        currentLevel = (stats and stats.Prestige) or 0
        nextLevel = currentLevel + 1

        if Balancing and Balancing.Prestige then
            reqRebirths = Balancing.Prestige.RequiredRebirths or 0
            reqRebirthsStr = Functions.AbbreviateNumber(reqRebirths)
        end

        descText = string.format("Current: Prestige #%d | Cost: %s Rebirths | Rewards: Permanent Multipliers & Stat Boosts", currentLevel, reqRebirthsStr)
    end)

    if setthreadidentity then setthreadidentity(7) end

    return {
        CurrentLevel = currentLevel,
        NextLevel = nextLevel,
        RequiredRebirths = reqRebirths,
        RequiredRebirthsStr = reqRebirthsStr,
        Description = descText
    }
end

local function teleportToIsland(islandId)
    if not islandId or islandId == "" then return end

    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("Portals")
            if chan and chan.list and chan.list.RemoteFunction then
                for rName, _ in pairs(chan.list.RemoteFunction) do
                    chan:InvokeServer(rName, islandId)
                    return
                end
            end
        end
    end)

    pcall(function()
        Remotes.Portals.Teleport(islandId)
    end)

    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local children = remotesFolder:GetChildren()
            if children[18] and children[18]:IsA("RemoteFunction") then
                children[18]:InvokeServer(islandId)
            elseif children[18] and children[18]:IsA("RemoteEvent") then
                children[18]:FireServer(islandId)
            end
        end
    end)

    pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local islandsFolder = workspace:FindFirstChild("Islands") or (workspace:FindFirstChild("_MAP") and workspace._MAP:FindFirstChild("Islands"))
            if islandsFolder then
                local isl = islandsFolder:FindFirstChild(islandId)
                if isl then
                    local spawn = isl:FindFirstChild("Spawn") or isl:FindFirstChild("Pad") or isl:FindFirstChild("Point") or isl:FindFirstChildWhichIsA("BasePart")
                    local targetCf = (spawn and spawn:IsA("BasePart") and spawn.CFrame) or isl:GetPivot()
                    hrp.CFrame = targetCf + Vector3.new(0, 5, 0)
                end
            end
        end
    end)
end

local function purchaseSkillTreeUpgrade(upgradeId)
    if not upgradeId or upgradeId == "" then return end
    pcall(function()
        local SkillTreeFrontend = require(ReplicatedStorage.Library.Client.SkillTreeFrontend)
        local Directory = require(ReplicatedStorage.Library.Directory)
        if Directory and Directory.SkillTree and Directory.SkillTree[upgradeId] and not Directory.SkillTree[upgradeId].Upgrades then
            SkillTreeFrontend.PurchaseCategory(upgradeId)
            return
        end
        SkillTreeFrontend.Purchase(upgradeId)
    end)
    pcall(function()
        Remotes.SkillTree.Purchase(upgradeId)
    end)
end

local function buyAvailableSkillTreeUpgrades()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local dirSuccess, Directory = pcall(function()
        return require(ReplicatedStorage.Library.Directory)
    end)
    local currSuccess, Currency = pcall(function()
        return require(ReplicatedStorage.Library.Client.Currency)
    end)
    local skillSuccess, SkillTreeFrontend = pcall(function()
        return require(ReplicatedStorage.Library.Client.SkillTreeFrontend)
    end)
    local skillTreeData = (dirSuccess and Directory and Directory.SkillTree) and (Directory.SkillTree.Default or Directory.SkillTree) or nil
    if not (success and Stats and skillTreeData) then return end

    local stats = Stats.Local()
    if not stats then return end
    local ownedSkills = stats.SkillTree or {}

    local function sortByIndex(tbl)
        if type(tbl) ~= "table" then return {} end
        local sorted = {}
        for i, v in pairs(tbl) do
            if type(v) == "table" then
                local idx = 0
                local successIdx, val = pcall(function() return rawget(v, "Index") or v.Index end)
                if successIdx and type(val) == "number" then
                    idx = val
                end
                table.insert(sorted, { Id = i, Data = v, Index = idx })
            end
        end
        table.sort(sorted, function(a, b)
            if a.Index == b.Index then return tostring(a.Id) < tostring(b.Id) end
            return a.Index < b.Index
        end)
        return sorted
    end

    for _, catEntry in ipairs(sortByIndex(skillTreeData)) do
        local catId = catEntry.Id
        local catData = catEntry.Data
        local upgrades = catData.Upgrades and sortByIndex(catData.Upgrades) or {}

        if #upgrades > 0 then
            for _, upg in ipairs(upgrades) do
                local upgId = upg.Id
                local upgData = upg.Data
                if not ownedSkills[upgId] then
                    local canBuy = true
                    if skillSuccess and SkillTreeFrontend and type(SkillTreeFrontend.GetRequirementFailure) == "function" then
                        local fail = SkillTreeFrontend.GetRequirementFailure(upgId)
                        if fail then
                            canBuy = false
                        end
                    end
                    if canBuy then
                        local priceAmt = upgData.Price and upgData.Price.Amount or 0
                        local priceCurr = upgData.Price and upgData.Price.Id or "Coins"
                        local playerCurr = 0
                        if currSuccess and Currency and type(Currency.Get) == "function" then
                            playerCurr = Currency.Get(priceCurr) or 0
                        elseif stats[priceCurr] then
                            playerCurr = stats[priceCurr]
                        end
                        if playerCurr >= priceAmt then
                            purchaseSkillTreeUpgrade(upgId)
                        end
                    end
                end
            end
        else
            if not ownedSkills[catId] then
                local canBuy = true
                if skillSuccess and SkillTreeFrontend and type(SkillTreeFrontend.GetRequirementFailure) == "function" then
                    local fail = SkillTreeFrontend.GetRequirementFailure(catId)
                    if fail then
                        canBuy = false
                    end
                end
                if canBuy then
                    local priceAmt = catData.Price and catData.Price.Amount or 0
                    local priceCurr = catData.Price and catData.Price.Id or "Coins"
                    local playerCurr = 0
                    if currSuccess and Currency and type(Currency.Get) == "function" then
                        playerCurr = Currency.Get(priceCurr) or 0
                    elseif stats[priceCurr] then
                        playerCurr = stats[priceCurr]
                    end
                    if playerCurr >= priceAmt then
                        purchaseSkillTreeUpgrade(catId)
                    end
                end
            end
        end
    end
end

local function claimCompletedQuests()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local questFrontendSuccess, QuestFrontend = pcall(function()
        return require(ReplicatedStorage.Library.Client.QuestFrontend)
    end)
    if not (success and questFrontendSuccess and Stats and QuestFrontend) then return end

    local stats = Stats.Local()
    if not (stats and stats.Quests) then return end

    for questId, questData in pairs(stats.Quests) do
        if type(questData) == "table" and not questData.Completed then
            local currentTier = QuestFrontend.GetCurrentTier(questId)
            local progress = QuestFrontend.GetProgress(questId)
            local required = QuestFrontend.GetRequiredAmount(questId)
            if currentTier and progress and required and required > 0 and progress >= required then
                pcall(function()
                    Remotes.Quest.Claim(questId, currentTier)
                end)
            end
        end
    end
end

local function claimCompletedMilestones()
    local success, AchievementsFrontend = pcall(function()
        return require(ReplicatedStorage.Library.Client.AchievementsFrontend)
    end)
    if not (success and AchievementsFrontend) then return end

    for _, ach in ipairs(AchievementsFrontend.GetOrderedAchievements()) do
        if ach and ach._id and AchievementsFrontend.IsClaimable(ach._id) then
            pcall(function()
                Remotes.Achievements.Claim(ach._id)
            end)
        end
    end
end

local function claimAvailableFreeGifts()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local dirSuccess, Directory = pcall(function()
        return require(ReplicatedStorage.Library.Directory)
    end)
    if not (success and dirSuccess and Stats and Directory) then return end

    local stats = Stats.Local()
    if not (stats and stats.FreeGifts and stats.FreeGiftsPlaytime and Directory.FreeGifts and Directory.FreeGifts.Times) then return end

    local masterySuccess, MasteryFrontend = pcall(function()
        return require(ReplicatedStorage.Library.Client.MasteryFrontend)
    end)
    local mult = 1
    if masterySuccess and MasteryFrontend then
        mult = MasteryFrontend.GetPower(stats, "FreeGiftsTimerMultiplier")
    end

    for i, baseTime in pairs(Directory.FreeGifts.Times) do
        if stats.FreeGifts[i] == nil then
            local requiredTime = baseTime * 60 * mult
            if stats.FreeGiftsPlaytime >= requiredTime then
                pcall(function()
                    Remotes.FreeGifts.ClaimGift(i)
                end)
            end
        end
    end
end

local function buyAvailableWorlds()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local dirSuccess, Directory = pcall(function()
        return require(ReplicatedStorage.Library.Directory)
    end)
    local currSuccess, Currency = pcall(function()
        return require(ReplicatedStorage.Library.Client.Currency)
    end)
    if not (success and dirSuccess and Stats and Directory and Directory.Islands) then return end

    local stats = Stats.Local()
    if not (stats and stats.UnlockedIslands) then return end

    local unlocked = {}
    for _, name in ipairs(stats.UnlockedIslands) do
        unlocked[name] = true
    end

    local sortedIslands = {}
    for id, data in pairs(Directory.Islands) do
        if id ~= "Spawn" then
            local worldData = Directory.Worlds and Directory.Worlds[data.World]
            local worldNum = worldData and tonumber(worldData.WorldNumber) or 1
            table.insert(sortedIslands, {
                Id = id,
                Cost = data.Cost or 0,
                Number = tonumber(data.IslandNumber) or 999,
                WorldNumber = worldNum,
                PreviousIsland = data.PreviousIsland
            })
        end
    end

    table.sort(sortedIslands, function(a, b)
        if a.WorldNumber ~= b.WorldNumber then
            return a.WorldNumber < b.WorldNumber
        end
        return a.Number < b.Number
    end)

    for _, island in ipairs(sortedIslands) do
        if not unlocked[island.Id] then
            local canUnlock = false
            if island.PreviousIsland then
                canUnlock = unlocked[island.PreviousIsland] == true
            else
                if island.WorldNumber == 1 then
                    canUnlock = true
                elseif island.WorldNumber == 2 then
                    canUnlock = unlocked["Hell"] == true
                end
            end

            if canUnlock then
                local currentClicks = 0
                if currSuccess and Currency and type(Currency.Get) == "function" then
                    currentClicks = Currency.Get("Clicks") or 0
                elseif stats.Currency and stats.Currency.Clicks then
                    currentClicks = stats.Currency.Clicks
                end

                if currentClicks >= island.Cost then
                    local purchaseSuccess, res = pcall(function()
                        return Remotes.Portals.PurchaseIsland(island.Id)
                    end)
                    if purchaseSuccess and res ~= false then
                        unlocked[island.Id] = true
                        task.wait(0.1)
                    else
                        break
                    end
                else
                    break
                end
            else
                break
            end
        end
    end
end

local buyNextAvailableWorld = buyAvailableWorlds

local function claimMiniChests()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (hrp and firetouchinterest) then return end

    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("BasePart") then
            local parentName = string.lower(desc.Parent and desc.Parent.Name or "")
            local descName = string.lower(desc.Name)
            if descName == "minichest" or parentName == "minichests" or parentName == "minichest" or (string.find(descName, "chest") and not string.find(parentName, "grand") and not string.find(parentName, "beach")) then
                pcall(function()
                    firetouchinterest(hrp, desc, 0)
                    firetouchinterest(hrp, desc, 1)
                end)
            end
        end
    end
end

local function claimBigChests()
    local chestChannels = {
        "GrandChest", "BeachChest", "HellChest", "DominusChest",
        "HeavenChest", "HeavenGiantChest", "TechChest", "SpaceshipChest",
        "CandyChest", "SummerChest", "ToyChest", "VolcanoChest", "ForestChest"
    }
    local Network = getNetworkModule()
    for _, chName in ipairs(chestChannels) do
        pcall(function()
            if Network then
                local chan = Network.Channel(chName)
                if chan and chan.list and chan.list.RemoteFunction and chan.list.RemoteFunction.Claim then
                    chan:InvokeServer("Claim")
                    return
                end
            end
        end)
        pcall(function()
            Remotes[chName].Claim()
        end)
    end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and firetouchinterest then
        for _, desc in ipairs(workspace:GetDescendants()) do
            if desc:IsA("BasePart") then
                local parentName = string.lower(desc.Parent and desc.Parent.Name or "")
                local descName = string.lower(desc.Name)
                if descName == "hitbox" and string.find(parentName, "chest") then
                    pcall(function()
                        firetouchinterest(hrp, desc, 0)
                        firetouchinterest(hrp, desc, 1)
                    end)
                end
            end
        end
    end
end

local function claimAllFeathers()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (hrp and firetouchinterest) then return end

    local things = workspace:FindFirstChild("_THINGS")
    local feathersFolder = things and things:FindFirstChild("Feathers")
    if not feathersFolder then return end

    for _, model in ipairs(feathersFolder:GetChildren()) do
        if model:IsA("Model") then
            for _, part in ipairs(model:GetDescendants()) do
                if part:IsA("BasePart") and part.CanTouch then
                    pcall(function()
                        firetouchinterest(hrp, part, 0)
                        firetouchinterest(hrp, part, 1)
                    end)
                end
            end
        end
    end
end

local function buyAvailableWorldUpgrades()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local dirSuccess, Directory = pcall(function()
        return require(ReplicatedStorage.Library.Directory)
    end)
    local currSuccess, Currency = pcall(function()
        return require(ReplicatedStorage.Library.Client.Currency)
    end)
    if not (success and dirSuccess and Stats and Directory and Directory.MiniUpgrades) then return end

    local stats = Stats.Local()
    if not (stats and stats.MiniUpgrades) then return end

    for id, data in pairs(Directory.MiniUpgrades) do
        if stats.MiniUpgrades[id] ~= true then
            local currName = data.Currency or "Gems"
            local currentAmount = 0
            if currSuccess and Currency then
                currentAmount = Currency.Get(currName) or 0
            elseif stats[currName] then
                currentAmount = stats[currName]
            end
            if currentAmount >= (data.Cost or 0) then
                pcall(function()
                    Remotes.MiniUpgrades.Purchase(id)
                end)
            end
        end
    end
end

local selectedCraftPets = {}
local craftAllPetsSelected = false
local craftPetAmount = 6

local function craftGoldenPets(onlySelected)
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local dirSuccess, Directory = pcall(function()
        return require(ReplicatedStorage.Library.Directory)
    end)
    if not (success and dirSuccess and Stats and Directory) then return end

    local stats = Stats.Local()
    if not (stats and stats.Pets) then return end

    local targetCount = craftPetAmount
    if targetCount < 1 then targetCount = 1 end
    if targetCount > 6 then targetCount = 6 end

    local petGroups = {}
    for uuid, pet in pairs(stats.Pets) do
        local pId = pet.id or pet.Id
        local variant = pet.v or pet.Variant
        local locked = pet.Locked or false
        local isExclusive = Directory.Pets[pId] and Directory.Pets[pId].Rarity == "Exclusive"
        local isNormal = (variant == nil or variant == "Normal" or variant == "" or variant == 0) and not pet.g and not pet.r and not pet.Golden and not pet.Rainbow
        if pId and isNormal and not locked and not isExclusive then
            local isShiny = pet.Shiny == true or pet.s == true
            local groupKey = pId .. (isShiny and "_Shiny" or "_Normal")
            if not petGroups[groupKey] then
                petGroups[groupKey] = {
                    PetId = pId,
                    IsShiny = isShiny,
                    Uuids = {}
                }
            end
            table.insert(petGroups[groupKey].Uuids, uuid)
        end
    end

    local hasSelection = false
    if onlySelected and not craftAllPetsSelected then
        for _, isSelected in pairs(selectedCraftPets) do
            if isSelected then
                hasSelection = true
                break
            end
        end
    end

    for _, group in pairs(petGroups) do
        local canCraft = false
        if not onlySelected or not hasSelection then
            canCraft = true
        elseif selectedCraftPets[group.PetId] then
            canCraft = true
        end

        if canCraft then
            while #group.Uuids >= targetCount do
                local batch = {}
                for i = 1, targetCount do
                    table.insert(batch, table.remove(group.Uuids))
                end
                pcall(function()
                    Remotes.Pets.CraftGolden(batch)
                end)
                if onlySelected then
                    break
                end
            end
        end
    end
end

local selectedRainbowCraftPets = {}
local craftRainbowPetAmount = 6

local function craftRainbowPets(onlySelected)
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local dirSuccess, Directory = pcall(function()
        return require(ReplicatedStorage.Library.Directory)
    end)
    if not (success and dirSuccess and Stats and Directory) then return end

    local stats = Stats.Local()
    if not (stats and stats.Pets) then return end

    local targetCount = craftRainbowPetAmount
    if targetCount < 1 then targetCount = 1 end
    if targetCount > 6 then targetCount = 6 end

    local petGroups = {}
    for uuid, pet in pairs(stats.Pets) do
        local pId = pet.id or pet.Id
        local variant = pet.v or pet.Variant
        local locked = pet.Locked or false
        local isExclusive = Directory.Pets[pId] and Directory.Pets[pId].Rarity == "Exclusive"
        local isGolden = (variant == "Golden" or pet.g == true or pet.Golden == true) and not pet.Rainbow
        if pId and isGolden and not locked and not isExclusive then
            local isShiny = pet.Shiny == true or pet.s == true
            local groupKey = pId .. (isShiny and "_Shiny" or "_Normal")
            if not petGroups[groupKey] then
                petGroups[groupKey] = {
                    PetId = pId,
                    IsShiny = isShiny,
                    Uuids = {}
                }
            end
            table.insert(petGroups[groupKey].Uuids, uuid)
        end
    end

    local hasSelection = false
    if onlySelected then
        for _, isSelected in pairs(selectedRainbowCraftPets) do
            if isSelected then
                hasSelection = true
                break
            end
        end
    end

    for _, group in pairs(petGroups) do
        local canCraft = false
        if not onlySelected or not hasSelection then
            canCraft = true
        elseif selectedRainbowCraftPets[group.PetId] then
            canCraft = true
        end

        if canCraft then
            while #group.Uuids >= targetCount do
                local batch = {}
                for i = 1, targetCount do
                    table.insert(batch, table.remove(group.Uuids))
                end
                pcall(function()
                    Remotes.Pets.StartRainbowCraft(batch)
                end)
                if onlySelected then
                    break
                end
            end
        end
    end
end

local petOptionToUid = {}

local function getEnchantablePetOptions()
    if setthreadidentity then setthreadidentity(7) end
    petOptionToUid = {}
    local options = {}
    local seenLabels = {}

    pcall(function()
        local Stats = require(ReplicatedStorage.Library.Client.Stats)
        local Directory = require(ReplicatedStorage.Library.Directory)
        local Balancing = require(ReplicatedStorage.Library.Balancing)
        local stats = Stats and Stats.Local()

        local romanNumerals = {"I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"}
        local function safeDirectoryLookup(section, key)
            if not (Directory and Directory[section]) then return nil end
            local ok, def = pcall(function() return Directory[section][key] end)
            if ok then return def end
            return nil
        end

        local function getPetEnchantString(petData)
            local enchantList = {}
            local raw = petData.Enchants
            if type(raw) == "table" then
                for _, entry in pairs(raw) do
                    if type(entry) == "table" and entry.Id then
                        local eId = entry.Id
                        local tier = entry.Tier or 1
                        local def = safeDirectoryLookup("Enchants", eId)
                        local title = (def and (def.Title or def.Name)) or tostring(eId)
                        local tierStr = romanNumerals[tier] or tostring(tier)
                        table.insert(enchantList, string.format("%s %s", title, tierStr))
                    end
                end
            end

            if #enchantList > 0 then
                return table.concat(enchantList, ", ")
            end
            return nil
        end

        if stats and stats.Pets then
            for uid, petData in pairs(stats.Pets) do
                local petId = petData.id
                local petDef = safeDirectoryLookup("Pets", petId)
                local petName = (petDef and petDef.Name) or tostring(petId or "Pet")

                local variantId = petData.v or "Normal"
                local variantDef = safeDirectoryLookup("PetVariants", variantId)
                local variant = (variantDef and variantDef.Title) or variantId

                local level = Balancing.PetLevelFromXP(petData.xp or 0)
                
                local enchantStr = getPetEnchantString(petData)
                local baseLabel = ""
                if enchantStr and enchantStr ~= "" then
                    baseLabel = string.format("%s (%s, Lvl %d) [%s]", petName, variant, level, enchantStr)
                else
                    baseLabel = string.format("%s (%s, Lvl %d)", petName, variant, level)
                end

                local label = baseLabel
                if seenLabels[baseLabel] then
                    seenLabels[baseLabel] = seenLabels[baseLabel] + 1
                    label = baseLabel .. string.rep("\226\128\139", seenLabels[baseLabel] - 1)
                else
                    seenLabels[baseLabel] = 1
                end

                petOptionToUid[label] = uid
                table.insert(options, label)
            end
        end
    end)

    table.sort(options)
    if #options == 0 then
        table.insert(options, "No Pets Found")
    end
    if setthreadidentity then setthreadidentity(7) end
    return options
end

local function checkEnchantMatch(enchantVal, targetEnchants)
    if not enchantVal or not targetEnchants then return false end
    
    local namesToCheck = {}
    local Directory = nil
    pcall(function()
        Directory = require(ReplicatedStorage.Library.Directory)
    end)
    
    local function addEnchantNames(val)
        if type(val) == "string" and val ~= "" and val ~= "None" then
            table.insert(namesToCheck, val)
            if Directory and Directory.Enchants and Directory.Enchants[val] then
                if Directory.Enchants[val].Title then table.insert(namesToCheck, Directory.Enchants[val].Title) end
                if Directory.Enchants[val].Name then table.insert(namesToCheck, Directory.Enchants[val].Name) end
            end
        elseif type(val) == "table" then
            local eId = val.Id or val.id or val.Name or val.name or val._id
            if eId then
                table.insert(namesToCheck, tostring(eId))
                if Directory and Directory.Enchants and Directory.Enchants[eId] then
                    if Directory.Enchants[eId].Title then table.insert(namesToCheck, Directory.Enchants[eId].Title) end
                    if Directory.Enchants[eId].Name then table.insert(namesToCheck, Directory.Enchants[eId].Name) end
                end
            end
            for k, v in pairs(val) do
                if type(v) == "table" then
                    addEnchantNames(v)
                elseif type(k) == "string" and (k == "Id" or k == "id" or k == "Name") then
                    table.insert(namesToCheck, tostring(v))
                end
            end
        end
    end
    
    addEnchantNames(enchantVal)
    
    for _, nameStr in ipairs(namesToCheck) do
        local lowerName = string.lower(nameStr)
        for targetName, isSelected in pairs(targetEnchants) do
            if isSelected then
                local lowerTarget = string.lower(tostring(targetName))
                if string.find(lowerName, lowerTarget, 1, true) or string.find(lowerTarget, lowerName, 1, true) then
                    return true, nameStr
                end
            end
        end
    end
    
    return false
end

local function getEnchantNameOptions()
    if setthreadidentity then setthreadidentity(7) end
    local options = {}
    pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        if Directory and Directory.Enchants then
            for id, def in pairs(Directory.Enchants) do
                local title = type(def) == "table" and (def.Title or def.Name or def.DisplayName) or tostring(id)
                if title and not table.find(options, title) then
                    table.insert(options, title)
                end
            end
        end
    end)
    if #options == 0 then
        options = { "Click Speed", "Coins", "Double Clicks", "Extra Roll Luck", "Gem Hunter", "Gems", "Luck", "Lucky", "Mega Luck", "More Clicks", "Rebirth", "Roll Speed", "Shiny", "Sonic Eggs", "Super Rebirth", "Ultra Luck" }
    end
    table.sort(options)
    if setthreadidentity then setthreadidentity(7) end
    return options
end

local function rollEnchantForPet(petUid)
    if not petUid or petUid == "" then return false, "No Pet Selected" end
    local Network = getNetworkModule()
    if Network then
        local channel = Network.Channel("Pets")
        if channel and type(channel.InvokeServer) == "function" then
            return channel:InvokeServer("RollEnchant", petUid)
        end
    end
    return false, "Network Error"
end

local function getRainbowMachineSlotsOptions()
    if setthreadidentity then setthreadidentity(7) end
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local dirSuccess, Directory = pcall(function()
        return require(ReplicatedStorage.Library.Directory)
    end)
    local stats = success and Stats and Stats.Local()
    if setthreadidentity then setthreadidentity(7) end

    local rainbowData = stats and (stats.RainbowCrafts or stats.RainbowQueue or stats.Rainbow or stats.PetsCrafting) or {}

    local options = {}
    for i = 1, 6 do
        local slotData = rainbowData[i] or rainbowData[tostring(i)]
        if slotData then
            local petName = "Pet"
            if type(slotData) == "table" then
                local petId = slotData.PetId or slotData.Id or slotData.id or slotData.petId
                if petId and dirSuccess and Directory and Directory.Pets and Directory.Pets[petId] then
                    petName = Directory.Pets[petId].Name or petId
                elseif petId then
                    petName = tostring(petId)
                end
                local readyTime = slotData.ReadyTime or slotData.FinishTime or slotData.EndTime or slotData.readyTime or slotData.ready
                local currentTime = os.time()
                if readyTime and currentTime >= readyTime then
                    table.insert(options, string.format("Slot %d | %s (Ready to Claim)", i, petName))
                elseif readyTime then
                    local remaining = math.max(0, math.floor(readyTime - currentTime))
                    local mins = math.floor(remaining / 60)
                    local secs = remaining % 60
                    table.insert(options, string.format("Slot %d | %s (%dm %ds left)", i, petName, mins, secs))
                else
                    table.insert(options, string.format("Slot %d | %s (Crafting)", i, petName))
                end
            else
                table.insert(options, string.format("Slot %d | Active", i))
            end
        else
            table.insert(options, string.format("Slot %d | Empty", i))
        end
    end
    return options
end

local function claimRainbowSlot(slotIndex)
    local slotNum = tonumber(slotIndex) or 1
    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("Pets")
            if chan and chan.list and chan.list.RemoteFunction and chan.list.RemoteFunction.ClaimRainbowCraft then
                chan:InvokeServer("ClaimRainbowCraft", slotNum)
                return
            end
        end
    end)
    pcall(function()
        Remotes.Pets.ClaimRainbowCraft(slotNum)
    end)
    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remotesFolder then
            local rem = remotesFolder:GetChildren()[161]
            if rem and rem:IsA("RemoteFunction") then
                rem:InvokeServer(slotNum)
            end
        end
    end)
end

local function claimCompletedRainbowCrafts()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    if not (success and Stats) then
        for i = 1, 6 do
            claimRainbowSlot(i)
        end
        return
    end

    local stats = Stats.Local()
    local rainbowData = stats and (stats.RainbowCrafts or stats.RainbowQueue or stats.Rainbow or stats.PetsCrafting) or {}
    local currentTime = os.time()
    local claimedAny = false

    for i = 1, 6 do
        local slotData = rainbowData[i] or rainbowData[tostring(i)]
        if slotData then
            local readyTime = type(slotData) == "table" and (slotData.ReadyTime or slotData.FinishTime or slotData.EndTime or slotData.readyTime or slotData.ready)
            if not readyTime or currentTime >= readyTime then
                claimRainbowSlot(i)
                claimedAny = true
            end
        end
    end

    if not claimedAny then
        for i = 1, 6 do
            claimRainbowSlot(i)
        end
    end
end

local function buyNextAvailableRebirthButton()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local constSuccess, Constants = pcall(function()
        return require(ReplicatedStorage.Library.Constants)
    end)
    local currSuccess, Currency = pcall(function()
        return require(ReplicatedStorage.Library.Client.Currency)
    end)
    if not (success and constSuccess and Stats and Constants and Constants.Rebirths) then return end

    local stats = Stats.Local()
    if not stats then return end

    local owned = stats.OwnedRebirthButtons or {}
    local unlocked = stats.UnlockedIslands or {}
    local currentGems = 0
    if currSuccess and Currency and type(Currency.Get) == "function" then
        currentGems = Currency.Get("Gems") or 0
    elseif stats.Gems then
        currentGems = stats.Gems
    end

    for i = 4, #Constants.Rebirths do
        if not table.find(owned, i) then
            local data = Constants.Rebirths[i]
            if data and (data.RequiredIsland == nil or table.find(unlocked, data.RequiredIsland)) then
                if currentGems >= (data.Cost or 0) then
                    pcall(function()
                        Remotes.RebirthShop.BuyRebirthButton(i)
                    end)
                end
            end
            break
        end
    end
end

local function buyNextAvailableDoubleJump()
    local success, Stats = pcall(function()
        return require(ReplicatedStorage.Library.Client.Stats)
    end)
    local dirSuccess, Directory = pcall(function()
        return require(ReplicatedStorage.Library.Directory)
    end)
    local currSuccess, Currency = pcall(function()
        return require(ReplicatedStorage.Library.Client.Currency)
    end)
    if not (success and dirSuccess and Stats and Directory and Directory.RebirthShop and Directory.RebirthShop.Jumps) then return end

    local stats = Stats.Local()
    if not stats then return end

    local currentJumps = (stats.Upgrades and stats.Upgrades.DoubleJumps) or 1
    local targetJump = currentJumps + 1
    local jumpData = Directory.RebirthShop.Jumps[targetJump]
    if not jumpData then return end

    local unlocked = stats.UnlockedIslands or {}
    local currentGems = 0
    if currSuccess and Currency and type(Currency.Get) == "function" then
        currentGems = Currency.Get("Gems") or 0
    elseif stats.Gems then
        currentGems = stats.Gems
    end

    if jumpData.RequiredIsland == nil or table.find(unlocked, jumpData.RequiredIsland) then
        if currentGems >= (jumpData.Cost or 0) then
            pcall(function()
                Remotes.RebirthShop.BuyDoubleJumpUpgrade(targetJump)
            end)
        end
    end
end

local OBSIDIAN_URL = "https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/Obsidian_UI.lua"

local Library = loadstring(game:HttpGet(OBSIDIAN_URL))()

local ObsidianWindow = Library:CreateWindow({
    Title = "Cryptic x Clicker Simulator",
    Footer = ".gg/XDpsSW7Ybs",
    Icon = 120217226033572,
    Center = true,
    AutoShow = true,
    Resizable = true,
    EnableSidebarResize = true,
    NotifySide = "Right",
    ToggleKeybind = Enum.KeyCode.RightControl,
    Folder = "Rift/ClicSim",
    Size = UDim2.fromOffset(760, 560)
})

Library:OnUnload(function()
    isRunning = false
end)

getgenv().ClickerSimulatorCleanup = function()
    isRunning = false
    pcall(function()
        Library:Unload()
    end)
end

local function ensureIdentity()
    if setthreadidentity then
        setthreadidentity(8)
    end
end

local function guardMethods(object, names)
    for _, name in ipairs(names) do
        local original = object[name]
        if type(original) == "function" then
            object[name] = function(...)
                ensureIdentity()
                return original(...)
            end
        end
    end
    return object
end

local tabLayout = {
    ["Main/Farming"] = { tab = "Farming" },
    ["Main/Click Skins"] = { tab = "Farming" },
    ["Eggs/Hatch"] = { tab = "Eggs" },
    ["Upgrades/Rebirth and Jumps"] = { tab = "Upgrades" },
    ["Upgrades/SkillTree"] = { tab = "Upgrades", side = "Left" },
    ["Upgrades/Stat Upgrades"] = { tab = "Upgrades", side = "Right" },
    ["Pets/Inventory"] = { tab = "Pets" },
    ["Pets/Gold Crafting"] = { tab = "Machines", side = "Left" },
    ["Pets/Rainbow Crafting"] = { tab = "Machines", side = "Right" },
    ["Pets/Enchanting"] = { tab = "Machines" },
    ["Worlds/Crafting"] = { tab = "Machines", side = "Left", section = "Item Crafting" },
    ["Worlds/Teleport"] = { tab = "Teleport" },
    ["Worlds/Buy Worlds"] = { tab = "Worlds", side = "Left" },
    ["Worlds/Merchant"] = { tab = "Worlds", side = "Right" },
    ["Worlds/Prestige"] = { tab = "Worlds", side = "Left" },
    ["Worlds/Extras"] = { tab = "Worlds" },
    ["Misc/Claimable"] = { tab = "Claimables" },
    ["Event (RNG)/Farming"] = { tab = "Event [RNG]" },
    ["Event (RNG)/Skill Tree"] = { tab = "Event [RNG]", side = "Right" },
    ["Event (RNG)/Upgrades/Shop"] = { tab = "Event [RNG]" },
    ["Event (RNG)/Crafting"] = { tab = "Event [RNG]", side = "Left" },
    ["Event (RNG)/Pets"] = { tab = "Event [RNG]", side = "Right" },
    ["Webhooks/Pets"] = { tab = "Pet Webhooks" },
    ["Webhooks/Server Events"] = { tab = "Event Webhooks" }
}

local tabIcons = {
    ["Farming"] = "mouse-pointer-click",
    ["Eggs"] = "egg",
    ["Raid"] = "swords",
    ["Upgrades"] = "trending-up",
    ["Pets"] = "paw-print",
    ["Machines"] = "cog",
    ["Teleport"] = "map-pin",
    ["Worlds"] = "globe",
    ["Claimables"] = "package-check",
    ["Event [RNG]"] = "dices",
    ["Pet Webhooks"] = "webhook",
    ["Event Webhooks"] = "bell"
}

local autoFlagCounter = 0

local function resolveFlag(flag)
    if type(flag) == "string" and flag ~= "" then
        return flag
    end
    autoFlagCounter = autoFlagCounter + 1
    return "Auto/" .. autoFlagCounter
end

local function copyList(list)
    local copy = {}
    for _, item in ipairs(list or {}) do
        table.insert(copy, item)
    end
    return copy
end

local function selectionToArray(selection)
    if type(selection) ~= "table" then
        return selection
    end
    local array = {}
    for name, active in pairs(selection) do
        if active == true then
            table.insert(array, name)
        end
    end
    table.sort(array, function(a, b)
        return tostring(a) < tostring(b)
    end)
    return array
end

local function createSection(obsidianTab, info)
    ensureIdentity()
    local groupbox = obsidianTab:AddGroupbox({
        Side = info.Side or "Left",
        Name = info.Name or "Section"
    })
    local Section = {}
    local lastDropdown = nil

    function Section:Divider(opts)
        ensureIdentity()
        opts = opts or {}
        if opts.Text and opts.Text ~= "" then
            return groupbox:AddDivider(opts.Text)
        end
        return groupbox:AddDivider()
    end

    function Section:Label(opts)
        ensureIdentity()
        opts = opts or {}
        return guardMethods(groupbox:AddLabel({
            Text = opts.Text or "",
            DoesWrap = true
        }), { "SetText" })
    end

    function Section:Button(opts)
        ensureIdentity()
        if opts.Name == "Refresh Dropdown" and lastDropdown and lastDropdown.OnRefresh then
            return nil
        end
        return groupbox:AddButton({
            Text = opts.Name or "Button",
            Func = opts.Callback or function() end
        })
    end

    function Section:Toggle(opts)
        ensureIdentity()
        return guardMethods(groupbox:AddToggle(resolveFlag(opts.Flag), {
            Text = opts.Name or "Toggle",
            Default = opts.Value == true,
            Callback = opts.Callback or function() end
        }), { "SetValue" })
    end

    function Section:Slider(opts)
        ensureIdentity()
        return groupbox:AddSlider(resolveFlag(opts.Flag), {
            Text = opts.Name or "Slider",
            Default = opts.Value or opts.Min or 0,
            Min = opts.Min or 0,
            Max = opts.Max or 100,
            Rounding = opts.Precise or 0,
            Suffix = opts.Unit or "",
            Callback = opts.Callback or function() end
        })
    end

    function Section:Textbox(opts)
        ensureIdentity()
        local autoClear = opts.AutoClear == true
        return groupbox:AddInput(resolveFlag(opts.Flag), {
            Text = opts.Name or "Textbox",
            Default = opts.Value or "",
            Placeholder = opts.Placeholder or "",
            Numeric = opts.NumbersOnly == true,
            Finished = autoClear,
            ClearTextOnFocus = false,
            ClearTextOnBlur = autoClear,
            Callback = opts.Callback or function() end
        })
    end

    function Section:Dropdown(opts)
        ensureIdentity()
        local isMulti = opts.Mode == "Toggle"
        local callback = opts.Callback or function() end
        local dropdown
        dropdown = groupbox:AddDropdown(resolveFlag(opts.Flag), {
            Text = opts.Name or "Dropdown",
            Values = copyList(opts.List),
            Default = opts.Value,
            Multi = isMulti,
            AllowNull = isMulti,
            Searchable = true,
            SelectAllButtons = isMulti,
            RefreshValues = function()
                if type(dropdown.OnRefresh) == "function" then
                    return copyList(dropdown.OnRefresh())
                end
                return nil
            end,
            Callback = function(selection)
                if isMulti then
                    callback(selectionToArray(selection))
                else
                    callback(selection)
                end
            end
        })
        function dropdown:Refresh(newList)
            ensureIdentity()
            self:SetValues(copyList(newList))
        end
        guardMethods(dropdown, { "SetValue" })
        lastDropdown = dropdown
        return dropdown
    end

    return Section
end

local Window = {}
local obsidianTabs = {}

function Window:Tab(info)
    local parentName = info.Name or "Tab"
    local Tab = {}

    function Tab:SubTab(subInfo)
        ensureIdentity()
        local subName = subInfo.Name or "Sub"
        local layout = tabLayout[parentName .. "/" .. subName] or { tab = subName }
        local obsidianTab = obsidianTabs[layout.tab]
        if not obsidianTab then
            obsidianTab = ObsidianWindow:AddTab(layout.tab, tabIcons[layout.tab])
            obsidianTabs[layout.tab] = obsidianTab
        end
        local SubTab = {}

        function SubTab:Section(sectionInfo)
            ensureIdentity()
            sectionInfo = sectionInfo or {}
            return createSection(obsidianTab, {
                Name = layout.section or sectionInfo.Name,
                Side = layout.side or sectionInfo.Side
            })
        end

        return SubTab
    end

    return Tab
end

local function buildMainTab(Window)
    if setthreadidentity then setthreadidentity(7) end

local MainTab = Window:Tab({ Name = "Main" })
local FarmingSubTab = MainTab:SubTab({ Name = "Farming" })
local ClickSection = FarmingSubTab:Section({ Name = "Auto Click", Side = "Left" })

local autoClickEnabled = false
local clickDelay = 0.1

task.spawn(function()
    while isRunning do
        if autoClickEnabled then
            pcall(function()
                Remotes.Click()
            end)
        end
        task.wait(clickDelay)
    end
end)

ClickSection:Divider({
    Text = "Automatic"
})

ClickSection:Toggle({
    Name = "Auto Click",
    Value = false,
    Flag = "Main/AutoClick",
    Callback = function(State)
        autoClickEnabled = State
    end
})

ClickSection:Slider({
    Name = "Click Delay",
    Min = 0.01,
    Max = 5,
    Value = 0.1,
    Precise = 2,
    Unit = "s",
    Flag = "Main/ClickDelay",
    Callback = function(Value)
        clickDelay = Value
    end
})

ClickSection:Divider({
    Text = "Manual"
})

ClickSection:Button({
    Name = "Click Once",
    Callback = function()
        pcall(function()
            Remotes.Click()
        end)
    end
})

local RebirthSection = FarmingSubTab:Section({ Name = "Auto Rebirth", Side = "Right" })

local autoRebirthEnabled = false
local rebirthDelay = 0.5
local selectedRebirthIndex = 1
local useLastRebirthEnabled = false
local currentUsingRebirthLabel = nil
local ddSelectRebirth = nil

local function getRebirthNameByIndex(idx)
    local options = getRebirthOptions()
    for _, opt in ipairs(options) do
        local optIdx = tonumber(string.match(opt, "^(%d+)"))
        if optIdx == idx then
            return opt
        end
    end
    return string.format("%d | Button %d", idx, idx)
end

local function updateSelectedRebirthDisplay(idx)
    if not idx then return end
    selectedRebirthIndex = idx
    if currentUsingRebirthLabel and currentUsingRebirthLabel.SetText then
        currentUsingRebirthLabel:SetText(string.format("Current Rebirth: #%d", idx))
    end
    if ddSelectRebirth then
        pcall(function()
            local optName = getRebirthNameByIndex(idx)
            ddSelectRebirth:SetValue(optName)
        end)
    end
end

local function setupRebirthButtonsUI()
    task.spawn(function()
        local success, rebirthContent = pcall(function()
            local pgui = Players.LocalPlayer:WaitForChild("PlayerGui", 10)
            return pgui:WaitForChild("Main", 10)
                :WaitForChild("Right", 10)
                :WaitForChild("Expanded", 10)
                :WaitForChild("Content", 10)
                :WaitForChild("Rebirths", 10)
                :WaitForChild("Content", 10)
        end)
        if not success or not rebirthContent then return end

        local function hookButton(btn, idx)
            if not btn or btn:GetAttribute("RebirthHooked") then return end
            btn:SetAttribute("RebirthHooked", true)
            local function onTrigger()
                if useLastRebirthEnabled then
                    updateSelectedRebirthDisplay(idx)
                end
            end
            if btn:IsA("GuiButton") then
                btn.MouseButton1Down:Connect(onTrigger)
                btn.MouseButton1Click:Connect(onTrigger)
                btn.Activated:Connect(onTrigger)
            end
            for _, desc in ipairs(btn:GetDescendants()) do
                if desc:IsA("GuiButton") then
                    desc.MouseButton1Down:Connect(onTrigger)
                    desc.MouseButton1Click:Connect(onTrigger)
                    desc.Activated:Connect(onTrigger)
                end
            end
        end

        local function attachBadgeAndHook(item)
            local idx = tonumber(string.match(item.Name, "Rebirth(%d+)"))
            if not idx then return end
            local btn = item:FindFirstChild("Button")
            if not btn then return end

            local existing = btn:FindFirstChild("RebirthIndexBadge")
            if not existing then
                local badge = Instance.new("TextLabel")
                badge.Name = "RebirthIndexBadge"
                badge.Size = UDim2.new(0, 28, 0, 18)
                badge.Position = UDim2.new(0, 4, 0, 4)
                badge.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
                badge.BackgroundTransparency = 0.2
                badge.TextColor3 = Color3.fromRGB(255, 220, 80)
                badge.Font = Enum.Font.GothamBold
                badge.TextSize = 12
                badge.Text = string.format("#%d", idx)
                badge.ZIndex = 15

                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 4)
                corner.Parent = badge

                local stroke = Instance.new("UIStroke")
                stroke.Color = Color3.fromRGB(255, 220, 80)
                stroke.Thickness = 1
                stroke.Transparency = 0.5
                stroke.Parent = badge

                badge.Parent = btn
            end

            hookButton(btn, idx)
        end

        for _, child in ipairs(rebirthContent:GetChildren()) do
            attachBadgeAndHook(child)
        end

        rebirthContent.ChildAdded:Connect(function(child)
            task.wait(0.1)
            attachBadgeAndHook(child)
        end)
    end)

    pcall(function()
        local Network = getNetworkModule()
        if Network then
            local chan = Network.Channel("Rebirths")
            if chan and type(chan.FireServer) == "function" and not chan._rebirthHooked then
                chan._rebirthHooked = true
                local origFire = chan.FireServer
                chan.FireServer = function(self, method, ...)
                    if method == "Rebirth" then
                        local idx = ...
                        if type(idx) == "number" and useLastRebirthEnabled then
                            updateSelectedRebirthDisplay(idx)
                        end
                    end
                    return origFire(self, method, ...)
                end
            end
        end
    end)
end

setupRebirthButtonsUI()

task.spawn(function()
    while isRunning do
        if autoRebirthEnabled then
            pcall(function()
                Remotes.Rebirths.Rebirth(selectedRebirthIndex)
            end)
        end
        task.wait(rebirthDelay)
    end
end)

RebirthSection:Divider({
    Text = "Automatic"
})

RebirthSection:Toggle({
    Name = "Auto Rebirth",
    Value = false,
    Flag = "Main/AutoRebirth",
    Callback = function(State)
        autoRebirthEnabled = State
    end
})

RebirthSection:Toggle({
    Name = "Use Last",
    Value = false,
    Flag = "Main/UseLastRebirth",
    Callback = function(State)
        useLastRebirthEnabled = State
    end
})

currentUsingRebirthLabel = RebirthSection:Label({
    Text = string.format("Current Rebirth: #%d", selectedRebirthIndex)
})

RebirthSection:Slider({
    Name = "Rebirth Delay",
    Min = 0.01,
    Max = 10,
    Value = 0.5,
    Precise = 2,
    Unit = "s",
    Flag = "Main/RebirthDelay",
    Callback = function(Value)
        rebirthDelay = Value
    end
})

RebirthSection:Divider({
    Text = "Manual"
})

ddSelectRebirth = RebirthSection:Dropdown({
    Name = "Select Rebirth",
    Value = rebirthOptions[1] or "1 | +1 Rebirths",
    List = rebirthOptions,
    Flag = "Main/SelectedRebirth",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local index = tonumber(string.match(selection, "^(%d+)"))
            if index then
                selectedRebirthIndex = index
                if currentUsingRebirthLabel and currentUsingRebirthLabel.SetText then
                    currentUsingRebirthLabel:SetText(string.format("Current Rebirth: #%d", index))
                end
            end
        end
    end
})
if ddSelectRebirth then
    ddSelectRebirth.OnRefresh = function() return getRebirthOptions() end
end

RebirthSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectRebirth and ddSelectRebirth.Refresh then
            ddSelectRebirth:Refresh(getRebirthOptions())
        end
    end
})

RebirthSection:Button({
    Name = "Rebirth Once",
    Callback = function()
        pcall(function()
            Remotes.Rebirths.Rebirth(selectedRebirthIndex)
        end)
    end
})

local ClickSkinsSubTab = MainTab:SubTab({ Name = "Click Skins" })
local ClickSkinsSection = ClickSkinsSubTab:Section({ Name = "Click Skins", Side = "Left" })

task.spawn(function()
    while isRunning do
        if autoRerollClickSkinsEnabled then
            local matched = autoRerollClickSkinStep()
            if matched then
                autoRerollClickSkinsEnabled = false
            end
        end
        task.wait(clickSkinsRerollDelay)
    end
end)

ClickSkinsSection:Divider({
    Text = "Automatic"
})

ClickSkinsSection:Toggle({
    Name = "Auto Reroll",
    Value = false,
    Flag = "Main/AutoRerollClickSkins",
    Callback = function(State)
        autoRerollClickSkinsEnabled = State
    end
})

ClickSkinsSection:Slider({
    Name = "Reroll Delay",
    Min = 0.1,
    Max = 10,
    Value = 0.5,
    Precise = 2,
    Unit = "s",
    Flag = "Main/ClickSkinsRerollDelay",
    Callback = function(Value)
        clickSkinsRerollDelay = Value
    end
})

ClickSkinsSection:Divider({
    Text = "Selection & Requirements"
})

local ddSelectClickSkin = ClickSkinsSection:Dropdown({
    Name = "Select Click Skin",
    Value = clickSkinOptions[1] or "Silver",
    List = clickSkinOptions,
    OnRefresh = function()
        return getClickSkinOptions()
    end,
    Flag = "Main/SelectedClickSkin",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local skinId = string.match(selection, "^([^|%s]+)")
            if skinId and skinId ~= "" then
                selectedClickSkinTier = skinId
            end
        end
    end
})

ClickSkinsSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectClickSkin and ddSelectClickSkin.Refresh then
            ddSelectClickSkin:Refresh(getClickSkinOptions())
        end
    end
})

local ddSelectEnchants = ClickSkinsSection:Dropdown({
    Name = "Select Enchants",
    Mode = "Toggle",
    Value = {},
    List = clickSkinEnchantOptions,
    OnRefresh = function()
        return getClickSkinEnchantOptions()
    end,
    Flag = "Main/SelectedClickSkinEnchants",
    Callback = function(SelectedTable)
        selectedClickSkinEnchants = {}
        if type(SelectedTable) == "table" then
            for _, item in ipairs(SelectedTable) do
                if type(item) == "string" then
                    local baseId = string.match(item, "^([^|%s]+)") or item
                    selectedClickSkinEnchants[baseId] = true
                    selectedClickSkinEnchants[item] = true
                end
            end
            for k, v in pairs(SelectedTable) do
                if type(k) == "string" and v == true then
                    local baseId = string.match(k, "^([^|%s]+)") or k
                    selectedClickSkinEnchants[baseId] = true
                    selectedClickSkinEnchants[k] = true
                end
            end
        elseif type(SelectedTable) == "string" and SelectedTable ~= "" then
            local baseId = string.match(SelectedTable, "^([^|%s]+)") or SelectedTable
            selectedClickSkinEnchants[baseId] = true
            selectedClickSkinEnchants[SelectedTable] = true
        end
    end
})

ClickSkinsSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectEnchants and ddSelectEnchants.Refresh then
            ddSelectEnchants:Refresh(getClickSkinEnchantOptions())
        end
    end
})

ClickSkinsSection:Slider({
    Name = "Min Stars",
    Min = 0,
    Max = 5,
    Value = 0,
    Precise = 0,
    Unit = "",
    Flag = "Main/ClickSkinsMinStars",
    Callback = function(Value)
        clickSkinsMinStars = math.floor(tonumber(Value) or 0)
    end
})

ClickSkinsSection:Dropdown({
    Name = "Match Mode",
    Value = "Any Selected",
    List = { "Any Selected", "All Selected" },
    Flag = "Main/ClickSkinsMatchMode",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            clickSkinsMatchAll = selection == "All Selected"
        end
    end
})

ClickSkinsSection:Textbox({
    Name = "Min Value (all enchants)",
    Value = "0",
    Placeholder = "e.g. 30 (0 = off)",
    NumbersOnly = true,
    Flag = "Main/ClickSkinsMinValue",
    Callback = function(Text)
        local num = tonumber(Text)
        if num and num ~= 0 then
            clickSkinsMinValue = num
        else
            clickSkinsMinValue = nil
        end
    end
})

local clickSkinMinimumsLabel = ClickSkinsSection:Label({
    Text = "Enchant Minimums: none"
})

ClickSkinsSection:Textbox({
    Name = "Enchant Minimums",
    Value = "",
    Placeholder = "Luck=50, PetEquip=2, Rebirths=-5",
    Flag = "Main/ClickSkinsEnchantMinimums",
    Callback = function(Text)
        local minimums, invalid = parseEnchantMinimums(Text)
        clickSkinEnchantMinValues = minimums
        local parts = {}
        for id, value in pairs(minimums) do
            table.insert(parts, string.format("%s >= %s", id, tostring(value)))
        end
        table.sort(parts)
        local summary = #parts > 0 and table.concat(parts, ", ") or "none"
        if #invalid > 0 then
            summary = summary .. " | Invalid: " .. table.concat(invalid, ", ")
        end
        if clickSkinMinimumsLabel and clickSkinMinimumsLabel.SetText then
            clickSkinMinimumsLabel:SetText("Enchant Minimums: " .. summary)
        end
    end
})

clickSkinLastRollLabel = ClickSkinsSection:Label({
    Text = "Rolls: 0 | Last: -"
})

ClickSkinsSection:Divider({
    Text = "Manual"
})

ClickSkinsSection:Button({
    Name = "Roll Once",
    Callback = function()
        rollClickSkin(selectedClickSkinTier, true)
    end
})

ClickSkinsSection:Button({
    Name = "Replace Pending",
    Callback = function()
        replaceClickSkin()
    end
})

ClickSkinsSection:Divider({
    Text = "Teleport"
})

ClickSkinsSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestClickSkinMachine()
    end
})
end

local function getEggStandCFrame(eggModel)
    local boundsCf, boundsSize = eggModel:GetBoundingBox()
    local point = eggModel:FindFirstChild("Point")
    local anchor = point and point.Position or eggModel:GetPivot().Position
    local center = boundsCf.Position
    local radius = math.max(boundsSize.X, boundsSize.Z) * 0.5
    local offset = Vector3.new(anchor.X - center.X, 0, anchor.Z - center.Z)
    local outward
    if offset.Magnitude >= 0.5 then
        outward = offset.Unit
    else
        outward = Vector3.new(boundsCf.LookVector.X, 0, boundsCf.LookVector.Z).Unit
    end
    local distance = math.max(offset.Magnitude, radius + 6)
    local target = Vector3.new(center.X, anchor.Y + 3, center.Z) + outward * distance
    return CFrame.lookAt(target, Vector3.new(center.X, target.Y, center.Z))
end

local function buildEggsTab(Window)
    if setthreadidentity then setthreadidentity(7) end

local EggsTab = Window:Tab({ Name = "Eggs" })
local HatchSubTab = EggsTab:SubTab({ Name = "Hatch" })
local HatchSection = HatchSubTab:Section({ Name = "Auto Hatch", Side = "Left" })

local autoHatchEnabled = false
local selectedEgg = eggOptions[1] or "BasicEgg"
local hatchAmount = 1

local hatchedTotal = 0
local hatchActiveSeconds = 0
local hatchStatsLabel

local function formatHatchStats()
    local perMinute = 0
    if hatchActiveSeconds >= 1 then
        perMinute = hatchedTotal / hatchActiveSeconds * 60
    end
    return string.format("Eggs: %d | Per Minute: %.1f | Per Hour: %d", hatchedTotal, perMinute, math.floor(perMinute * 60))
end

local function teleportToSelectedEgg(maxDistance)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not selectedEgg or selectedEgg == "" then return end
    local eggsFolder = workspace:FindFirstChild("_MAP") and workspace._MAP:FindFirstChild("Interact") and workspace._MAP.Interact:FindFirstChild("Eggs")
    if not eggsFolder then return end

    local eggModel = eggsFolder:FindFirstChild(selectedEgg)
    if not eggModel then return end

    if maxDistance and (hrp.Position - eggModel:GetPivot().Position).Magnitude <= maxDistance then return end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.CFrame = getEggStandCFrame(eggModel)
end

local useMaxAmount = true
local hatchFailStreak = 0
local eggsFrontend
pcall(function()
    eggsFrontend = require(ReplicatedStorage.Library.Client.EggsFrontend)
end)

local function getEffectiveAmount()
    if useMaxAmount and eggsFrontend then
        local ok, maxCount = pcall(eggsFrontend.GetMaxHatchCount, selectedEgg)
        if ok and type(maxCount) == "number" and maxCount >= 1 then
            return math.floor(maxCount)
        end
    end
    return hatchAmount
end

task.spawn(function()
    while isRunning do
        local delayTime = 0.1
        if autoHatchEnabled then
            local startedAt = os.clock()
            pcall(function()
                teleportToSelectedEgg(20)
                local guid = HttpService:GenerateGUID(false)
                local amount = getEffectiveAmount()
                local ok, _, cooldown = Remotes.Egg.Open(selectedEgg, amount, guid)
                if ok == true then
                    hatchedTotal = hatchedTotal + amount
                    hatchFailStreak = 0
                    delayTime = 1.5
                else
                    hatchFailStreak = hatchFailStreak + 1
                    if type(cooldown) == "number" then
                        delayTime = math.clamp(cooldown, 0.1, 5)
                    else
                        delayTime = hatchFailStreak > 10 and 1 or 0.15
                    end
                end
            end)
            task.wait(delayTime)
            hatchActiveSeconds = hatchActiveSeconds + (os.clock() - startedAt)
            if hatchStatsLabel and hatchStatsLabel.SetText then
                hatchStatsLabel:SetText(formatHatchStats())
            end
        else
            task.wait(delayTime)
        end
    end
end)

HatchSection:Divider({
    Text = "Automatic"
})

HatchSection:Toggle({
    Name = "Auto Hatch",
    Value = false,
    Flag = "Eggs/AutoHatch",
    Callback = function(State)
        if State and not autoHatchEnabled then
            hatchedTotal = 0
            hatchActiveSeconds = 0
        end
        autoHatchEnabled = State
    end
})

hatchStatsLabel = HatchSection:Label({
    Text = formatHatchStats()
})

HatchSection:Divider({
    Text = "Selection & Amount"
})

local ddSelectEgg = HatchSection:Dropdown({
    Name = "Select Egg",
    Value = eggOptions[1] or "BasicEgg",
    List = eggOptions,
    Flag = "Eggs/SelectedEgg",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" and selection ~= "" then
            selectedEgg = selection
        end
    end
})
if ddSelectEgg then
    ddSelectEgg.OnRefresh = function() return getSortedHatchableEggs() end
end

HatchSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectEgg and ddSelectEgg.Refresh then
            ddSelectEgg:Refresh(getSortedHatchableEggs())
        end
    end
})

HatchSection:Toggle({
    Name = "Use Max Hatch Amount",
    Value = true,
    Flag = "Eggs/UseMaxAmount",
    Callback = function(State)
        useMaxAmount = State
    end
})

HatchSection:Textbox({
    Name = "Hatch Amount",
    Value = "1",
    Placeholder = "1, 3 or 8",
    NumbersOnly = true,
    Flag = "Eggs/HatchAmount",
    Callback = function(Text)
        local num = tonumber(Text)
        if num and num > 0 then
            hatchAmount = num
        end
    end
})

HatchSection:Divider({
    Text = "Manual & Teleport"
})

HatchSection:Button({
    Name = "Hatch Once",
    Callback = function()
        pcall(function()
            teleportToSelectedEgg(20)
            local guid = HttpService:GenerateGUID(false)
            Remotes.Egg.Open(selectedEgg, getEffectiveAmount(), guid)
        end)
    end
})

HatchSection:Button({
    Name = "Teleport To Egg",
    Callback = function()
        teleportToSelectedEgg()
    end
})

HatchSection:Label({
    Text = "Notice: Stay close to the egg podium to hatch."
})
end

local function buildRaidTab(Window)
    if setthreadidentity then setthreadidentity(7) end

    local RaidTab = Window:Tab({ Name = "Raid" })
    local RaidSubTab = RaidTab:SubTab({ Name = "Raid" })
    local StatusSection = RaidSubTab:Section({ Name = "Raid Status", Side = "Left" })
    local AutoSection = RaidSubTab:Section({ Name = "Auto Raid", Side = "Left" })
    local ManualSection = RaidSubTab:Section({ Name = "Manual", Side = "Left" })
    local PetSection = RaidSubTab:Section({ Name = "Raid Pets", Side = "Right" })
    local UpgradeSection = RaidSubTab:Section({ Name = "Raid Upgrades", Side = "Right" })

    local gateCount = 6
    local slotCount = 10
    local lobbyTypes = { "Solo", "Friends", "Public" }
    local difficultyOptions = { "Highest Unlocked", "1 - Easy", "2 - Medium", "3 - Pro", "4 - Insane", "5 - Impossible" }
    local portalOptions = { "Auto" }
    for i = 1, slotCount do
        table.insert(portalOptions, tostring(i))
    end

    local autoRaidEnabled = false
    local autoGatesEnabled = false
    local autoUpgradeEnabled = false
    local autoEquipRaidPetsEnabled = false
    local equipRaidPetsDelay = 5
    local selectedLobbyType = "Solo"
    local selectedDifficulty = 0
    local selectedPortal = "Auto"
    local hatchAmounts = { 8, 3, 1 }
    local hatchAmountIndex = 1
    local hatchFailures = 0
    local minEggLuck = 1
    local stayDuration = 30
    local stayForever = false
    local finishedSince = nil
    local leaveRequested = false
    local eggPhaseStart = nil
    local selectedUpgrades = {}
    local upgradeRotation = 1
    local upgradeBuyDelay = 1
    local raidVictory = false
    local eggTeleported = false
    local teleportedGate = nil
    local raidEggsFrontend
    pcall(function()
        raidEggsFrontend = require(ReplicatedStorage.Library.Client.EggsFrontend)
    end)
    local petHitTimes = {}
    local petsModule
    local actionLabel

    local function getMinigamesFrontend()
        local ok, module = pcall(function()
            return require(ReplicatedStorage.Library.Client.MinigamesFrontend)
        end)
        return ok and module or nil
    end

    local function getRaidShared()
        local ok, module = pcall(function()
            return require(ReplicatedStorage.Library.Utils.MinigamesUtil.RaidEventShared)
        end)
        return ok and module or nil
    end

    local function getPetsModule()
        if not petsModule then
            local ok, module = pcall(function()
                return require(ReplicatedStorage.Library.Client.Pets)
            end)
            petsModule = ok and module or nil
        end
        return petsModule
    end

    local function getUpgradeOptions()
        local options = {}
        pcall(function()
            local directory = require(ReplicatedStorage.Library.Directory.RaidUpgrades)
            local entries = {}
            for id, data in pairs(directory) do
                table.insert(entries, { Id = id, Name = data.Name or id, Order = data.Order or math.huge })
            end
            table.sort(entries, function(a, b)
                return a.Order < b.Order
            end)
            for _, entry in ipairs(entries) do
                table.insert(options, entry.Id .. " | " .. entry.Name)
            end
        end)
        if #options == 0 then
            table.insert(options, "MoreDamage | More Damage")
        end
        return options
    end

    local function setAction(text)
        if actionLabel and actionLabel.SetText then
            actionLabel:SetText("Last Action: " .. text)
        end
    end

    local function getRootPart()
        local char = LocalPlayer.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function getStatusText()
        local minigame = LocalPlayer:GetAttribute("Minigame")
        local level = LocalPlayer:GetAttribute("RaidLevel") or 0
        local broken = 0
        local nextGate, nextHp, nextMax
        for i = 1, gateCount do
            if LocalPlayer:GetAttribute("RaidGate" .. i .. "Broken") == true then
                broken = broken + 1
            elseif not nextGate then
                nextGate = i
                nextHp = LocalPlayer:GetAttribute("RaidGate" .. i .. "HP")
                nextMax = LocalPlayer:GetAttribute("RaidGate" .. i .. "MaxHP")
            end
        end
        local deadline = LocalPlayer:GetAttribute("RaidRoomDeadline")
        local timeLeft = type(deadline) == "number" and math.max(0, math.floor(deadline - workspace:GetServerTimeNow())) or 0
        local gateText = nextGate and string.format("Gate %d: %s / %s HP", nextGate, tostring(nextHp or "?"), tostring(nextMax or "?")) or "No gate open"
        return string.format(
            "Minigame: %s | Raid Level: %d\nGates Broken: %d/%d | %s\nRoom Time Left: %ds | Finished: %s",
            tostring(minigame or "None"),
            level,
            broken,
            gateCount,
            gateText,
            timeLeft,
            tostring(LocalPlayer:GetAttribute("RaidFinished") == true)
        )
    end

    local statusLabel = StatusSection:Label({ Text = getStatusText() })

    task.spawn(function()
        while isRunning do
            if statusLabel and statusLabel.SetText then
                statusLabel:SetText(getStatusText())
            end
            task.wait(1)
        end
    end)

    pcall(function()
        local Network = getNetworkModule()
        local gates = Network and Network.Channel("RaidGates")
        if not gates then return end
        gates.OnClientEvent("RaidEnd"):Connect(function(result)
            if not isRunning then return end
            raidVictory = type(result) == "table" and result.Victory == true
            eggTeleported = false
        end)
        gates.OnClientEvent("EggPhaseEnd"):Connect(function()
            if not isRunning then return end
            raidVictory = false
        end)
    end)

    local function getActiveRaidWorld()
        local frontend = getMinigamesFrontend()
        local active = frontend and frontend.Active()
        if active and active.Name == "RaidLobby" then
            return active.WorldModel
        end
        return nil
    end

    local function getNextGate()
        local world = getActiveRaidWorld()
        local rooms = world and world:FindFirstChild("Rooms")
        if not rooms then return nil end
        for i = 1, gateCount do
            if LocalPlayer:GetAttribute("RaidGate" .. i .. "Broken") ~= true then
                local room = rooms:FindFirstChild(tostring(i))
                local gate = room and room:FindFirstChild("Gate")
                if gate then
                    return i, gate
                end
                return nil
            end
        end
        return nil
    end

    local function teleportToGate(gate)
        local hrp = getRootPart()
        local host = gate:FindFirstChild("Host")
        if not hrp or not host then return false end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = host.CFrame + Vector3.new(0, 4, 8)
        return true
    end

    local function getRaidHatchAmount()
        if raidEggsFrontend then
            local ok, maxCount = pcall(raidEggsFrontend.GetMaxHatchCount, "EmperorEgg")
            if ok and type(maxCount) == "number" and maxCount >= 1 then
                return math.floor(maxCount)
            end
        end
        return hatchAmounts[hatchAmountIndex]
    end

    local function attackNextGate()
        local index, gate = getNextGate()
        if not index then return end
        local hrp = getRootPart()
        local hitbox = gate:FindFirstChild("Hitbox")
        if not hrp or not hitbox then return end
        if teleportedGate ~= index then
            teleportedGate = index
            teleportToGate(gate)
        end

        local key = tostring(index)
        task.spawn(function()
            pcall(Remotes.RaidGates.Click, key)
        end)

        local Pets = getPetsModule()
        if not Pets then return end
        local speed = LocalPlayer:GetAttribute("RaidPetSpeedMultiplier")
        local interval = 0.7 / ((type(speed) == "number" and speed > 0) and speed or 1)
        local now = os.clock()
        for uuid in pairs(Pets.GetEquippedPets() or {}) do
            if now - (petHitTimes[uuid] or 0) >= interval then
                petHitTimes[uuid] = now
                task.spawn(function()
                    pcall(Remotes.RaidGates.Hit, key, uuid)
                end)
            end
        end
    end

    local function enterMinigame(name)
        local frontend = getMinigamesFrontend()
        if not frontend then
            setAction("Minigames module not found")
            return false
        end
        local ok, success, message = pcall(frontend.Enter, name)
        if ok and success then
            setAction("Entered " .. name)
            return true
        end
        setAction(ok and tostring(message or "Enter refused") or "Enter failed")
        return false
    end

    local function teleportToPortal(slot)
        local hrp = getRootPart()
        local things = workspace:FindFirstChild("_THINGS")
        local raidEvent = things and things:FindFirstChild("Minigames") and things.Minigames:FindFirstChild("RaidEvent")
        local raids = raidEvent and raidEvent:FindFirstChild("Portals") and raidEvent.Portals:FindFirstChild("Raids")
        local portal = raids and raids:FindFirstChild(tostring(slot))
        local pad = portal and portal:FindFirstChild("Pad") and portal.Pad:FindFirstChild("Part")
        if not hrp or not pad then return false end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = pad.CFrame + Vector3.new(0, 4, 0)
        return true
    end

    local function resolveDifficulty()
        local shared = getRaidShared()
        if not shared then return 1 end
        local level = LocalPlayer:GetAttribute("RaidLevel") or 0
        local highest = 1
        for i, difficulty in ipairs(shared.Difficulties) do
            if level >= difficulty.RequiredLevel then
                highest = i
            end
        end
        if selectedDifficulty == 0 then
            return highest
        end
        return math.min(selectedDifficulty, highest)
    end

    local function findOwnedSlot()
        local okSlots, slots = pcall(function()
            return Remotes.RaidPortals.GetAllSlots()
        end)
        if not okSlots or type(slots) ~= "table" then
            return nil
        end
        for _, slotData in pairs(slots) do
            if type(slotData) == "table" and slotData.OwnerId == LocalPlayer.UserId then
                return slotData.Slot, slotData.Started == true
            end
        end
        return nil
    end

    local function pickSlot()
        local okSlots, slots = pcall(function()
            return Remotes.RaidPortals.GetAllSlots()
        end)
        local taken = {}
        if okSlots and type(slots) == "table" then
            for _, slotData in pairs(slots) do
                if type(slotData) == "table" and slotData.OwnerId then
                    if slotData.OwnerId == LocalPlayer.UserId then
                        return slotData.Slot, true, slotData.Started == true
                    end
                    taken[slotData.Slot] = true
                end
            end
        end
        local wanted = tonumber(selectedPortal)
        if wanted and not taken[wanted] then
            return wanted, false
        end
        for i = 1, slotCount do
            if not taken[i] then
                return i, false
            end
        end
        return nil, false
    end

    local function startRaid()
        local slot, owned, alreadyStarted = pickSlot()
        if not slot then
            setAction("No free raid portal")
            return false
        end
        if alreadyStarted then
            setAction("Re-entering raid on portal " .. slot)
            for _ = 1, 5 do
                if LocalPlayer:GetAttribute("Minigame") == "RaidLobby" or enterMinigame("RaidLobby") then
                    return true
                end
                task.wait(0.5)
            end
            return false
        end
        teleportToPortal(slot)
        task.wait(0.4)
        if not owned then
            local okClaim, claimed, claimMessage = pcall(function()
                return Remotes.RaidPortals.ClaimSlot(slot)
            end)
            if not okClaim or not claimed then
                if okClaim and type(claimMessage) == "string" and claimMessage:lower():find("already own") then
                    local ownedSlot, ownedStarted = findOwnedSlot()
                    if ownedSlot then
                        slot = ownedSlot
                        owned = true
                        alreadyStarted = ownedStarted
                        teleportToPortal(slot)
                        task.wait(0.2)
                    else
                        setAction(claimMessage)
                        return false
                    end
                else
                    setAction(type(claimMessage) == "string" and claimMessage or "Claim failed")
                    return false
                end
            end
        end
        if alreadyStarted then
            setAction("Re-entering raid on portal " .. slot)
            for _ = 1, 5 do
                if LocalPlayer:GetAttribute("Minigame") == "RaidLobby" or enterMinigame("RaidLobby") then
                    return true
                end
                task.wait(0.5)
            end
            return false
        end
        local shared = getRaidShared()
        local maxDifficulty = selectedDifficulty
        if selectedDifficulty == 0 then
            maxDifficulty = shared and #shared.Difficulties or 1
        end
        for difficulty = maxDifficulty, 1, -1 do
            local okConfig, configured = pcall(function()
                return Remotes.RaidPortals.ConfigureSlot(slot, difficulty, selectedLobbyType)
            end)
            if okConfig and configured then break end
        end
        local okStart, started, startMessage = pcall(function()
            return Remotes.RaidPortals.StartRaid(slot)
        end)
        if not okStart or not started then
            setAction(type(startMessage) == "string" and startMessage or "Start failed")
            return false
        end
        setAction("Raid started on portal " .. slot)
        for _ = 1, 5 do
            if LocalPlayer:GetAttribute("Minigame") == "RaidLobby" or enterMinigame("RaidLobby") then
                return true
            end
            task.wait(0.5)
        end
        return false
    end

    local function getEggSignText(egg)
        local ok, text = pcall(function()
            return egg.Podium.Label.SurfaceGui.TextLabel.Text
        end)
        return ok and type(text) == "string" and text or ""
    end

    local function getEggLuck(signText)
        local attribute = LocalPlayer:GetAttribute("RaidEggLuckMultiplier")
        if type(attribute) == "number" then
            return attribute
        end
        return tonumber(signText:match("([%d%.]+)x"))
    end

    local function leaveRaid()
        if leaveRequested then return end
        leaveRequested = true
        task.spawn(function()
            local frontend = getMinigamesFrontend()
            if frontend then
                pcall(frontend.Exit)
            end
        end)
    end

    local function hatchRaidEgg()
        if leaveRequested then
            return 1
        end
        local world = getActiveRaidWorld()
        local eggs = world and world:FindFirstChild("Interact") and world.Interact:FindFirstChild("Eggs")
        local egg = eggs and eggs:FindFirstChild("EmperorEgg")
        if not egg then
            return 0.5
        end

        eggPhaseStart = eggPhaseStart or os.clock()
        local elapsed = os.clock() - eggPhaseStart
        local signText = getEggSignText(egg)
        local luck = getEggLuck(signText)
        if not luck and elapsed < 3 then
            return 0.5
        end

        if (luck or 1) < minEggLuck or (not stayForever and elapsed >= stayDuration) then
            setAction(string.format("Leaving raid, egg luck %sx", tostring(luck or 1)))
            leaveRaid()
            return 1
        end

        local hrp = getRootPart()
        if hrp and not eggTeleported then
            eggTeleported = true
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = getEggStandCFrame(egg)
        end

        local amount = getRaidHatchAmount()
        local ok, _, cooldown = Remotes.Egg.Open("EmperorEgg", amount, HttpService:GenerateGUID(false))
        if ok == true then
            hatchFailures = 0
            return 0.1
        end
        if type(cooldown) == "number" then
            return math.clamp(cooldown, 0.1, 5)
        end
        hatchFailures = hatchFailures + 1
        if hatchFailures >= 2 and hatchAmountIndex < #hatchAmounts then
            hatchAmountIndex = hatchAmountIndex + 1
            hatchFailures = 0
        end
        return 0.5
    end

    local function runAutoRaid()
        local minigame = LocalPlayer:GetAttribute("Minigame")
        if minigame == "RaidLobby" then
            if LocalPlayer:GetAttribute("RaidFinished") == true then
                finishedSince = finishedSince or os.clock()
                if raidVictory then
                    return hatchRaidEgg()
                end
                if os.clock() - finishedSince > 6 then
                    local world = getActiveRaidWorld()
                    if world and world:FindFirstChild("Interact") then
                        raidVictory = true
                    else
                        leaveRaid()
                    end
                end
            end
            return 0.5
        end
        finishedSince = nil
        raidVictory = false
        eggTeleported = false
        teleportedGate = nil
        leaveRequested = false
        eggPhaseStart = nil
        hatchAmountIndex = 1
        hatchFailures = 0
        table.clear(petHitTimes)
        if minigame ~= "RaidEvent" then
            enterMinigame("RaidEvent")
            return 3
        end
        startRaid()
        return 3
    end

    task.spawn(function()
        while isRunning do
            local delayTime = 0.5
            if autoRaidEnabled then
                local ok, result = pcall(runAutoRaid)
                if ok and type(result) == "number" then
                    delayTime = result
                end
            end
            task.wait(delayTime)
        end
    end)

    task.spawn(function()
        while isRunning do
            if (autoRaidEnabled or autoGatesEnabled)
                and LocalPlayer:GetAttribute("Minigame") == "RaidLobby"
                and LocalPlayer:GetAttribute("RaidFinished") ~= true then
                pcall(attackNextGate)
            end
            task.wait(0.1)
        end
    end)

    task.spawn(function()
        while isRunning do
            if autoEquipRaidPetsEnabled then
                equipBestPets()
            end
            task.wait(equipRaidPetsDelay)
        end
    end)

    task.spawn(function()
        while isRunning do
            if autoUpgradeEnabled and #selectedUpgrades > 0 then
                pcall(function()
                    local stats = require(ReplicatedStorage.Library.Client.Stats).Local()
                    local directory = require(ReplicatedStorage.Library.Directory.RaidUpgrades)
                    local points = stats.Currency and stats.Currency.RaidPoints or 0
                    local count = #selectedUpgrades
                    for offset = 0, count - 1 do
                        local id = selectedUpgrades[((upgradeRotation + offset - 1) % count) + 1]
                        local data = directory[id]
                        local owned = stats.RaidUpgrades and stats.RaidUpgrades[id] or 0
                        local tier = data and data.Tiers[owned + 1]
                        if tier and points >= tier.Price then
                            points = points - tier.Price
                            Remotes.RaidUpgrades.Buy(id)
                            task.wait(0.3)
                        end
                    end
                    upgradeRotation = (upgradeRotation % count) + 1
                end)
            end
            task.wait(upgradeBuyDelay)
        end
    end)

    AutoSection:Divider({ Text = "Full Automation" })

    AutoSection:Toggle({
        Name = "Auto Raid",
        Value = false,
        Flag = "Raid/AutoRaid",
        Callback = function(State)
            autoRaidEnabled = State
        end
    })

    AutoSection:Dropdown({
        Name = "Lobby Type",
        Value = "Solo",
        List = lobbyTypes,
        Flag = "Raid/LobbyType",
        Callback = function(Selected)
            local selection = type(Selected) == "table" and Selected[1] or Selected
            if type(selection) == "string" and selection ~= "" then
                selectedLobbyType = selection
            end
        end
    })

    AutoSection:Dropdown({
        Name = "Difficulty",
        Value = "Highest Unlocked",
        List = difficultyOptions,
        Flag = "Raid/Difficulty",
        Callback = function(Selected)
            local selection = type(Selected) == "table" and Selected[1] or Selected
            if type(selection) == "string" and selection ~= "" then
                selectedDifficulty = tonumber(selection:match("^(%d)")) or 0
            end
        end
    })

    AutoSection:Dropdown({
        Name = "Raid Portal",
        Value = "Auto",
        List = portalOptions,
        Flag = "Raid/SelectedPortal",
        Callback = function(Selected)
            local selection = type(Selected) == "table" and Selected[1] or Selected
            if type(selection) == "string" and selection ~= "" then
                selectedPortal = selection
            end
        end
    })

    AutoSection:Divider({ Text = "Raid Egg" })

    AutoSection:Textbox({
        Name = "Min Egg Luck",
        Value = "1",
        Placeholder = "100",
        NumbersOnly = true,
        Flag = "Raid/MinEggLuck",
        Callback = function(Text)
            local num = tonumber(Text)
            if num and num >= 1 then
                minEggLuck = num
            end
        end
    })

    AutoSection:Textbox({
        Name = "Stay At Egg (Minutes)",
        Value = "0.5",
        Placeholder = "0.5 or inf",
        Flag = "Raid/StayMinutes",
        Callback = function(Text)
            local input = tostring(Text or ""):lower():gsub("%s", "")
            if input == "inf" then
                stayForever = true
                return
            end
            local minutes = tonumber(input)
            if minutes and minutes > 0 then
                stayForever = false
                stayDuration = minutes * 60
            end
        end
    })

    AutoSection:Label({
        Text = "Leaves when egg luck is below Min Egg Luck. Otherwise hatches the max amount and leaves after the stay time. Enter inf to stay forever."
    })

    AutoSection:Toggle({
        Name = "Auto Attack Gates",
        Value = false,
        Flag = "Raid/AutoAttackGates",
        Callback = function(State)
            autoGatesEnabled = State
        end
    })

    ManualSection:Button({
        Name = "Enter Raid World",
        Callback = function()
            task.spawn(enterMinigame, "RaidEvent")
        end
    })

    ManualSection:Button({
        Name = "Start Raid Now",
        Callback = function()
            task.spawn(function()
                pcall(startRaid)
            end)
        end
    })

    ManualSection:Button({
        Name = "Exit Minigame",
        Callback = function()
            task.spawn(function()
                local frontend = getMinigamesFrontend()
                if not frontend then
                    setAction("Minigames module not found")
                    return
                end
                local ok, success, message = pcall(frontend.Exit)
                setAction(ok and (success and "Left minigame" or tostring(message or "Exit refused")) or "Exit failed")
            end)
        end
    })

    ManualSection:Button({
        Name = "Teleport To Next Gate",
        Callback = function()
            local _, gate = getNextGate()
            if gate and teleportToGate(gate) then
                setAction("Teleported to next gate")
            else
                setAction("No open gate found")
            end
        end
    })

    ManualSection:Button({
        Name = "Teleport To Raid Portal",
        Callback = function()
            local slot = tonumber(selectedPortal) or 1
            if teleportToPortal(slot) then
                setAction("Teleported to portal " .. slot)
            else
                setAction("Raid portal not found, enter the raid world first")
            end
        end
    })

    actionLabel = ManualSection:Label({ Text = "Last Action: None" })

    PetSection:Divider({ Text = "Automatic" })

    PetSection:Toggle({
        Name = "Auto Equip Best Raid Pets",
        Value = false,
        Flag = "Raid/AutoEquipPets",
        Callback = function(State)
            autoEquipRaidPetsEnabled = State
        end
    })

    PetSection:Slider({
        Name = "Equip Delay",
        Min = 0.5,
        Max = 30,
        Value = 5,
        Precise = 1,
        Unit = "s",
        Flag = "Raid/EquipPetsDelay",
        Callback = function(Value)
            equipRaidPetsDelay = Value
        end
    })

    PetSection:Divider({ Text = "Manual" })

    PetSection:Button({
        Name = "Equip Best Raid Pets Once",
        Callback = function()
            task.spawn(function()
                equipBestPets()
                setAction("Equipped best raid pets")
            end)
        end
    })

    UpgradeSection:Divider({ Text = "Automatic" })

    UpgradeSection:Toggle({
        Name = "Auto Buy Raid Upgrades",
        Value = false,
        Flag = "Raid/AutoBuyUpgrades",
        Callback = function(State)
            autoUpgradeEnabled = State
        end
    })

    UpgradeSection:Slider({
        Name = "Upgrade Buy Delay",
        Min = 0.1,
        Max = 10,
        Value = 1,
        Precise = 2,
        Unit = "s",
        Flag = "Raid/UpgradeBuyDelay",
        Callback = function(Value)
            upgradeBuyDelay = Value
        end
    })

    UpgradeSection:Dropdown({
        Name = "Upgrades",
        Mode = "Toggle",
        Value = {},
        List = getUpgradeOptions(),
        Flag = "Raid/SelectedUpgrades",
        Callback = function(SelectedList)
            selectedUpgrades = {}
            local seen = {}
            local function add(entry)
                if type(entry) ~= "string" then return end
                local id = entry:match("^([^|%s]+)") or entry
                if not seen[id] then
                    seen[id] = true
                    table.insert(selectedUpgrades, id)
                end
            end
            if type(SelectedList) == "table" then
                for key, value in pairs(SelectedList) do
                    if type(key) == "number" then
                        add(value)
                    elseif value == true then
                        add(key)
                    end
                end
            end
        end
    })

    UpgradeSection:Label({
        Text = "Raid upgrades cost Raid Points."
    })
end

local function buildUpgradesTab(Window)
    if setthreadidentity then setthreadidentity(7) end

local UpgradesTab = Window:Tab({ Name = "Upgrades" })
local RebirthAndJumpsSubTab = UpgradesTab:SubTab({ Name = "Rebirth and Jumps" })
local RebirthButtonsSection = RebirthAndJumpsSubTab:Section({ Name = "Rebirth Buttons", Side = "Left" })
local JumpsSection = RebirthAndJumpsSubTab:Section({ Name = "Jumps", Side = "Right" })

local autoBuyRebirthButtonsEnabled = false
local rebirthButtonsDelay = 1
local selectedRebirthButtonIndex = 4

task.spawn(function()
    while isRunning do
        if autoBuyRebirthButtonsEnabled then
            buyNextAvailableRebirthButton()
        end
        task.wait(rebirthButtonsDelay)
    end
end)

RebirthButtonsSection:Divider({
    Text = "Automatic"
})

RebirthButtonsSection:Toggle({
    Name = "Auto Buy Next Button",
    Value = false,
    Flag = "Upgrades/AutoBuyRebirthButtons",
    Callback = function(State)
        autoBuyRebirthButtonsEnabled = State
    end
})

RebirthButtonsSection:Slider({
    Name = "Rebirth Button Delay",
    Min = 0.1,
    Max = 10,
    Value = 1,
    Precise = 1,
    Unit = "s",
    Flag = "Upgrades/RebirthButtonsDelay",
    Callback = function(Value)
        rebirthButtonsDelay = Value
    end
})

RebirthButtonsSection:Button({
    Name = "Buy Next Rebirth Button",
    Callback = function()
        buyNextAvailableRebirthButton()
    end
})

RebirthButtonsSection:Divider({
    Text = "Manual"
})

local ddSelectRebirthButton = RebirthButtonsSection:Dropdown({
    Name = "Select Rebirth Button",
    Value = rebirthButtonOptions[1] or "4 | +25 Rebirths (150 Gems)",
    List = rebirthButtonOptions,
    Flag = "Upgrades/SelectedRebirthButton",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local index = tonumber(string.match(selection, "^(%d+)"))
            if index then
                selectedRebirthButtonIndex = index
            end
        end
    end
})
if ddSelectRebirthButton then
    ddSelectRebirthButton.OnRefresh = function() return getRebirthButtonOptions() end
end

RebirthButtonsSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectRebirthButton and ddSelectRebirthButton.Refresh then
            ddSelectRebirthButton:Refresh(getRebirthButtonOptions())
        end
    end
})

RebirthButtonsSection:Button({
    Name = "Buy Selected Button",
    Callback = function()
        pcall(function()
            Remotes.RebirthShop.BuyRebirthButton(selectedRebirthButtonIndex)
        end)
    end
})

local autoBuyDoubleJumpsEnabled = false
local doubleJumpsDelay = 1
local selectedJumpLevel = 2

task.spawn(function()
    while isRunning do
        if autoBuyDoubleJumpsEnabled then
            buyNextAvailableDoubleJump()
        end
        task.wait(doubleJumpsDelay)
    end
end)

JumpsSection:Divider({
    Text = "Automatic"
})

JumpsSection:Toggle({
    Name = "Auto Buy Next Jump",
    Value = false,
    Flag = "Upgrades/AutoBuyDoubleJumps",
    Callback = function(State)
        autoBuyDoubleJumpsEnabled = State
    end
})

JumpsSection:Slider({
    Name = "Jump Upgrade Delay",
    Min = 0.1,
    Max = 10,
    Value = 1,
    Precise = 1,
    Unit = "s",
    Flag = "Upgrades/DoubleJumpsDelay",
    Callback = function(Value)
        doubleJumpsDelay = Value
    end
})

JumpsSection:Button({
    Name = "Buy Next Jump Upgrade",
    Callback = function()
        buyNextAvailableDoubleJump()
    end
})

JumpsSection:Divider({
    Text = "Manual"
})

local ddSelectJumpUpgrade = JumpsSection:Dropdown({
    Name = "Select Jump Upgrade",
    Value = jumpUpgradeOptions[1] or "Jump 2 (150 Gems)",
    List = jumpUpgradeOptions,
    Flag = "Upgrades/SelectedJumpUpgrade",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local level = tonumber(string.match(selection, "Jump (%d+)"))
            if level then
                selectedJumpLevel = level
            end
        end
    end
})
if ddSelectJumpUpgrade then
    ddSelectJumpUpgrade.OnRefresh = function() return getJumpUpgradeOptions() end
end

JumpsSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectJumpUpgrade and ddSelectJumpUpgrade.Refresh then
            ddSelectJumpUpgrade:Refresh(getJumpUpgradeOptions())
        end
    end
})

JumpsSection:Button({
    Name = "Buy Selected Jump",
    Callback = function()
        pcall(function()
            Remotes.RebirthShop.BuyDoubleJumpUpgrade(selectedJumpLevel)
        end)
    end
})

JumpsSection:Divider({
    Text = "Teleport"
})

JumpsSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestRebirthShopMachine()
    end
})

local SkillTreeSubTab = UpgradesTab:SubTab({ Name = "SkillTree" })
local SkillTreeSection = SkillTreeSubTab:Section({ Name = "Skill Tree", Side = "Left" })

local autoBuySkillTreeEnabled = false
local skillTreeDelay = 1
local selectedSkillTreeUpgradeId = "SmashStrongPets"

task.spawn(function()
    while isRunning do
        if autoBuySkillTreeEnabled then
            buyAvailableSkillTreeUpgrades()
        end
        task.wait(skillTreeDelay)
    end
end)

SkillTreeSection:Divider({
    Text = "Automatic"
})

SkillTreeSection:Toggle({
    Name = "Auto Buy Skills",
    Value = false,
    Flag = "Upgrades/AutoBuySkillTree",
    Callback = function(State)
        autoBuySkillTreeEnabled = State
    end
})

SkillTreeSection:Slider({
    Name = "Skill Tree Delay",
    Min = 0.1,
    Max = 10,
    Value = 1,
    Precise = 1,
    Unit = "s",
    Flag = "Upgrades/SkillTreeDelay",
    Callback = function(Value)
        skillTreeDelay = Value
    end
})

SkillTreeSection:Divider({
    Text = "Manual"
})

local ddSelectSkill = SkillTreeSection:Dropdown({
    Name = "Select Skill",
    Value = skillTreeOptions[1] or "SmashStrongPets",
    List = skillTreeOptions,
    OnRefresh = function()
        return getSkillTreeOptions()
    end,
    Flag = "Upgrades/SelectedSkill",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local skillId = string.match(selection, "^([^|%s]+)")
            if skillId and skillId ~= "" then
                selectedSkillTreeUpgradeId = skillId
            end
        end
    end
})

SkillTreeSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectSkill and ddSelectSkill.Refresh then
            ddSelectSkill:Refresh(getSkillTreeOptions())
        end
    end
})

SkillTreeSection:Button({
    Name = "Buy Selected Skill",
    Callback = function()
        if selectedSkillTreeUpgradeId and selectedSkillTreeUpgradeId ~= "" then
            purchaseSkillTreeUpgrade(selectedSkillTreeUpgradeId)
        end
    end
})

SkillTreeSection:Divider({
    Text = "Teleport"
})

SkillTreeSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestSkillTreeMachine()
    end
})

local StatUpgradesSubTab = UpgradesTab:SubTab({ Name = "Stat Upgrades" })
local StatUpgradesSection = StatUpgradesSubTab:Section({ Name = "Stat Upgrades", Side = "Left" })

local autoBuyStatUpgradesEnabled = false
local statUpgradesDelay = 1
local selectedStatUpgradeId = "Combo"

task.spawn(function()
    while isRunning do
        if autoBuyStatUpgradesEnabled then
            buyAvailableStatUpgrades()
        end
        task.wait(statUpgradesDelay)
    end
end)

StatUpgradesSection:Divider({
    Text = "Automatic"
})

StatUpgradesSection:Toggle({
    Name = "Auto Buy Stat Upgrades",
    Value = false,
    Flag = "Upgrades/AutoBuyStatUpgrades",
    Callback = function(State)
        autoBuyStatUpgradesEnabled = State
    end
})

StatUpgradesSection:Slider({
    Name = "Upgrade Delay",
    Min = 0.1,
    Max = 10,
    Value = 1,
    Precise = 1,
    Unit = "s",
    Flag = "Upgrades/StatUpgradesDelay",
    Callback = function(Value)
        statUpgradesDelay = Value
    end
})

StatUpgradesSection:Button({
    Name = "Buy All Available Upgrades",
    Callback = function()
        buyAvailableStatUpgrades()
    end
})

StatUpgradesSection:Divider({
    Text = "Manual"
})

local ddSelectStatUpgrade = StatUpgradesSection:Dropdown({
    Name = "Select Stat Upgrade",
    Value = statUpgradeOptions[1] or "Combo",
    List = statUpgradeOptions,
    OnRefresh = function()
        return getStatUpgradeOptions()
    end,
    Flag = "Upgrades/SelectedStatUpgrade",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local upgradeId = string.match(selection, "^([^|%s]+)")
            if upgradeId and upgradeId ~= "" then
                selectedStatUpgradeId = upgradeId
            end
        end
    end
})

StatUpgradesSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectStatUpgrade and ddSelectStatUpgrade.Refresh then
            ddSelectStatUpgrade:Refresh(getStatUpgradeOptions())
        end
    end
})

StatUpgradesSection:Button({
    Name = "Buy Selected Upgrade",
    Callback = function()
        if selectedStatUpgradeId and selectedStatUpgradeId ~= "" then
            purchaseStatUpgrade(selectedStatUpgradeId)
        end
    end
})

StatUpgradesSection:Divider({
    Text = "Teleport"
})

StatUpgradesSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestStatUpgradeMachine()
    end
})
end

local function buildPetsTab(Window)
    if setthreadidentity then setthreadidentity(7) end

local PetsTab = Window:Tab({ Name = "Pets" })
local InventorySubTab = PetsTab:SubTab({ Name = "Inventory" })
local EquipBestSection = InventorySubTab:Section({ Name = "Equip Best", Side = "Left" })

local autoEquipBestEnabled = false
local equipBestDelay = 2

task.spawn(function()
    while isRunning do
        if autoEquipBestEnabled then
            equipBestPets()
        end
        task.wait(equipBestDelay)
    end
end)

EquipBestSection:Divider({
    Text = "Automatic"
})

EquipBestSection:Toggle({
    Name = "Auto Equip Best",
    Value = false,
    Flag = "Pets/AutoEquipBest",
    Callback = function(State)
        autoEquipBestEnabled = State
    end
})

EquipBestSection:Slider({
    Name = "Equip Delay",
    Min = 0.1,
    Max = 20,
    Value = 2,
    Precise = 1,
    Unit = "s",
    Flag = "Pets/EquipBestDelay",
    Callback = function(Value)
        equipBestDelay = Value
    end
})

EquipBestSection:Divider({
    Text = "Manual"
})

EquipBestSection:Button({
    Name = "Equip Best Once",
    Callback = function()
        equipBestPets()
    end
})

local GoldCraftSubTab = PetsTab:SubTab({ Name = "Gold Crafting" })
local GoldCraftSection = GoldCraftSubTab:Section({ Name = "Gold Crafting", Side = "Left" })

local autoGoldCraftEnabled = false
local goldCraftDelay = 0.1

task.spawn(function()
    while isRunning do
        if autoGoldCraftEnabled then
            craftGoldenPets(false)
        end
        task.wait(goldCraftDelay)
    end
end)

GoldCraftSection:Divider({
    Text = "Automatic"
})

GoldCraftSection:Toggle({
    Name = "Auto Gold Craft",
    Value = false,
    Flag = "Pets/AutoGoldCraft",
    Callback = function(State)
        autoGoldCraftEnabled = State
    end
})

GoldCraftSection:Slider({
    Name = "Craft Delay",
    Min = 0.1,
    Max = 10,
    Value = 0.1,
    Precise = 2,
    Unit = "s",
    Flag = "Pets/GoldCraftDelay",
    Callback = function(Value)
        goldCraftDelay = Value
    end
})

GoldCraftSection:Divider({
    Text = "Manual & Selection"
})

local ddSelectPets = GoldCraftSection:Dropdown({
    Name = "Select Pets",
    Mode = "Toggle",
    Value = {},
    List = normalPetOptions,
    OnRefresh = function()
        return getNormalPetOptions()
    end,
    Flag = "Pets/SelectedPets",
    Callback = function(SelectedTable)
        selectedCraftPets = {}
        craftAllPetsSelected = false
        if type(SelectedTable) == "table" then
            for _, item in ipairs(SelectedTable) do
                if type(item) == "string" then
                    selectedCraftPets[item] = true
                    if item == "All Pets" then craftAllPetsSelected = true end
                end
            end
            for k, v in pairs(SelectedTable) do
                if type(k) == "string" and v == true then
                    selectedCraftPets[k] = true
                    if k == "All Pets" then craftAllPetsSelected = true end
                end
            end
        elseif type(SelectedTable) == "string" and SelectedTable ~= "" then
            selectedCraftPets[SelectedTable] = true
            if SelectedTable == "All Pets" then craftAllPetsSelected = true end
        end
    end
})

GoldCraftSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectPets and ddSelectPets.Refresh then
            ddSelectPets:Refresh(getNormalPetOptions())
        end
    end
})

GoldCraftSection:Button({
    Name = "Craft Once",
    Callback = function()
        craftGoldenPets(true)
    end
})

GoldCraftSection:Slider({
    Name = "Craft Amount",
    Min = 1,
    Max = 6,
    Value = 6,
    Precise = 0,
    Flag = "Pets/CraftAmount",
    Callback = function(Value)
        craftPetAmount = math.floor(Value)
    end
})

GoldCraftSection:Divider({
    Text = "Teleport"
})

GoldCraftSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestGoldMachine()
    end
})

local RainbowCraftSubTab = PetsTab:SubTab({ Name = "Rainbow Crafting" })
local RainbowCraftSection = RainbowCraftSubTab:Section({ Name = "Rainbow Crafting", Side = "Left" })

local autoRainbowCraftEnabled = false
local rainbowCraftDelay = 1
local autoClaimRainbowEnabled = false
local claimRainbowDelay = 1
local selectedRainbowMachineSlotIndex = 1

local rainbowMachineSlotOptions = getRainbowMachineSlotsOptions()

task.spawn(function()
    while isRunning do
        if autoRainbowCraftEnabled then
            craftRainbowPets(false)
        end
        task.wait(rainbowCraftDelay)
    end
end)

task.spawn(function()
    while isRunning do
        if autoClaimRainbowEnabled then
            claimCompletedRainbowCrafts()
        end
        task.wait(claimRainbowDelay)
    end
end)

RainbowCraftSection:Divider({
    Text = "Automatic"
})

RainbowCraftSection:Toggle({
    Name = "Auto Rainbow Craft",
    Value = false,
    Flag = "Pets/AutoRainbowCraft",
    Callback = function(State)
        autoRainbowCraftEnabled = State
    end
})

RainbowCraftSection:Slider({
    Name = "Craft Delay",
    Min = 0.5,
    Max = 10,
    Value = 1,
    Precise = 2,
    Unit = "s",
    Flag = "Pets/RainbowCraftDelay",
    Callback = function(Value)
        rainbowCraftDelay = Value
    end
})

RainbowCraftSection:Toggle({
    Name = "Auto Claim Rainbow",
    Value = false,
    Flag = "Pets/AutoClaimRainbow",
    Callback = function(State)
        autoClaimRainbowEnabled = State
    end
})

RainbowCraftSection:Slider({
    Name = "Claim Delay",
    Min = 0.5,
    Max = 10,
    Value = 1,
    Precise = 2,
    Unit = "s",
    Flag = "Pets/RainbowClaimDelay",
    Callback = function(Value)
        claimRainbowDelay = Value
    end
})

RainbowCraftSection:Divider({
    Text = "Manual & Selection"
})

local ddSelectRainbowPets = RainbowCraftSection:Dropdown({
    Name = "Select Pets",
    Mode = "Toggle",
    Value = {},
    List = goldenPetOptions,
    OnRefresh = function()
        return getGoldenPetOptions()
    end,
    Flag = "Pets/SelectedRainbowPets",
    Callback = function(SelectedTable)
        selectedRainbowCraftPets = {}
        if type(SelectedTable) == "table" then
            for _, item in ipairs(SelectedTable) do
                if type(item) == "string" then
                    selectedRainbowCraftPets[item] = true
                end
            end
            for k, v in pairs(SelectedTable) do
                if type(k) == "string" and v == true then
                    selectedRainbowCraftPets[k] = true
                end
            end
        elseif type(SelectedTable) == "string" and SelectedTable ~= "" then
            selectedRainbowCraftPets[SelectedTable] = true
        end
    end
})

RainbowCraftSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectRainbowPets and ddSelectRainbowPets.Refresh then
            ddSelectRainbowPets:Refresh(getGoldenPetOptions())
        end
    end
})

RainbowCraftSection:Button({
    Name = "Craft Once",
    Callback = function()
        craftRainbowPets(true)
    end
})

RainbowCraftSection:Slider({
    Name = "Craft Amount",
    Min = 1,
    Max = 6,
    Value = 6,
    Precise = 0,
    Flag = "Pets/RainbowCraftAmount",
    Callback = function(Value)
        craftRainbowPetAmount = math.floor(Value)
    end
})

RainbowCraftSection:Divider({
    Text = "Machine Slots & Claim"
})

local ddSelectRainbowSlot = RainbowCraftSection:Dropdown({
    Name = "Select Machine Slot",
    Value = rainbowMachineSlotOptions[1] or "Slot 1 | Empty",
    List = rainbowMachineSlotOptions,
    OnRefresh = function()
        return getRainbowMachineSlotsOptions()
    end,
    Flag = "Pets/SelectedRainbowSlot",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local slotIdx = string.match(selection, "^Slot%s+(%d+)")
            if slotIdx then
                selectedRainbowMachineSlotIndex = tonumber(slotIdx) or 1
            end
        end
    end
})

RainbowCraftSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectRainbowSlot and ddSelectRainbowSlot.Refresh then
            ddSelectRainbowSlot:Refresh(getRainbowMachineSlotsOptions())
        end
    end
})

RainbowCraftSection:Button({
    Name = "Claim Selected Slot",
    Callback = function()
        claimRainbowSlot(selectedRainbowMachineSlotIndex)
        if ddSelectRainbowSlot and ddSelectRainbowSlot.Refresh then
            ddSelectRainbowSlot:Refresh(getRainbowMachineSlotsOptions())
        end
    end
})

RainbowCraftSection:Button({
    Name = "Claim All Ready Slots",
    Callback = function()
        claimCompletedRainbowCrafts()
        if ddSelectRainbowSlot and ddSelectRainbowSlot.Refresh then
            ddSelectRainbowSlot:Refresh(getRainbowMachineSlotsOptions())
        end
    end
})

RainbowCraftSection:Divider({
    Text = "Teleport"
})

RainbowCraftSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestRainbowMachine()
    end
})

local EnchantingSubTab = PetsTab:SubTab({ Name = "Enchanting" })
local AutoEnchantSection = EnchantingSubTab:Section({ Name = "Auto Enchant", Side = "Left" })
local ManualEnchantSection = EnchantingSubTab:Section({ Name = "Selection & Manual", Side = "Right" })

local autoEnchantEnabled = false
local enchantDelay = 1
local selectedEnchantPetUid = ""
local selectedTargetEnchants = {}
local enchantStatusLabel = nil
local autoEnchantToggle = nil

task.spawn(function()
    while isRunning do
        if autoEnchantEnabled then
            if not selectedEnchantPetUid or selectedEnchantPetUid == "" then
                if enchantStatusLabel and enchantStatusLabel.SetText then
                    enchantStatusLabel:SetText("Status: Error - No Pet Selected")
                end
            else
                local hasRelic = false
                pcall(function()
                    local Stats = require(ReplicatedStorage.Library.Client.Stats)
                    local stats = Stats and Stats.Local()
                    hasRelic = stats and stats.Items and (stats.Items.EnchantRelic_1 or 0) > 0
                end)

                if not hasRelic then
                    if enchantStatusLabel and enchantStatusLabel.SetText then
                        enchantStatusLabel:SetText("Status: Error - Not Enough Enchant Relics!")
                    end
                    autoEnchantEnabled = false
                    if autoEnchantToggle and autoEnchantToggle.SetValue then
                        autoEnchantToggle:SetValue(false)
                    end
                else
                    local currentEnchantVal = nil
                    pcall(function()
                        local Stats = require(ReplicatedStorage.Library.Client.Stats)
                        local stats = Stats and Stats.Local()
                        local petData = stats and stats.Pets and stats.Pets[selectedEnchantPetUid]
                        if petData then
                            currentEnchantVal = petData.Enchants or petData.enchants or petData.Enchant or petData.e
                        end
                    end)

                    local isMatch, matchedName = checkEnchantMatch(currentEnchantVal, selectedTargetEnchants)

                    if isMatch then
                        if enchantStatusLabel and enchantStatusLabel.SetText then
                            enchantStatusLabel:SetText("Status: Stopped - Desired Enchant (" .. tostring(matchedName or "Target") .. ") Obtained!")
                        end
                        autoEnchantEnabled = false
                        if autoEnchantToggle and autoEnchantToggle.SetValue then
                            autoEnchantToggle:SetValue(false)
                        end
                    else
                        if enchantStatusLabel and enchantStatusLabel.SetText then
                            enchantStatusLabel:SetText("Status: Enchanting...")
                        end

                        local success, res1, res2 = rollEnchantForPet(selectedEnchantPetUid)
                        local rolledMatch, rolledName = false, nil
                        if success then
                            rolledMatch, rolledName = checkEnchantMatch(res1, selectedTargetEnchants)
                            if not rolledMatch and res2 then
                                rolledMatch, rolledName = checkEnchantMatch(res2, selectedTargetEnchants)
                            end
                        end

                        if not rolledMatch then
                            pcall(function()
                                local Stats = require(ReplicatedStorage.Library.Client.Stats)
                                local stats = Stats and Stats.Local()
                                local petData = stats and stats.Pets and stats.Pets[selectedEnchantPetUid]
                                if petData then
                                    local newEnchants = petData.Enchants or petData.enchants or petData.Enchant or petData.e
                                    rolledMatch, rolledName = checkEnchantMatch(newEnchants, selectedTargetEnchants)
                                end
                            end)
                        end

                        if rolledMatch then
                            if enchantStatusLabel and enchantStatusLabel.SetText then
                                enchantStatusLabel:SetText("Status: Stopped - Desired Enchant (" .. tostring(rolledName or "Target") .. ") Obtained!")
                            end
                            autoEnchantEnabled = false
                            if autoEnchantToggle and autoEnchantToggle.SetValue then
                                autoEnchantToggle:SetValue(false)
                            end
                        end
                    end
                end
            end
        else
            if enchantStatusLabel and enchantStatusLabel.SetText then
                enchantStatusLabel:SetText("Status: Idle (Auto Enchant Disabled)")
            end
        end
        task.wait(enchantDelay)
    end
end)

AutoEnchantSection:Divider({
    Text = "Automatic"
})

autoEnchantToggle = AutoEnchantSection:Toggle({
    Name = "Auto Enchant",
    Value = false,
    Flag = "Pets/AutoEnchant",
    Callback = function(State)
        autoEnchantEnabled = State
    end
})

AutoEnchantSection:Slider({
    Name = "Enchant Delay",
    Min = 0.1,
    Max = 10,
    Value = 1,
    Precise = 1,
    Unit = "s",
    Flag = "Pets/EnchantDelay",
    Callback = function(Value)
        enchantDelay = Value
    end
})

enchantStatusLabel = AutoEnchantSection:Label({
    Text = "Status: Idle (Auto Enchant Disabled)"
})

ManualEnchantSection:Divider({
    Text = "Selection"
})

local ddSelectEnchantPet = ManualEnchantSection:Dropdown({
    Name = "Select Pet",
    Value = getEnchantablePetOptions()[1] or "",
    List = getEnchantablePetOptions(),
    OnRefresh = function()
        return getEnchantablePetOptions()
    end,
    Flag = "Pets/SelectedEnchantPet",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local uid = petOptionToUid[selection] or string.match(selection, "^([^|%s]+)")
            if uid and uid ~= "" then
                selectedEnchantPetUid = uid
            end
        end
    end
})

ManualEnchantSection:Button({
    Name = "Refresh Pet List",
    Callback = function()
        if ddSelectEnchantPet and ddSelectEnchantPet.Refresh then
            ddSelectEnchantPet:Refresh(getEnchantablePetOptions())
        end
    end
})

local ddSelectTargetEnchants = ManualEnchantSection:Dropdown({
    Name = "Select Target Enchants",
    Mode = "Toggle",
    Value = {},
    List = getEnchantNameOptions(),
    OnRefresh = function()
        return getEnchantNameOptions()
    end,
    Flag = "Pets/SelectedTargetEnchants",
    Callback = function(SelectedTable)
        selectedTargetEnchants = {}
        if type(SelectedTable) == "table" then
            for _, item in ipairs(SelectedTable) do
                if type(item) == "string" then
                    selectedTargetEnchants[item] = true
                end
            end
            for k, v in pairs(SelectedTable) do
                if type(k) == "string" and v == true then
                    selectedTargetEnchants[k] = true
                end
            end
        elseif type(SelectedTable) == "string" and SelectedTable ~= "" then
            selectedTargetEnchants[SelectedTable] = true
        end
    end
})

ManualEnchantSection:Divider({
    Text = "Manual Actions"
})

ManualEnchantSection:Button({
    Name = "Enchant Once",
    Callback = function()
        if not selectedEnchantPetUid or selectedEnchantPetUid == "" then
            if enchantStatusLabel and enchantStatusLabel.SetText then
                enchantStatusLabel:SetText("Status: Error - Select a Pet First!")
            end
            return
        end
        local success, msg = rollEnchantForPet(selectedEnchantPetUid)
        if success then
            if enchantStatusLabel and enchantStatusLabel.SetText then
                enchantStatusLabel:SetText("Status: Rolled Enchant Successfully!")
            end
        else
            if enchantStatusLabel and enchantStatusLabel.SetText then
                enchantStatusLabel:SetText("Status: " .. tostring(msg or "Failed to Roll"))
            end
        end
        if ddSelectEnchantPet and ddSelectEnchantPet.Refresh then
            ddSelectEnchantPet:Refresh(getEnchantablePetOptions())
        end
    end
})

ManualEnchantSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestEnchantPetsMachine()
    end
})
end

local function buildWorldsTab(Window)
    if setthreadidentity then setthreadidentity(7) end

local WorldsTab = Window:Tab({ Name = "Worlds" })
local TeleportSubTab = WorldsTab:SubTab({ Name = "Teleport" })
local TeleportWorld1Section = TeleportSubTab:Section({ Name = "World 1 Islands", Side = "Left" })
local TeleportWorld2Section = TeleportSubTab:Section({ Name = "World 2 & Other", Side = "Right" })

local selectedTeleportIslandId = "Spawn"

local ddTeleportIsland = TeleportWorld1Section:Dropdown({
    Name = "Select Island",
    Value = islandOptions[1] or "Spawn",
    List = islandOptions,
    OnRefresh = function()
        return getIslandOptions()
    end,
    Flag = "Worlds/TeleportSelectedIsland",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local islandId = string.match(selection, "^([^|%s]+)")
            if islandId and islandId ~= "" then
                selectedTeleportIslandId = islandId
            end
        end
    end
})

TeleportWorld1Section:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddTeleportIsland and ddTeleportIsland.Refresh then
            ddTeleportIsland:Refresh(getIslandOptions())
        end
    end
})

TeleportWorld1Section:Button({
    Name = "Teleport To Selected",
    Callback = function()
        teleportToIsland(selectedTeleportIslandId)
    end
})

TeleportWorld1Section:Divider({
    Text = "World 1 Islands"
})

TeleportWorld2Section:Divider({
    Text = "World 2 & Other"
})

local sortedIslandsData = {}
pcall(function()
    local Directory = require(ReplicatedStorage.Library.Directory)
    if Directory and Directory.Islands then
        for id, data in pairs(Directory.Islands) do
            local worldId = data.World or "1"
            local worldNum = 1
            if Directory.Worlds and Directory.Worlds[worldId] then
                worldNum = tonumber(Directory.Worlds[worldId].WorldNumber) or 1
            end
            table.insert(sortedIslandsData, {
                id = id,
                num = tonumber(data.IslandNumber) or 999,
                worldNum = worldNum
            })
        end
        table.sort(sortedIslandsData, function(a, b)
            if a.worldNum ~= b.worldNum then return a.worldNum < b.worldNum end
            return a.num < b.num
        end)
    end
end)

if #sortedIslandsData == 0 then
    sortedIslandsData = {
        { id = "Spawn", num = 1, worldNum = 1 },
        { id = "Winter", num = 2, worldNum = 1 },
        { id = "Desert", num = 3, worldNum = 1 },
        { id = "Volcano", num = 4, worldNum = 1 },
        { id = "Beach", num = 5, worldNum = 1 },
        { id = "Forest", num = 6, worldNum = 1 },
        { id = "Hell", num = 7, worldNum = 1 },
        { id = "Heaven", num = 8, worldNum = 1 },
        { id = "Candy", num = 9, worldNum = 1 },
        { id = "Toy", num = 10, worldNum = 1 },
        { id = "Summer", num = 11, worldNum = 1 },
        { id = "Spaceship", num = 12, worldNum = 1 },
        { id = "Future", num = 13, worldNum = 1 },
        { id = "City", num = 14, worldNum = 1 },
        { id = "Atlantis", num = 15, worldNum = 1 }
    }
end

for _, isl in ipairs(sortedIslandsData) do
    local targetSection = isl.worldNum == 1 and TeleportWorld1Section or TeleportWorld2Section
    targetSection:Button({
        Name = isl.id,
        Callback = function()
            teleportToIsland(isl.id)
        end
    })
end
local EventWorldsSection = TeleportSubTab:Section({ Name = "Event Worlds", Side = "Right" })

EventWorldsSection:Divider({
    Text = "RNG Event"
})

EventWorldsSection:Button({
    Name = "TP to Spawn",
    Callback = function()
        teleportToRNGEventSpawn()
    end
})

EventWorldsSection:Button({
    Name = "TP to Void",
    Callback = function()
        teleportToRNGEventVoid()
    end
})

EventWorldsSection:Button({
    Name = "TP to Winter",
    Callback = function()
        teleportToRNGEventWinter()
    end
})

local BuyWorldsSubTab = WorldsTab:SubTab({ Name = "Buy Worlds" })
local BuyWorldsSection = BuyWorldsSubTab:Section({ Name = "Buy Worlds", Side = "Left" })

local autoBuyWorldsEnabled = false
local worldsBuyDelay = 1
local selectedWorldId = "Winter"

task.spawn(function()
    while isRunning do
        if autoBuyWorldsEnabled then
            buyNextAvailableWorld()
        end
        task.wait(worldsBuyDelay)
    end
end)

BuyWorldsSection:Divider({
    Text = "Automatic"
})

BuyWorldsSection:Toggle({
    Name = "Auto Buy Worlds",
    Value = false,
    Flag = "Worlds/AutoBuyWorlds",
    Callback = function(State)
        autoBuyWorldsEnabled = State
    end
})

BuyWorldsSection:Slider({
    Name = "Buy Delay",
    Min = 0.1,
    Max = 10,
    Value = 0.5,
    Precise = 2,
    Unit = "s",
    Flag = "Worlds/WorldsBuyDelay",
    Callback = function(Value)
        worldsBuyDelay = Value
    end
})

BuyWorldsSection:Button({
    Name = "Buy All Available Worlds",
    Callback = function()
        buyAvailableWorlds()
    end
})

BuyWorldsSection:Divider({
    Text = "Manual"
})

local ddSelectWorld = BuyWorldsSection:Dropdown({
    Name = "Select World",
    Value = islandOptions[1] or "Winter",
    List = islandOptions,
    OnRefresh = function()
        return getIslandOptions()
    end,
    Flag = "Worlds/SelectedWorld",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local islandId = string.match(selection, "^([^|%s]+)")
            if islandId and islandId ~= "" then
                selectedWorldId = islandId
            end
        end
    end
})

BuyWorldsSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectWorld and ddSelectWorld.Refresh then
            ddSelectWorld:Refresh(getIslandOptions())
        end
    end
})

BuyWorldsSection:Button({
    Name = "Buy Selected World",
    Callback = function()
        if selectedWorldId and selectedWorldId ~= "" then
            pcall(function()
                Remotes.Portals.PurchaseIsland(selectedWorldId)
            end)
        end
    end
})

local MerchantSubTab = WorldsTab:SubTab({ Name = "Merchant" })
local MerchantSection = MerchantSubTab:Section({ Name = "Merchant", Side = "Left" })

local autoBuyMerchantEnabled = false
local merchantBuyDelay = 1
local merchantOfferOptions = getMerchantOfferOptions()
local selectedMerchantItems = {}

task.spawn(function()
    while isRunning do
        if autoBuyMerchantEnabled then
            for itemKey, isSelected in pairs(selectedMerchantItems) do
                if isSelected and autoBuyMerchantEnabled and isRunning then
                    local actualKey = merchantOfferKeyMap[itemKey] or itemKey
                    if type(actualKey) == "string" and string.find(actualKey, "%(") then
                        actualKey = string.match(actualKey, "^([%w_]+)") or actualKey
                    end
                    local success, reason, remainingStock = buyMerchantOfferOnce(actualKey)
                    if success and remainingStock and remainingStock > 0 then
                        for _ = 1, math.min(remainingStock, 10) do
                            if not autoBuyMerchantEnabled or not isRunning then break end
                            task.wait(0.05)
                            local s, _, left = buyMerchantOfferOnce(actualKey)
                            if not s or (left and left <= 0) then break end
                        end
                    end
                    task.wait(0.05)
                end
            end
        end
        task.wait(merchantBuyDelay)
    end
end)

MerchantSection:Divider({
    Text = "Automatic"
})

MerchantSection:Toggle({
    Name = "Auto Buy Items",
    Value = false,
    Flag = "Worlds/AutoBuyMerchantItems",
    Callback = function(State)
        autoBuyMerchantEnabled = State
    end
})

MerchantSection:Slider({
    Name = "Buy Delay",
    Min = 0.1,
    Max = 10,
    Value = 0.5,
    Precise = 2,
    Unit = "s",
    Flag = "Worlds/MerchantBuyDelay",
    Callback = function(Value)
        merchantBuyDelay = Value
    end
})

local ddSelectMerchantItems = MerchantSection:Dropdown({
    Name = "Select Items",
    Value = {},
    List = merchantOfferOptions,
    Mode = "Toggle",
    Flag = "Worlds/SelectedMerchantItems",
    Callback = function(SelectedTable)
        selectedMerchantItems = {}
        if type(SelectedTable) == "table" then
            for _, item in ipairs(SelectedTable) do
                if type(item) == "string" then
                    selectedMerchantItems[item] = true
                end
            end
            for k, v in pairs(SelectedTable) do
                if type(k) == "string" and v == true then
                    selectedMerchantItems[k] = true
                end
            end
        end
    end
})
if ddSelectMerchantItems then
    ddSelectMerchantItems.OnRefresh = function() return getMerchantOfferOptions() end
end

MerchantSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectMerchantItems and ddSelectMerchantItems.Refresh then
            ddSelectMerchantItems:Refresh(getMerchantOfferOptions())
        end
    end
})

MerchantSection:Divider({
    Text = "Manual"
})

MerchantSection:Button({
    Name = "Buy Selected Once",
    Callback = function()
        for itemKey, isSelected in pairs(selectedMerchantItems) do
            if isSelected then
                local actualKey = merchantOfferKeyMap[itemKey] or itemKey
                if type(actualKey) == "string" and string.find(actualKey, "%(") then
                    actualKey = string.match(actualKey, "^([%w_]+)") or actualKey
                end
                buyMerchantOfferOnce(actualKey)
            end
        end
    end
})

MerchantSection:Divider({
    Text = "Teleport"
})

local merchantStatusLabel = MerchantSection:Label({
    Text = "Merchant: Checking..."
})

task.spawn(function()
    while isRunning do
        local state = getMerchantState()
        local world = getActiveMerchantWorld(state)
        local text = "Merchant: Not active"
        if world then
            text = string.format("Merchant: %s (%ds left)", world, math.floor(state.RemainingSeconds or 0))
        end
        if merchantStatusLabel and merchantStatusLabel.SetText then
            merchantStatusLabel:SetText(text)
        end
        task.wait(2)
    end
end)

MerchantSection:Button({
    Name = "TP to Active Merchant",
    Callback = function()
        teleportToMerchant()
    end
})

MerchantSection:Button({
    Name = "TP to Overworld Merchant",
    Callback = function()
        teleportToMerchant("Overworld")
    end
})

MerchantSection:Button({
    Name = "TP to Tech Merchant",
    Callback = function()
        teleportToMerchant("Tech")
    end
})

local CraftingSubTab = WorldsTab:SubTab({ Name = "Crafting" })
local CraftingSection = CraftingSubTab:Section({ Name = "Crafting", Side = "Left" })

local autoCraftEnabled = false
local craftRecipeDelay = 1
local autoClaimCraftsEnabled = false
local claimCraftsDelay = 1
local selectedCraftRecipeId = "RebirthsEnchantI"
local craftRecipeAmount = 1
local selectedMachineSlotIndex = 1
local recipeCostLabel = nil

task.spawn(function()
    while isRunning do
        if autoCraftEnabled then
            craftPotionRecipe(selectedCraftRecipeId, craftRecipeAmount)
        end
        task.wait(craftRecipeDelay)
    end
end)

task.spawn(function()
    while isRunning do
        if autoClaimCraftsEnabled then
            claimCompletedCrafts()
        end
        task.wait(claimCraftsDelay)
    end
end)

CraftingSection:Divider({
    Text = "Automatic"
})

CraftingSection:Toggle({
    Name = "Auto Craft Selected",
    Value = false,
    Flag = "Worlds/AutoCraftSelected",
    Callback = function(State)
        autoCraftEnabled = State
    end
})

CraftingSection:Slider({
    Name = "Craft Delay",
    Min = 0.5,
    Max = 10,
    Value = 1,
    Precise = 2,
    Unit = "s",
    Flag = "Worlds/CraftDelay",
    Callback = function(Value)
        craftRecipeDelay = Value
    end
})

CraftingSection:Toggle({
    Name = "Auto Claim Crafts",
    Value = false,
    Flag = "Worlds/AutoClaimCrafts",
    Callback = function(State)
        autoClaimCraftsEnabled = State
    end
})

CraftingSection:Slider({
    Name = "Claim Delay",
    Min = 0.5,
    Max = 10,
    Value = 1,
    Precise = 2,
    Unit = "s",
    Flag = "Worlds/ClaimCraftsDelay",
    Callback = function(Value)
        claimCraftsDelay = Value
    end
})

CraftingSection:Divider({
    Text = "Manual & Selection"
})

local ddSelectRecipe = CraftingSection:Dropdown({
    Name = "Select Recipe",
    Value = recipeOptions[1] or "RebirthsEnchantI",
    List = recipeOptions,
    OnRefresh = function()
        return getRecipeOptions()
    end,
    Flag = "Worlds/SelectedRecipe",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local recipeId = string.match(selection, "^([^|%s]+)")
            if recipeId and recipeId ~= "" then
                selectedCraftRecipeId = recipeId
                if recipeCostLabel and recipeCostLabel.SetText then
                    recipeCostLabel:SetText("Cost: " .. getRecipeCostString(recipeId))
                end
            end
        end
    end
})

CraftingSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectRecipe and ddSelectRecipe.Refresh then
            ddSelectRecipe:Refresh(getRecipeOptions())
        end
        if recipeCostLabel and recipeCostLabel.SetText then
            recipeCostLabel:SetText("Cost: " .. getRecipeCostString(selectedCraftRecipeId))
        end
    end
})

recipeCostLabel = CraftingSection:Label({
    Text = "Cost: " .. getRecipeCostString(selectedCraftRecipeId)
})

CraftingSection:Textbox({
    Name = "Craft Amount",
    Value = "1",
    Placeholder = "Amount to craft...",
    NumbersOnly = true,
    Flag = "Worlds/CraftAmount",
    Callback = function(Text)
        local num = tonumber(Text)
        if num and num > 0 then
            craftRecipeAmount = math.floor(num)
        end
    end
})

CraftingSection:Button({
    Name = "Craft Once",
    Callback = function()
        craftPotionRecipe(selectedCraftRecipeId, craftRecipeAmount)
    end
})

CraftingSection:Divider({
    Text = "Machine Slots & Claim"
})

local ddSelectMachineSlot = CraftingSection:Dropdown({
    Name = "Select Machine Slot",
    Value = machineSlotOptions[1] or "Slot 1 | Empty",
    List = machineSlotOptions,
    OnRefresh = function()
        return getMachineSlotsOptions()
    end,
    Flag = "Worlds/SelectedMachineSlot",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local slotNum = tonumber(string.match(selection, "^Slot%s*(%d+)"))
            if slotNum then
                selectedMachineSlotIndex = slotNum
            end
        end
    end
})

CraftingSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectMachineSlot and ddSelectMachineSlot.Refresh then
            ddSelectMachineSlot:Refresh(getMachineSlotsOptions())
        end
    end
})

CraftingSection:Button({
    Name = "Claim Selected Slot",
    Callback = function()
        claimCraftSlot(selectedMachineSlotIndex)
    end
})

CraftingSection:Button({
    Name = "Claim All Completed Crafts",
    Callback = function()
        claimCompletedCrafts()
    end
})

CraftingSection:Divider({
    Text = "Teleport"
})

CraftingSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestCraftingMachine()
    end
})

local PrestigeSubTab = WorldsTab:SubTab({ Name = "Prestige" })
local PrestigeSection = PrestigeSubTab:Section({ Name = "Prestige", Side = "Left" })

local prestigeInfo = getPrestigeData()
local prestigeButton = nil

local function updatePrestigeDisplay()
    prestigeInfo = getPrestigeData()
    if prestigeButton and prestigeButton.SetText then
        prestigeButton:SetText(string.format("Prestige #%d (%s Rebirths)", prestigeInfo.NextLevel, prestigeInfo.RequiredRebirthsStr))
    end
end

PrestigeSection:Divider({
    Text = "Prestige"
})

prestigeButton = PrestigeSection:Button({
    Name = string.format("Prestige #%d (%s Rebirths)", prestigeInfo.NextLevel, prestigeInfo.RequiredRebirthsStr),
    Callback = function()
        performPrestige()
        task.wait(1)
        updatePrestigeDisplay()
    end
})

PrestigeSection:Divider({
    Text = "Teleport"
})

PrestigeSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestPrestigeMachine()
    end
})

local ExtrasSubTab = WorldsTab:SubTab({ Name = "Extras" })
local ChestsSection = ExtrasSubTab:Section({ Name = "Chests", Side = "Left" })
local WorldUpgradesSection = ExtrasSubTab:Section({ Name = "World Upgrades", Side = "Right" })

local autoClaimMiniChestsEnabled = false
local miniChestsClaimDelay = 5

task.spawn(function()
    while isRunning do
        if autoClaimMiniChestsEnabled then
            claimMiniChests()
        end
        task.wait(miniChestsClaimDelay)
    end
end)

local autoClaimBigChestsEnabled = false
local bigChestsClaimDelay = 10

task.spawn(function()
    while isRunning do
        if autoClaimBigChestsEnabled then
            claimBigChests()
        end
        task.wait(bigChestsClaimDelay)
    end
end)

ChestsSection:Divider({
    Text = "Mini Chests"
})

ChestsSection:Toggle({
    Name = "Auto Claim Mini Chests",
    Value = false,
    Flag = "Worlds/AutoClaimMiniChests",
    Callback = function(State)
        autoClaimMiniChestsEnabled = State
    end
})

ChestsSection:Slider({
    Name = "Mini Chest Delay",
    Min = 1,
    Max = 30,
    Value = 5,
    Precise = 1,
    Unit = "s",
    Flag = "Worlds/MiniChestsClaimDelay",
    Callback = function(Value)
        miniChestsClaimDelay = Value
    end
})

ChestsSection:Button({
    Name = "Claim Mini Chests",
    Callback = function()
        claimMiniChests()
    end
})

ChestsSection:Divider({
    Text = "Big Chests"
})

ChestsSection:Toggle({
    Name = "Auto Claim Big Chests",
    Value = false,
    Flag = "Worlds/AutoClaimBigChests",
    Callback = function(State)
        autoClaimBigChestsEnabled = State
    end
})

ChestsSection:Slider({
    Name = "Big Chest Delay",
    Min = 1,
    Max = 30,
    Value = 10,
    Precise = 1,
    Unit = "s",
    Flag = "Worlds/BigChestsClaimDelay",
    Callback = function(Value)
        bigChestsClaimDelay = Value
    end
})

ChestsSection:Button({
    Name = "Claim Big Chests",
    Callback = function()
        claimBigChests()
    end
})

local autoBuyWorldUpgradesEnabled = false
local worldUpgradesDelay = 5
local selectedWorldUpgradeId = "AutoClick"

task.spawn(function()
    while isRunning do
        if autoBuyWorldUpgradesEnabled then
            buyAvailableWorldUpgrades()
        end
        task.wait(worldUpgradesDelay)
    end
end)

WorldUpgradesSection:Divider({
    Text = "Automatic"
})

WorldUpgradesSection:Toggle({
    Name = "Auto Buy Upgrades",
    Value = false,
    Flag = "Worlds/AutoBuyWorldUpgrades",
    Callback = function(State)
        autoBuyWorldUpgradesEnabled = State
    end
})

WorldUpgradesSection:Slider({
    Name = "Upgrade Delay",
    Min = 1,
    Max = 30,
    Value = 5,
    Precise = 1,
    Unit = "s",
    Flag = "Worlds/WorldUpgradesDelay",
    Callback = function(Value)
        worldUpgradesDelay = Value
    end
})

WorldUpgradesSection:Button({
    Name = "Buy All Available Upgrades",
    Callback = function()
        buyAvailableWorldUpgrades()
    end
})

WorldUpgradesSection:Divider({
    Text = "Manual"
})

local ddSelectWorldUpgrade = WorldUpgradesSection:Dropdown({
    Name = "Select Upgrade",
    Value = worldUpgradeOptions[1] or "AutoClick",
    List = worldUpgradeOptions,
    OnRefresh = function()
        return getWorldUpgradeOptions()
    end,
    Flag = "Worlds/SelectedWorldUpgrade",
    Callback = function(Selected)
        local selection = type(Selected) == "table" and Selected[1] or Selected
        if type(selection) == "string" then
            local upgradeId = string.match(selection, "^([^|%s]+)")
            if upgradeId and upgradeId ~= "" then
                selectedWorldUpgradeId = upgradeId
            end
        end
    end
})

WorldUpgradesSection:Button({
    Name = "Refresh Dropdown",
    Callback = function()
        if ddSelectWorldUpgrade and ddSelectWorldUpgrade.Refresh then
            ddSelectWorldUpgrade:Refresh(getWorldUpgradeOptions())
        end
    end
})

WorldUpgradesSection:Button({
    Name = "Buy Upgrade",
    Callback = function()
        if selectedWorldUpgradeId and selectedWorldUpgradeId ~= "" then
            pcall(function()
                Remotes.MiniUpgrades.Purchase(selectedWorldUpgradeId)
            end)
        end
    end
})
end

local function buildMiscTab(Window)
    if setthreadidentity then setthreadidentity(7) end

local MiscTab = Window:Tab({ Name = "Misc" })
local ClaimableSubTab = MiscTab:SubTab({ Name = "Claimable" })
local QuestSection = ClaimableSubTab:Section({ Name = "Quests", Side = "Left" })

local autoClaimQuestsEnabled = false
local questClaimDelay = 1

task.spawn(function()
    while isRunning do
        if autoClaimQuestsEnabled then
            claimCompletedQuests()
        end
        task.wait(questClaimDelay)
    end
end)

QuestSection:Divider({
    Text = "Automatic"
})

QuestSection:Toggle({
    Name = "Auto Claim Quests",
    Value = false,
    Flag = "Misc/AutoClaimQuests",
    Callback = function(State)
        autoClaimQuestsEnabled = State
    end
})

QuestSection:Slider({
    Name = "Claim Delay",
    Min = 0.5,
    Max = 20,
    Value = 1,
    Precise = 2,
    Unit = "s",
    Flag = "Misc/QuestClaimDelay",
    Callback = function(Value)
        questClaimDelay = Value
    end
})

QuestSection:Divider({
    Text = "Manual"
})

QuestSection:Button({
    Name = "Claim Quests Once",
    Callback = function()
        claimCompletedQuests()
    end
})

local MilestonesSection = ClaimableSubTab:Section({ Name = "Milestones", Side = "Right" })

local autoClaimMilestonesEnabled = false
local milestonesClaimDelay = 1

task.spawn(function()
    while isRunning do
        if autoClaimMilestonesEnabled then
            claimCompletedMilestones()
        end
        task.wait(milestonesClaimDelay)
    end
end)

MilestonesSection:Divider({
    Text = "Automatic"
})

MilestonesSection:Toggle({
    Name = "Auto Claim Milestones",
    Value = false,
    Flag = "Misc/AutoClaimMilestones",
    Callback = function(State)
        autoClaimMilestonesEnabled = State
    end
})

MilestonesSection:Slider({
    Name = "Claim Delay",
    Min = 0.5,
    Max = 20,
    Value = 1,
    Precise = 2,
    Unit = "s",
    Flag = "Misc/MilestonesClaimDelay",
    Callback = function(Value)
        milestonesClaimDelay = Value
    end
})

MilestonesSection:Divider({
    Text = "Manual"
})

MilestonesSection:Button({
    Name = "Claim Milestones Once",
    Callback = function()
        claimCompletedMilestones()
    end
})

local FreeGiftsSection = ClaimableSubTab:Section({ Name = "Free Gifts", Side = "Left" })

local autoClaimFreeGiftsEnabled = false
local freeGiftsClaimDelay = 1

task.spawn(function()
    while isRunning do
        if autoClaimFreeGiftsEnabled then
            claimAvailableFreeGifts()
        end
        task.wait(freeGiftsClaimDelay)
    end
end)

FreeGiftsSection:Divider({
    Text = "Automatic"
})

FreeGiftsSection:Toggle({
    Name = "Auto Claim Free Gifts",
    Value = false,
    Flag = "Misc/AutoClaimFreeGifts",
    Callback = function(State)
        autoClaimFreeGiftsEnabled = State
    end
})

FreeGiftsSection:Slider({
    Name = "Claim Delay",
    Min = 0.5,
    Max = 20,
    Value = 1,
    Precise = 2,
    Unit = "s",
    Flag = "Misc/FreeGiftsClaimDelay",
    Callback = function(Value)
        freeGiftsClaimDelay = Value
    end
})

FreeGiftsSection:Divider({
    Text = "Manual"
})

FreeGiftsSection:Button({
    Name = "Claim Free Gifts Once",
    Callback = function()
        claimAvailableFreeGifts()
    end
})

FreeGiftsSection:Divider({
    Text = "Teleport"
})

FreeGiftsSection:Button({
    Name = "Teleport To Machine",
    Callback = function()
        teleportToNearestFreeGiftsMachine()
    end
})

local SecretQuestSection = ClaimableSubTab:Section({ Name = "??? Quest", Side = "Right" })

SecretQuestSection:Divider({
    Text = "Manual"
})

SecretQuestSection:Button({
    Name = "Claim all 10 Feathers",
    Callback = function()
        claimAllFeathers()
    end
})
end

local function buildEventRNGFarmingSubTab(EventRNGTab)
    local FarmingSubTab = EventRNGTab:SubTab({ Name = "Farming" })
    local RollSection = FarmingSubTab:Section({ Name = "Roll", Side = "Left" })
    local DicesSection = FarmingSubTab:Section({ Name = "Use Dices", Side = "Right" })

    local autoRollEnabled = false
    local rollDelay = 0.1

    task.spawn(function()
        while isRunning do
            if autoRollEnabled then
                local success, waitTime = rollRNGEventOnce()
                if waitTime and waitTime > 0 then
                    task.wait(math.max(rollDelay, waitTime))
                else
                    task.wait(rollDelay)
                end
            else
                task.wait(0.2)
            end
        end
    end)

    RollSection:Divider({
        Text = "Automatic"
    })

    RollSection:Toggle({
        Name = "Auto Roll",
        Value = false,
        Flag = "EventRNG/AutoRoll",
        Callback = function(State)
            autoRollEnabled = State
        end
    })

    RollSection:Slider({
        Name = "Roll Delay",
        Min = 0.01,
        Max = 10,
        Value = 0.1,
        Precise = 2,
        Unit = "s",
        Flag = "EventRNG/RollDelay",
        Callback = function(Value)
            rollDelay = Value
        end
    })

    RollSection:Divider({
        Text = "Manual"
    })

    RollSection:Button({
        Name = "Roll Once",
        Callback = function()
            rollRNGEventOnce()
        end
    })

    local autoUseDicesEnabled = false
    local onlyOnEventEnabled = false
    local useDicesDelay = 1
    local diceOptions = getDiceOptions()
    local eventOptions = getServerEventOptions()
    local selectedDices = {}
    local selectedEvents = {}

    task.spawn(function()
        while isRunning do
            if autoUseDicesEnabled then
                local shouldRun = true
                if onlyOnEventEnabled then
                    shouldRun = isAnySelectedEventActive(selectedEvents)
                end
                if shouldRun then
                    for diceKey, isSelected in pairs(selectedDices) do
                        if isSelected and autoUseDicesEnabled and isRunning then
                            local diceId = string.match(diceKey, "^([^|%s]+)") or diceKey
                            if getDiceCount(diceId) > 0 then
                                useDiceOnce(diceId)
                            end
                        end
                    end
                end
            end
            task.wait(useDicesDelay)
        end
    end)

    DicesSection:Divider({
        Text = "Automatic"
    })

    DicesSection:Toggle({
        Name = "Auto Use",
        Value = false,
        Flag = "EventRNG/AutoUseDices",
        Callback = function(State)
            autoUseDicesEnabled = State
        end
    })

    DicesSection:Toggle({
        Name = "Only on Event",
        Value = false,
        Flag = "EventRNG/OnlyOnEvent",
        Callback = function(State)
            onlyOnEventEnabled = State
        end
    })

    DicesSection:Slider({
        Name = "Use Delay",
        Min = 0.1,
        Max = 10,
        Value = 1,
        Precise = 1,
        Unit = "s",
        Flag = "EventRNG/UseDicesDelay",
        Callback = function(Value)
            useDicesDelay = Value
        end
    })

    local ddSelectDices = DicesSection:Dropdown({
        Name = "Select Dices",
        Value = {},
        List = diceOptions,
        Mode = "Toggle",
        Flag = "EventRNG/SelectedDices",
        Callback = function(SelectedTable)
            table.clear(selectedDices)
            if type(SelectedTable) == "table" then
                for _, item in ipairs(SelectedTable) do
                    if type(item) == "string" then
                        selectedDices[item] = true
                    end
                end
                for k, v in pairs(SelectedTable) do
                    if type(k) == "string" and v == true then
                        selectedDices[k] = true
                    end
                end
            end
        end
    })

    DicesSection:Button({
        Name = "Refresh Dropdown",
        Callback = function()
            if ddSelectDices and ddSelectDices.Refresh then
                ddSelectDices:Refresh(getDiceOptions())
            end
        end
    })

    local ddSelectEvents = DicesSection:Dropdown({
        Name = "Select Events",
        Value = {},
        List = eventOptions,
        Mode = "Toggle",
        Flag = "EventRNG/SelectedEvents",
        Callback = function(SelectedTable)
            table.clear(selectedEvents)
            if type(SelectedTable) == "table" then
                for _, item in ipairs(SelectedTable) do
                    if type(item) == "string" then
                        selectedEvents[item] = true
                    end
                end
                for k, v in pairs(SelectedTable) do
                    if type(k) == "string" and v == true then
                        selectedEvents[k] = true
                    end
                end
            end
        end
    })

    DicesSection:Divider({
        Text = "Manual"
    })

    DicesSection:Button({
        Name = "Use Selected Dices Once",
        Callback = function()
            for diceKey, isSelected in pairs(selectedDices) do
                if isSelected then
                    local diceId = string.match(diceKey, "^([^|%s]+)") or diceKey
                    useDiceOnce(diceId)
                end
            end
        end
    })

    local RNGRebirthSection = FarmingSubTab:Section({ Name = "RNG Rebirth", Side = "Left" })

    local autoRNGRebirthEnabled = false
    local rngRebirthDelay = 1

    task.spawn(function()
        while isRunning do
            if autoRNGRebirthEnabled then
                rngRebirthOnce()
            end
            task.wait(rngRebirthDelay)
        end
    end)

    RNGRebirthSection:Divider({
        Text = "Automatic"
    })

    RNGRebirthSection:Toggle({
        Name = "Auto RNG Rebirth",
        Value = false,
        Flag = "EventRNG/AutoRNGRebirth",
        Callback = function(State)
            autoRNGRebirthEnabled = State
        end
    })

    RNGRebirthSection:Slider({
        Name = "RNG Rebirth Delay",
        Min = 0.1,
        Max = 10,
        Value = 1,
        Precise = 1,
        Unit = "s",
        Flag = "EventRNG/RNGRebirthDelay",
        Callback = function(Value)
            rngRebirthDelay = Value
        end
    })

    local rngRebirthCountLabel = RNGRebirthSection:Label({
        Text = string.format("RNG Rebirths: %s", tostring(getCurrentRNGRebirths()))
    })

    task.spawn(function()
        while isRunning do
            if rngRebirthCountLabel and rngRebirthCountLabel.SetText then
                rngRebirthCountLabel:SetText(string.format("RNG Rebirths: %s", tostring(getCurrentRNGRebirths())))
            end
            task.wait(1)
        end
    end)

    RNGRebirthSection:Divider({
        Text = "Manual"
    })

    RNGRebirthSection:Button({
        Name = "Rebirth Once",
        Callback = function()
            rngRebirthOnce()
        end
    })

    RNGRebirthSection:Button({
        Name = "TP to Machine",
        Callback = function()
            teleportToRNGRebirthMachine()
        end
    })

    local BreakableZoneTPSection = FarmingSubTab:Section({ Name = "Auto Breakable Zone TP", Side = "Right" })

    local function getZoneCFrame(islandName)
        local success, part = pcall(function()
            return workspace._THINGS.Minigames.ServerOwned.RNGEvent.Islands[islandName].Interact.BreakableZones["1"]
        end)
        if not success or not part then return nil end
        if part:IsA("BasePart") then
            return part.CFrame
        end
        local ok, cf = pcall(function()
            return part:GetPivot()
        end)
        if ok then return cf end
        return nil
    end

    local function startAutoZoneTP(islandName, worldSequence, isEnabledGetter)
        task.spawn(function()
            local hasRequestedWorldTP = false
            local hasTeleported = false
            while isRunning do
                if isEnabledGetter() then
                    if not hasRequestedWorldTP then
                        for _, worldId in ipairs(worldSequence) do
                            teleportToRNGIsland(worldId)
                            task.wait(2)
                        end
                        hasRequestedWorldTP = true
                    end

                    local char = LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    local targetCf = getZoneCFrame(islandName)
                    if hrp and targetCf then
                        if not hasTeleported then
                            pcall(function() hrp.CFrame = targetCf end)
                            hasTeleported = true
                        else
                            local dist = (hrp.Position - targetCf.Position).Magnitude
                            if dist > 10 then
                                pcall(function() hrp.CFrame = targetCf end)
                            end
                        end
                    end
                else
                    hasRequestedWorldTP = false
                    hasTeleported = false
                end
                task.wait(0.5)
            end
        end)
    end

    local autoSpawnZoneTPEnabled = false
    local autoWinterZoneTPEnabled = false

    startAutoZoneTP("RNGSpawn", { "RNGSpawn" }, function() return autoSpawnZoneTPEnabled end)
    startAutoZoneTP("RNGWinter", { "RNGSpawn", "RNGWinter" }, function() return autoWinterZoneTPEnabled end)

    BreakableZoneTPSection:Toggle({
        Name = "Auto Spawn Zone TP",
        Value = false,
        Flag = "EventRNG/AutoSpawnZoneTP",
        Callback = function(State)
            autoSpawnZoneTPEnabled = State
        end
    })

    BreakableZoneTPSection:Toggle({
        Name = "Auto Winter Zone TP",
        Value = false,
        Flag = "EventRNG/AutoWinterZoneTP",
        Callback = function(State)
            autoWinterZoneTPEnabled = State
        end
    })
end

local function buildEventRNGSkillTreeSubTab(EventRNGTab)
    local SkillTreeSubTab = EventRNGTab:SubTab({ Name = "Skill Tree" })
    local SkillTreeSection = SkillTreeSubTab:Section({ Name = "Skill Tree", Side = "Left" })

    local autoBuyRNGSkillTreeEnabled = false
    local rngSkillTreeDelay = 1
    local rngSkillOptions = getRNGSkillTreeOptions()
    local selectedRNGSkillTreeUpgradeId = "RNGFasterRolls"

    task.spawn(function()
        while isRunning do
            if autoBuyRNGSkillTreeEnabled then
                buyAvailableRNGSkillTreeUpgrades()
            end
            task.wait(rngSkillTreeDelay)
        end
    end)

    SkillTreeSection:Divider({
        Text = "Automatic"
    })

    SkillTreeSection:Toggle({
        Name = "Auto Buy Skills",
        Value = false,
        Flag = "EventRNG/AutoBuySkillTree",
        Callback = function(State)
            autoBuyRNGSkillTreeEnabled = State
        end
    })

    SkillTreeSection:Slider({
        Name = "Skill Tree Delay",
        Min = 0.1,
        Max = 10,
        Value = 1,
        Precise = 1,
        Unit = "s",
        Flag = "EventRNG/SkillTreeDelay",
        Callback = function(Value)
            rngSkillTreeDelay = Value
        end
    })

    SkillTreeSection:Divider({
        Text = "Manual"
    })

    local ddSelectRNGSkill = SkillTreeSection:Dropdown({
        Name = "Select Skill",
        Value = rngSkillOptions[1] or "RNGFasterRolls",
        List = rngSkillOptions,
        OnRefresh = function()
            return getRNGSkillTreeOptions()
        end,
        Flag = "EventRNG/SelectedSkill",
        Callback = function(Selected)
            local selection = type(Selected) == "table" and Selected[1] or Selected
            if type(selection) == "string" then
                local skillId = string.match(selection, "^([^|%s]+)")
                if skillId and skillId ~= "" then
                    selectedRNGSkillTreeUpgradeId = skillId
                end
            end
        end
    })

    SkillTreeSection:Button({
        Name = "Refresh Dropdown",
        Callback = function()
            if ddSelectRNGSkill and ddSelectRNGSkill.Refresh then
                ddSelectRNGSkill:Refresh(getRNGSkillTreeOptions())
            end
        end
    })

    SkillTreeSection:Button({
        Name = "Buy Selected Skill",
        Callback = function()
            if selectedRNGSkillTreeUpgradeId and selectedRNGSkillTreeUpgradeId ~= "" then
                purchaseRNGSkillTreeUpgrade(selectedRNGSkillTreeUpgradeId)
            end
        end
    })
end

local function buildEventRNGUpgradesSubTab(EventRNGTab)
    local UpgradesShopSubTab = EventRNGTab:SubTab({ Name = "Upgrades/Shop" })
    local UpgradesSection = UpgradesShopSubTab:Section({ Name = "Upgrades", Side = "Left" })
    local ShopSection = UpgradesShopSubTab:Section({ Name = "Shop", Side = "Right" })

    local autoUpgradeEnabled = false
    local upgradeDelay = 1
    local rngUpgradeOptions = getRNGUpgradeOptions()
    local selectedRNGUpgrades = {
        ["Breakable Health & Pixel Coins"] = true,
        ["Luck Upgrade"] = true,
        ["Pixel Coins Multiplier"] = true
    }

    task.spawn(function()
        while isRunning do
            if autoUpgradeEnabled then
                for upgradeName, isSelected in pairs(selectedRNGUpgrades) do
                    if isSelected and autoUpgradeEnabled and isRunning then
                        local actualId = rngUpgradeIdMap[upgradeName] or upgradeName
                        local count = getAffordableRNGUpgradeCount(actualId)
                        if count > 0 then
                            buyRNGUpgradeOnce(actualId, count)
                            task.wait(0.05)
                        end
                    end
                end
            end
            task.wait(upgradeDelay)
        end
    end)

    UpgradesSection:Divider({
        Text = "Automatic"
    })

    UpgradesSection:Toggle({
        Name = "Auto Upgrade",
        Value = false,
        Flag = "EventRNG/AutoUpgrade",
        Callback = function(State)
            autoUpgradeEnabled = State
        end
    })

    UpgradesSection:Slider({
        Name = "Upgrade Delay",
        Min = 0.01,
        Max = 20,
        Value = 0.1,
        Precise = 2,
        Unit = "s",
        Flag = "EventRNG/UpgradeDelay",
        Callback = function(Value)
            upgradeDelay = Value
        end
    })

    local ddSelectUpgrades = UpgradesSection:Dropdown({
        Name = "Select Upgrades",
        Value = rngUpgradeOptions,
        List = rngUpgradeOptions,
        Mode = "Toggle",
        Flag = "EventRNG/SelectedUpgrades",
        Callback = function(SelectedTable)
            selectedRNGUpgrades = {}
            if type(SelectedTable) == "table" then
                for _, item in ipairs(SelectedTable) do
                    if type(item) == "string" then
                        selectedRNGUpgrades[item] = true
                    end
                end
                for k, v in pairs(SelectedTable) do
                    if type(k) == "string" and v == true then
                        selectedRNGUpgrades[k] = true
                    end
                end
            end
        end
    })
    if ddSelectUpgrades then
        ddSelectUpgrades.OnRefresh = function() return getRNGUpgradeOptions() end
    end

    UpgradesSection:Button({
        Name = "Refresh Dropdown",
        Callback = function()
            if ddSelectUpgrades and ddSelectUpgrades.Refresh then
                ddSelectUpgrades:Refresh(getRNGUpgradeOptions())
            end
        end
    })

    UpgradesSection:Divider({
        Text = "Manual"
    })

    UpgradesSection:Button({
        Name = "Buy Upgrade Once",
        Callback = function()
            for upgradeName, isSelected in pairs(selectedRNGUpgrades) do
                if isSelected then
                    local actualId = rngUpgradeIdMap[upgradeName] or upgradeName
                    local count = getAffordableRNGUpgradeCount(actualId)
                    if count > 0 then
                        buyRNGUpgradeOnce(actualId, count)
                    else
                        buyRNGUpgradeOnce(actualId, 1)
                    end
                end
            end
        end
    })

    local autoBuyShopEnabled = false
    local buyShopDelay = 1
    local merchantOffers = getMerchantOfferOptions()
    local selectedShopItems = {}

    task.spawn(function()
        while isRunning do
            if autoBuyShopEnabled then
                for itemKey, isSelected in pairs(selectedShopItems) do
                    if isSelected and autoBuyShopEnabled and isRunning then
                        local actualKey = merchantOfferKeyMap[itemKey] or itemKey
                        if type(actualKey) == "string" and string.find(actualKey, "%(") then
                            actualKey = string.match(actualKey, "^([%w_]+)") or actualKey
                        end
                        local success, reason, remainingStock = buyMerchantOfferOnce(actualKey)
                        if success and remainingStock and remainingStock > 0 then
                            for _ = 1, math.min(remainingStock, 10) do
                                if not autoBuyShopEnabled or not isRunning then break end
                                task.wait(0.05)
                                local s, _, left = buyMerchantOfferOnce(actualKey)
                                if not s or (left and left <= 0) then break end
                            end
                        end
                        task.wait(0.05)
                    end
                end
            end
            task.wait(buyShopDelay)
        end
    end)

    ShopSection:Divider({
        Text = "Automatic"
    })

    ShopSection:Toggle({
        Name = "Auto Buy",
        Value = false,
        Flag = "EventRNG/AutoBuy",
        Callback = function(State)
            autoBuyShopEnabled = State
        end
    })

    ShopSection:Slider({
        Name = "Buy Delay",
        Min = 0.01,
        Max = 20,
        Value = 1,
        Precise = 2,
        Unit = "s",
        Flag = "EventRNG/BuyDelay",
        Callback = function(Value)
            buyShopDelay = Value
        end
    })

    local ddSelectShop = ShopSection:Dropdown({
        Name = "Select Items",
        Value = {},
        List = merchantOffers,
        Mode = "Toggle",
        Flag = "EventRNG/SelectedShopItems",
        Callback = function(SelectedTable)
            selectedShopItems = {}
            if type(SelectedTable) == "table" then
                for _, item in ipairs(SelectedTable) do
                    if type(item) == "string" then
                        selectedShopItems[item] = true
                    end
                end
                for k, v in pairs(SelectedTable) do
                    if type(k) == "string" and v == true then
                        selectedShopItems[k] = true
                    end
                end
            end
        end
    })
    if ddSelectShop then
        ddSelectShop.OnRefresh = function() return getMerchantOfferOptions() end
    end

    ShopSection:Button({
        Name = "Refresh Dropdown",
        Callback = function()
            if ddSelectShop and ddSelectShop.Refresh then
                ddSelectShop:Refresh(getMerchantOfferOptions())
            end
        end
    })

    ShopSection:Divider({
        Text = "Manual"
    })

    ShopSection:Button({
        Name = "Buy Once",
        Callback = function()
            for itemKey, isSelected in pairs(selectedShopItems) do
                if isSelected then
                    local actualKey = merchantOfferKeyMap[itemKey] or itemKey
                    if type(actualKey) == "string" and string.find(actualKey, "%(") then
                        actualKey = string.match(actualKey, "^([%w_]+)") or actualKey
                    end
                    buyMerchantOfferOnce(actualKey)
                end
            end
        end
    })
end

local function buildEventRNGCraftingSubTab(EventRNGTab)
    local CraftingSubTab = EventRNGTab:SubTab({ Name = "Crafting" })
    local CraftingSection = CraftingSubTab:Section({ Name = "Crafting", Side = "Left" })

    local autoCraftEnabled = false
    local craftDelay = 1
    local craftOptions = getEventCraftOptions()
    local selectedCrafts = {}

    task.spawn(function()
        while isRunning do
            if autoCraftEnabled then
                for craftKey, isSelected in pairs(selectedCrafts) do
                    if isSelected and autoCraftEnabled and isRunning then
                        local entry = eventCraftMap[craftKey]
                        local cat, idx
                        if entry then
                            cat = entry.Category
                            idx = entry.Index
                        else
                            local parsedCat, parsedIdx = string.match(craftKey, "^([%w_]+)_(%d+)")
                            cat = parsedCat or "Dices"
                            idx = tonumber(parsedIdx) or 1
                        end
                        craftEventRecipeOnce(cat, idx)
                    end
                end
            end
            task.wait(craftDelay)
        end
    end)

    CraftingSection:Divider({
        Text = "Automatic"
    })

    CraftingSection:Toggle({
        Name = "Auto Craft",
        Value = false,
        Flag = "EventRNG/AutoCraft",
        Callback = function(State)
            autoCraftEnabled = State
        end
    })

    CraftingSection:Slider({
        Name = "Craft Delay",
        Min = 0.1,
        Max = 10,
        Value = 1,
        Precise = 1,
        Unit = "s",
        Flag = "EventRNG/CraftDelay",
        Callback = function(Value)
            craftDelay = Value
        end
    })

    local ddSelectCrafts = CraftingSection:Dropdown({
        Name = "Select Crafts",
        Value = {},
        List = craftOptions,
        Mode = "Toggle",
        Flag = "EventRNG/SelectedCrafts",
        Callback = function(SelectedTable)
            table.clear(selectedCrafts)
            if type(SelectedTable) == "table" then
                for _, item in ipairs(SelectedTable) do
                    if type(item) == "string" then
                        selectedCrafts[item] = true
                    end
                end
                for k, v in pairs(SelectedTable) do
                    if type(k) == "string" and v == true then
                        selectedCrafts[k] = true
                    end
                end
            end
        end
    })
    if ddSelectCrafts then
        ddSelectCrafts.OnRefresh = function()
            return getEventCraftOptions()
        end
    end

    CraftingSection:Button({
        Name = "Refresh Dropdown",
        Callback = function()
            if ddSelectCrafts and ddSelectCrafts.Refresh then
                ddSelectCrafts:Refresh(getEventCraftOptions())
            end
        end
    })

    CraftingSection:Divider({
        Text = "Manual"
    })

    CraftingSection:Button({
        Name = "Craft Selected Once",
        Callback = function()
            for craftKey, isSelected in pairs(selectedCrafts) do
                if isSelected then
                    local entry = eventCraftMap[craftKey]
                    local cat, idx
                    if entry then
                        cat = entry.Category
                        idx = entry.Index
                    else
                        local parsedCat, parsedIdx = string.match(craftKey, "^([%w_]+)_(%d+)")
                        cat = parsedCat or "Dices"
                        idx = tonumber(parsedIdx) or 1
                    end
                    craftEventRecipeOnce(cat, idx)
                end
            end
        end
    })
end

local function buildEventRNGPetsSubTab(EventRNGTab)
    local PetsSubTab = EventRNGTab:SubTab({ Name = "Pets" })
    local EquipSection = PetsSubTab:Section({ Name = "Equip Best", Side = "Left" })

    local autoEquipBestEventEnabled = false
    local equipBestEventDelay = 2

    task.spawn(function()
        while isRunning do
            if autoEquipBestEventEnabled then
                equipBestEventPets()
            end
            task.wait(equipBestEventDelay)
        end
    end)

    EquipSection:Divider({
        Text = "Automatic"
    })

    EquipSection:Toggle({
        Name = "Auto Equip Best",
        Value = false,
        Flag = "EventRNG/AutoEquipBest",
        Callback = function(State)
            autoEquipBestEventEnabled = State
        end
    })

    EquipSection:Slider({
        Name = "Equip Delay",
        Min = 0.1,
        Max = 20,
        Value = 2,
        Precise = 1,
        Unit = "s",
        Flag = "EventRNG/EquipDelay",
        Callback = function(Value)
            equipBestEventDelay = Value
        end
    })

    EquipSection:Divider({
        Text = "Manual"
    })

    EquipSection:Button({
        Name = "Equip Best Once",
        Callback = function()
            equipBestEventPets()
        end
    })
end

local function buildEventRNGTab(Window)
    if setthreadidentity then setthreadidentity(7) end

    local EventRNGTab = Window:Tab({ Name = "Event (RNG)" })
    buildEventRNGFarmingSubTab(EventRNGTab)
    buildEventRNGSkillTreeSubTab(EventRNGTab)
    buildEventRNGUpgradesSubTab(EventRNGTab)
    buildEventRNGCraftingSubTab(EventRNGTab)
    buildEventRNGPetsSubTab(EventRNGTab)
end

local function getHttpRequestFunction()
    return syn and syn.request or http_request or request
end

local function sendDiscordWebhook(url, embed)
    if type(url) ~= "string" or url == "" then return end
    local requestFn = getHttpRequestFunction()
    if not requestFn then return end

    pcall(function()
        requestFn({
            Url = url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({ embeds = { embed } })
        })
    end)
end

local function getAssetIdFromPetDef(petDef)
    if type(petDef) ~= "table" then return nil end
    local raw = petDef.Icon or petDef.Image or petDef.Thumbnail or petDef.AssetId or petDef.ImageId
    if type(raw) == "number" then return raw end
    if type(raw) == "string" then
        local id = string.match(raw, "%d+")
        if id then return tonumber(id) end
    end
    return nil
end

local function getPetThumbnailUrl(petDef)
    local assetId = getAssetIdFromPetDef(petDef)
    if not assetId then return nil end
    return string.format("https://www.roblox.com/asset-thumbnail/image?assetId=%d&width=420&height=420&format=png", assetId)
end

local function getAllPetRarityOptions()
    local rarities = {}
    local seen = {}
    pcall(function()
        local Directory = require(ReplicatedStorage.Library.Directory)
        if Directory and Directory.Pets then
            for _, petDef in pairs(Directory.Pets) do
                local rarity = type(petDef) == "table" and petDef.Rarity
                if type(rarity) == "string" and rarity ~= "" and not seen[rarity] then
                    seen[rarity] = true
                    table.insert(rarities, rarity)
                end
            end
        end
    end)
    table.sort(rarities)
    return rarities
end

local function getAccountName()
    return LocalPlayer.DisplayName or LocalPlayer.Name
end

local function getTotalHatchesStat(stats)
    if type(stats) ~= "table" then return "N/A" end
    local direct = stats.TotalHatches or stats.Hatches or stats.EggsHatched or stats.TotalEggsHatched
    if type(direct) == "number" then return tostring(direct) end
    if type(stats.Stats) == "table" then
        local nested = stats.Stats.TotalHatches or stats.Stats.Hatches or stats.Stats.EggsHatched
        if type(nested) == "number" then return tostring(nested) end
    end
    return "N/A"
end

local function buildWebhooksTab(Window)
    if setthreadidentity then setthreadidentity(7) end

    local WebhooksTab = Window:Tab({ Name = "Webhooks" })

    local PetsWebhookSubTab = WebhooksTab:SubTab({ Name = "Pets" })
    local PetsWebhookSettingsSection = PetsWebhookSubTab:Section({ Name = "Settings & Filter", Side = "Left" })
    local PetsWebhookAddedSection = PetsWebhookSubTab:Section({ Name = "Added Pets", Side = "Right" })

    local petWebhookEnabled = false
    local petWebhookUrl = ""
    local petWebhookRarities = {}
    local petWebhookNameInput = ""
    local petWebhookNames = {}
    local petWebhookNameButtons = {}

    local function isRaritySelected(rarity)
        return rarity ~= nil and petWebhookRarities[rarity] == true
    end

    local function isPetNameSelected(petName)
        if type(petName) ~= "string" then return false end
        local lower = string.lower(petName)
        for _, addedName in ipairs(petWebhookNames) do
            if string.lower(addedName) == lower then
                return true
            end
        end
        return false
    end

    local function removeAddedPetName(petName)
        for index, addedName in ipairs(petWebhookNames) do
            if addedName == petName then
                table.remove(petWebhookNames, index)
                break
            end
        end
        local button = petWebhookNameButtons[petName]
        if button then
            petWebhookNameButtons[petName] = nil
            if button.Instance then
                button.Instance:Destroy()
            end
        end
    end

    local function addPetNameButton(petName)
        local button = PetsWebhookAddedSection:Button({
            Name = petName .. " (Click to delete)",
            Callback = function()
                removeAddedPetName(petName)
            end
        })
        petWebhookNameButtons[petName] = button
    end

    local function addPetName(petName)
        if type(petName) ~= "string" then return end
        petName = string.gsub(petName, "^%s+", "")
        petName = string.gsub(petName, "%s+$", "")
        if petName == "" or isPetNameSelected(petName) then return end
        table.insert(petWebhookNames, petName)
        addPetNameButton(petName)
    end

    PetsWebhookSettingsSection:Toggle({
        Name = "Activate Webhooks",
        Value = false,
        Flag = "Webhooks/Pets/Enabled",
        Callback = function(State)
            petWebhookEnabled = State
        end
    })

    PetsWebhookSettingsSection:Textbox({
        Name = "Webhook URL",
        Value = "",
        Placeholder = "https://discord.com/api/webhooks/...",
        Flag = "Webhooks/Pets/URL",
        Callback = function(Text)
            petWebhookUrl = Text or ""
        end
    })

    PetsWebhookSettingsSection:Dropdown({
        Name = "Rarities",
        Mode = "Toggle",
        Value = {},
        List = getAllPetRarityOptions(),
        Flag = "Webhooks/Pets/Rarities",
        Callback = function(SelectedTable)
            petWebhookRarities = {}
            if type(SelectedTable) == "table" then
                for _, item in ipairs(SelectedTable) do
                    if type(item) == "string" then
                        petWebhookRarities[item] = true
                    end
                end
                for key, value in pairs(SelectedTable) do
                    if type(key) == "string" and value == true then
                        petWebhookRarities[key] = true
                    end
                end
            elseif type(SelectedTable) == "string" and SelectedTable ~= "" then
                petWebhookRarities[SelectedTable] = true
            end
        end
    })

    PetsWebhookSettingsSection:Textbox({
        Name = "Pet Name",
        Value = "",
        Placeholder = "Enter pet name",
        AutoClear = true,
        Flag = "Webhooks/Pets/NameInput",
        Callback = function(Text)
            petWebhookNameInput = Text or ""
        end
    })

    PetsWebhookSettingsSection:Button({
        Name = "Add Pet",
        Callback = function()
            addPetName(petWebhookNameInput)
            petWebhookNameInput = ""
        end
    })

    local knownPetUuids = {}
    local firstPetScan = true

    task.spawn(function()
        while isRunning do
            if petWebhookEnabled then
                pcall(function()
                    local Stats = require(ReplicatedStorage.Library.Client.Stats)
                    local Directory = require(ReplicatedStorage.Library.Directory)
                    local stats = Stats and Stats.Local()
                    if stats and stats.Pets then
                        for uuid, pet in pairs(stats.Pets) do
                            if not knownPetUuids[uuid] then
                                knownPetUuids[uuid] = true
                                if not firstPetScan then
                                    local petDef = Directory.Pets and Directory.Pets[pet.id]
                                    local petName = (petDef and petDef.Name) or tostring(pet.id or "Pet")
                                    local rarity = (petDef and petDef.Rarity) or "Unknown"
                                    if isPetNameSelected(petName) or isRaritySelected(rarity) then
                                        sendDiscordWebhook(petWebhookUrl, {
                                            title = petName,
                                            color = 3447003,
                                            thumbnail = getPetThumbnailUrl(petDef) and { url = getPetThumbnailUrl(petDef) } or nil,
                                            fields = {
                                                { name = "Rarity", value = rarity, inline = true },
                                                { name = "Account", value = getAccountName(), inline = true },
                                                { name = "Total Hatches", value = getTotalHatchesStat(stats), inline = true }
                                            }
                                        })
                                    end
                                end
                            end
                        end
                        firstPetScan = false
                    end
                end)
            end
            task.wait(1)
        end
    end)

    local ServerEventsWebhookSubTab = WebhooksTab:SubTab({ Name = "Server Events" })
    local ServerEventsWebhookSettingsSection = ServerEventsWebhookSubTab:Section({ Name = "Settings & Filter", Side = "Left" })

    local serverEventWebhookEnabled = false
    local serverEventWebhookUrl = ""
    local serverEventWebhookSelected = {}
    local serverEventActiveState = {}

    ServerEventsWebhookSettingsSection:Toggle({
        Name = "Activate Webhooks",
        Value = false,
        Flag = "Webhooks/ServerEvents/Enabled",
        Callback = function(State)
            serverEventWebhookEnabled = State
        end
    })

    ServerEventsWebhookSettingsSection:Textbox({
        Name = "Webhook URL",
        Value = "",
        Placeholder = "https://discord.com/api/webhooks/...",
        Flag = "Webhooks/ServerEvents/URL",
        Callback = function(Text)
            serverEventWebhookUrl = Text or ""
        end
    })

    ServerEventsWebhookSettingsSection:Dropdown({
        Name = "Server Events",
        Mode = "Toggle",
        Value = {},
        List = getServerEventOptions(),
        Flag = "Webhooks/ServerEvents/Events",
        Callback = function(SelectedTable)
            serverEventWebhookSelected = {}
            if type(SelectedTable) == "table" then
                for _, item in ipairs(SelectedTable) do
                    if type(item) == "string" then
                        serverEventWebhookSelected[item] = true
                    end
                end
                for key, value in pairs(SelectedTable) do
                    if type(key) == "string" and value == true then
                        serverEventWebhookSelected[key] = true
                    end
                end
            elseif type(SelectedTable) == "string" and SelectedTable ~= "" then
                serverEventWebhookSelected[SelectedTable] = true
            end
        end
    })

    task.spawn(function()
        while isRunning do
            if serverEventWebhookEnabled then
                pcall(function()
                    local EventFrontend = require(ReplicatedStorage.Library.Client.EventFrontend)
                    if EventFrontend and type(EventFrontend.IsActive) == "function" then
                        for eventKey in pairs(serverEventWebhookSelected) do
                            local eventId = string.match(eventKey, "^([^|%s]+)") or eventKey
                            local eventTitle = string.match(eventKey, "|%s*(.+)$") or eventKey
                            local isActive = EventFrontend.IsActive(eventId) == true
                            if isActive and not serverEventActiveState[eventId] then
                                sendDiscordWebhook(serverEventWebhookUrl, {
                                    title = "Server Event: " .. eventTitle,
                                    description = eventTitle .. " is now active!",
                                    color = 15105570,
                                    fields = {
                                        { name = "Account", value = getAccountName(), inline = true }
                                    }
                                })
                            end
                            serverEventActiveState[eventId] = isActive
                        end
                    end
                end)
            end
            task.wait(2)
        end
    end)
end

buildMainTab(Window)
buildEggsTab(Window)
buildRaidTab(Window)
buildUpgradesTab(Window)
buildPetsTab(Window)
buildWorldsTab(Window)
buildEventRNGTab(Window)
buildMiscTab(Window)
buildWebhooksTab(Window)

task.spawn(function()
    for _ = 1, 120 do
        local settingsTab = Library.Tabs and Library.Tabs["UI Settings"]
        if settingsTab and settingsTab.Button then
            settingsTab.Button.LayoutOrder = 9999
            return
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    for _ = 1, 40 do
        if Library.SaveManager then
            pcall(function()
                Library.SaveManager:LoadAutoloadConfig()
            end)
            return
        end
        task.wait(0.5)
    end
end)
