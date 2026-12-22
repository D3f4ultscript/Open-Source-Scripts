local Bracket = loadstring(game:HttpGet("https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/Custom_Obsidian_UI.lua"))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")

local equipSkin
local claimDailyReward
local buySeashellChest
local openSummerCrate
local applyClientSkinOverride

local antiCheatConn = nil
local function disableAntiCheat(character)
    if not character then return end
    if antiCheatConn then
        pcall(function() antiCheatConn:Disconnect() end)
        antiCheatConn = nil
    end
    local ac = character:FindFirstChild("AntiCheat") or character:FindFirstChild("Anticheat") or character:FindFirstChild("AC")
    if ac then
        pcall(function() ac.Disabled = true end)
        pcall(function() ac:Destroy() end)
    end

    antiCheatConn = character.ChildAdded:Connect(function(child)
        if string.find(string.lower(child.Name), "anticheat") then
            pcall(function() child.Disabled = true end)
            pcall(function() child:Destroy() end)
        end
    end)
end

if LocalPlayer.Character then
    task.spawn(disableAntiCheat, LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(disableAntiCheat)

local ZapReliable = ReplicatedStorage:FindFirstChild("ZAP") and ReplicatedStorage.ZAP:FindFirstChild("ZAP_RELIABLE")
local ZapClient = nil
local function getZapClient()
    if ZapClient then return ZapClient end
    pcall(function()
        local rf = ReplicatedStorage
        if rf:FindFirstChild("client") and rf.client:FindFirstChild("zap") then
            ZapClient = require(rf.client.zap)
        elseif rf:FindFirstChild("zap") then
            ZapClient = require(rf.zap)
        elseif rf:FindFirstChild("ZAP") and rf.ZAP:FindFirstChild("zap") then
            ZapClient = require(rf.ZAP.zap)
        end
    end)
    return ZapClient
end
ZapClient = getZapClient()

local KillAuraSettings = {
    Enabled = false,
    Keybind = Enum.KeyCode.Unknown,
    TargetMode = "Closest to Cursor",
    HitPartMode = "HumanoidRootPart",
    Range = 500,
    MaxTargets = 5,
    AttackDelay = 0.05,
    WallCheck = false,
    AliveCheck = true,
    IgnoreTeam = true,
    BurstMultiplier = 3,
    FOVRadius = 150,
    FOVColor = Color3.fromRGB(255, 255, 255)
}

local SilentAimSettings = {
    Enabled = false,
    Keybind = Enum.KeyCode.Unknown,
    TargetPart = "Head",
    Hitchance = 100,
    FOVRadius = 200,
    MaxDistance = 2000,
    ShowFOV = true,
    FOVColor = Color3.fromRGB(0, 170, 255),
    ShowTracers = false,
    TracerColor = Color3.fromRGB(255, 0, 0),
    WallCheck = false,
    AliveCheck = true,
    IgnoreTeam = true
}

local ESP_Settings = {
    Enabled = false,
    Box = false,
    BoxType = "Corner Box",
    BoxFill = false,
    BoxFillTransparency = 0.5,
    BoxColor = Color3.fromRGB(255, 255, 255),
    BoxFillColor = Color3.fromRGB(255, 255, 255),
    Skeleton = false,
    SkeletonJoints = true,
    SkeletonThickness = 1,
    SkeletonColor = Color3.fromRGB(255, 255, 255),
    HeadCircle = false,
    HeadMarkerMode = "Circle",
    HeadMarkerRadius = 3,
    HeadMarkerColor = Color3.fromRGB(255, 255, 255),
    Tracer = false,
    TracerOrigin = "Bottom",
    TracerThickness = 1,
    TracerColor = Color3.fromRGB(255, 255, 255),
    HealthBar = false,
    HealthBarPosition = "Left",
    HealthText = false,
    Name = false,
    Distance = false,
    Team = false,
    Tool = false,
    TextColor = Color3.fromRGB(255, 255, 255),
    TextSize = 13,
    OffScreenArrows = false,
    OffScreenRadius = 200,
    OffScreenSize = 12,
    OffScreenColor = Color3.fromRGB(255, 255, 255),
    Chams = false,
    ChamsVisibleOnly = false,
    ChamsFillTransparency = 0.5,
    ChamsOutlineTransparency = 0,
    ChamsFillColor = Color3.fromRGB(255, 0, 100),
    ChamsOutlineColor = Color3.fromRGB(255, 255, 255),
    MaxDistance = 2000,
    Teamcheck = false,
    IgnoreFriends = false,
    IgnoreDead = true,
    WallColor = true,
    TeamColors = false,
    Rainbow = false,
    VisibleColor = Color3.fromRGB(0, 255, 120),
    InvisibleColor = Color3.fromRGB(255, 50, 50)
}

local EventSettings = {
    AutoClaimDailySeashells = false,
    DailyClaimDelay = 5,
    DailyDayIndex = 5,
    AutoBuySeashellChest = false,
    BuyChestDelay = 1,
    AutoOpenSummerCrate = false,
    OpenCrateDelay = 1
}

local SkinSettings = {
    SelectedSkin = "revolver_tropical",
    AutoEquipOnRespawn = true,
    AutoSwitchAll = false,
    AutoSwitchAllDelay = 1
}

local AFKSettings = {
    Enabled = false,
    Keybind = Enum.KeyCode.Unknown,
    MovementMode = "Teleport",
    TweenSpeed = 100,
    DistanceBehind = 5,
    HeightOffset = 0,
    TargetSelection = "Random Alive",
    AutoSwitchOnDeath = true,
    IgnoreTeam = false,
    LockPosition = true,
    Noclip = true,
    AntiAFK = true,
    CurrentTarget = nil
}

local AutomationSettings = {
    AutoRespawn = false,
    AutoDeploy = false,
    RespawnDelay = 0.5,
    DeployDelay = 0.5
}

local SkeletonConnections = {
    { "Head", "UpperTorso" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" },
    { "LeftUpperArm", "LeftLowerArm" },
    { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" },
    { "RightUpperArm", "RightLowerArm" },
    { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" },
    { "LeftUpperLeg", "LeftLowerLeg" },
    { "LeftLowerLeg", "LeftFoot" },
    { "RightUpperLeg", "RightLowerLeg" },
    { "RightLowerLeg", "RightFoot" }
}

local SkeletonJointParts = {
    "Head", "UpperTorso", "LowerTorso",
    "LeftUpperArm", "LeftLowerArm", "LeftHand",
    "RightUpperArm", "RightLowerArm", "RightHand",
    "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
    "RightUpperLeg", "RightLowerLeg", "RightFoot"
}

local KillAuraFOVCircleOk, KillAuraFOVCircleObj = pcall(function() return Drawing.new("Circle") end)
local KillAuraFOVCircle = KillAuraFOVCircleOk and KillAuraFOVCircleObj or nil
if KillAuraFOVCircle then
    KillAuraFOVCircle.Thickness = 1.5
    KillAuraFOVCircle.NumSides = 64
    KillAuraFOVCircle.Filled = false
    KillAuraFOVCircle.Visible = false
end

local SilentAimFOVCircleOk, SilentAimFOVCircleObj = pcall(function() return Drawing.new("Circle") end)
local SilentAimFOVCircle = SilentAimFOVCircleOk and SilentAimFOVCircleObj or nil
if SilentAimFOVCircle then
    SilentAimFOVCircle.Thickness = 1.5
    SilentAimFOVCircle.NumSides = 64
    SilentAimFOVCircle.Filled = false
    SilentAimFOVCircle.Visible = false
end

local SilentAimTracerLineOk, SilentAimTracerLineObj = pcall(function() return Drawing.new("Line") end)
local SilentAimTracerLine = SilentAimTracerLineOk and SilentAimTracerLineObj or nil
if SilentAimTracerLine then
    SilentAimTracerLine.Thickness = 1.5
    SilentAimTracerLine.Visible = false
end

local function clearSilentAimTracers()
    if SilentAimTracerLine then
        SilentAimTracerLine.Visible = false
    end
end

local function getRoot(character)
    return character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso"))
end

local function getHumanoid(character)
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function isDead(character)
    if not character or not character.Parent or not character:IsDescendantOf(Workspace) then return true end
    local hum = getHumanoid(character)
    if not hum or hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then return true end

    local inRound = character:GetAttribute("InRound")
    if inRound == false or inRound == "false" or inRound == "False" or inRound == "0" then
        return true
    end

    local player = Players:GetPlayerFromCharacter(character)
    if player then
        local pInRound = player:GetAttribute("InRound")
        if pInRound == false or pInRound == "false" or pInRound == "False" or pInRound == "0" then
            return true
        end
    end

    return false
end

local function isKnockedDown(character)
    if not character then return true end
    local hum = getHumanoid(character)
    if hum and (hum.PlatformStand or hum:GetState() == Enum.HumanoidStateType.Physics or hum:GetState() == Enum.HumanoidStateType.Ragdoll) then
        return true
    end
    return false
end

local function isSameTeam(player)
    if not player or player == LocalPlayer then return true end
    if LocalPlayer.Team and player.Team and LocalPlayer.Team == player.Team then return true end
    if LocalPlayer.TeamColor and player.TeamColor and LocalPlayer.TeamColor == player.TeamColor then return true end
    return false
end

local function isVisibleToLocal(targetCharacter, customPos)
    if not targetCharacter or not targetCharacter.Parent then return false end
    local cam = Workspace.CurrentCamera
    if not cam then return false end
    local localChar = LocalPlayer.Character
    if not localChar then return false end

    local targetPos = customPos or (getRoot(targetCharacter) and getRoot(targetCharacter).Position)
    if not targetPos then return false end

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = { localChar }
    rayParams.IgnoreWater = true

    local rayResult = Workspace:Raycast(cam.CFrame.Position, targetPos - cam.CFrame.Position, rayParams)
    if not rayResult or rayResult.Instance:IsDescendantOf(targetCharacter) then
        return true
    end
    return false
end

local function getDistanceToCursor(worldPos)
    local camera = Workspace.CurrentCamera
    if not camera then return math.huge end
    local vp, onScreen = camera:WorldToViewportPoint(worldPos)
    if not onScreen then return math.huge end

    local mousePos = UserInputService:GetMouseLocation()
    local screenPos = Vector2.new(vp.X, vp.Y)
    return (screenPos - mousePos).Magnitude
end

local function getRainbowColor()
    local t = os.clock() * 0.8
    return Color3.fromHSV(t % 1, 0.8, 1)
end

local function getESPColor(player, character, isVis)
    if ESP_Settings.Rainbow then
        return getRainbowColor()
    end
    if ESP_Settings.WallColor then
        return isVis and ESP_Settings.VisibleColor or ESP_Settings.InvisibleColor
    end
    if ESP_Settings.TeamColors and player and player.Team then
        return player.Team.TeamColor.Color
    end
    return ESP_Settings.VisibleColor
end

local function getToolName(character, player)
    if not character then return "" end
    local tool = character:FindFirstChildOfClass("Tool")
    if not tool and player and player:FindFirstChild("Backpack") then
        tool = player.Backpack:FindFirstChildOfClass("Tool")
    end
    return tool and tool.Name or ""
end

local function isLocalPlayerReady()
    local char = LocalPlayer.Character
    if not char or not char.Parent or not char:IsDescendantOf(Workspace) then return false end
    local root = getRoot(char)
    if not root or not root.Parent then return false end
    local hum = getHumanoid(char)
    if not hum or hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then return false end
    return true
end

local AFKStatusLabel = nil
local AFKTargetLabel = nil

LocalPlayer.Idled:Connect(function()
    if AFKSettings.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

local function getValidAFKCandidates()
    local candidates = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and not isDead(p.Character) then
            if not (AFKSettings.IgnoreTeam and isSameTeam(p)) then
                table.insert(candidates, p)
            end
        end
    end
    return candidates
end

local function pickNextAFKTarget()
    local candidates = getValidAFKCandidates()
    if #candidates == 0 then
        AFKSettings.CurrentTarget = nil
        if AFKTargetLabel then
            AFKTargetLabel:SetText("Target: None")
        end
        return nil
    end

    local selected = nil
    if AFKSettings.TargetSelection == "Random Alive" then
        selected = candidates[math.random(1, #candidates)]
    elseif AFKSettings.TargetSelection == "Closest" then
        local myChar = LocalPlayer.Character
        local myRoot = getRoot(myChar)
        local minDist = math.huge
        for _, p in ipairs(candidates) do
            local pRoot = getRoot(p.Character)
            if pRoot and myRoot then
                local d = (pRoot.Position - myRoot.Position).Magnitude
                if d < minDist then
                    minDist = d
                    selected = p
                end
            end
        end
        if not selected then selected = candidates[1] end
    elseif AFKSettings.TargetSelection == "Lowest Health" then
        local minHp = math.huge
        for _, p in ipairs(candidates) do
            local hum = getHumanoid(p.Character)
            if hum and hum.Health < minHp then
                minHp = hum.Health
                selected = p
            end
        end
        if not selected then selected = candidates[1] end
    else
        selected = candidates[1]
    end

    AFKSettings.CurrentTarget = selected
    if AFKTargetLabel and selected then
        AFKTargetLabel:SetText("Target: " .. selected.Name)
    end
    return selected
end

local function validateOrGetAFKTarget()
    if AFKSettings.CurrentTarget then
        local p = AFKSettings.CurrentTarget
        if p and p.Parent == Players and p.Character and not isDead(p.Character) then
            if not (AFKSettings.IgnoreTeam and isSameTeam(p)) then
                return p
            end
        end
    end

    if AFKSettings.AutoSwitchOnDeath or not AFKSettings.CurrentTarget then
        return pickNextAFKTarget()
    end

    return nil
end

local function updateAFKMovement(dt)
    if not AFKSettings.Enabled or not isLocalPlayerReady() or isDead(LocalPlayer.Character) then return end

    local targetPlayer = validateOrGetAFKTarget()
    if not targetPlayer or not targetPlayer.Character then
        if AFKTargetLabel then AFKTargetLabel:SetText("Target: None") end
        return
    end

    local targetRoot = getRoot(targetPlayer.Character)
    local myChar = LocalPlayer.Character
    local myRoot = getRoot(myChar)
    if not targetRoot or not myRoot then return end

    if AFKSettings.Noclip then
        for _, part in ipairs(myChar:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end

    local targetCF = targetRoot.CFrame
    local desiredCFrame = targetCF * CFrame.new(0, AFKSettings.HeightOffset, AFKSettings.DistanceBehind)

    if AFKSettings.MovementMode == "Teleport" then
        myRoot.CFrame = desiredCFrame
        if AFKSettings.LockPosition then
            pcall(function()
                myRoot.AssemblyLinearVelocity = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    elseif AFKSettings.MovementMode == "Tween" then
        local dist = (desiredCFrame.Position - myRoot.Position).Magnitude
        if dist > 0.3 then
            local speed = AFKSettings.TweenSpeed or 100
            local lerpFactor = math.clamp((dt or 0.016) * (speed / 10), 0.05, 1)
            myRoot.CFrame = myRoot.CFrame:Lerp(desiredCFrame, lerpFactor)
        else
            myRoot.CFrame = desiredCFrame
        end

        if AFKSettings.LockPosition then
            pcall(function()
                myRoot.AssemblyLinearVelocity = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end
end

local lastRespawnTrigger = 0
local lastDeployTrigger = 0

local function triggerRespawn()
    local now = os.clock()
    if now - lastRespawnTrigger < (AutomationSettings.RespawnDelay or 0.3) then return end
    lastRespawnTrigger = now

    pcall(function()
        local zap = getZapClient()
        if zap then
            if zap.request_respawn and type(zap.request_respawn.fire) == "function" then
                pcall(function() zap.request_respawn.fire() end)
            end
            if zap.request_deploy and type(zap.request_deploy.fire) == "function" then
                pcall(function() zap.request_deploy.fire() end)
            end
        end

        if not ZapReliable then
            ZapReliable = ReplicatedStorage:FindFirstChild("ZAP") and ReplicatedStorage.ZAP:FindFirstChild("ZAP_RELIABLE")
        end
        if ZapReliable then
            local b16 = buffer.create(1)
            buffer.writeu8(b16, 0, 16)
            pcall(function() ZapReliable:FireServer(b16, {}) end)

            local b14 = buffer.create(1)
            buffer.writeu8(b14, 0, 14)
            pcall(function() ZapReliable:FireServer(b14, {}) end)
        end

        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if playerGui then
            for _, btn in ipairs(playerGui:GetDescendants()) do
                if btn:IsA("GuiButton") and btn.Visible then
                    local nameLower = string.lower(btn.Name)
                    local textLower = (btn:IsA("TextButton") or btn:IsA("TextLabel")) and string.lower(btn.Text) or ""
                    if string.find(nameLower, "respawn") or string.find(nameLower, "deploy") or string.find(nameLower, "spawn") or string.find(nameLower, "play") or
                       string.find(textLower, "respawn") or string.find(textLower, "deploy") or string.find(textLower, "spawn") or string.find(textLower, "play") then
                        if firesignal then
                            pcall(function() firesignal(btn.MouseButton1Click) end)
                            pcall(function() firesignal(btn.Activated) end)
                        end
                    end
                end
            end
        end
    end)
end

local function triggerDeploy()
    local now = os.clock()
    if now - lastDeployTrigger < (AutomationSettings.DeployDelay or 0.5) then return end
    lastDeployTrigger = now

    pcall(function()
        local zap = getZapClient()
        if zap and zap.request_deploy and type(zap.request_deploy.fire) == "function" then
            pcall(function() zap.request_deploy.fire() end)
        end

        if not ZapReliable then
            ZapReliable = ReplicatedStorage:FindFirstChild("ZAP") and ReplicatedStorage.ZAP:FindFirstChild("ZAP_RELIABLE")
        end
        if ZapReliable then
            local b14 = buffer.create(1)
            buffer.writeu8(b14, 0, 14)
            pcall(function() ZapReliable:FireServer(b14, {}) end)
        end

        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if playerGui then
            for _, btn in ipairs(playerGui:GetDescendants()) do
                if btn:IsA("GuiButton") and btn.Visible then
                    local nameLower = string.lower(btn.Name)
                    local textLower = (btn:IsA("TextButton") or btn:IsA("TextLabel")) and string.lower(btn.Text) or ""
                    if string.find(nameLower, "deploy") or string.find(nameLower, "spawn") or string.find(nameLower, "play") or
                       string.find(textLower, "deploy") or string.find(textLower, "spawn") or string.find(textLower, "play") then
                        if firesignal then
                            pcall(function() firesignal(btn.MouseButton1Click) end)
                            pcall(function() firesignal(btn.Activated) end)
                        end
                    end
                end
            end
        end
    end)
end

local function updateAutomationLoop()
    if not (AutomationSettings.AutoRespawn or AutomationSettings.AutoDeploy) then
        return
    end
    local char = LocalPlayer.Character
    local deadOrNotInRound = false

    if not char or not char.Parent or not char:IsDescendantOf(Workspace) then
        deadOrNotInRound = true
    else
        local hum = getHumanoid(char)
        if not hum or hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then
            deadOrNotInRound = true
        end

        local charInRound = char:GetAttribute("InRound")
        if charInRound == false or charInRound == "false" or charInRound == "False" or charInRound == "0" then
            deadOrNotInRound = true
        end

        local pInRound = LocalPlayer:GetAttribute("InRound")
        if pInRound == false or pInRound == "false" or pInRound == "False" or pInRound == "0" then
            deadOrNotInRound = true
        end
    end

    if deadOrNotInRound then
        if AutomationSettings.AutoRespawn then
            triggerRespawn()
        end
        if AutomationSettings.AutoDeploy then
            triggerDeploy()
        end
    end
end

local cachedWorkspaceNPCs = {}
local lastNPCScan = 0
local function getWorkspaceNPCs()
    local now = os.clock()
    if now - lastNPCScan < 0.2 then
        return cachedWorkspaceNPCs
    end
    lastNPCScan = now
    local npcs = {}
    local botsFolder = Workspace:FindFirstChild("bots") or Workspace:FindFirstChild("Bots")
    if botsFolder then
        for _, botModel in ipairs(botsFolder:GetChildren()) do
            if botModel:IsA("Model") and botModel ~= LocalPlayer.Character then
                table.insert(npcs, botModel)
            end
        end
    end
    for _, child in ipairs(Workspace:GetChildren()) do
        if child:IsA("Model") and child ~= LocalPlayer.Character and child.Name ~= LocalPlayer.Name and not Players:GetPlayerFromCharacter(child) and child.Name ~= "bots" and child.Name ~= "Bots" then
            if child:FindFirstChildOfClass("Humanoid") then
                table.insert(npcs, child)
            end
        end
    end
    cachedWorkspaceNPCs = npcs
    return npcs
end

local function ValidateKillAuraEntity(model, isBot)
    if not model or not model:IsA("Model") then return false end

    local myChar = LocalPlayer.Character
    if model == myChar or model == Workspace:FindFirstChild(LocalPlayer.Name) then return false end
    local targetPlayer = Players:GetPlayerFromCharacter(model)
    if targetPlayer and targetPlayer == LocalPlayer then return false end
    if KillAuraSettings.IgnoreTeam and targetPlayer and isSameTeam(targetPlayer) then return false end

    local humanoid = getHumanoid(model)
    local root = getRoot(model)
    if not humanoid or not root then return false end

    if KillAuraSettings.AliveCheck and isDead(model) then return false end

    local myRoot = getRoot(myChar)
    if not myRoot then return false end

    local dist = (root.Position - myRoot.Position).Magnitude
    if dist > KillAuraSettings.Range then return false end

    if KillAuraSettings.WallCheck and not isVisibleToLocal(model, root.Position) then
        return false
    end

    local cursorDist = getDistanceToCursor(root.Position)
    if KillAuraSettings.TargetMode == "Only FOV" and cursorDist > KillAuraSettings.FOVRadius then
        return false
    end

    return true, dist, humanoid.Health, root, cursorDist
end

local function GetKillAuraTargets()
    if not isLocalPlayerReady() then return {} end
    local candidates = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character ~= LocalPlayer.Character then
            local valid, dist, hp, root, cursorDist = ValidateKillAuraEntity(player.Character, false)
            if valid then
                table.insert(candidates, { Model = player.Character, Player = player, IsBot = false, Distance = dist, Health = hp, Root = root, CursorDist = cursorDist })
            end
        end
    end

    for _, botModel in ipairs(getWorkspaceNPCs()) do
        local valid, dist, hp, root, cursorDist = ValidateKillAuraEntity(botModel, true)
        if valid then
            table.insert(candidates, { Model = botModel, Player = nil, IsBot = true, Distance = dist, Health = hp, Root = root, CursorDist = cursorDist })
        end
    end

    if KillAuraSettings.TargetMode == "Closest to Cursor" or KillAuraSettings.TargetMode == "Only FOV" then
        table.sort(candidates, function(a, b) return a.CursorDist < b.CursorDist end)
    elseif KillAuraSettings.TargetMode == "Closest Distance" then
        table.sort(candidates, function(a, b) return a.Distance < b.Distance end)
    elseif KillAuraSettings.TargetMode == "Lowest Health" then
        table.sort(candidates, function(a, b) return a.Health < b.Health end)
    elseif KillAuraSettings.TargetMode == "Highest Health" then
        table.sort(candidates, function(a, b) return a.Health > b.Health end)
    elseif KillAuraSettings.TargetMode == "Random" then
        for i = #candidates, 2, -1 do
            local j = math.random(i)
            candidates[i], candidates[j] = candidates[j], candidates[i]
        end
    end

    local finalTargets = {}
    local maxT = math.clamp(KillAuraSettings.MaxTargets or 5, 1, 5)
    for i = 1, math.min(#candidates, maxT) do
        table.insert(finalTargets, candidates[i])
    end
    return finalTargets
end

local function InstantDamageTarget(targetData, customHitPart)
    local myChar = LocalPlayer.Character
    local myRoot = getRoot(myChar)
    if not myRoot then return end

    local targetModel = targetData.Model
    if not targetModel or targetModel == myChar or targetModel.Name == LocalPlayer.Name then return end

    local targetPlayer = targetData.Player or Players:GetPlayerFromCharacter(targetModel)
    if targetPlayer and targetPlayer == LocalPlayer then return end

    local isBot = (targetPlayer == nil)

    local camera = Workspace.CurrentCamera
    local originPos = camera and camera.CFrame.Position or (myChar:FindFirstChild("Head") and myChar.Head.Position) or myRoot.Position
    local partName = customHitPart or KillAuraSettings.HitPartMode
    local targetPart = (partName ~= "Random" and targetModel:FindFirstChild(partName)) or targetModel:FindFirstChild("Head") or getRoot(targetModel)
    if not targetPart then return end

    local hitPos = targetPart.Position
    local diff = hitPos - originPos
    local dirVector = diff.Magnitude > 0 and diff.Unit or Vector3.new(0, 1, 0)

    local isHeadshot = (partName == "Head") or (math.random() > 0.3)
    local isAirborne = false
    if myChar and myChar:FindFirstChildOfClass("Humanoid") then
        local state = myChar:FindFirstChildOfClass("Humanoid"):GetState()
        if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall then
            isAirborne = true
        end
    end

    local zapFired = false
    if ZapClient then
        if isBot then
            if ZapClient.shoot_dummy and ZapClient.shoot_dummy.fire then
                local ok = pcall(function()
                    ZapClient.shoot_dummy.fire({
                        dummy = targetModel,
                        is_headshot = isHeadshot,
                        origin = originPos,
                        direction = dirVector,
                        is_airborne = isAirborne
                    })
                end)
                if ok then zapFired = true end
            end
        else
            if targetPlayer and ZapClient.shoot and ZapClient.shoot.fire then
                local ok = pcall(function()
                    ZapClient.shoot.fire({
                        target = targetPlayer,
                        is_headshot = isHeadshot,
                        origin = originPos,
                        direction = dirVector,
                        is_airborne = isAirborne
                    })
                end)
                if ok then zapFired = true end
            end
        end
    end

    if zapFired then return end

    if not ZapReliable then
        ZapReliable = ReplicatedStorage:FindFirstChild("ZAP") and ReplicatedStorage.ZAP:FindFirstChild("ZAP_RELIABLE")
    end
    if not ZapReliable then return end

    if isBot then
        local b = buffer.create(26)
        buffer.writeu8(b, 0, 16)
        local bitfield = 0
        if targetModel ~= nil then bitfield = bit32.bor(bitfield, 1) end
        if isHeadshot then bitfield = bit32.bor(bitfield, 2) end
        if isAirborne then bitfield = bit32.bor(bitfield, 4) end
        buffer.writeu8(b, 1, bitfield)

        buffer.writef32(b, 2, originPos.X)
        buffer.writef32(b, 6, originPos.Y)
        buffer.writef32(b, 10, originPos.Z)
        buffer.writef32(b, 14, dirVector.X)
        buffer.writef32(b, 18, dirVector.Y)
        buffer.writef32(b, 22, dirVector.Z)

        pcall(function() ZapReliable:FireServer(b, { targetModel }) end)
    else
        if not targetPlayer or targetPlayer == LocalPlayer then return end

        local b = buffer.create(26)
        buffer.writeu8(b, 0, 6)
        local bitfield = 0
        bitfield = bit32.bor(bitfield, 1)
        if isHeadshot then bitfield = bit32.bor(bitfield, 2) end
        if isAirborne then bitfield = bit32.bor(bitfield, 4) end
        buffer.writeu8(b, 1, bitfield)

        buffer.writef32(b, 2, originPos.X)
        buffer.writef32(b, 6, originPos.Y)
        buffer.writef32(b, 10, originPos.Z)
        buffer.writef32(b, 14, dirVector.X)
        buffer.writef32(b, 18, dirVector.Y)
        buffer.writef32(b, 22, dirVector.Z)

        pcall(function() ZapReliable:FireServer(b, { targetPlayer }) end)
    end
end

local function GetSilentAimTarget()
    if not SilentAimSettings.Enabled or not isLocalPlayerReady() then return nil end

    local candidates = {}
    local camera = Workspace.CurrentCamera
    if not camera then return nil end

    local myChar = LocalPlayer.Character
    local myRoot = getRoot(myChar)

    local function checkEntity(model, isBot, player)
        if not model or not model:IsA("Model") or model == LocalPlayer.Character then return end
        if SilentAimSettings.IgnoreTeam and player and isSameTeam(player) then return end
        local hum = getHumanoid(model)
        local root = getRoot(model)
        if not hum or not root then return end

        if SilentAimSettings.AliveCheck and isDead(model) then return end

        if myRoot then
            local dist = (root.Position - myRoot.Position).Magnitude
            if dist > SilentAimSettings.MaxDistance then return end
        end

        local partName = SilentAimSettings.TargetPart
        local targetPart = (partName ~= "Random" and model:FindFirstChild(partName)) or model:FindFirstChild("Head") or root
        local cursorDist = getDistanceToCursor(targetPart.Position)
        if cursorDist > SilentAimSettings.FOVRadius then return end

        if SilentAimSettings.WallCheck and not isVisibleToLocal(model, targetPart.Position) then return end

        table.insert(candidates, { Model = model, Player = player, IsBot = isBot, Part = targetPart, CursorDist = cursorDist })
    end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            checkEntity(p.Character, false, p)
        end
    end

    for _, botModel in ipairs(getWorkspaceNPCs()) do
        checkEntity(botModel, true, nil)
    end

    table.sort(candidates, function(a, b) return a.CursorDist < b.CursorDist end)

    return candidates[1]
end

local function TriggerSilentAimAttack()
    if not SilentAimSettings.Enabled or not isLocalPlayerReady() then return end
    local target = GetSilentAimTarget()
    if target and math.random(1, 100) <= SilentAimSettings.Hitchance then
        InstantDamageTarget(target, SilentAimSettings.TargetPart)
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        TriggerSilentAimAttack()
    end
end)

local ESPObjects = {}

local function createDrawing(drawType, props)
    local ok, obj = pcall(function() return Drawing.new(drawType) end)
    if ok and obj then
        for k, v in pairs(props or {}) do obj[k] = v end
        return obj
    end
    return nil
end

local function getESP(entityKey)
    local obj = ESPObjects[entityKey]
    if obj then return obj end
    obj = {}

    obj.Box = createDrawing("Square", { Thickness = 1, Filled = false })
    obj.BoxOutline = createDrawing("Square", { Thickness = 2, Filled = false })
    obj.BoxFill = createDrawing("Square", { Filled = true })

    obj.CornerLines = {}
    obj.CornerOutlines = {}
    for i = 1, 8 do
        obj.CornerLines[i] = createDrawing("Line", { Thickness = 1 })
        obj.CornerOutlines[i] = createDrawing("Line", { Thickness = 3 })
    end

    obj.Tracer = createDrawing("Line", { Thickness = 1 })

    obj.HealthBg = createDrawing("Square", { Filled = true })
    obj.Health = createDrawing("Square", { Filled = true })
    obj.HealthText = createDrawing("Text", { Center = true, Size = 11, Font = 2, Outline = true, OutlineColor = Color3.fromRGB(0, 0, 0) })

    obj.Name = createDrawing("Text", { Center = true, Size = 13, Font = 2, Outline = true, OutlineColor = Color3.fromRGB(0, 0, 0) })
    obj.Distance = createDrawing("Text", { Center = true, Size = 12, Font = 2, Outline = true, OutlineColor = Color3.fromRGB(0, 0, 0) })
    obj.Team = createDrawing("Text", { Center = true, Size = 12, Font = 2, Outline = true, OutlineColor = Color3.fromRGB(0, 0, 0) })
    obj.Tool = createDrawing("Text", { Center = true, Size = 12, Font = 2, Outline = true, OutlineColor = Color3.fromRGB(0, 0, 0) })

    obj.HeadCircle = createDrawing("Circle", { Thickness = 1, Filled = false, NumSides = 32 })

    obj.Skeleton = {}
    for i = 1, #SkeletonConnections do
        obj.Skeleton[i] = createDrawing("Line", { Thickness = 1 })
    end

    obj.Joints = {}
    for i = 1, #SkeletonJointParts do
        obj.Joints[i] = createDrawing("Circle", { Radius = 2, Filled = true, NumSides = 12 })
    end

    obj.OffScreenArrow = {}
    for i = 1, 3 do
        obj.OffScreenArrow[i] = createDrawing("Line", { Thickness = 2 })
    end

    obj.Chams = nil

    ESPObjects[entityKey] = obj
    return obj
end

local function hideESPObject(obj)
    if not obj then return end
    if obj.Box then obj.Box.Visible = false end
    if obj.BoxOutline then obj.BoxOutline.Visible = false end
    if obj.BoxFill then obj.BoxFill.Visible = false end
    for _, line in ipairs(obj.CornerLines or {}) do if line then line.Visible = false end end
    for _, line in ipairs(obj.CornerOutlines or {}) do if line then line.Visible = false end end
    if obj.Tracer then obj.Tracer.Visible = false end
    if obj.HealthBg then obj.HealthBg.Visible = false end
    if obj.Health then obj.Health.Visible = false end
    if obj.HealthText then obj.HealthText.Visible = false end
    if obj.Name then obj.Name.Visible = false end
    if obj.Distance then obj.Distance.Visible = false end
    if obj.Team then obj.Team.Visible = false end
    if obj.Tool then obj.Tool.Visible = false end
    if obj.HeadCircle then obj.HeadCircle.Visible = false end
    for _, line in ipairs(obj.Skeleton or {}) do if line then line.Visible = false end end
    for _, dot in ipairs(obj.Joints or {}) do if dot then dot.Visible = false end end
    for _, line in ipairs(obj.OffScreenArrow or {}) do if line then line.Visible = false end end
    if obj.Chams then obj.Chams.Enabled = false end
end

local function destroyESPObject(obj)
    if not obj then return end
    hideESPObject(obj)
    for key, draw in pairs(obj) do
        if key == "Chams" then
            if draw and draw.Parent then pcall(function() draw:Destroy() end) end
        elseif type(draw) == "table" then
            for _, item in pairs(draw) do
                if item and item.Remove then pcall(function() item:Remove() end) end
            end
        elseif type(draw) == "userdata" and draw.Remove then
            pcall(function() draw:Remove() end)
        end
    end
end

local function clearAllESPObjects()
    for entityKey, obj in pairs(ESPObjects) do
        destroyESPObject(obj)
        ESPObjects[entityKey] = nil
    end
end

Players.PlayerRemoving:Connect(function(player)
    local obj = ESPObjects[player]
    if obj then
        destroyESPObject(obj)
        ESPObjects[player] = nil
    end
    for key, item in pairs(ESPObjects) do
        if typeof(key) == "Instance" and key:IsDescendantOf(player.Character or Workspace) then
            destroyESPObject(item)
            ESPObjects[key] = nil
        end
    end
end)

local function updateESPForModel(model, nameStr, playerObj)
    local obj = getESP(model)
    hideESPObject(obj)

    if not ESP_Settings.Enabled or model == LocalPlayer.Character or (playerObj and playerObj == LocalPlayer) then return end
    if not model or not model.Parent then return end

    local root = getRoot(model)
    if not root then return end

    local humanoid = getHumanoid(model)
    if not humanoid then return end

    local camera = Workspace.CurrentCamera
    if not camera then return end

    if ESP_Settings.IgnoreDead and (isDead(model) or isKnockedDown(model)) then return end

    local distance = (camera.CFrame.Position - root.Position).Magnitude
    if distance > ESP_Settings.MaxDistance then return end

    local isVis = isVisibleToLocal(model, root.Position)
    local mainColor = getESPColor(playerObj, model, isVis)
    local textColor = ESP_Settings.Rainbow and mainColor or ESP_Settings.TextColor
    local textSize = math.clamp(ESP_Settings.TextSize, 10, 22)

    if ESP_Settings.Chams then
        if not obj.Chams or not obj.Chams.Parent then
            local highlight = Instance.new("Highlight")
            highlight.Name = "RiftChams"
            pcall(function() highlight.Parent = model end)
            obj.Chams = highlight
        end
        local h = obj.Chams
        h.Adornee = model
        h.Enabled = true
        h.DepthMode = ESP_Settings.ChamsVisibleOnly and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop

        local chamsFill = ESP_Settings.ChamsFillColor
        if ESP_Settings.WallColor then
            chamsFill = isVis and ESP_Settings.VisibleColor or ESP_Settings.InvisibleColor
        elseif ESP_Settings.Rainbow then
            chamsFill = mainColor
        end

        h.FillColor = chamsFill
        h.OutlineColor = ESP_Settings.ChamsOutlineColor
        h.FillTransparency = ESP_Settings.ChamsFillTransparency
        h.OutlineTransparency = ESP_Settings.ChamsOutlineTransparency
    elseif obj.Chams then
        obj.Chams.Enabled = false
    end

    local rootScreen, onScreen = camera:WorldToViewportPoint(root.Position)

    if not onScreen or rootScreen.Z <= 0 then
        if ESP_Settings.OffScreenArrows then
            local camCF = camera.CFrame
            local relativePos = camCF:PointToObjectSpace(root.Position)
            local angle = math.atan2(-relativePos.Z, relativePos.X)

            local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
            local radius = ESP_Settings.OffScreenRadius
            local size = ESP_Settings.OffScreenSize

            local arrowPos = screenCenter + Vector2.new(math.cos(angle), -math.sin(angle)) * radius
            local dir = Vector2.new(math.cos(angle), -math.sin(angle)).Unit
            local perp = Vector2.new(-dir.Y, dir.X)

            local tip = arrowPos + dir * size
            local left = arrowPos - dir * (size * 0.6) + perp * (size * 0.5)
            local right = arrowPos - dir * (size * 0.6) - perp * (size * 0.5)

            local arrowColor = ESP_Settings.OffScreenColor
            if ESP_Settings.Rainbow then arrowColor = mainColor end

            obj.OffScreenArrow[1].From = tip
            obj.OffScreenArrow[1].To = left
            obj.OffScreenArrow[1].Color = arrowColor
            obj.OffScreenArrow[1].Visible = true

            obj.OffScreenArrow[2].From = tip
            obj.OffScreenArrow[2].To = right
            obj.OffScreenArrow[2].Color = arrowColor
            obj.OffScreenArrow[2].Visible = true

            obj.OffScreenArrow[3].From = left
            obj.OffScreenArrow[3].To = right
            obj.OffScreenArrow[3].Color = arrowColor
            obj.OffScreenArrow[3].Visible = true
        end
        return
    end

    local head = model:FindFirstChild("Head")
    local headPos = head and head.Position or (root.Position + Vector3.new(0, 2, 0))
    local headScreen = camera:WorldToViewportPoint(headPos + Vector3.new(0, 0.5, 0))
    local legScreen = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))

    local height = math.abs(headScreen.Y - legScreen.Y)
    local width = height * 0.65
    local boxPos = Vector2.new(rootScreen.X - width / 2, headScreen.Y)
    local boxSize = Vector2.new(width, height)

    if ESP_Settings.BoxFill then
        obj.BoxFill.Position = boxPos
        obj.BoxFill.Size = boxSize
        obj.BoxFill.Color = ESP_Settings.BoxFillColor
        obj.BoxFill.Transparency = ESP_Settings.BoxFillTransparency
        obj.BoxFill.Visible = true
    end

    if ESP_Settings.Box then
        if ESP_Settings.BoxType == "Corner Box" then
            local lineLen = width * 0.25
            local corners = {
                { boxPos, Vector2.new(boxPos.X + lineLen, boxPos.Y) },
                { boxPos, Vector2.new(boxPos.X, boxPos.Y + lineLen) },
                { Vector2.new(boxPos.X + width, boxPos.Y), Vector2.new(boxPos.X + width - lineLen, boxPos.Y) },
                { Vector2.new(boxPos.X + width, boxPos.Y), Vector2.new(boxPos.X + width, boxPos.Y + lineLen) },
                { Vector2.new(boxPos.X, boxPos.Y + height), Vector2.new(boxPos.X + lineLen, boxPos.Y + height) },
                { Vector2.new(boxPos.X, boxPos.Y + height), Vector2.new(boxPos.X, boxPos.Y + height - lineLen) },
                { Vector2.new(boxPos.X + width, boxPos.Y + height), Vector2.new(boxPos.X + width - lineLen, boxPos.Y + height) },
                { Vector2.new(boxPos.X + width, boxPos.Y + height), Vector2.new(boxPos.X + width, boxPos.Y + height - lineLen) }
            }

            for i = 1, 8 do
                obj.CornerOutlines[i].From = corners[i][1]
                obj.CornerOutlines[i].To = corners[i][2]
                obj.CornerOutlines[i].Color = Color3.fromRGB(0, 0, 0)
                obj.CornerOutlines[i].Visible = true

                obj.CornerLines[i].From = corners[i][1]
                obj.CornerLines[i].To = corners[i][2]
                obj.CornerLines[i].Color = mainColor
                obj.CornerLines[i].Visible = true
            end
        else
            obj.BoxOutline.Position = boxPos
            obj.BoxOutline.Size = boxSize
            obj.BoxOutline.Color = Color3.fromRGB(0, 0, 0)
            obj.BoxOutline.Visible = true

            obj.Box.Position = boxPos
            obj.Box.Size = boxSize
            obj.Box.Color = mainColor
            obj.Box.Visible = true
        end
    end

    if ESP_Settings.Tracer then
        local tracerStart = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
        if ESP_Settings.TracerOrigin == "Center" then
            tracerStart = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
        elseif ESP_Settings.TracerOrigin == "Top" then
            tracerStart = Vector2.new(camera.ViewportSize.X / 2, 0)
        elseif ESP_Settings.TracerOrigin == "Mouse" then
            tracerStart = UserInputService:GetMouseLocation()
        end

        local tColor = ESP_Settings.TracerColor
        if ESP_Settings.Rainbow or ESP_Settings.WallColor or ESP_Settings.TeamColors then
            tColor = mainColor
        end

        obj.Tracer.From = tracerStart
        obj.Tracer.To = Vector2.new(rootScreen.X, rootScreen.Y)
        obj.Tracer.Color = tColor
        obj.Tracer.Thickness = math.clamp(ESP_Settings.TracerThickness, 1, 5)
        obj.Tracer.Visible = true
    end

    if ESP_Settings.HealthBar then
        local hp = humanoid.Health
        local maxHp = math.max(humanoid.MaxHealth, 1)
        local hpPct = math.clamp(hp / maxHp, 0, 1)

        local barWidth = 3
        local barPos = Vector2.new(boxPos.X - 6, boxPos.Y)
        local barSize = Vector2.new(barWidth, height)

        if ESP_Settings.HealthBarPosition == "Right" then
            barPos = Vector2.new(boxPos.X + width + 3, boxPos.Y)
        elseif ESP_Settings.HealthBarPosition == "Top" then
            barPos = Vector2.new(boxPos.X, boxPos.Y - 6)
            barSize = Vector2.new(width, barWidth)
        elseif ESP_Settings.HealthBarPosition == "Bottom" then
            barPos = Vector2.new(boxPos.X, boxPos.Y + height + 3)
            barSize = Vector2.new(width, barWidth)
        end

        obj.HealthBg.Position = barPos
        obj.HealthBg.Size = barSize
        obj.HealthBg.Color = Color3.fromRGB(0, 0, 0)
        obj.HealthBg.Visible = true

        local fillH = height * hpPct
        obj.Health.Position = Vector2.new(barPos.X, barPos.Y + (height - fillH))
        obj.Health.Size = Vector2.new(barWidth, fillH)
        obj.Health.Color = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), hpPct)
        obj.Health.Visible = true

        if ESP_Settings.HealthText then
            obj.HealthText.Position = Vector2.new(barPos.X - 12, barPos.Y + (height - fillH) - 6)
            obj.HealthText.Text = tostring(math.floor(hp))
            obj.HealthText.Color = textColor
            obj.HealthText.Visible = true
        end
    end

    local topOffset = 16
    if ESP_Settings.Name then
        obj.Name.Position = Vector2.new(boxPos.X + width / 2, boxPos.Y - topOffset)
        obj.Name.Text = nameStr
        obj.Name.Color = textColor
        obj.Name.Size = textSize
        obj.Name.Visible = true
        topOffset = topOffset + 14
    end

    local bottomOffset = 2
    if ESP_Settings.Distance then
        obj.Distance.Position = Vector2.new(boxPos.X + width / 2, boxPos.Y + height + bottomOffset)
        obj.Distance.Text = math.floor(distance) .. "m"
        obj.Distance.Color = textColor
        obj.Distance.Size = textSize - 1
        obj.Distance.Visible = true
        bottomOffset = bottomOffset + 14
    end

    if ESP_Settings.Team and playerObj and playerObj.Team then
        obj.Team.Position = Vector2.new(boxPos.X + width / 2, boxPos.Y + height + bottomOffset)
        obj.Team.Text = playerObj.Team.Name
        obj.Team.Color = textColor
        obj.Team.Size = textSize - 1
        obj.Team.Visible = true
        bottomOffset = bottomOffset + 14
    end

    if ESP_Settings.Tool then
        local toolName = getToolName(model, playerObj)
        if toolName ~= "" then
            obj.Tool.Position = Vector2.new(boxPos.X + width / 2, boxPos.Y + height + bottomOffset)
            obj.Tool.Text = toolName
            obj.Tool.Color = textColor
            obj.Tool.Size = textSize - 1
            obj.Tool.Visible = true
            bottomOffset = bottomOffset + 14
        end
    end

    if ESP_Settings.HeadCircle and head and obj.HeadCircle then
        local headWorldPos = head.Position
        local headPoint = camera:WorldToViewportPoint(headWorldPos)
        if headPoint.Z > 0 then
            local radius = ESP_Settings.HeadMarkerRadius
            local hColor = ESP_Settings.HeadMarkerColor
            if ESP_Settings.Rainbow or ESP_Settings.WallColor or ESP_Settings.TeamColors then
                hColor = mainColor
            end

            obj.HeadCircle.Position = Vector2.new(headPoint.X, headPoint.Y)
            obj.HeadCircle.Radius = radius
            obj.HeadCircle.Color = hColor
            obj.HeadCircle.Filled = (ESP_Settings.HeadMarkerMode == "Dot")
            obj.HeadCircle.Visible = true
        end
    end

    if ESP_Settings.Skeleton then
        local skelColor = ESP_Settings.SkeletonColor
        if ESP_Settings.Rainbow or ESP_Settings.WallColor or ESP_Settings.TeamColors then
            skelColor = mainColor
        end

        for i, conn in ipairs(SkeletonConnections) do
            local p1 = model:FindFirstChild(conn[1])
            local p2 = model:FindFirstChild(conn[2])
            if p1 and p2 then
                local vp1, vis1 = camera:WorldToViewportPoint(p1.Position)
                local vp2, vis2 = camera:WorldToViewportPoint(p2.Position)
                if vis1 and vis2 and vp1.Z > 0 and vp2.Z > 0 then
                    local line = obj.Skeleton[i]
                    line.From = Vector2.new(vp1.X, vp1.Y)
                    line.To = Vector2.new(vp2.X, vp2.Y)
                    line.Color = skelColor
                    line.Thickness = math.clamp(ESP_Settings.SkeletonThickness, 1, 5)
                    line.Visible = true
                end
            end
        end

        if ESP_Settings.SkeletonJoints then
            for i, partName in ipairs(SkeletonJointParts) do
                local part = model:FindFirstChild(partName)
                if part then
                    local vp, vis = camera:WorldToViewportPoint(part.Position)
                    if vis and vp.Z > 0 then
                        local dot = obj.Joints[i]
                        if dot then
                            dot.Position = Vector2.new(vp.X, vp.Y)
                            dot.Color = skelColor
                            dot.Visible = true
                        end
                    end
                end
            end
        end
    end
end

local Window = Bracket:Window({
    Name = "Cryptic x One Shot",
    Enabled = true,
    Color = Color3.fromRGB(239, 43, 122),
    Position = UDim2.new(0.5, -275, 0.5, -200),
    Size = UDim2.new(0, 560, 0, 430),
    ToggleButton = true
})

local MainTab = Window:Tab({ Name = "Main" })
local EventTab = Window:Tab({ Name = "Event" })
local SummerSubTab = EventTab:SubTab({ Name = "Summer" })

local DailyShopSection = SummerSubTab:Section({ Name = "Daily & Shop", Side = "Left" })

DailyShopSection:Toggle({
    Name = "Auto Claim Daily Seashells",
    Value = false,
    Flag = "Event/AutoClaimDailySeashells",
    Callback = function(State)
        EventSettings.AutoClaimDailySeashells = State
    end
})

DailyShopSection:Button({
    Name = "Claim Daily Seashells Now",
    Callback = function()
        if claimDailyReward then claimDailyReward(EventSettings.DailyDayIndex) end
    end
})

DailyShopSection:Slider({
    Name = "Daily Claim Interval",
    Min = 1,
    Max = 30,
    Value = 5,
    Unit = " s",
    Precise = 0,
    Flag = "Event/DailyClaimDelay",
    Callback = function(Value)
        EventSettings.DailyClaimDelay = Value
    end
})

DailyShopSection:Divider()

DailyShopSection:Toggle({
    Name = "Auto Buy Seashell Chest",
    Value = false,
    Flag = "Event/AutoBuySeashellChest",
    Callback = function(State)
        EventSettings.AutoBuySeashellChest = State
    end
})

DailyShopSection:Button({
    Name = "Buy 1 Seashell Chest Now",
    Callback = function()
        if buySeashellChest then buySeashellChest() end
    end
})

DailyShopSection:Slider({
    Name = "Buy Chest Interval",
    Min = 1,
    Max = 10,
    Value = 1,
    Unit = " s",
    Precise = 0,
    Flag = "Event/BuyChestDelay",
    Callback = function(Value)
        EventSettings.BuyChestDelay = Value
    end
})

DailyShopSection:Divider()

DailyShopSection:Toggle({
    Name = "Auto Open Summer Crate",
    Value = false,
    Flag = "Event/AutoOpenSummerCrate",
    Callback = function(State)
        EventSettings.AutoOpenSummerCrate = State
    end
})

DailyShopSection:Button({
    Name = "Open 1 Summer Crate Now",
    Callback = function()
        if openSummerCrate then openSummerCrate() end
    end
})

DailyShopSection:Slider({
    Name = "Open Crate Interval",
    Min = 1,
    Max = 10,
    Value = 1,
    Unit = " s",
    Precise = 0,
    Flag = "Event/OpenCrateDelay",
    Callback = function(Value)
        EventSettings.OpenCrateDelay = Value
    end
})

local enableSkinsTab = false
local SkinsTab = nil
if enableSkinsTab then
    SkinsTab = Window:Tab({ Name = "Skins" })
end

local function getAvailableSkins()
    local skins = {}
    local weaponsFolder = ReplicatedStorage:FindFirstChild("assets") and ReplicatedStorage.assets:FindFirstChild("weapons")
    if weaponsFolder then
        for _, item in ipairs(weaponsFolder:GetChildren()) do
            if item.Name ~= "PackageLink" then
                table.insert(skins, string.lower(item.Name))
            end
        end
        table.sort(skins)
    end
    if #skins == 0 then
        skins = {
            "revolver_tropical", "revolver_gold", "revolver_ice", "revolver_fire", "revolver_coral", "revolver_devil", "revolver_hacker", "revolver_sandcastle", "revolver_strawberry", "revolver_toxic", "revolver_grape", "revolver",
            "deagle_ancient", "deagle_camo", "deagle_coconut", "deagle_diamond", "deagle_gold", "deagle_honey", "deagle_pegasus", "deagle_pineapple", "deagle_poseidon", "deagle_redline", "deagle_sakura", "deagle_thunder", "deagle",
            "flintlock_banana", "flintlock_gold", "flintlock_greendragon", "flintlock_kraken", "flintlock_pirate", "flintlock_ruby", "flintlock_watermelon", "flintlock"
        }
    end
    return skins
end

if SkinsTab then
    local SkinchangerSubTab = SkinsTab:SubTab({ Name = "Skinchanger" })
    local SkinchangerControls = SkinchangerSubTab:Section({ Name = "Skin Selection", Side = "Left" })

    local PresetSkinsDropdown = SkinchangerControls:Dropdown({
        Name = "Preset Skins",
        Value = "revolver_tropical",
        List = getAvailableSkins(),
        Flag = "Skins/PresetSkin",
        Callback = function(Selected)
            if type(Selected) == "table" then Selected = Selected[1] end
            if Selected and Selected ~= "" then
                SkinSettings.SelectedSkin = string.lower(Selected)
                if equipSkin then equipSkin(SkinSettings.SelectedSkin) end
            end
        end
    })

    SkinchangerControls:Button({
        Name = "Refresh Preset Skins",
        Callback = function()
            PresetSkinsDropdown:Clear()
            PresetSkinsDropdown:BulkAdd(getAvailableSkins())
        end
    })

    SkinchangerControls:Textbox({
        Name = "Custom Skin Name",
        Value = "revolver_tropical",
        Placeholder = "Enter skin string (lowercase)...",
        Flag = "Skins/CustomSkin",
        Callback = function(Text)
            if Text and Text ~= "" then
                SkinSettings.SelectedSkin = string.lower(Text)
            end
        end
    })

    SkinchangerControls:Button({
        Name = "Swap Weapon Model",
        Callback = function()
            if equipSkin then equipSkin(SkinSettings.SelectedSkin) end
        end
    })

    local SkinSettingsSection = SkinchangerSubTab:Section({ Name = "Skinchanger Options", Side = "Right" })

    SkinSettingsSection:Toggle({
        Name = "Auto Swap on Respawn",
        Value = true,
        Flag = "Skins/AutoEquipOnRespawn",
        Callback = function(State)
            SkinSettings.AutoEquipOnRespawn = State
        end
    })

    SkinSettingsSection:Divider()

    SkinSettingsSection:Toggle({
        Name = "Auto Switch Skins Loop",
        Value = false,
        Flag = "Skins/AutoSwitchAll",
        Callback = function(State)
            SkinSettings.AutoSwitchAll = State
        end
    })

    SkinSettingsSection:Slider({
        Name = "Switch Interval Delay",
        Min = 0.1,
        Max = 10.0,
        Value = 1.0,
        Unit = " s",
        Precise = 1,
        Flag = "Skins/AutoSwitchAllDelay",
        Callback = function(Value)
            SkinSettings.AutoSwitchAllDelay = Value
        end
    })
end

local KillAuraSubTab = MainTab:SubTab({ Name = "Kill Aura" })
local ControlsSection = KillAuraSubTab:Section({ Name = "Kill Aura Controls", Side = "Left" })

local StatusLabel = ControlsSection:Label({ Text = "Status: Disabled" })
local TargetLabel = ControlsSection:Label({ Text = "Active Targets: 0" })

local KillAuraToggle = ControlsSection:Toggle({
    Name = "Kill Aura",
    Value = false,
    Flag = "KillAura/Enabled",
    Callback = function(State)
        KillAuraSettings.Enabled = State
        StatusLabel:SetText("Status: " .. (State and "Enabled" or "Disabled"))
        if not State then TargetLabel:SetText("Active Targets: 0") end
    end
})

KillAuraToggle:Keybind({
    Value = Enum.KeyCode.Unknown,
    Mode = "Toggle",
    Flag = "KillAura/Keybind",
    Callback = function(State) end
})

local TargetPriorityDropdown = ControlsSection:Dropdown({
    Name = "Target Priority",
    Value = "Closest to Cursor",
    List = {"Closest to Cursor", "Only FOV", "Closest Distance", "Lowest Health", "Highest Health", "Random"},
    Flag = "KillAura/TargetMode",
    Callback = function(Selected)
        if type(Selected) == "table" then Selected = Selected[1] end
        KillAuraSettings.TargetMode = Selected or "Closest to Cursor"
    end
})

ControlsSection:Button({
    Name = "Refresh Target Priority",
    Callback = function()
        TargetPriorityDropdown:Clear()
        TargetPriorityDropdown:BulkAdd({"Closest to Cursor", "Only FOV", "Closest Distance", "Lowest Health", "Highest Health", "Random"})
    end
})

local HitPartDropdown = ControlsSection:Dropdown({
    Name = "Hit Part",
    Value = "HumanoidRootPart",
    List = {"HumanoidRootPart", "Head", "Torso", "Random"},
    Flag = "KillAura/HitPartMode",
    Callback = function(Selected)
        if type(Selected) == "table" then Selected = Selected[1] end
        KillAuraSettings.HitPartMode = Selected or "HumanoidRootPart"
    end
})

ControlsSection:Button({
    Name = "Refresh Hit Part",
    Callback = function()
        HitPartDropdown:Clear()
        HitPartDropdown:BulkAdd({"HumanoidRootPart", "Head", "Torso", "Random"})
    end
})

local SettingsSection = KillAuraSubTab:Section({ Name = "Kill Aura Settings", Side = "Right" })

SettingsSection:Slider({
    Name = "Attack Range (Studs)",
    Min = 10,
    Max = 2000,
    Value = 500,
    Unit = " studs",
    Precise = 0,
    Flag = "KillAura/Range",
    Callback = function(Value) KillAuraSettings.Range = Value end
})

SettingsSection:Slider({
    Name = "FOV Radius",
    Min = 20,
    Max = 800,
    Value = 150,
    Unit = " px",
    Precise = 0,
    Flag = "KillAura/FOVRadius",
    Callback = function(Value)
        KillAuraSettings.FOVRadius = Value
    end
})

SettingsSection:Slider({
    Name = "Max Targets",
    Min = 1,
    Max = 5,
    Value = 5,
    Unit = " targets",
    Precise = 0,
    Flag = "KillAura/MaxTargets",
    Callback = function(Value) KillAuraSettings.MaxTargets = math.clamp(Value, 1, 5) end
})

SettingsSection:Slider({
    Name = "Attack Speed Delay",
    Min = 20,
    Max = 200,
    Value = 50,
    Unit = " ms",
    Precise = 0,
    Flag = "KillAura/AttackDelay",
    Callback = function(Value) KillAuraSettings.AttackDelay = Value / 1000 end
})

SettingsSection:Toggle({
    Name = "Ignore Teammates",
    Value = true,
    Flag = "KillAura/IgnoreTeam",
    Callback = function(State) KillAuraSettings.IgnoreTeam = State end
})

SettingsSection:Toggle({
    Name = "Wall Check",
    Value = false,
    Flag = "KillAura/WallCheck",
    Callback = function(State) KillAuraSettings.WallCheck = State end
})

SettingsSection:Toggle({
    Name = "Ignore Dead",
    Value = true,
    Flag = "KillAura/AliveCheck",
    Callback = function(State) KillAuraSettings.AliveCheck = State end
})

local SilentAimSubTab = MainTab:SubTab({ Name = "Silent Aim" })
local SilentAimControls = SilentAimSubTab:Section({ Name = "Silent Aim Controls", Side = "Left" })

local SilentAimToggle = SilentAimControls:Toggle({
    Name = "Silent Aim",
    Value = false,
    Flag = "SilentAim/Enabled",
    Callback = function(State)
        SilentAimSettings.Enabled = State
        if not State then clearSilentAimTracers() end
    end
})

SilentAimToggle:Keybind({
    Value = Enum.KeyCode.Unknown,
    Mode = "Toggle",
    Flag = "SilentAim/Keybind"
})

local TargetPartDropdown = SilentAimControls:Dropdown({
    Name = "Target Part",
    Value = "Head",
    List = { "Head", "HumanoidRootPart", "Torso" },
    Flag = "SilentAim/TargetPart",
    Callback = function(Selected)
        if type(Selected) == "table" then Selected = Selected[1] end
        SilentAimSettings.TargetPart = Selected or "Head"
    end
})

SilentAimControls:Button({
    Name = "Refresh Target Part",
    Callback = function()
        TargetPartDropdown:Clear()
        TargetPartDropdown:BulkAdd({ "Head", "HumanoidRootPart", "Torso" })
    end
})

local SilentAimFOVPicker = SilentAimControls:Toggle({
    Name = "Show FOV Circle",
    Value = true,
    Flag = "SilentAim/ShowFOV",
    Callback = function(State)
        SilentAimSettings.ShowFOV = State
    end
})

SilentAimFOVPicker:Colorpicker({
    Name = "FOV Circle Color",
    Value = { 0, 0.66, 1, 0, false },
    Flag = "SilentAim/FOVColor",
    Callback = function(ValueTable, Color3Val)
        SilentAimSettings.FOVColor = Color3Val or Color3.fromRGB(0, 170, 255)
    end
})

local SilentAimTracerPicker = SilentAimControls:Toggle({
    Name = "Target Tracers",
    Value = false,
    Flag = "SilentAim/ShowTracers",
    Callback = function(State)
        SilentAimSettings.ShowTracers = State
        if not State then clearSilentAimTracers() end
    end
})

SilentAimTracerPicker:Colorpicker({
    Name = "Tracer Color",
    Value = { 1, 0, 0, 0, false },
    Flag = "SilentAim/TracerColor",
    Callback = function(ValueTable, Color3Val)
        SilentAimSettings.TracerColor = Color3Val or Color3.fromRGB(255, 0, 0)
    end
})

local SilentAimSettingsSection = SilentAimSubTab:Section({ Name = "Silent Aim Settings", Side = "Right" })

SilentAimSettingsSection:Slider({
    Name = "Hit Chance",
    Min = 1,
    Max = 100,
    Value = 100,
    Unit = "%",
    Precise = 0,
    Flag = "SilentAim/Hitchance",
    Callback = function(Value)
        SilentAimSettings.Hitchance = Value
    end
})

SilentAimSettingsSection:Slider({
    Name = "Max Distance",
    Min = 10,
    Max = 2000,
    Value = 2000,
    Unit = " studs",
    Precise = 0,
    Flag = "SilentAim/MaxDistance",
    Callback = function(Value)
        SilentAimSettings.MaxDistance = Value
    end
})

SilentAimSettingsSection:Slider({
    Name = "FOV Radius",
    Min = 20,
    Max = 800,
    Value = 200,
    Unit = " px",
    Precise = 0,
    Flag = "SilentAim/FOVRadius",
    Callback = function(Value)
        SilentAimSettings.FOVRadius = Value
    end
})

SilentAimSettingsSection:Toggle({
    Name = "Ignore Teammates",
    Value = true,
    Flag = "SilentAim/IgnoreTeam",
    Callback = function(State)
        SilentAimSettings.IgnoreTeam = State
    end
})

SilentAimSettingsSection:Toggle({
    Name = "Wall Check",
    Value = false,
    Flag = "SilentAim/WallCheck",
    Callback = function(State)
        SilentAimSettings.WallCheck = State
    end
})

SilentAimSettingsSection:Toggle({
    Name = "Ignore Dead",
    Value = true,
    Flag = "SilentAim/AliveCheck",
    Callback = function(State)
        SilentAimSettings.AliveCheck = State
    end
})

local AFKSubTab = MainTab:SubTab({ Name = "Afk" })
local AFKControlsSection = AFKSubTab:Section({
    Name = "AFK Controls",
    Side = "Left"
})

AFKStatusLabel = AFKControlsSection:Label({ Text = "Status: Disabled" })
AFKTargetLabel = AFKControlsSection:Label({ Text = "Target: None" })

local AFKToggle = AFKControlsSection:Toggle({
    Name = "Enable AFK Follow",
    Value = false,
    Flag = "AFK/Enabled",
    Callback = function(State)
        AFKSettings.Enabled = State
        if AFKStatusLabel then
            AFKStatusLabel:SetText("Status: " .. (State and "Enabled" or "Disabled"))
        end
        if State then
            pickNextAFKTarget()
        else
            AFKSettings.CurrentTarget = nil
            if AFKTargetLabel then AFKTargetLabel:SetText("Target: None") end
        end
    end
})

AFKToggle:Keybind({
    Value = Enum.KeyCode.Unknown,
    Mode = "Toggle",
    Flag = "AFK/Keybind"
})

AFKControlsSection:Button({
    Name = "Switch Target Now",
    Callback = function()
        pickNextAFKTarget()
    end
})

local TargetSelectionDropdown = AFKControlsSection:Dropdown({
    Name = "Target Selection",
    Value = "Random Alive",
    List = { "Random Alive", "Closest", "Lowest Health" },
    Flag = "AFK/TargetSelection",
    Callback = function(Selected)
        if type(Selected) == "table" then Selected = Selected[1] end
        AFKSettings.TargetSelection = Selected or "Random Alive"
        if AFKSettings.Enabled then pickNextAFKTarget() end
    end
})

AFKControlsSection:Button({
    Name = "Refresh Target Selection",
    Callback = function()
        TargetSelectionDropdown:Clear()
        TargetSelectionDropdown:BulkAdd({ "Random Alive", "Closest", "Lowest Health" })
    end
})

AFKControlsSection:Toggle({
    Name = "Auto Switch on Death",
    Value = true,
    Flag = "AFK/AutoSwitchOnDeath",
    Callback = function(State)
        AFKSettings.AutoSwitchOnDeath = State
    end
})

AFKControlsSection:Toggle({
    Name = "Ignore Teammates",
    Value = false,
    Flag = "AFK/IgnoreTeam",
    Callback = function(State)
        AFKSettings.IgnoreTeam = State
    end
})

local AFKSettingsSection = AFKSubTab:Section({
    Name = "AFK Settings",
    Side = "Right"
})

local MovementModeDropdown = AFKSettingsSection:Dropdown({
    Name = "Movement Mode",
    Value = "Teleport",
    List = { "Teleport", "Tween" },
    Flag = "AFK/MovementMode",
    Callback = function(Selected)
        if type(Selected) == "table" then Selected = Selected[1] end
        AFKSettings.MovementMode = Selected or "Teleport"
    end
})

AFKSettingsSection:Button({
    Name = "Refresh Movement Mode",
    Callback = function()
        MovementModeDropdown:Clear()
        MovementModeDropdown:BulkAdd({ "Teleport", "Tween" })
    end
})

AFKSettingsSection:Slider({
    Name = "Tween Speed",
    Min = 10,
    Max = 500,
    Value = 100,
    Unit = " studs/s",
    Precise = 0,
    Flag = "AFK/TweenSpeed",
    Callback = function(Value)
        AFKSettings.TweenSpeed = Value
    end
})

AFKSettingsSection:Slider({
    Name = "Distance Behind Target",
    Min = 1,
    Max = 30,
    Value = 5,
    Unit = " studs",
    Precise = 0,
    Flag = "AFK/DistanceBehind",
    Callback = function(Value)
        AFKSettings.DistanceBehind = Value
    end
})

AFKSettingsSection:Slider({
    Name = "Height Offset",
    Min = -10,
    Max = 20,
    Value = 0,
    Unit = " studs",
    Precise = 0,
    Flag = "AFK/HeightOffset",
    Callback = function(Value)
        AFKSettings.HeightOffset = Value
    end
})

AFKSettingsSection:Toggle({
    Name = "Lock Position (Anti-Walk)",
    Value = true,
    Flag = "AFK/LockPosition",
    Callback = function(State)
        AFKSettings.LockPosition = State
    end
})

AFKSettingsSection:Toggle({
    Name = "Noclip While AFK",
    Value = true,
    Flag = "AFK/Noclip",
    Callback = function(State)
        AFKSettings.Noclip = State
    end
})

AFKSettingsSection:Toggle({
    Name = "Anti-AFK (Idle Kick Bypass)",
    Value = true,
    Flag = "AFK/AntiAFK",
    Callback = function(State)
        AFKSettings.AntiAFK = State
    end
})

local ESPSubTab = MainTab:SubTab({ Name = "Esp" })

local PlayerESPSection = ESPSubTab:Section({
    Name = "Esp Controls",
    Side = "Left"
})

local EnableESPToggle = PlayerESPSection:Toggle({
    Name = "Enable Esp",
    Value = false,
    Flag = "Visuals/EnableESP",
    Callback = function(State)
        ESP_Settings.Enabled = State
        if not State then clearAllESPObjects() end
    end
})

EnableESPToggle:Keybind({
    Value = Enum.KeyCode.P,
    Mode = "Toggle",
    Flag = "Visuals/EnableESPKeybind"
})

local BoxToggle = PlayerESPSection:Toggle({
    Name = "Box ESP",
    Value = false,
    Flag = "Visuals/BoxESP",
    Callback = function(State) ESP_Settings.Box = State end
})

BoxToggle:Colorpicker({
    Name = "Box Color",
    Value = { 1, 1, 1, 0, false },
    Flag = "Visuals/BoxColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.BoxColor = Color3Val or Color3.fromRGB(255, 255, 255) end
})

local BoxTypeDropdown = PlayerESPSection:Dropdown({
    Name = "Box Type",
    Value = "Corner Box",
    List = { "Corner Box", "2D Box" },
    Flag = "Visuals/BoxType",
    Callback = function(Value)
        if type(Value) == "table" then Value = Value[1] end
        ESP_Settings.BoxType = Value or "Corner Box"
    end
})

PlayerESPSection:Button({
    Name = "Refresh Box Type",
    Callback = function()
        BoxTypeDropdown:Clear()
        BoxTypeDropdown:BulkAdd({ "Corner Box", "2D Box" })
    end
})

local BoxFillToggle = PlayerESPSection:Toggle({
    Name = "Box Fill",
    Value = false,
    Flag = "Visuals/BoxFill",
    Callback = function(State) ESP_Settings.BoxFill = State end
})

BoxFillToggle:Colorpicker({
    Name = "Box Fill Color",
    Value = { 1, 1, 1, 0, false },
    Flag = "Visuals/BoxFillColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.BoxFillColor = Color3Val or Color3.fromRGB(255, 255, 255) end
})

PlayerESPSection:Slider({
    Name = "Box Fill Opacity",
    Min = 0,
    Max = 100,
    Value = 50,
    Unit = "%",
    Precise = 0,
    Flag = "Visuals/BoxFillOpacity",
    Callback = function(Value) ESP_Settings.BoxFillTransparency = Value / 100 end
})

PlayerESPSection:Divider()

local SkeletonToggle = PlayerESPSection:Toggle({
    Name = "Skeleton ESP",
    Value = false,
    Flag = "Visuals/SkeletonESP",
    Callback = function(State) ESP_Settings.Skeleton = State end
})

SkeletonToggle:Colorpicker({
    Name = "Skeleton Color",
    Value = { 1, 1, 1, 0, false },
    Flag = "Visuals/SkeletonColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.SkeletonColor = Color3Val or Color3.fromRGB(255, 255, 255) end
})

PlayerESPSection:Slider({
    Name = "Skeleton Thickness",
    Min = 1,
    Max = 5,
    Value = 1,
    Unit = " px",
    Precise = 0,
    Flag = "Visuals/SkeletonThickness",
    Callback = function(Value) ESP_Settings.SkeletonThickness = Value end
})

PlayerESPSection:Toggle({
    Name = "Joint Dots",
    Value = true,
    Flag = "Visuals/JointDots",
    Callback = function(State) ESP_Settings.SkeletonJoints = State end
})

PlayerESPSection:Divider()

local HeadMarkerToggle = PlayerESPSection:Toggle({
    Name = "Head Marker",
    Value = false,
    Flag = "Visuals/HeadMarker",
    Callback = function(State) ESP_Settings.HeadCircle = State end
})

HeadMarkerToggle:Colorpicker({
    Name = "Head Marker Color",
    Value = { 1, 1, 1, 0, false },
    Flag = "Visuals/HeadMarkerColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.HeadMarkerColor = Color3Val or Color3.fromRGB(255, 255, 255) end
})

local HeadMarkerModeDropdown = PlayerESPSection:Dropdown({
    Name = "Head Marker Mode",
    Value = "Circle",
    List = { "Circle", "Dot" },
    Flag = "Visuals/HeadMarkerMode",
    Callback = function(Value)
        if type(Value) == "table" then Value = Value[1] end
        ESP_Settings.HeadMarkerMode = Value or "Circle"
    end
})

PlayerESPSection:Button({
    Name = "Refresh Head Marker Mode",
    Callback = function()
        HeadMarkerModeDropdown:Clear()
        HeadMarkerModeDropdown:BulkAdd({ "Circle", "Dot" })
    end
})

PlayerESPSection:Slider({
    Name = "Head Marker Radius",
    Min = 2,
    Max = 15,
    Value = 3,
    Unit = " px",
    Precise = 0,
    Flag = "Visuals/HeadMarkerRadius",
    Callback = function(Value) ESP_Settings.HeadMarkerRadius = Value end
})

PlayerESPSection:Divider()

PlayerESPSection:Toggle({
    Name = "Health Bar",
    Value = false,
    Flag = "Visuals/HealthBar",
    Callback = function(State) ESP_Settings.HealthBar = State end
})

local HealthBarPositionDropdown = PlayerESPSection:Dropdown({
    Name = "Health Bar Position",
    Value = "Left",
    List = { "Left", "Right", "Top", "Bottom" },
    Flag = "Visuals/HealthBarPosition",
    Callback = function(Value)
        if type(Value) == "table" then Value = Value[1] end
        ESP_Settings.HealthBarPosition = Value or "Left"
    end
})

PlayerESPSection:Button({
    Name = "Refresh Health Bar Position",
    Callback = function()
        HealthBarPositionDropdown:Clear()
        HealthBarPositionDropdown:BulkAdd({ "Left", "Right", "Top", "Bottom" })
    end
})

PlayerESPSection:Toggle({
    Name = "Health Text",
    Value = false,
    Flag = "Visuals/HealthText",
    Callback = function(State) ESP_Settings.HealthText = State end
})

PlayerESPSection:Divider()

local NameToggle = PlayerESPSection:Toggle({
    Name = "Name ESP",
    Value = false,
    Flag = "Visuals/Name",
    Callback = function(State) ESP_Settings.Name = State end
})

NameToggle:Colorpicker({
    Name = "Text Color",
    Value = { 1, 1, 1, 0, false },
    Flag = "Visuals/TextColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.TextColor = Color3Val or Color3.fromRGB(255, 255, 255) end
})

PlayerESPSection:Toggle({
    Name = "Distance ESP",
    Value = false,
    Flag = "Visuals/Distance",
    Callback = function(State) ESP_Settings.Distance = State end
})

PlayerESPSection:Toggle({
    Name = "Team ESP",
    Value = false,
    Flag = "Visuals/Team",
    Callback = function(State) ESP_Settings.Team = State end
})

PlayerESPSection:Toggle({
    Name = "Weapon / Tool ESP",
    Value = false,
    Flag = "Visuals/Tool",
    Callback = function(State) ESP_Settings.Tool = State end
})

PlayerESPSection:Divider()

local TracerToggle = PlayerESPSection:Toggle({
    Name = "Tracer",
    Value = false,
    Flag = "Visuals/Tracer",
    Callback = function(State) ESP_Settings.Tracer = State end
})

TracerToggle:Colorpicker({
    Name = "Tracer Color",
    Value = { 1, 1, 1, 0, false },
    Flag = "Visuals/TracerColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.TracerColor = Color3Val or Color3.fromRGB(255, 255, 255) end
})

local TracerOriginDropdown = PlayerESPSection:Dropdown({
    Name = "Tracer Origin",
    Value = "Bottom",
    List = { "Bottom", "Center", "Top", "Mouse" },
    Flag = "Visuals/TracerOrigin",
    Callback = function(Value)
        if type(Value) == "table" then Value = Value[1] end
        ESP_Settings.TracerOrigin = Value or "Bottom"
    end
})

PlayerESPSection:Button({
    Name = "Refresh Tracer Origin",
    Callback = function()
        TracerOriginDropdown:Clear()
        TracerOriginDropdown:BulkAdd({ "Bottom", "Center", "Top", "Mouse" })
    end
})

PlayerESPSection:Slider({
    Name = "Tracer Thickness",
    Min = 1,
    Max = 5,
    Value = 1,
    Unit = " px",
    Precise = 0,
    Flag = "Visuals/TracerThickness",
    Callback = function(Value) ESP_Settings.TracerThickness = Value end
})

PlayerESPSection:Divider()

local OffScreenToggle = PlayerESPSection:Toggle({
    Name = "Off-Screen Arrows",
    Value = false,
    Flag = "Visuals/OffScreenArrows",
    Callback = function(State) ESP_Settings.OffScreenArrows = State end
})

OffScreenToggle:Colorpicker({
    Name = "Arrow Color",
    Value = { 1, 1, 1, 0, false },
    Flag = "Visuals/OffScreenColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.OffScreenColor = Color3Val or Color3.fromRGB(255, 255, 255) end
})

PlayerESPSection:Slider({
    Name = "Arrow Distance Margin",
    Min = 50,
    Max = 400,
    Value = 200,
    Unit = " px",
    Precise = 0,
    Flag = "Visuals/OffScreenRadius",
    Callback = function(Value) ESP_Settings.OffScreenRadius = Value end
})

PlayerESPSection:Slider({
    Name = "Arrow Size",
    Min = 6,
    Max = 30,
    Value = 12,
    Unit = " px",
    Precise = 0,
    Flag = "Visuals/OffScreenSize",
    Callback = function(Value) ESP_Settings.OffScreenSize = Value end
})

PlayerESPSection:Divider()

local ChamsToggle = PlayerESPSection:Toggle({
    Name = "Chams",
    Value = false,
    Flag = "Visuals/Chams",
    Callback = function(State)
        ESP_Settings.Chams = State
        if not State then
            for _, obj in pairs(ESPObjects) do
                if obj.Chams then obj.Chams.Enabled = false end
            end
        end
    end
})

ChamsToggle:Colorpicker({
    Name = "Chams Fill Color",
    Value = { 0.9, 1, 1, 0, false },
    Flag = "Visuals/ChamsFillColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.ChamsFillColor = Color3Val or Color3.fromRGB(255, 0, 100) end
})

PlayerESPSection:Toggle({
    Name = "Chams Visible Only",
    Value = false,
    Flag = "Visuals/ChamsVisibleOnly",
    Callback = function(State) ESP_Settings.ChamsVisibleOnly = State end
})

PlayerESPSection:Slider({
    Name = "Chams Fill Opacity",
    Min = 0,
    Max = 100,
    Value = 50,
    Unit = "%",
    Precise = 0,
    Flag = "Visuals/ChamsFillOpacity",
    Callback = function(Value) ESP_Settings.ChamsFillTransparency = 1 - (Value / 100) end
})

PlayerESPSection:Slider({
    Name = "Chams Outline Opacity",
    Min = 0,
    Max = 100,
    Value = 100,
    Unit = "%",
    Precise = 0,
    Flag = "Visuals/ChamsOutlineOpacity",
    Callback = function(Value) ESP_Settings.ChamsOutlineTransparency = 1 - (Value / 100) end
})

local ESPSettingsSection = ESPSubTab:Section({
    Name = "Esp Settings",
    Side = "Right"
})

ESPSettingsSection:Slider({
    Name = "Max Distance",
    Min = 100,
    Max = 5000,
    Value = 2000,
    Unit = " studs",
    Precise = 0,
    Flag = "Visuals/MaxDistance",
    Callback = function(Value) ESP_Settings.MaxDistance = Value end
})

ESPSettingsSection:Slider({
    Name = "Text Size",
    Min = 10,
    Max = 22,
    Value = 13,
    Unit = " px",
    Precise = 0,
    Flag = "Visuals/TextSize",
    Callback = function(Value) ESP_Settings.TextSize = Value end
})

local WallColorToggle = ESPSettingsSection:Toggle({
    Name = "Visibility Color (Visible/Hidden)",
    Value = true,
    Flag = "Visuals/WallColor",
    Callback = function(State) ESP_Settings.WallColor = State end
})

WallColorToggle:Colorpicker({
    Name = "Visible Color",
    Value = { 0.38, 1, 1, 0, false },
    Flag = "Visuals/VisibleColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.VisibleColor = Color3Val or Color3.fromRGB(0, 255, 120) end
})

WallColorToggle:Colorpicker({
    Name = "Invisible Color",
    Value = { 0, 1, 1, 0, false },
    Flag = "Visuals/InvisibleColor",
    Callback = function(ValueTable, Color3Val) ESP_Settings.InvisibleColor = Color3Val or Color3.fromRGB(255, 50, 50) end
})

ESPSettingsSection:Toggle({
    Name = "Team Colors",
    Value = false,
    Flag = "Visuals/TeamColors",
    Callback = function(State) ESP_Settings.TeamColors = State end
})

ESPSettingsSection:Toggle({
    Name = "Rainbow Mode",
    Value = false,
    Flag = "Visuals/RainbowMode",
    Callback = function(State) ESP_Settings.Rainbow = State end
})

ESPSettingsSection:Toggle({
    Name = "Ignore Friends",
    Value = false,
    Flag = "Visuals/IgnoreFriends",
    Callback = function(State) ESP_Settings.IgnoreFriends = State end
})

ESPSettingsSection:Toggle({
    Name = "Ignore Dead",
    Value = true,
    Flag = "Visuals/IgnoreDead",
    Callback = function(State) ESP_Settings.IgnoreDead = State end
})

local lastKillAuraAttack = 0
local lastTargetCount = -1

local lastDailyClaimTime = 0
local lastBuyChestTime = 0
local lastOpenCrateTime = 0
local lastAutoSwitchAllTime = 0

applyClientSkinOverride = function()
    local skinName = SkinSettings.SelectedSkin
    if not skinName or skinName == "" then return end

    local weaponsFolder = ReplicatedStorage:FindFirstChild("assets") and ReplicatedStorage.assets:FindFirstChild("weapons")
    if not weaponsFolder then return end

    local targetTemplate = nil
    for _, item in ipairs(weaponsFolder:GetChildren()) do
        if string.lower(item.Name) == string.lower(skinName) then
            targetTemplate = item
            break
        end
    end
    if not targetTemplate then return end

    local templateModel = targetTemplate:FindFirstChild("Weapon Model") or targetTemplate:FindFirstChild("Weapon") or targetTemplate:FindFirstChildWhichIsA("Model")
    if not templateModel then return end

    local templateParts = {}
    for _, part in ipairs(templateModel:GetDescendants()) do
        if part:IsA("BasePart") then
            templateParts[string.lower(part.Name)] = part
        end
    end

    local function applyToPart(activePart, tPart)
        if not activePart or not tPart then return end
        pcall(function()
            if activePart:IsA("MeshPart") and tPart:IsA("MeshPart") then
                if activePart.MeshId ~= tPart.MeshId and tPart.MeshId ~= "" then
                    activePart.MeshId = tPart.MeshId
                end
                if activePart.TextureID ~= tPart.TextureID then
                    activePart.TextureID = tPart.TextureID
                end
            end
            activePart.Color = tPart.Color
            activePart.Material = tPart.Material

            for _, c in ipairs(tPart:GetChildren()) do
                if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("Texture") then
                    local existing = activePart:FindFirstChildOfClass(c.ClassName)
                    if not existing then
                        c:Clone().Parent = activePart
                    elseif existing:IsA("SurfaceAppearance") and c:IsA("SurfaceAppearance") then
                        existing.ColorMap = c.ColorMap
                        existing.MetalnessMap = c.MetalnessMap
                        existing.NormalMap = c.NormalMap
                        existing.RoughnessMap = c.RoughnessMap
                    end
                end
            end
        end)
    end

    local cam = Workspace.CurrentCamera
    if cam then
        for _, camChild in ipairs(cam:GetChildren()) do
            if camChild:IsA("Model") and camChild.Name ~= "AudioListener" then
                local baseFamily = string.match(string.lower(targetTemplate.Name), "^([^_]+)")
                if baseFamily and string.find(string.lower(camChild.Name), baseFamily) then
                    for _, activePart in ipairs(camChild:GetDescendants()) do
                        if activePart:IsA("BasePart") and activePart.Name ~= "RootPart" then
                            local tPart = templateParts[string.lower(activePart.Name)] or templateModel:FindFirstChildWhichIsA("MeshPart")
                            if tPart then
                                applyToPart(activePart, tPart)
                            end
                        end
                    end
                end
            end
        end
    end

    local char = LocalPlayer.Character
    if char then
        local charWM = char:FindFirstChild("WeaponModel")
        if charWM then
            for _, activePart in ipairs(charWM:GetDescendants()) do
                if activePart:IsA("BasePart") and activePart.Name ~= "Handle" and activePart.Name ~= "RootPart" then
                    local tPart = templateParts[string.lower(activePart.Name)] or templateModel:FindFirstChildWhichIsA("MeshPart")
                    if tPart then
                        applyToPart(activePart, tPart)
                    end
                end
            end
        end
    end
end

equipSkin = function(skinName)
    if not skinName or skinName == "" then return end
    SkinSettings.SelectedSkin = string.lower(skinName)
    applyClientSkinOverride()
end

local function autoSkinSwitchLoop()
    if SkinSettings.AutoSwitchAll then
        local now = os.clock()
        if now - lastAutoSwitchAllTime >= (SkinSettings.AutoSwitchAllDelay or 1) then
            lastAutoSwitchAllTime = now
            local allSkins = getAvailableSkins()
            if #allSkins > 0 then
                local randomSkin = allSkins[math.random(1, #allSkins)]
                equipSkin(randomSkin)
            end
        end
    end
end

LocalPlayer.CharacterAdded:Connect(function(char)
    if SkinSettings.AutoEquipOnRespawn and SkinSettings.SelectedSkin ~= "" then
        task.delay(0.5, function()
            equipSkin(SkinSettings.SelectedSkin)
        end)
    end
end)

claimDailyReward = function(dayIndex)
    dayIndex = dayIndex or EventSettings.DailyDayIndex or 5
    local zap = getZapClient()
    if zap and zap.claim_daily_reward then
        pcall(function()
            if type(zap.claim_daily_reward.call) == "function" then
                zap.claim_daily_reward.call(dayIndex)
            elseif type(zap.claim_daily_reward.fire) == "function" then
                zap.claim_daily_reward.fire(dayIndex)
            end
        end)
    end
    if not ZapReliable then
        ZapReliable = ReplicatedStorage:FindFirstChild("ZAP") and ReplicatedStorage.ZAP:FindFirstChild("ZAP_RELIABLE")
    end
    if ZapReliable then
        local b = buffer.create(2)
        buffer.writeu8(b, 0, 28)
        buffer.writeu8(b, 1, dayIndex)
        pcall(function() ZapReliable:FireServer(b, {}) end)
    end
end

buySeashellChest = function()
    local zap = getZapClient()
    if zap and zap.buy_crate_with_currency then
        pcall(function()
            if type(zap.buy_crate_with_currency.call) == "function" then
                zap.buy_crate_with_currency.call("summer_crate", "seashell")
            elseif type(zap.buy_crate_with_currency.fire) == "function" then
                zap.buy_crate_with_currency.fire("summer_crate", "seashell")
            end
        end)
    end
    if not ZapReliable then
        ZapReliable = ReplicatedStorage:FindFirstChild("ZAP") and ReplicatedStorage.ZAP:FindFirstChild("ZAP_RELIABLE")
    end
    if ZapReliable then
        local b = buffer.create(26)
        buffer.writeu8(b, 0, 24)
        buffer.writeu8(b, 1, 10)
        buffer.writeu16(b, 2, 12)
        buffer.writestring(b, 4, "summer_crate")
        buffer.writeu16(b, 16, 8)
        buffer.writestring(b, 18, "seashell")
        pcall(function() ZapReliable:FireServer(b, {}) end)
    end
end

openSummerCrate = function()
    local zap = getZapClient()
    if zap and zap.open_crate then
        pcall(function()
            if type(zap.open_crate.call) == "function" then
                zap.open_crate.call("summer_crate")
            elseif type(zap.open_crate.fire) == "function" then
                zap.open_crate.fire("summer_crate")
            end
        end)
    end
    if not ZapReliable then
        ZapReliable = ReplicatedStorage:FindFirstChild("ZAP") and ReplicatedStorage.ZAP:FindFirstChild("ZAP_RELIABLE")
    end
    if ZapReliable then
        local b = buffer.create(16)
        buffer.writeu8(b, 0, 25)
        buffer.writeu8(b, 1, 98)
        buffer.writeu16(b, 2, 12)
        buffer.writestring(b, 4, "summer_crate")
        pcall(function() ZapReliable:FireServer(b, {}) end)
    end
end

local function autoEventAutomationLoop()
    local now = os.clock()
    if EventSettings.AutoClaimDailySeashells and now - lastDailyClaimTime >= (EventSettings.DailyClaimDelay or 5) then
        lastDailyClaimTime = now
        claimDailyReward(EventSettings.DailyDayIndex)
    end
    if EventSettings.AutoBuySeashellChest and now - lastBuyChestTime >= (EventSettings.BuyChestDelay or 1) then
        lastBuyChestTime = now
        buySeashellChest()
    end
    if EventSettings.AutoOpenSummerCrate and now - lastOpenCrateTime >= (EventSettings.OpenCrateDelay or 1) then
        lastOpenCrateTime = now
        openSummerCrate()
    end
end

RunService.RenderStepped:Connect(function(dt)
    local camera = Workspace.CurrentCamera
    local screenCenter = camera and Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2) or Vector2.new(0, 0)

    if KillAuraFOVCircle then
        local showKillAuraFOV = KillAuraSettings.Enabled and (KillAuraSettings.TargetMode == "Only FOV")
        KillAuraFOVCircle.Visible = showKillAuraFOV
        if showKillAuraFOV then
            KillAuraFOVCircle.Position = screenCenter
            KillAuraFOVCircle.Radius = KillAuraSettings.FOVRadius
            KillAuraFOVCircle.Color = KillAuraSettings.FOVColor
        end
    end

    if SilentAimFOVCircle then
        local showSilentAimFOV = SilentAimSettings.Enabled and SilentAimSettings.ShowFOV
        SilentAimFOVCircle.Visible = showSilentAimFOV
        if showSilentAimFOV then
            SilentAimFOVCircle.Position = screenCenter
            SilentAimFOVCircle.Radius = SilentAimSettings.FOVRadius
            SilentAimFOVCircle.Color = SilentAimSettings.FOVColor
        end
    end

    if SilentAimSettings.Enabled and SilentAimSettings.ShowTracers then
        local target = GetSilentAimTarget()
        if camera and target and target.Part then
            local vp, onScreen = camera:WorldToViewportPoint(target.Part.Position)
            if onScreen and vp.Z > 0 and SilentAimTracerLine then
                SilentAimTracerLine.From = screenCenter
                SilentAimTracerLine.To = Vector2.new(vp.X, vp.Y)
                SilentAimTracerLine.Color = SilentAimSettings.TracerColor
                SilentAimTracerLine.Visible = true
            else
                clearSilentAimTracers()
            end
        else
            clearSilentAimTracers()
        end
    else
        clearSilentAimTracers()
    end

    if SilentAimSettings.Enabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        TriggerSilentAimAttack()
    end

    if KillAuraSettings.Enabled and isLocalPlayerReady() then
        local now = os.clock()
        if now - lastKillAuraAttack >= (KillAuraSettings.AttackDelay or 0.05) then
            lastKillAuraAttack = now
            local targets = GetKillAuraTargets()
            if #targets ~= lastTargetCount then
                lastTargetCount = #targets
                TargetLabel:SetText("Active Targets: " .. #targets)
            end

            for _, tData in ipairs(targets) do
                InstantDamageTarget(tData, KillAuraSettings.HitPartMode)
            end
        end
    else
        if lastTargetCount ~= 0 then
            lastTargetCount = 0
            TargetLabel:SetText("Active Targets: 0")
        end
    end

    if ESP_Settings.Enabled then
        local validRenderKeys = {}

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                validRenderKeys[p.Character] = true
                updateESPForModel(p.Character, p.Name, p)
            end
        end

        for _, botModel in ipairs(getWorkspaceNPCs()) do
            validRenderKeys[botModel] = true
            updateESPForModel(botModel, botModel.Name, nil)
        end

        for entityKey, obj in pairs(ESPObjects) do
            if not validRenderKeys[entityKey] then
                destroyESPObject(obj)
                ESPObjects[entityKey] = nil
            end
        end
    else
        clearAllESPObjects()
    end

    autoEventAutomationLoop()
    autoSkinSwitchLoop()
    applyClientSkinOverride()
    updateAFKMovement(dt)
    updateAutomationLoop()
end)

Bracket:AutoloadConfig()
