local Bracket = loadstring(game:HttpGet("https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/Custom_Obsidian_UI.lua"))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local function disableAntiCheat(character)
    if not character then return end
    local ac = character:FindFirstChild("AntiCheat") or character:FindFirstChild("Anticheat") or character:FindFirstChild("AC")
    if ac then
        pcall(function() ac.Disabled = true end)
        pcall(function() ac:Destroy() end)
    end

    character.ChildAdded:Connect(function(child)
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

task.spawn(function()
    while task.wait(0.5) do
        local char = Workspace:FindFirstChild(LocalPlayer.Name) or LocalPlayer.Character
        if char then
            local ac = char:FindFirstChild("AntiCheat")
            if ac then
                pcall(function() ac.Disabled = true end)
                pcall(function() ac:Destroy() end)
            end
        end
    end
end)

local Window = Bracket:Window({
    Name = "Cryptic x Fluxo PVP",
    Enabled = true,
    Color = Color3.fromRGB(239, 43, 122),
    Position = UDim2.new(0.5, -275, 0.5, -200),
    Size = UDim2.new(0, 550, 0, 400),
    ToggleButton = true
})

local AimbotMainTab = Window:Tab({ Name = "Combat" })
local AimbotSubTab = AimbotMainTab:SubTab({ Name = "Aimbot" })
local TriggerbotSubTab = AimbotMainTab:SubTab({ Name = "Triggerbot (PC)" })
local KillAuraSubTab = AimbotMainTab:SubTab({ Name = "KillAura" })

local VisualsMainTab = Window:Tab({ Name = "Visuals" })
local VisualsSubTab = VisualsMainTab:SubTab({ Name = "Player ESP" })

local CharacterMainTab = Window:Tab({ Name = "Character" })
local CharacterSubTab = CharacterMainTab:SubTab({ Name = "Local Player" })

local AimbotSettings = {
    Enabled = false,
    Active = false,
    AlwaysActive = false,
    Sticky = false,
    Smoothness = 0.5,
    ShowFOV = false,
    FOVColor = Color3.fromRGB(255, 255, 255),
    FOVSize = 90,
    Teamcheck = false,
    Wallcheck = false,
    IgnoreDead = false,
    HeadChance = 50,
    TorsoChance = 50,
    SwitchDelay = 1,
}

local PriorityDropdown
local HitboxDropdown

local AimbotTarget = nil
local BothPart = "Head"
local lastSwitchTime = 0
local AimbotKeyHeld = false

local function getRoot(character)
    return character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("umanoidRootPart"))
end

local function getHumanoid(character)
    character = character or LocalPlayer.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
raycastParams.FilterDescendantsInstances = {}

local function updateRaycastFilter()
    if LocalPlayer.Character then
        raycastParams.FilterDescendantsInstances = { LocalPlayer.Character }
    end
end
updateRaycastFilter()
LocalPlayer.CharacterAdded:Connect(updateRaycastFilter)

local function currentPriority()
    local v = PriorityDropdown and PriorityDropdown.Value
    if type(v) == "table" then
        return v[1] or "Closest to Cursor"
    elseif type(v) == "string" then
        return v
    end
    return "Closest to Cursor"
end

local function currentHitbox()
    local v = HitboxDropdown and HitboxDropdown.Value
    if type(v) == "table" then
        return v[1] or "Head"
    elseif type(v) == "string" then
        return v
    end
    return "Head"
end

local function sameTeam(player)
    if not AimbotSettings.Teamcheck then return false end
    if not LocalPlayer.Team or not player.Team then return false end
    return LocalPlayer.Team == player.Team
end

local getHitboxPosition

local function isVisibleToLocal(targetCharacter, customPos)
    if not targetCharacter or not targetCharacter.Parent then return false end
    local camera = Workspace.CurrentCamera
    if not camera then return false end

    local localChar = LocalPlayer.Character
    if not localChar then return false end

    local targetPos = customPos or getHitboxPosition(targetCharacter)
    if not targetPos then
        local root = getRoot(targetCharacter)
        targetPos = root and root.Position or nil
    end
    if not targetPos then return false end

    local ignoreList = { localChar }

    local function checkLine(originPos)
        local currentOrigin = originPos
        local localRayParams = RaycastParams.new()
        localRayParams.FilterType = Enum.RaycastFilterType.Exclude
        localRayParams.FilterDescendantsInstances = ignoreList
        localRayParams.IgnoreWater = true

        local passes = 0
        while passes < 10 do
            passes = passes + 1
            local dir = targetPos - currentOrigin
            local dist = dir.Magnitude
            if dist < 0.05 then return true end

            local result = Workspace:Raycast(currentOrigin, dir, localRayParams)
            if not result then
                return true
            end

            local hitPart = result.Instance
            if not hitPart then return true end

            if hitPart:IsDescendantOf(targetCharacter) then
                return true
            end

            local isIgnorable = false
            if not hitPart.CanCollide then
                isIgnorable = true
            elseif hitPart.Transparency >= 0.75 then
                isIgnorable = true
            elseif hitPart:IsA("Accessory") or (hitPart.Parent and hitPart.Parent:IsA("Accessory")) then
                isIgnorable = true
            elseif hitPart.Name == "Handle" or hitPart.Name == "HumanoidRootPart" then
                isIgnorable = true
            end

            if isIgnorable then
                table.insert(ignoreList, hitPart)
                localRayParams.FilterDescendantsInstances = ignoreList
                currentOrigin = result.Position + (dir.Unit * 0.1)
            else
                return false
            end
        end
        return false
    end

    if checkLine(camera.CFrame.Position) then
        return true
    end

    local localHead = localChar:FindFirstChild("Head") or getRoot(localChar)
    if localHead then
        local headPos = localHead.Position
        if (headPos - camera.CFrame.Position).Magnitude > 0.5 then
            if checkLine(headPos) then
                return true
            end
        end
    end

    return false
end

local function isKnockedDown(character)
    if not character then return true end
    local root = getRoot(character)
    if not root then return true end

    if root.Position.Y < -200 then
        return true
    end

    local up = root.CFrame.UpVector
    if math.abs(up.Y) < 0.65 then
        return true
    end

    local head = character:FindFirstChild("Head")
    if head and (head.Position.Y - root.Position.Y) < 0.5 then
        return true
    end

    local hum = character:FindFirstChildOfClass("Humanoid")
    if hum then
        if hum.PlatformStand then return true end
        local state = hum:GetState()
        if state == Enum.HumanoidStateType.Physics
            or state == Enum.HumanoidStateType.Ragdoll
            or state == Enum.HumanoidStateType.FallingDown
            or state == Enum.HumanoidStateType.Dead then
            return true
        end
    end

    return false
end

local function isDead(character)
    if not character or not character.Parent then return true end

    local parentName = string.lower(character.Parent.Name)
    if parentName == "debris" or parentName == "dead" or parentName == "knocked" or parentName == "graveyard" then
        return true
    end

    if character:FindFirstChildOfClass("ForceField") then
        return true
    end

    local hum = character:FindFirstChildOfClass("Humanoid")
    if not hum then return true end
    if hum.Health <= 0 or hum.MaxHealth <= 0 then return true end

    local state = hum:GetState()
    if state == Enum.HumanoidStateType.Dead then return true end

    local charHealth = character:GetAttribute("Health") or character:GetAttribute("HP") or hum:GetAttribute("Health") or hum:GetAttribute("HP")
    if type(charHealth) == "number" and charHealth <= 0 then
        return true
    end

    local isKO = character:GetAttribute("KO") or character:GetAttribute("Knocked") or character:GetAttribute("Down") or character:GetAttribute("Downed") or character:GetAttribute("Dead") or character:GetAttribute("IsDead") or character:GetAttribute("KnockedOut") or character:GetAttribute("Dying") or character:GetAttribute("K.O.")
    if isKO == true or (type(isKO) == "number" and isKO > 0) then
        return true
    end

    local statusAttr = character:GetAttribute("Status") or character:GetAttribute("State") or hum:GetAttribute("Status") or hum:GetAttribute("State")
    if type(statusAttr) == "string" then
        local lower = string.lower(statusAttr)
        if string.find(lower, "dead") or string.find(lower, "knock") or string.find(lower, "down") or string.find(lower, "ko") or string.find(lower, "ragdoll") or string.find(lower, "executed") or string.find(lower, "unconscious") then
            return true
        end
    end

    local koVal = character:FindFirstChild("KO") or character:FindFirstChild("Knocked") or character:FindFirstChild("Down") or character:FindFirstChild("Downed") or character:FindFirstChild("Ragdoll") or character:FindFirstChild("Dead") or character:FindFirstChild("IsDead") or character:FindFirstChild("KnockedOut") or character:FindFirstChild("Status") or character:FindFirstChild("State")
    if koVal then
        if koVal:IsA("BoolValue") and koVal.Value == true then
            return true
        elseif (koVal:IsA("NumberValue") or koVal:IsA("IntValue")) and koVal.Value > 0 then
            return true
        elseif koVal:IsA("StringValue") then
            local lower = string.lower(koVal.Value)
            if string.find(lower, "dead") or string.find(lower, "knock") or string.find(lower, "down") or string.find(lower, "ko") or string.find(lower, "ragdoll") or string.find(lower, "executed") then
                return true
            end
        end
    end

    local CollectionService = game:GetService("CollectionService")
    if CollectionService:HasTag(character, "Dead") or CollectionService:HasTag(character, "Knocked") or CollectionService:HasTag(character, "KO") or CollectionService:HasTag(character, "Downed") then
        return true
    end

    return isKnockedDown(character)
end

getHitboxPosition = function(character)
    if not character then return nil end
    local head = character:FindFirstChild("Head")
    local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("LowerTorso")
    
    local choice = currentHitbox()
    if choice == "Torso" then
        return (torso or head) and (torso or head).Position or nil
    elseif choice == "Both" then
        local now = os.clock()
        if now - lastSwitchTime >= math.max(AimbotSettings.SwitchDelay, 0.05) then
            lastSwitchTime = now
            local headW = math.max(AimbotSettings.HeadChance, 0)
            local torsoW = math.max(AimbotSettings.TorsoChance, 0)
            if headW + torsoW <= 0 then headW, torsoW = 50, 50 end
            BothPart = (math.random(1, headW + torsoW) <= headW) and "Head" or "Torso"
        end
        local part = (BothPart == "Head") and (head or torso) or (torso or head)
        return part and part.Position or nil
    else
        return (head or torso) and (head or torso).Position or nil
    end
end

local function anchorPoints(character)
    local pts = {}
    local root = getRoot(character)
    if root then pts[#pts + 1] = root.Position end
    local head = character:FindFirstChild("Head")
    if head then pts[#pts + 1] = head.Position end
    local torso = character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("LowerTorso")
        or character:FindFirstChild("Torso")
    if torso then pts[#pts + 1] = torso.Position end
    return pts
end

local function getAimbotCenter()
    local camera = Workspace.CurrentCamera
    if not camera then return Vector2.new(0, 0) end
    if UserInputService.TouchEnabled or AimbotSettings.AlwaysActive then
        return Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    end
    local mouse = UserInputService:GetMouseLocation()
    local inset = GuiService:GetGuiInset()
    return Vector2.new(mouse.X, mouse.Y - inset.Y)
end

local function isAimbotTargetValid(player)
    if not player or player == LocalPlayer then return false end
    local char = player.Character
    if not char or not char.Parent then return false end
    if AimbotSettings.IgnoreDead and isDead(char) then return false end
    if sameTeam(player) then return false end
    local hitPos = getHitboxPosition(char)
    if not hitPos then return false end
    if AimbotSettings.Wallcheck and not isVisibleToLocal(char, hitPos) then return false end
    return true
end

local function findAimbotTarget()
    local camera = Workspace.CurrentCamera
    if not camera then return nil end

    local center = getAimbotCenter()
    local bestPlayer = nil
    local bestScore = math.huge
    local priority = currentPriority()

    for _, p in ipairs(Players:GetPlayers()) do
        if isAimbotTargetValid(p) then
            local hitPos = getAimbotHitbox and getAimbotHitbox(p.Character) or getHitboxPosition(p.Character)
            if hitPos then
                local vp, onScreen = camera:WorldToViewportPoint(hitPos)
                if onScreen then
                    local screenPos = Vector2.new(vp.X, vp.Y)
                    local distToCenter = (screenPos - center).Magnitude

                    if distToCenter <= AimbotSettings.FOVSize then
                        local score = distToCenter
                        if priority == "Distance" then
                            local r = getRoot(p.Character)
                            local myR = getRoot(LocalPlayer.Character)
                            score = (r and myR) and (r.Position - myR.Position).Magnitude or distToCenter
                        elseif priority == "Lowest Health" then
                            local hum = p.Character:FindFirstChildOfClass("Humanoid")
                            score = hum and hum.Health or distToCenter
                        end

                        if score < bestScore then
                            bestScore = score
                            bestPlayer = p
                        end
                    end
                end
            end
        end
    end
    return bestPlayer
end

local lastFrameTime = os.clock()

RunService.RenderStepped:Connect(function(dt)
    local camera = Workspace.CurrentCamera
    if not camera then return end

    local isTouch = UserInputService.TouchEnabled
    local active = AimbotSettings.Enabled and (isTouch or AimbotSettings.AlwaysActive or AimbotKeyHeld or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
    AimbotSettings.Active = active

    if not active then
        AimbotTarget = nil
        return
    end

    if not isAimbotTargetValid(AimbotTarget) then
        AimbotTarget = findAimbotTarget()
    end

    local target = AimbotTarget
    if not target or not target.Character then return end

    local aimPos = getHitboxPosition(target.Character)
    if not aimPos then return end

    local camPos = camera.CFrame.Position
    local targetCFrame = CFrame.lookAt(camPos, aimPos)

    if AimbotSettings.Sticky or AimbotSettings.Smoothness >= 0.99 then
        camera.CFrame = targetCFrame
    else
        local s = math.clamp(AimbotSettings.Smoothness, 0.01, 1.0)
        local lerpFactor = math.clamp(dt * (4.0 + (s ^ 2.5) * 160.0), 0.01, 1.0)
        camera.CFrame = camera.CFrame:Lerp(targetCFrame, lerpFactor)
    end
end)

local fovCircleOk, fovCircle = pcall(function()
    return Drawing.new("Circle")
end)
local FOVCircle = fovCircleOk and fovCircle or nil
if FOVCircle then
    FOVCircle.Thickness = 1
    FOVCircle.NumSides = 64
    FOVCircle.Filled = false
    FOVCircle.Visible = false
end

RunService.RenderStepped:Connect(function()
    if FOVCircle then
        local camera = Workspace.CurrentCamera
        local visible = AimbotSettings.ShowFOV and camera ~= nil
        FOVCircle.Visible = visible
        if visible then
            if UserInputService.TouchEnabled or AimbotSettings.AlwaysActive then
                local inset = GuiService:GetGuiInset()
                FOVCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2 + inset.Y)
            else
                FOVCircle.Position = UserInputService:GetMouseLocation()
            end
            FOVCircle.Radius = AimbotSettings.FOVSize
            FOVCircle.Color = AimbotSettings.FOVColor
        end
    end
end)



local TriggerbotSettings = {
    Enabled = false,
    KeyHeld = false,
    AlwaysOn = false,
    ReactionDelay = 0,
    HitboxFilter = "Any Part",
    Wallcheck = false,
    IgnoreDead = false,
    Teamcheck = false,
}
local TriggerbotTargetHitPos = nil

local KillAuraSettings = {
    Enabled = false,
    HitHash = "56d2123a3d",
    ReloadHash = "2r232a424fh3a",
    AmmoValue = 13,
    MaxDistance = 300,
    FireGap = 0.03,
    ShotDelay = 0.01,
    CycleGap = 0.06,
    JitterAmount = 0.02,
    HitRetries = 2,
    MinShotInterval = 0.12,
    MaxSameTarget = 2,
    OnlyNearest = true,
    SkipForceField = true,
    SkipTeammates = true,
    AutoReload = true,
    ReloadEvery = 8,
    ReloadDelay = 0.08,
    AimFOV = 360,
    AimFOVEnabled = true,
    AntiWallBang = true,
    AWBExtraDelay = 0.15,
}

local KillAuraState = {
    Token = 0,
    LastShotAt = 0,
    LastShotPlayer = nil,
    SameTargetCount = 0,
    ShotCounter = 0,
}
local KillAuraRemote = nil

local function isKillAuraTeammate(player)
    if not player then return false end
    if not LocalPlayer.Team or not player.Team then return false end
    return LocalPlayer.Team == player.Team
end

local function hasForceField(character)
    return character and character:FindFirstChildOfClass("ForceField") ~= nil
end

local function getKillAuraOrigin()
    local character = LocalPlayer.Character
    if not character then return nil end

    local tool = character:FindFirstChildOfClass("Tool")
    if tool then
        for _, name in ipairs({ "Muzzle", "Fire", "Barrel", "Handle" }) do
            local part = tool:FindFirstChild(name, true)
            if part and part:IsA("BasePart") then
                return part.Position
            end
        end

        local anyPart = tool:FindFirstChildWhichIsA("BasePart")
        if anyPart then
            return anyPart.Position
        end
    end

    local head = character:FindFirstChild("Head")
    if head then return head.Position end

    local root = getRoot(character)
    return root and root.Position or nil
end

local function isInKillAuraFOV(worldPos)
    if not KillAuraSettings.AimFOVEnabled or KillAuraSettings.AimFOV >= 360 then
        return true
    end

    local camera = Workspace.CurrentCamera
    if not camera then return true end

    local localPos = camera.CFrame:PointToObjectSpace(worldPos)
    if localPos.Z > -0.1 then
        return false
    end

    local half = KillAuraSettings.AimFOV * 0.5
    local xAngle = math.abs(math.deg(math.atan2(localPos.X, -localPos.Z)))
    local yAngle = math.abs(math.deg(math.atan2(localPos.Y, -localPos.Z)))
    return xAngle <= half and yAngle <= half
end

local function getKillAuraHitParts(character)
    local out = {}
    for _, name in ipairs({ "Head", "UpperTorso", "Torso", "HumanoidRootPart", "LowerTorso" }) do
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            out[#out + 1] = part
        end
    end
    return out
end

local function isKillAuraPathClear(origin, hitPos, targetCharacter)
    local dir = hitPos - origin
    local dist = dir.Magnitude
    if dist < 0.4 then return true end

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater = true
    if LocalPlayer.Character then
        rayParams.FilterDescendantsInstances = { LocalPlayer.Character }
    end

    local result = Workspace:Raycast(origin, dir.Unit * dist, rayParams)
    if not result then return true end
    return result.Instance and result.Instance:IsDescendantOf(targetCharacter)
end

local function getBestKillAuraHit(origin, targetCharacter)
    local parts = getKillAuraHitParts(targetCharacter)
    for _, part in ipairs(parts) do
        if isInKillAuraFOV(part.Position) then
            return part, part.Position
        end
    end
    return nil, nil
end

local function getCombatSendRequest()
    local rep = game:GetService("ReplicatedStorage")
    local zexis = rep:FindFirstChild("ZexisShared")
    if zexis then
        local packages = zexis:FindFirstChild("Packages")
        if packages then
            local index = packages:FindFirstChild("_Index")
            if index then
                for _, child in ipairs(index:GetChildren()) do
                    if string.find(string.lower(child.Name), "sleitnick_knit") then
                        local knit = child:FindFirstChild("knit")
                        local services = knit and knit:FindFirstChild("Services")
                        local combat = services and services:FindFirstChild("CombatService")
                        local re = combat and combat:FindFirstChild("RE")
                        local sendReq = re and re:FindFirstChild("SendRequest")
                        if sendReq then return sendReq end
                    end
                end
            end
        end
    end
    local sendReq = rep:FindFirstChild("SendRequest", true)
    if sendReq then return sendReq end

    for _, obj in ipairs(rep:GetDescendants()) do
        if obj:IsA("RemoteEvent") and string.lower(obj.Name) == "sendrequest" then
            return obj
        end
    end
    return nil
end

local function resolveKillAuraRemote()
    local sendReq = getCombatSendRequest()
    if sendReq then return sendReq end

    local ok, result = pcall(function()
        return game:GetService("ReplicatedStorage").ZexisShared.Packages._Index["sleitnick_knit@1.4.7"].knit.Services.CombatService.RE.SendRequest
    end)
    if ok and result and typeof(result) == "Instance" then
        return result
    end

    return nil
end

local function newUID()
    return "{" .. string.upper(string.gsub("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx", "[xy]", function(char)
        local value = (char == "x") and math.random(0, 15) or math.random(8, 11)
        return string.format("%x", value)
    end)) .. "}"
end

local function fireKillAuraReload(remote)
    local ok = pcall(function()
        remote:FireServer(KillAuraSettings.ReloadHash, {})
    end)
    if ok then
        KillAuraState.ShotCounter = 0
    end
end

local function maybeKillAuraAutoReload(remote)
    if KillAuraSettings.AutoReload and KillAuraState.ShotCounter >= KillAuraSettings.ReloadEvery then
        task.wait(KillAuraSettings.ReloadDelay)
        fireKillAuraReload(remote)
    end
end

local function fireKillAuraShot(remote, targetPlayer, targetCharacter, hitPart, hitPos)
    local now = tick()
    if now - KillAuraState.LastShotAt < KillAuraSettings.MinShotInterval then
        task.wait(KillAuraSettings.MinShotInterval - (now - KillAuraState.LastShotAt))
    end

    local origin = getKillAuraOrigin()
    if not origin then return false end
    if not targetCharacter or not targetCharacter.Parent then return false end
    if isDead(targetCharacter) then return false end
    if KillAuraSettings.SkipTeammates and isKillAuraTeammate(targetPlayer) then return false end
    if KillAuraSettings.SkipForceField and hasForceField(targetCharacter) then return false end

    local bestPart, bestPos = getBestKillAuraHit(origin, targetCharacter)
    if bestPart and bestPos then
        hitPart = bestPart
        hitPos = bestPos
    end

    if not hitPart or not hitPos then return false end

    local pathClear = isKillAuraPathClear(origin, hitPos, targetCharacter)
    if not pathClear then
        if not KillAuraSettings.AntiWallBang then
            return false
        end

        task.wait(KillAuraSettings.AWBExtraDelay)
        origin = getKillAuraOrigin() or origin
        local retryPart, retryPos = getBestKillAuraHit(origin, targetCharacter)
        if not retryPart or not retryPos then return false end
        hitPart, hitPos = retryPart, retryPos
        if not isKillAuraPathClear(origin, hitPos, targetCharacter) then return false end
    end

    local uid = newUID()
    local fireOk = pcall(function()
        remote:FireServer("Fire", { { Direction = hitPos, Origin = origin, UID = uid } }, KillAuraSettings.AmmoValue)
    end)
    if not fireOk then return false end

    if KillAuraSettings.FireGap > 0 then
        task.wait(KillAuraSettings.FireGap)
    end

    local sentHit = false
    for _ = 1, KillAuraSettings.HitRetries do
        if not targetCharacter or not targetCharacter.Parent or isDead(targetCharacter) then
            break
        end

        local currentOrigin = getKillAuraOrigin() or origin
        local retryPart, retryPos = getBestKillAuraHit(currentOrigin, targetCharacter)
        if not retryPart or not retryPos then
            break
        end
        if not isKillAuraPathClear(currentOrigin, retryPos, targetCharacter) then
            break
        end

        local hitOk = pcall(function()
            remote:FireServer(KillAuraSettings.HitHash, targetCharacter, retryPart, uid, retryPos)
        end)
        if hitOk then
            sentHit = true
            break
        end

        task.wait(0.02)
    end

    if not sentHit then return false end

    KillAuraState.LastShotAt = tick()
    KillAuraState.ShotCounter = KillAuraState.ShotCounter + 1

    if KillAuraSettings.ShotDelay > 0 then
        task.wait(KillAuraSettings.ShotDelay + math.random() * KillAuraSettings.JitterAmount)
    end

    maybeKillAuraAutoReload(remote)
    return true
end

local function getKillAuraTargets()
    local origin = getKillAuraOrigin()
    if not origin then return {} end

    local targets = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character.Parent then
            local character = player.Character
            if not isDead(character) then
                if (not KillAuraSettings.SkipTeammates or not isKillAuraTeammate(player))
                    and (not KillAuraSettings.SkipForceField or not hasForceField(character)) then
                    local root = getRoot(character)
                    if root then
                        local dist = (origin - root.Position).Magnitude
                        if dist <= KillAuraSettings.MaxDistance then
                            local part, hitPos = getBestKillAuraHit(origin, character)
                            if part and hitPos then
                                targets[#targets + 1] = {
                                    Player = player,
                                    Character = character,
                                    Root = root,
                                    Part = part,
                                    HitPos = hitPos,
                                    Distance = dist,
                                }
                            end
                        end
                    end
                end
            end
        end
    end

    table.sort(targets, function(a, b)
        return a.Distance < b.Distance
    end)

    if KillAuraSettings.OnlyNearest and targets[1] then
        return { targets[1] }
    end

    return targets
end

local function setKillAuraEnabled(state)
    KillAuraSettings.Enabled = state
    if state then
        KillAuraState.Token = KillAuraState.Token + 1
        KillAuraState.LastShotPlayer = nil
        KillAuraState.SameTargetCount = 0
        local loopToken = KillAuraState.Token

        task.spawn(function()
            while KillAuraSettings.Enabled and KillAuraState.Token == loopToken do
                local remote = KillAuraRemote
                if not remote or not remote.Parent then
                    KillAuraRemote = resolveKillAuraRemote()
                    remote = KillAuraRemote
                end
                if remote then
                    local targets = getKillAuraTargets()
                    if #targets == 0 then
                        KillAuraState.LastShotPlayer = nil
                        KillAuraState.SameTargetCount = 0
                    else
                        for _, targetEntry in ipairs(targets) do
                            if not KillAuraSettings.Enabled or KillAuraState.Token ~= loopToken then
                                break
                            end

                            local player = targetEntry.Player
                            if player == KillAuraState.LastShotPlayer then
                                KillAuraState.SameTargetCount = KillAuraState.SameTargetCount + 1
                                if KillAuraState.SameTargetCount > KillAuraSettings.MaxSameTarget and #targets > 1 then
                                    continue
                                end
                            else
                                KillAuraState.LastShotPlayer = player
                                KillAuraState.SameTargetCount = 1
                            end

                            fireKillAuraShot(
                                remote,
                                targetEntry.Player,
                                targetEntry.Character,
                                targetEntry.Part,
                                targetEntry.HitPos
                            )
                        end
                    end
                end

                task.wait(KillAuraSettings.CycleGap)
            end
        end)
    else
        KillAuraState.Token = KillAuraState.Token + 1
        KillAuraState.LastShotPlayer = nil
        KillAuraState.SameTargetCount = 0
    end
end

local function redirectSilentShots(args)
    if not TriggerbotSettings.Enabled then return end
    if type(args) ~= "table" or #args < 1 then return end

    local action = args[1]
    if type(action) == "string" then
        local lowerAct = string.lower(action)
        if lowerAct == "ping" or lowerAct == "equip" or lowerAct == "unequip" or lowerAct == "chat" or lowerAct == "emote" then
            return
        end
    end

    local targetHitPos = TriggerbotTargetHitPos
    if not targetHitPos then return end

    for argIndex = 1, #args do
        local bulletData = args[argIndex]
        if type(bulletData) == "table" then
            local function redirectBullet(bullet)
                if type(bullet) ~= "table" then return end
                local origin = bullet.Origin or bullet.origin or bullet.Position or bullet.position or bullet.CFrame or bullet.cframe
                if typeof(origin) == "CFrame" then origin = origin.Position end
                
                if origin and typeof(origin) == "Vector3" then
                    local newDir = targetHitPos - origin
                    if newDir.Magnitude > 0.001 then
                        if bullet.Direction ~= nil then bullet.Direction = newDir end
                        if bullet.direction ~= nil then bullet.direction = newDir end
                        if bullet.Dir ~= nil then bullet.Dir = newDir end
                        if bullet.dir ~= nil then bullet.dir = newDir end
                        if bullet.Vector ~= nil then bullet.Vector = newDir end
                        if bullet.vector ~= nil then bullet.vector = newDir end
                    end
                end
                
                if bullet.Hit ~= nil then bullet.Hit = targetHitPos end
                if bullet.hit ~= nil then bullet.hit = targetHitPos end
                if bullet.Target ~= nil then bullet.Target = targetHitPos end
                if bullet.target ~= nil then bullet.target = targetHitPos end
                if bullet.EndPosition ~= nil then bullet.EndPosition = targetHitPos end
                if bullet.endPosition ~= nil then bullet.endPosition = targetHitPos end
                if bullet.Destination ~= nil then bullet.Destination = targetHitPos end
                if bullet.destination ~= nil then bullet.destination = targetHitPos end
                if bullet.HitPosition ~= nil then bullet.HitPosition = targetHitPos end
                if bullet.hitPosition ~= nil then bullet.hitPosition = targetHitPos end
                if bullet.Point ~= nil then bullet.Point = targetHitPos end
                if bullet.point ~= nil then bullet.point = targetHitPos end
            end

            if bulletData[1] and type(bulletData[1]) == "table" then
                for _, bullet in ipairs(bulletData) do
                    redirectBullet(bullet)
                end
            else
                redirectBullet(bulletData)
            end
        elseif typeof(bulletData) == "Vector3" and argIndex > 1 then
            args[argIndex] = targetHitPos
        end
    end
end

task.spawn(function()
    task.wait(0.5)
    local sendRequestRemote = getCombatSendRequest()

    if hookmetamethod then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if (method == "FireServer" or method == "fireServer") then
                local origArgs = { ... }
                local selfName = type(self) == "userdata" and string.lower(self.Name) or ""
                local isTargetRemote = (sendRequestRemote and (self == sendRequestRemote or rawequal(self, sendRequestRemote)))
                    or string.find(selfName, "sendrequest")
                    or string.find(selfName, "re")
                    or string.find(selfName, "combat")
                    or string.find(selfName, "fire")
                    or string.find(selfName, "shoot")
                    or string.find(selfName, "gun")
                    or string.find(selfName, "weapon")
                    or string.find(selfName, "bullet")
                    or (origArgs[1] and type(origArgs[1]) == "string" and (string.find(string.lower(origArgs[1]), "fire") or string.find(string.lower(origArgs[1]), "shoot") or string.find(string.lower(origArgs[1]), "attack")))

                if isTargetRemote then
                    pcall(redirectSilentShots, origArgs)
                end
            end
            return oldNamecall(self, ...)
        end)
    elseif hookfunction then
        local remote = sendRequestRemote or getCombatSendRequest()
        if remote and remote.FireServer then
            local oldFireServer
            oldFireServer = hookfunction(remote.FireServer, function(self, ...)
                local origArgs = { ... }
                pcall(redirectSilentShots, origArgs)
                return oldFireServer(self, ...)
            end)
        end
    end
end)

local triggerbotLastClick = 0
local VirtualInputManager = game:GetService("VirtualInputManager")

local function fireTriggerClick()
    pcall(function()
        if mouse1click then
            mouse1click()
        elseif mouse1press and mouse1release then
            mouse1press()
            task.wait(0.01)
            mouse1release()
        elseif VirtualInputManager then
            local mousePos = UserInputService:GetMouseLocation()
            VirtualInputManager:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, true, game, 0)
            task.wait(0.01)
            VirtualInputManager:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, false, game, 0)
        end
    end)
end

local function getPlayerFromPart(part)
    if not part then return nil, nil end
    local current = part
    while current and current ~= Workspace and current ~= game do
        if current:IsA("Model") then
            local player = Players:GetPlayerFromCharacter(current)
            if player then
                return player, current
            end
        end
        current = current.Parent
    end
    return nil, nil
end

local function isTriggerbotAllowedPart(part)
    if not part then return false end
    if TriggerbotSettings.HitboxFilter == "Any Part" then return true end

    local partName = string.lower(part.Name)
    local parentName = part.Parent and string.lower(part.Parent.Name) or ""

    if TriggerbotSettings.HitboxFilter == "Head Only" then
        return partName == "head"
            or parentName == "head"
            or string.find(partName, "head") ~= nil
            or string.find(parentName, "head") ~= nil
    end

    if TriggerbotSettings.HitboxFilter == "Torso Only" then
        return partName == "uppertorso"
            or partName == "lowertorso"
            or partName == "torso"
            or parentName == "uppertorso"
            or parentName == "lowertorso"
            or parentName == "torso"
            or string.find(partName, "torso") ~= nil
            or string.find(parentName, "torso") ~= nil
            or partName == "humanoidrootpart"
    end

    return true
end

local function getTriggerbotCandidateParts(character)
    local parts = {}
    local seen = {}

    local function addPart(part)
        if part and not seen[part] then
            seen[part] = true
            parts[#parts + 1] = part
        end
    end

    local head = character:FindFirstChild("Head")
    local upperTorso = character:FindFirstChild("UpperTorso")
    local lowerTorso = character:FindFirstChild("LowerTorso")
    local torso = character:FindFirstChild("Torso")
    local root = getRoot(character)

    if TriggerbotSettings.HitboxFilter == "Head Only" then
        addPart(head)
    elseif TriggerbotSettings.HitboxFilter == "Torso Only" then
        addPart(upperTorso)
        addPart(lowerTorso)
        addPart(torso)
        addPart(root)
    else
        addPart(head)
        addPart(upperTorso)
        addPart(lowerTorso)
        addPart(torso)
        addPart(root)
    end

    return parts
end

local function getTriggerbotCursorTolerance(character, camera, preferredPart)
    local minTol, maxTol, heightScale

    if TriggerbotSettings.HitboxFilter == "Head Only" then
        minTol, maxTol, heightScale = 6, 14, 0.12
    elseif TriggerbotSettings.HitboxFilter == "Torso Only" then
        minTol, maxTol, heightScale = 8, 18, 0.16
    else
        minTol, maxTol, heightScale = 7, 16, 0.14
    end

    local root = getRoot(character)
    local head = character and character:FindFirstChild("Head")
    if head and root then
        local headPoint, headOnScreen = camera:WorldToViewportPoint(head.Position)
        local rootPoint, rootOnScreen = camera:WorldToViewportPoint(root.Position)
        if headOnScreen and rootOnScreen then
            local projectedHeight = math.abs(headPoint.Y - rootPoint.Y)
            local tolerance = math.clamp(projectedHeight * heightScale, minTol, maxTol)

            if preferredPart and preferredPart.Name == "Head" then
                tolerance = math.max(minTol, tolerance - 2)
            end

            return tolerance
        end
    end

    return maxTol
end

local function getScreenDistanceToPoint(camera, mousePos, worldPos)
    if not camera or not worldPos then return math.huge, false end
    local screenPoint, onScreen = camera:WorldToViewportPoint(worldPos)
    if not onScreen then return math.huge, false end
    return (Vector2.new(screenPoint.X, screenPoint.Y) - mousePos).Magnitude, true
end

local function findBestTriggerbotScreenTarget(camera, mousePos)
    local bestPlayer = nil
    local bestChar = nil
    local bestPart = nil
    local bestPos = nil
    local bestDist = math.huge

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character.Parent then
            if TriggerbotSettings.Teamcheck and sameTeam(p) then continue end
            if TriggerbotSettings.IgnoreDead and isDead(p.Character) then continue end

            local char = p.Character

            for _, part in ipairs(getTriggerbotCandidateParts(char)) do
                local dist2d, onScreen = getScreenDistanceToPoint(camera, mousePos, part.Position)
                if onScreen then
                    local maxCursorDist = getTriggerbotCursorTolerance(char, camera, part)
                    if dist2d <= maxCursorDist and dist2d < bestDist then
                        bestDist = dist2d
                        bestPlayer = p
                        bestChar = char
                        bestPart = part
                        bestPos = part.Position
                    end
                end
            end
        end
    end

    return bestPlayer, bestChar, bestPart, bestPos
end

task.spawn(function()
    while task.wait(0.01) do
        if TriggerbotSettings.Enabled then
            local active = TriggerbotSettings.AlwaysOn or TriggerbotSettings.KeyHeld or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            if active then
                local camera = Workspace.CurrentCamera
                local mousePos = UserInputService:GetMouseLocation()
                if camera then
                    local ray = camera:ScreenPointToRay(mousePos.X, mousePos.Y)
                    
                    local includeList = {}
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LocalPlayer and p.Character then
                            table.insert(includeList, p.Character)
                        end
                    end
                    
                    local localRayParams = RaycastParams.new()
                    localRayParams.FilterType = Enum.RaycastFilterType.Include
                    localRayParams.FilterDescendantsInstances = includeList
                    
                    local maxDist = 100000
                    local res = nil
                    
                    if Workspace.Spherecast then
                        pcall(function()
                            res = Workspace:Spherecast(ray.Origin, 1.15, ray.Direction * maxDist, localRayParams)
                        end)
                    end
                    if not res then
                        res = Workspace:Raycast(ray.Origin, ray.Direction * maxDist, localRayParams)
                    end
                    
                    local targetPlayer = nil
                    local targetChar = nil
                    local hitPart = nil
                    local hitPos = nil
                    
                    if res and res.Instance then
                        hitPart = res.Instance
                        hitPos = res.Position
                        targetPlayer, targetChar = getPlayerFromPart(hitPart)
                    end

                    local hasPreciseAim = false
                    if targetPlayer and targetChar and hitPos and isTriggerbotAllowedPart(hitPart) then
                        local cursorDist, onScreen = getScreenDistanceToPoint(camera, mousePos, hitPos)
                        if onScreen then
                            local allowedDist = getTriggerbotCursorTolerance(targetChar, camera, hitPart)
                            hasPreciseAim = cursorDist <= allowedDist
                        end
                    end

                    if not hasPreciseAim then
                        local fallbackPlayer, fallbackChar, fallbackPart, fallbackPos = findBestTriggerbotScreenTarget(camera, mousePos)
                        if fallbackPlayer then
                            targetPlayer = fallbackPlayer
                            targetChar = fallbackChar
                            hitPart = fallbackPart
                            hitPos = fallbackPos
                            hasPreciseAim = true
                        else
                            targetPlayer = nil
                            targetChar = nil
                            hitPart = nil
                            hitPos = nil
                        end
                    end

                    if targetPlayer and targetPlayer ~= LocalPlayer and targetChar and targetChar.Parent then
                        local valid = true
                        if TriggerbotSettings.Teamcheck and sameTeam(targetPlayer) then valid = false end
                        if TriggerbotSettings.IgnoreDead and isDead(targetChar) then valid = false end
                        if TriggerbotSettings.Wallcheck and hitPos and not isVisibleToLocal(targetChar, hitPos) then valid = false end

                        if valid and not isTriggerbotAllowedPart(hitPart) then
                            valid = false
                        end
                        
                        if valid then
                            TriggerbotTargetHitPos = hitPos
                            local now = os.clock()
                            local delaySec = (TriggerbotSettings.ReactionDelay or 0) / 1000
                            if now - triggerbotLastClick >= (0.1 + delaySec) then
                                triggerbotLastClick = now
                                task.spawn(fireTriggerClick)
                            end
                        else
                            TriggerbotTargetHitPos = nil
                        end
                    else
                        TriggerbotTargetHitPos = nil
                    end
                else
                    TriggerbotTargetHitPos = nil
                end
            else
                TriggerbotTargetHitPos = nil
            end
        else
            TriggerbotTargetHitPos = nil
        end
    end
end)

local AimbotSection = AimbotSubTab:Section({
    Name = "Aimbot Controls",
    Side = "Left"
})

AimbotSection:Divider({ Text = "Controls" })

local EnableAimbotToggle = AimbotSection:Toggle({
    Name = "Enable Aimbot",
    Value = false,
    Flag = "Aimbot/Enabled",
    Callback = function(State)
        AimbotSettings.Enabled = State
        if not State then
            AimbotTarget = nil
            local hum = getHumanoid(LocalPlayer.Character)
            if hum then hum.AutoRotate = true end
        end
    end
})
EnableAimbotToggle:Keybind({
    Value = Enum.KeyCode.N,
    Mode = "Toggle",
    Flag = "Aimbot/EnabledKeybind"
})

AimbotSection:Keybind({
    Name = "Aimbot Key (Hold)",
    Value = "MouseButton2",
    Mode = "Hold",
    Flag = "Aimbot/Key",
    Callback = function(State)
        AimbotKeyHeld = State
        if not State then
            AimbotTarget = nil
            local hum = getHumanoid(LocalPlayer.Character)
            if hum then hum.AutoRotate = true end
        end
    end
})

AimbotSection:Toggle({
    Name = "Always Active",
    Value = false,
    Flag = "Aimbot/AlwaysActive",
    Callback = function(State)
        AimbotSettings.AlwaysActive = State
    end
})

AimbotSection:Toggle({
    Name = "Sticky Aim",
    Value = false,
    Flag = "Aimbot/Sticky",
    Callback = function(State)
        AimbotSettings.Sticky = State
        if not State then AimbotTarget = nil end
    end
})

local function refreshDropdown(Dropdown, List)
    Dropdown:Clear()
    Dropdown:BulkAdd(List)
end

local PriorityDropdownList = {
    "Closest to Cursor",
    "Distance",
    "Lowest Health"
}

PriorityDropdown = AimbotSection:Dropdown({
    Name = "Target Priority",
    Value = "Closest to Cursor",
    List = PriorityDropdownList,
    Flag = "Aimbot/Priority"
})

AimbotSection:Button({
    Name = "Refresh Target Priority",
    Callback = function()
        refreshDropdown(PriorityDropdown, PriorityDropdownList)
    end
})

local HitboxDropdownList = {
    "Head",
    "Torso",
    "Both"
}

HitboxDropdown = AimbotSection:Dropdown({
    Name = "Hitpart",
    Value = "Head",
    List = HitboxDropdownList,
    Flag = "Aimbot/Hitbox"
})

AimbotSection:Button({
    Name = "Refresh Hitpart",
    Callback = function()
        refreshDropdown(HitboxDropdown, HitboxDropdownList)
    end
})

AimbotSection:Divider({ Text = "Target Switch" })
AimbotSection:Label({ Text = "Note: Target Switch only applies when Hitpart is 'Both'" })

AimbotSection:Slider({
    Name = "Head Chance",
    Min = 0,
    Max = 100,
    Value = 50,
    Unit = "%",
    Precise = 0,
    Flag = "Aimbot/HeadChance",
    Callback = function(Value)
        AimbotSettings.HeadChance = Value
    end
})

AimbotSection:Slider({
    Name = "Torso Chance",
    Min = 0,
    Max = 100,
    Value = 50,
    Unit = "%",
    Precise = 0,
    Flag = "Aimbot/TorsoChance",
    Callback = function(Value)
        AimbotSettings.TorsoChance = Value
    end
})

AimbotSection:Slider({
    Name = "Switch Delay",
    Min = 0,
    Max = 5000,
    Value = 1000,
    Unit = " ms",
    Precise = 0,
    Flag = "Aimbot/SwitchDelay",
    Callback = function(Value)
        AimbotSettings.SwitchDelay = Value / 1000
    end
})

local AimbotSettingsSection = AimbotSubTab:Section({
    Name = "Aimbot Settings",
    Side = "Right"
})

AimbotSettingsSection:Divider({ Text = "Settings & Checks" })

AimbotSettingsSection:Slider({
    Name = "Smoothness",
    Min = 1,
    Max = 100,
    Value = 50,
    Unit = "%",
    Precise = 0,
    Flag = "Aimbot/Smoothness",
    Callback = function(Value)
        AimbotSettings.Smoothness = Value / 100
    end
})

AimbotSettingsSection:Toggle({
    Name = "Show FOV",
    Value = false,
    Flag = "Aimbot/ShowFOV",
    Callback = function(State)
        AimbotSettings.ShowFOV = State
    end
})

AimbotSettingsSection:Colorpicker({
    Name = "FOV Color",
    Value = { 0, 0, 1, 0, false },
    Flag = "Aimbot/FOVColor",
    Callback = function(ValueTable, Color3Val)
        AimbotSettings.FOVColor = Color3Val or Color3.fromRGB(255, 255, 255)
    end
})

AimbotSettingsSection:Slider({
    Name = "FOV Size",
    Min = 20,
    Max = 500,
    Value = 90,
    Unit = " px",
    Precise = 0,
    Flag = "Aimbot/FOVSize",
    Callback = function(Value)
        AimbotSettings.FOVSize = Value
    end
})

AimbotSettingsSection:Toggle({
    Name = "Team Check",
    Value = false,
    Flag = "Aimbot/Teamcheck",
    Callback = function(State)
        AimbotSettings.Teamcheck = State
    end
})

AimbotSettingsSection:Toggle({
    Name = "Wall Check",
    Value = false,
    Flag = "Aimbot/Wallcheck",
    Callback = function(State)
        AimbotSettings.Wallcheck = State
    end
})

AimbotSettingsSection:Toggle({
    Name = "Ignore Dead",
    Value = false,
    Flag = "Aimbot/IgnoreDead",
    Callback = function(State)
        AimbotSettings.IgnoreDead = State
    end
})



local TriggerbotSection = TriggerbotSubTab:Section({
    Name = "Triggerbot Controls",
    Side = "Left"
})

TriggerbotSection:Divider({ Text = "Controls" })

local EnableTriggerbotToggle = TriggerbotSection:Toggle({
    Name = "Enable Triggerbot",
    Value = false,
    Flag = "Triggerbot/Enabled",
    Callback = function(State)
        TriggerbotSettings.Enabled = State
    end
})
EnableTriggerbotToggle:Keybind({
    Value = Enum.KeyCode.M,
    Mode = "Toggle",
    Flag = "Triggerbot/EnabledKeybind"
})

TriggerbotSection:Keybind({
    Name = "Triggerbot Key (Hold)",
    Value = "MouseButton2",
    Mode = "Hold",
    Flag = "Triggerbot/Key",
    Callback = function(State)
        TriggerbotSettings.KeyHeld = State
    end
})

TriggerbotSection:Toggle({
    Name = "Always On",
    Value = false,
    Flag = "Triggerbot/AlwaysOn",
    Callback = function(State)
        TriggerbotSettings.AlwaysOn = State
    end
})

local TriggerbotHitboxFilterList = {
    "Any Part",
    "Head Only",
    "Torso Only"
}

local TriggerbotHitboxFilterDropdown = TriggerbotSection:Dropdown({
    Name = "Hitpart Filter",
    Value = "Any Part",
    List = TriggerbotHitboxFilterList,
    Flag = "Triggerbot/HitboxFilter",
    Callback = function(Value)
        local v = type(Value) == "table" and Value[1] or Value
        TriggerbotSettings.HitboxFilter = v or "Any Part"
    end
})

TriggerbotSection:Button({
    Name = "Refresh Hitpart Filter",
    Callback = function()
        refreshDropdown(TriggerbotHitboxFilterDropdown, TriggerbotHitboxFilterList)
    end
})

TriggerbotSection:Slider({
    Name = "Reaction Delay",
    Min = 0,
    Max = 500,
    Value = 0,
    Unit = " ms",
    Precise = 0,
    Flag = "Triggerbot/ReactionDelay",
    Callback = function(Value)
        TriggerbotSettings.ReactionDelay = Value
    end
})



local TriggerbotSettingsSection = TriggerbotSubTab:Section({
    Name = "Triggerbot Settings",
    Side = "Right"
})

TriggerbotSettingsSection:Divider({ Text = "Settings & Checks" })

TriggerbotSettingsSection:Toggle({
    Name = "Wall Check",
    Value = false,
    Flag = "Triggerbot/Wallcheck",
    Callback = function(State)
        TriggerbotSettings.Wallcheck = State
    end
})

local KillAuraSection = KillAuraSubTab:Section({
    Name = "KillAura",
    Side = "Left"
})

KillAuraSection:Divider({ Text = "KillAura Controls" })

local EnableKillAuraToggle = KillAuraSection:Toggle({
    Name = "Enable KillAura",
    Value = false,
    Flag = "KillAura/Enabled",
    Callback = function(State)
        setKillAuraEnabled(State)
    end
})
EnableKillAuraToggle:Keybind({
    Value = Enum.KeyCode.K,
    Mode = "Toggle",
    Flag = "KillAura/EnabledKeybind"
})

KillAuraSection:Toggle({
    Name = "AntiWallBang",
    Value = true,
    Flag = "KillAura/AntiWallBang",
    Callback = function(State)
        KillAuraSettings.AntiWallBang = State
    end
})

KillAuraSection:Toggle({
    Name = "Skip Teammates",
    Value = true,
    Flag = "KillAura/SkipTeammates",
    Callback = function(State)
        KillAuraSettings.SkipTeammates = State
    end
})

KillAuraSection:Toggle({
    Name = "Auto Reload",
    Value = true,
    Flag = "KillAura/AutoReload",
    Callback = function(State)
        KillAuraSettings.AutoReload = State
    end
})

KillAuraSection:Toggle({
    Name = "Skip ForceField",
    Value = true,
    Flag = "KillAura/SkipForceField",
    Callback = function(State)
        KillAuraSettings.SkipForceField = State
    end
})

KillAuraSection:Toggle({
    Name = "Only Nearest",
    Value = true,
    Flag = "KillAura/OnlyNearest",
    Callback = function(State)
        KillAuraSettings.OnlyNearest = State
    end
})

KillAuraSection:Toggle({
    Name = "FOV Check",
    Value = true,
    Flag = "KillAura/FOVCheck",
    Callback = function(State)
        KillAuraSettings.AimFOVEnabled = State
    end
})

KillAuraSection:Slider({
    Name = "FOV",
    Min = 30,
    Max = 360,
    Value = 360,
    Unit = " deg",
    Precise = 0,
    Flag = "KillAura/FOV",
    Callback = function(Value)
        KillAuraSettings.AimFOV = Value
    end
})

KillAuraSection:Slider({
    Name = "Max Distance",
    Min = 50,
    Max = 600,
    Value = 300,
    Unit = " stud",
    Precise = 0,
    Flag = "KillAura/MaxDistance",
    Callback = function(Value)
        KillAuraSettings.MaxDistance = Value
    end
})

KillAuraSection:Slider({
    Name = "Ammo",
    Min = 1,
    Max = 50,
    Value = 13,
    Unit = " ammo",
    Precise = 0,
    Flag = "KillAura/Ammo",
    Callback = function(Value)
        KillAuraSettings.AmmoValue = Value
    end
})

KillAuraSection:Slider({
    Name = "Fire Delay",
    Min = 1,
    Max = 300,
    Value = 10,
    Unit = " ms",
    Precise = 0,
    Flag = "KillAura/FireDelay",
    Callback = function(Value)
        KillAuraSettings.ShotDelay = Value / 1000
    end
})

KillAuraSection:Slider({
    Name = "AWB Delay",
    Min = 0,
    Max = 500,
    Value = 150,
    Unit = " ms",
    Precise = 0,
    Flag = "KillAura/AWBDelay",
    Callback = function(Value)
        KillAuraSettings.AWBExtraDelay = Value / 1000
    end
})

TriggerbotSettingsSection:Toggle({
    Name = "Ignore Dead",
    Value = false,
    Flag = "Triggerbot/IgnoreDead",
    Callback = function(State)
        TriggerbotSettings.IgnoreDead = State
    end
})

TriggerbotSettingsSection:Toggle({
    Name = "Team Check",
    Value = false,
    Flag = "Triggerbot/Teamcheck",
    Callback = function(State)
        TriggerbotSettings.Teamcheck = State
    end
})



local ESP_Settings = {
    Enabled = false,
    Skeleton = false,
    Box = false,
    Tracer = false,
    HealthBar = false,
    Name = false,
    Distance = false,
    HeadCircle = false,
    Team = false,
    WallColor = false,
    TeamColors = false,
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
    { "LowerTorso", "RightUpperLeg" },
    { "RightUpperLeg", "RightLowerLeg" },
    { "RightLowerLeg", "RightFoot" },
}

local function isVisible(character)
    local root = getRoot(character)
    if not root then return false end
    local camera = Workspace.CurrentCamera
    if not camera then return false end
    local result = Workspace:Raycast(camera.CFrame.Position, root.Position - camera.CFrame.Position, raycastParams)
    if not result then return true end
    return result.Instance and result.Instance:IsDescendantOf(character)
end

local function getColor(player, character)
    if ESP_Settings.WallColor and not isVisible(character) then
        return Color3.fromRGB(255, 0, 0)
    end
    if ESP_Settings.TeamColors then
        return player.TeamColor.Color
    end
    return Color3.fromRGB(0, 255, 0)
end

local ESPObjects = {}

local function getESP(player)
    local obj = ESPObjects[player]
    if obj then return obj end
    obj = {}
    obj.Box = Drawing.new("Square")
    obj.Box.Thickness = 1
    obj.Box.Filled = false
    obj.BoxOutline = Drawing.new("Square")
    obj.BoxOutline.Thickness = 2
    obj.BoxOutline.Filled = false
    obj.Tracer = Drawing.new("Line")
    obj.Tracer.Thickness = 1
    obj.HealthBg = Drawing.new("Square")
    obj.HealthBg.Filled = true
    obj.Health = Drawing.new("Square")
    obj.Health.Filled = true

    obj.Name = Drawing.new("Text")
    obj.Name.Center = true
    obj.Name.Size = 14
    obj.Name.Font = 2
    obj.Name.Outline = true
    obj.Name.OutlineColor = Color3.fromRGB(0, 0, 0)

    obj.Distance = Drawing.new("Text")
    obj.Distance.Center = true
    obj.Distance.Size = 13
    obj.Distance.Font = 2
    obj.Distance.Outline = true
    obj.Distance.OutlineColor = Color3.fromRGB(0, 0, 0)

    obj.Team = Drawing.new("Text")
    obj.Team.Center = true
    obj.Team.Size = 14
    obj.Team.Font = 2
    obj.Team.Outline = true
    obj.Team.OutlineColor = Color3.fromRGB(0, 0, 0)

    local circleOk, circle = pcall(function()
        return Drawing.new("Circle")
    end)
    obj.HeadCircle = circleOk and circle or nil
    if obj.HeadCircle then
        obj.HeadCircle.Thickness = 1
        obj.HeadCircle.Filled = false
        obj.HeadCircle.NumSides = 32
    end
    obj.Skeleton = {}
    for i = 1, #SkeletonConnections do
        obj.Skeleton[i] = Drawing.new("Line")
        obj.Skeleton[i].Thickness = 1
    end
    ESPObjects[player] = obj
    return obj
end

local function clearESP(obj)
    for _, draw in pairs(obj) do
        if type(draw) == "table" then
            for _, line in ipairs(draw) do
                line:Remove()
            end
        else
            draw:Remove()
        end
    end
end

local function clearAllESPObjects()
    for player, obj in pairs(ESPObjects) do
        clearESP(obj)
        ESPObjects[player] = nil
    end
end

local function updatePlayer(player)
    if not ESP_Settings.Enabled then return end
    local obj = getESP(player)
    local character = player.Character

    obj.Box.Visible = false
    obj.BoxOutline.Visible = false
    obj.Tracer.Visible = false
    obj.HealthBg.Visible = false
    obj.Health.Visible = false
    obj.Name.Visible = false
    obj.Distance.Visible = false
    obj.Team.Visible = false
    if obj.HeadCircle then obj.HeadCircle.Visible = false end
    for _, line in ipairs(obj.Skeleton) do
        line.Visible = false
    end

    if not character then return end
    local root = getRoot(character)
    if not root then return end
    local camera = Workspace.CurrentCamera
    if not camera then return end

    local color = getColor(player, character)
    local rootPos = root.Position
    local head = character:FindFirstChild("Head")
    local headPos = head and head.Position or (rootPos + Vector3.new(0, 3, 0))
    local distance = (camera.CFrame.Position - rootPos).Magnitude

    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local foundPoint = false
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            local half = part.Size * 0.5
            local cf = part.CFrame
            local corners = {
                Vector3.new(half.X, half.Y, half.Z),
                Vector3.new(half.X, half.Y, -half.Z),
                Vector3.new(half.X, -half.Y, half.Z),
                Vector3.new(half.X, -half.Y, -half.Z),
                Vector3.new(-half.X, half.Y, half.Z),
                Vector3.new(-half.X, half.Y, -half.Z),
                Vector3.new(-half.X, -half.Y, half.Z),
                Vector3.new(-half.X, -half.Y, -half.Z),
            }
            for _, corner in ipairs(corners) do
                local world = cf:PointToWorldSpace(corner)
                local screen = camera:WorldToViewportPoint(world)
                if screen.Z > 0.1 then
                    foundPoint = true
                    minX = math.min(minX, screen.X)
                    minY = math.min(minY, screen.Y)
                    maxX = math.max(maxX, screen.X)
                    maxY = math.max(maxY, screen.Y)
                end
            end
        end
    end

    if not foundPoint then
        return
    end

    local boxX = minX
    local boxY = minY
    local boxWidth = math.max(maxX - minX, 1)
    local boxHeight = math.max(maxY - minY, 1)
    local bottom = Vector3.new((minX + maxX) * 0.5, maxY, 1)

    obj.Box.Visible = ESP_Settings.Box
    obj.BoxOutline.Visible = ESP_Settings.Box
    if ESP_Settings.Box then
        obj.Box.Color = color
        obj.BoxOutline.Color = Color3.fromRGB(0, 0, 0)
        obj.Box.Position = Vector2.new(boxX, boxY)
        obj.Box.Size = Vector2.new(boxWidth, boxHeight)
        obj.BoxOutline.Position = Vector2.new(boxX - 1, boxY - 1)
        obj.BoxOutline.Size = Vector2.new(boxWidth + 2, boxHeight + 2)
    end

    obj.Tracer.Visible = ESP_Settings.Tracer
    if ESP_Settings.Tracer then
        obj.Tracer.Color = color
        obj.Tracer.From = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
        obj.Tracer.To = Vector2.new(bottom.X, bottom.Y)
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    obj.HealthBg.Visible = ESP_Settings.HealthBar
    obj.Health.Visible = ESP_Settings.HealthBar
    if ESP_Settings.HealthBar and humanoid then
        local pct = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
        obj.HealthBg.Position = Vector2.new(boxX - 6, boxY)
        obj.HealthBg.Size = Vector2.new(3, boxHeight)
        obj.HealthBg.Color = Color3.fromRGB(0, 0, 0)
        obj.Health.Position = Vector2.new(boxX - 6, boxY + boxHeight * (1 - pct))
        obj.Health.Size = Vector2.new(3, boxHeight * pct)
        obj.Health.Color = Color3.fromRGB(math.clamp((1 - pct) * 255, 0, 255), math.clamp(pct * 255, 0, 255), 0)
    end

    obj.Name.Visible = ESP_Settings.Name
    if ESP_Settings.Name then
        obj.Name.Text = player.Name
        obj.Name.Color = color
        obj.Name.Position = Vector2.new(boxX + boxWidth / 2, boxY - 16)
    end

    obj.Distance.Visible = ESP_Settings.Distance
    if ESP_Settings.Distance then
        obj.Distance.Text = string.format("%.0f", distance) .. " studs"
        obj.Distance.Color = color
        obj.Distance.Position = Vector2.new(boxX + boxWidth / 2, bottom.Y + 4)
    end

    obj.Team.Visible = ESP_Settings.Team
    if ESP_Settings.Team then
        local teamName = "Unknown"
        if player.Team then
            teamName = player.Team.Name
        elseif player.TeamColor then
            teamName = player.TeamColor.Name
        end
        obj.Team.Text = teamName
        obj.Team.Color = (player.Team and player.Team.TeamColor.Color) or color
        obj.Team.Position = Vector2.new(boxX + boxWidth / 2, boxY - 30)
    end

    if obj.HeadCircle then
        obj.HeadCircle.Visible = ESP_Settings.HeadCircle
        if ESP_Settings.HeadCircle and head then
            local headScreen = camera:WorldToViewportPoint(headPos)
            local radius = math.max(head.Size.X, head.Size.Z) / 2
            local edge = camera:WorldToViewportPoint(headPos + camera.CFrame.RightVector * radius)
            local radiusPixels = math.max(math.abs(edge.X - headScreen.X), 1)
            obj.HeadCircle.Color = color
            obj.HeadCircle.Position = Vector2.new(headScreen.X, headScreen.Y)
            obj.HeadCircle.Radius = radiusPixels
        end
    end

    if ESP_Settings.Skeleton then
        for i, connection in ipairs(SkeletonConnections) do
            local line = obj.Skeleton[i]
            local from = character:FindFirstChild(connection[1])
            local to = character:FindFirstChild(connection[2])
            if from and to then
                local fromPos = camera:WorldToViewportPoint(from.Position)
                local toPos = camera:WorldToViewportPoint(to.Position)
                line.Visible = true
                line.Color = color
                line.From = Vector2.new(fromPos.X, fromPos.Y)
                line.To = Vector2.new(toPos.X, toPos.Y)
            end
        end
    end
end

RunService.RenderStepped:Connect(function()
    if not ESP_Settings.Enabled or not (ESP_Settings.Skeleton or ESP_Settings.Box or ESP_Settings.Tracer or ESP_Settings.HealthBar or ESP_Settings.Name or ESP_Settings.Distance or ESP_Settings.HeadCircle or ESP_Settings.Team) then
        clearAllESPObjects()
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            updatePlayer(player)
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    local obj = ESPObjects[player]
    if obj then
        clearESP(obj)
        ESPObjects[player] = nil
    end
end)

local PlayerESPSection = VisualsSubTab:Section({
    Name = "Player ESP",
    Side = "Left"
})

PlayerESPSection:Divider({ Text = "Player ESP Controls" })

local EnableESPToggle = PlayerESPSection:Toggle({
    Name = "Enable ESP",
    Value = false,
    Flag = "Visuals/EnableESP",
    Callback = function(State)
        ESP_Settings.Enabled = State
        if not State then
            clearAllESPObjects()
        end
    end
})
EnableESPToggle:Keybind({
    Value = Enum.KeyCode.P,
    Mode = "Toggle",
    Flag = "Visuals/EnableESPKeybind"
})

PlayerESPSection:Toggle({
    Name = "Skeleton ESP",
    Value = false,
    Flag = "Visuals/SkeletonESP",
    Callback = function(State)
        ESP_Settings.Skeleton = State
    end
})

PlayerESPSection:Toggle({
    Name = "Head Circle",
    Value = false,
    Flag = "Visuals/HeadCircle",
    Callback = function(State)
        ESP_Settings.HeadCircle = State
    end
})

PlayerESPSection:Toggle({
    Name = "Box ESP",
    Value = false,
    Flag = "Visuals/BoxESP",
    Callback = function(State)
        ESP_Settings.Box = State
    end
})

PlayerESPSection:Toggle({
    Name = "Tracer",
    Value = false,
    Flag = "Visuals/Tracer",
    Callback = function(State)
        ESP_Settings.Tracer = State
    end
})

PlayerESPSection:Toggle({
    Name = "Health Bar",
    Value = false,
    Flag = "Visuals/HealthBar",
    Callback = function(State)
        ESP_Settings.HealthBar = State
    end
})

PlayerESPSection:Toggle({
    Name = "Name",
    Value = false,
    Flag = "Visuals/Name",
    Callback = function(State)
        ESP_Settings.Name = State
    end
})

PlayerESPSection:Toggle({
    Name = "Distance",
    Value = false,
    Flag = "Visuals/Distance",
    Callback = function(State)
        ESP_Settings.Distance = State
    end
})

PlayerESPSection:Toggle({
    Name = "Team",
    Value = false,
    Flag = "Visuals/Team",
    Callback = function(State)
        ESP_Settings.Team = State
    end
})

local ESPSettingsSection = VisualsSubTab:Section({
    Name = "ESP Settings",
    Side = "Right"
})

ESPSettingsSection:Divider({ Text = "Color Options" })

ESPSettingsSection:Toggle({
    Name = "Wall Color (Green/Red)",
    Value = false,
    Flag = "Visuals/WallColor",
    Callback = function(State)
        ESP_Settings.WallColor = State
    end
})

ESPSettingsSection:Toggle({
    Name = "Team Colors",
    Value = false,
    Flag = "Visuals/TeamColors",
    Callback = function(State)
        ESP_Settings.TeamColors = State
    end
})

local WalkSpeedValue = 16
local JumpPowerValue = 50
local WalkSpeedEnabled = false
local JumpPowerEnabled = false
local OriginalWalkSpeed = nil
local OriginalJumpPower = nil
local OriginalUseJumpPower = nil
local FlySpeed = 50
local Flying = false
local NoClip = false
local ClickTP = false
local AutoRespawn = false
local FlyBodyVelocity = nil
local FlyBodyGyro = nil
local BunnyHopEnabled = false
local BunnyHopMaxSpeed = 35
local BunnyHopJumpDistance = 20
local BunnyHopCurrentSpeed = 16
local BunnyHopSmoothVelocity = 16
local BunnyHopWasGrounded = true
local BunnyHopConnection = nil

local BHOP_START_SPEED = 16
local BHOP_ACCEL = 1
local BHOP_FRICTION = 0.85
local BHOP_GAIN = 0.8
local BHOP_STRAFE = 1.2
local AntiAimEnabled = false
local AntiAimConnection = nil
local AntiAimMode = 5
local AntiAimSpeed = 22
local AntiAimJitter = 70
local AntiAimSway = 35
local AntiAimRandomYaw = 0
local AntiAimLastRandomSwitch = 0
local InfiniteCameraScroll = false
local CameraScrollConnection = nil
local OriginalCameraMinZoom = nil
local OriginalCameraMaxZoom = nil
local OriginalCameraMode = nil

local function getHumanoid()
    local character = LocalPlayer.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50

local function captureOriginals()
    local humanoid = getHumanoid()
    if not humanoid then return end
    if OriginalWalkSpeed == nil then
        if humanoid.WalkSpeed > 0 and humanoid.WalkSpeed ~= WalkSpeedValue then
            OriginalWalkSpeed = humanoid.WalkSpeed
        else
            OriginalWalkSpeed = DEFAULT_WALKSPEED
        end
    end
    if OriginalJumpPower == nil then
        if humanoid.JumpPower > 0 and humanoid.JumpPower ~= JumpPowerValue then
            OriginalJumpPower = humanoid.JumpPower
        else
            OriginalJumpPower = DEFAULT_JUMPPOWER
        end
    end
    if OriginalUseJumpPower == nil then
        OriginalUseJumpPower = humanoid.UseJumpPower
    end
end

local function applyWalkSpeed()
    captureOriginals()
    local humanoid = getHumanoid()
    if not humanoid then return end
    if WalkSpeedEnabled then
        humanoid.WalkSpeed = WalkSpeedValue
    else
        humanoid.WalkSpeed = OriginalWalkSpeed or DEFAULT_WALKSPEED
    end
end

local function applyJumpPower()
    captureOriginals()
    local humanoid = getHumanoid()
    if not humanoid then return end
    if JumpPowerEnabled then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = JumpPowerValue
    else
        humanoid.JumpPower = OriginalJumpPower or DEFAULT_JUMPPOWER
        if OriginalUseJumpPower ~= nil then
            humanoid.UseJumpPower = OriginalUseJumpPower
        end
    end
end

local function stopFly()
    Flying = false
    if FlyBodyVelocity then FlyBodyVelocity:Destroy() end
    if FlyBodyGyro then FlyBodyGyro:Destroy() end
    FlyBodyVelocity, FlyBodyGyro = nil, nil
    local humanoid = getHumanoid()
    if humanoid then humanoid.PlatformStand = false end
end

local function startFly()
    if Flying then return end
    local character = LocalPlayer.Character
    local root = getRoot(character)
    local humanoid = getHumanoid()
    if not character or not root or not humanoid then return end
    humanoid.PlatformStand = true
    FlyBodyVelocity = Instance.new("BodyVelocity")
    FlyBodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    FlyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
    FlyBodyVelocity.Parent = root
    FlyBodyGyro = Instance.new("BodyGyro")
    FlyBodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    FlyBodyGyro.D = 100
    FlyBodyGyro.P = 10000
    FlyBodyGyro.CFrame = root.CFrame
    FlyBodyGyro.Parent = root
    Flying = true
end

local function stopBunnyHop()
    BunnyHopEnabled = false
    BunnyHopCurrentSpeed = BHOP_START_SPEED
    BunnyHopSmoothVelocity = BHOP_START_SPEED
    BunnyHopWasGrounded = true

    if BunnyHopConnection then
        BunnyHopConnection:Disconnect()
        BunnyHopConnection = nil
    end
end

local function startBunnyHop()
    stopBunnyHop()
    BunnyHopEnabled = true
    BunnyHopCurrentSpeed = BHOP_START_SPEED
    BunnyHopSmoothVelocity = BHOP_START_SPEED
    BunnyHopWasGrounded = true

    BunnyHopConnection = RunService.Heartbeat:Connect(function(dt)
        if not BunnyHopEnabled then return end

        local character = LocalPlayer.Character
        if not character then return end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = getRoot(character)
        if not humanoid or not root then return end

        local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
        local moveDirection = humanoid.MoveDirection
        local velocity = root.AssemblyLinearVelocity
        local flatVelocity = Vector3.new(velocity.X, 0, velocity.Z)
        local smoothAccel = BHOP_ACCEL * dt * 60
        local jumpVelocity = BunnyHopJumpDistance * 0.8

        if grounded then
            if not BunnyHopWasGrounded then
                local target = math.min(flatVelocity.Magnitude + BHOP_GAIN, BunnyHopMaxSpeed)
                BunnyHopSmoothVelocity = BunnyHopSmoothVelocity + (target - BunnyHopSmoothVelocity) * math.min(smoothAccel * 0.5, 1)
            else
                if moveDirection.Magnitude < 0.05 then
                    BunnyHopSmoothVelocity = math.max(BHOP_START_SPEED, BunnyHopSmoothVelocity * BHOP_FRICTION)
                else
                    BunnyHopSmoothVelocity = BunnyHopSmoothVelocity + (BunnyHopMaxSpeed - BunnyHopSmoothVelocity) * math.min(smoothAccel * 0.15, 0.3)
                end

            end

            BunnyHopCurrentSpeed = math.clamp(BunnyHopSmoothVelocity, BHOP_START_SPEED, BunnyHopMaxSpeed)

            if moveDirection.Magnitude > 0.05 then
                local wish = Vector3.new(moveDirection.X, 0, moveDirection.Z).Unit * math.min(BunnyHopCurrentSpeed, BunnyHopMaxSpeed)
                root.AssemblyLinearVelocity = Vector3.new(wish.X, jumpVelocity, wish.Z)
            else
                root.AssemblyLinearVelocity = Vector3.new(0, jumpVelocity, 0)
            end

            BunnyHopWasGrounded = true
        else
            if moveDirection.Magnitude > 0.05 then
                local wish = Vector3.new(moveDirection.X, 0, moveDirection.Z).Unit
                local current = flatVelocity
                local add = BunnyHopCurrentSpeed * BHOP_STRAFE - current:Dot(wish)

                if add > 0 then
                    current = current + wish * math.min(smoothAccel * BunnyHopCurrentSpeed * 0.5, add)
                end

                BunnyHopSmoothVelocity = BunnyHopSmoothVelocity + (BunnyHopMaxSpeed - BunnyHopSmoothVelocity) * math.min(smoothAccel * 0.05, 0.15)
                BunnyHopCurrentSpeed = math.clamp(BunnyHopSmoothVelocity, BHOP_START_SPEED, BunnyHopMaxSpeed)

                if current.Magnitude > BunnyHopMaxSpeed then
                    current = current.Unit * BunnyHopMaxSpeed
                end

                root.AssemblyLinearVelocity = Vector3.new(current.X, velocity.Y, current.Z)
            end

            BunnyHopWasGrounded = false
        end
    end)
end

local function setAntiAimEnabled(state)
    AntiAimEnabled = state
    if AntiAimConnection then
        AntiAimConnection:Disconnect()
        AntiAimConnection = nil
    end

    if not state or AntiAimMode == 0 then
        local hum = getHumanoid()
        if hum then
            hum.AutoRotate = true
        end
        return
    end

    AntiAimConnection = RunService.RenderStepped:Connect(function()
        if not AntiAimEnabled then return end
        local character = LocalPlayer.Character
        local root = getRoot(character)
        local hum = getHumanoid()
        if not character or not root or not hum then return end

        hum.AutoRotate = false
        local cam = Workspace.CurrentCamera
        local baseLook = cam and cam.CFrame.LookVector or root.CFrame.LookVector
        local baseYaw = math.atan2(-baseLook.X, -baseLook.Z)
        local yaw = baseYaw
        if AntiAimMode == 1 then
            yaw = math.rad((tick() * AntiAimSpeed * 15) % 360)
        elseif AntiAimMode == 2 then
            yaw = baseYaw + math.rad((math.floor(tick() * 12) % 2 == 0) and AntiAimJitter or -AntiAimJitter)
        elseif AntiAimMode == 3 then
            yaw = baseYaw + math.pi
        elseif AntiAimMode == 4 then
            local now = tick()
            if now - AntiAimLastRandomSwitch >= 0.125 then
                AntiAimLastRandomSwitch = now
                AntiAimRandomYaw = math.random() * math.pi * 2
            end
            yaw = AntiAimRandomYaw
        elseif AntiAimMode == 5 then
            yaw = baseYaw + math.rad(math.sin(tick() * 6) * AntiAimSway)
        else
            yaw = baseYaw + math.pi
        end
        local velocity = root.AssemblyLinearVelocity
        root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
        root.AssemblyLinearVelocity = velocity
    end)
end

local function setInfiniteCameraScroll(state)
    InfiniteCameraScroll = state
    if CameraScrollConnection then
        CameraScrollConnection:Disconnect()
        CameraScrollConnection = nil
    end

    if state then
        OriginalCameraMinZoom = LocalPlayer.CameraMinZoomDistance
        OriginalCameraMaxZoom = LocalPlayer.CameraMaxZoomDistance
        OriginalCameraMode = LocalPlayer.CameraMode
        pcall(function()
            LocalPlayer.CameraMode = Enum.CameraMode.Classic
        end)
        CameraScrollConnection = RunService.RenderStepped:Connect(function()
            if not InfiniteCameraScroll then return end
            pcall(function() LocalPlayer.CameraMode = Enum.CameraMode.Classic end)
            pcall(function() LocalPlayer.CameraMaxZoomDistance = 1000000 end)
            pcall(function() LocalPlayer.CameraMinZoomDistance = 0 end)
        end)
    else
        if OriginalCameraMaxZoom ~= nil then
            pcall(function() LocalPlayer.CameraMaxZoomDistance = OriginalCameraMaxZoom end)
        end
        if OriginalCameraMinZoom ~= nil then
            pcall(function() LocalPlayer.CameraMinZoomDistance = OriginalCameraMinZoom end)
        end
        if OriginalCameraMode ~= nil then
            pcall(function() LocalPlayer.CameraMode = OriginalCameraMode end)
        end
    end
end

task.spawn(function()
    while task.wait() do
        if Flying then
            local character = LocalPlayer.Character
            local root = getRoot(character)
            if root and FlyBodyVelocity and FlyBodyGyro then
                local cam = Workspace.CurrentCamera
                local move = Vector3.new()
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.new(0, 1, 0) end
                if move.Magnitude > 0 then move = move.Unit end
                FlyBodyVelocity.Velocity = move * FlySpeed
                FlyBodyGyro.CFrame = cam.CFrame
            end
        end
    end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.2)
    local hum = char:WaitForChild("Humanoid", 3)
    if hum then
        if not WalkSpeedEnabled then
            OriginalWalkSpeed = hum.WalkSpeed
        end
        if not JumpPowerEnabled then
            OriginalJumpPower = hum.JumpPower
            OriginalUseJumpPower = hum.UseJumpPower
        end
        applyWalkSpeed()
        applyJumpPower()
    end
    if Flying then stopFly() end
    if BunnyHopEnabled then startBunnyHop() end
    if AntiAimEnabled then setAntiAimEnabled(true) end
    if InfiniteCameraScroll then setInfiniteCameraScroll(true) end
end)

RunService.Stepped:Connect(function()
    if NoClip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

local function clickTPHandler()
    local character = LocalPlayer.Character
    if not character then return end
    local mouse = UserInputService:GetMouseLocation()
    local camera = Workspace.CurrentCamera
    local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { character }
    local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
    local pos = result and result.Position or (ray.Origin + ray.Direction * 500)
    local root = getRoot(character)
    if root then
        root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if ClickTP and not gameProcessed and input.UserInputType == Enum.UserInputType.MouseButton1 then
        clickTPHandler()
    end
end)

local function isInLobby()
    local charInWorkspace = Workspace:FindFirstChild(LocalPlayer.Name) or LocalPlayer.Character
    if charInWorkspace then
        local mapAttr = charInWorkspace:GetAttribute("CurrentMap")
            or charInWorkspace:GetAttribute("Map")
            or charInWorkspace:GetAttribute("currentmap")
        
        if mapAttr and type(mapAttr) == "string" and string.lower(mapAttr) == "lobby" then
            return true
        end

        local mapVal = charInWorkspace:FindFirstChild("CurrentMap") or charInWorkspace:FindFirstChild("Map")
        if mapVal and mapVal:IsA("ValueBase") and type(mapVal.Value) == "string" and string.lower(mapVal.Value) == "lobby" then
            return true
        end
    end
    return false
end

task.spawn(function()
    while task.wait(0.1) do
        if AutoRespawn and not isInLobby() then
            local Event = game:GetService("ReplicatedStorage"):FindFirstChild("RespawnEvent")
            if Event then Event:FireServer() end
        end
    end
end)

local CharacterSection = CharacterSubTab:Section({
    Name = "Character Modifications",
    Side = "Left"
})

CharacterSection:Divider({ Text = "Character Controls" })

CharacterSection:Toggle({
    Name = "Speed Changer",
    Value = false,
    Flag = "Character/WalkSpeedToggle",
    Callback = function(State)
        WalkSpeedEnabled = State
        applyWalkSpeed()
    end
})

local BunnyHopSection = CharacterSubTab:Section({
    Name = "Bunny Hop",
    Side = "Right"
})

BunnyHopSection:Divider({ Text = "Bunny Hop Controls" })

BunnyHopSection:Toggle({
    Name = "Bunny Hop",
    Value = false,
    Flag = "Character/BunnyHop",
    Callback = function(State)
        if State then
            startBunnyHop()
        else
            stopBunnyHop()
        end
    end
})

BunnyHopSection:Slider({
    Name = "Max Speed",
    Min = 10,
    Max = 80,
    Value = 35,
    Unit = " speed",
    Precise = 0,
    Flag = "Character/BunnyHopMaxSpeed",
    Callback = function(Value)
        BunnyHopMaxSpeed = Value
    end
})

BunnyHopSection:Slider({
    Name = "Jump Distance",
    Min = 5,
    Max = 50,
    Value = 20,
    Unit = " dist",
    Precise = 0,
    Flag = "Character/BunnyHopJumpDistance",
    Callback = function(Value)
        BunnyHopJumpDistance = Value
    end
})

CharacterSection:Slider({
    Name = "Walk Speed Changer",
    Min = 1,
    Max = 500,
    Value = 16,
    Unit = " WS",
    Precise = 0,
    Flag = "Character/WalkSpeed",
    Callback = function(Value)
        WalkSpeedValue = Value
        applyWalkSpeed()
    end
})

CharacterSection:Toggle({
    Name = "Jump Power",
    Value = false,
    Flag = "Character/JumpPowerToggle",
    Callback = function(State)
        JumpPowerEnabled = State
        applyJumpPower()
    end
})

CharacterSection:Slider({
    Name = "Jump Power Changer",
    Min = 0,
    Max = 500,
    Value = 50,
    Unit = " JP",
    Precise = 0,
    Flag = "Character/JumpPower",
    Callback = function(Value)
        JumpPowerValue = Value
        applyJumpPower()
    end
})

local FlyToggle = CharacterSection:Toggle({
    Name = "Fly",
    Value = false,
    Flag = "Character/Fly",
    Callback = function(State)
        if State then
            startFly()
        else
            stopFly()
        end
    end
})
FlyToggle:Keybind({
    Value = Enum.KeyCode.V,
    Mode = "Toggle",
    Flag = "Character/FlyKeybind"
})

CharacterSection:Slider({
    Name = "Fly Speed",
    Min = 1,
    Max = 500,
    Value = 50,
    Unit = " speed",
    Precise = 0,
    Flag = "Character/FlySpeed",
    Callback = function(Value)
        FlySpeed = Value
    end
})

local NoClipToggle = CharacterSection:Toggle({
    Name = "NoClip",
    Value = false,
    Flag = "Character/NoClip",
    Callback = function(State)
        NoClip = State
    end
})
NoClipToggle:Keybind({
    Value = Enum.KeyCode.X,
    Mode = "Toggle",
    Flag = "Character/NoClipKeybind"
})

local ClickTPToggle = CharacterSection:Toggle({
    Name = "Click-TP",
    Value = false,
    Flag = "Character/ClickTP",
    Callback = function(State)
        ClickTP = State
    end
})
ClickTPToggle:Keybind({
    Value = Enum.KeyCode.C,
    Mode = "Toggle",
    Flag = "Character/ClickTPKeybind"
})

CharacterSection:Toggle({
    Name = "Inf Camera Scroll",
    Value = false,
    Flag = "Character/InfCameraScroll",
    Callback = function(State)
        setInfiniteCameraScroll(State)
    end
})

local AntiAimSection = CharacterSubTab:Section({
    Name = "Anti Aim",
    Side = "Right"
})

AntiAimSection:Divider({ Text = "Anti Aim Controls" })

AntiAimSection:Toggle({
    Name = "Enable Anti Aim",
    Value = false,
    Flag = "Character/AntiAim",
    Callback = function(State)
        setAntiAimEnabled(State)
    end
})

local AntiAimModeList = { "OFF", "SPIN", "JITTER", "INVERT", "RANDOM", "SWAY" }

local AntiAimModeDropdown = AntiAimSection:Dropdown({
    Name = "Mode",
    Value = "SWAY",
    List = AntiAimModeList,
    Flag = "Character/AntiAimMode",
    Callback = function(Value)
        local modeName = type(Value) == "table" and Value[1] or Value
        local map = {
            OFF = 0,
            SPIN = 1,
            JITTER = 2,
            INVERT = 3,
            RANDOM = 4,
            SWAY = 5,
        }
        AntiAimMode = map[modeName] or 0
        setAntiAimEnabled(AntiAimEnabled)
    end
})

AntiAimSection:Button({
    Name = "Refresh Mode",
    Callback = function()
        refreshDropdown(AntiAimModeDropdown, AntiAimModeList)
    end
})

AntiAimSection:Slider({
    Name = "AA Speed",
    Min = 5,
    Max = 60,
    Value = 22,
    Unit = " spd",
    Precise = 0,
    Flag = "Character/AntiAimSpeed",
    Callback = function(Value)
        AntiAimSpeed = Value
    end
})

AntiAimSection:Slider({
    Name = "AA Jitter",
    Min = 10,
    Max = 180,
    Value = 70,
    Unit = " deg",
    Precise = 0,
    Flag = "Character/AntiAimJitter",
    Callback = function(Value)
        AntiAimJitter = Value
    end
})

AntiAimSection:Slider({
    Name = "AA Sway",
    Min = 5,
    Max = 90,
    Value = 35,
    Unit = " deg",
    Precise = 0,
    Flag = "Character/AntiAimSway",
    Callback = function(Value)
        AntiAimSway = Value
    end
})

CharacterSection:Toggle({
    Name = "Auto Respawn",
    Value = false,
    Flag = "Character/AutoRespawn",
    Callback = function(State)
        AutoRespawn = State
    end
})

Bracket:AutoloadConfig()
