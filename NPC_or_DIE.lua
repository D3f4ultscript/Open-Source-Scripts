if getgenv().NpcOrDieLibrary then
    pcall(function()
        getgenv().NpcOrDieLibrary:Unload()
    end)
    getgenv().NpcOrDieLibrary = nil
end

local libraryUrl = "https://raw.githubusercontent.com/D3f4ultscript/Obsidian-UI/main/Obsidian_UI.lua"

local loaded, Library = pcall(function()
    return loadstring(game:HttpGet(libraryUrl))()
end)

if not loaded or type(Library) ~= "table" then
    warn("Failed to load Obsidian UI: " .. tostring(Library))
    return
end

getgenv().NpcOrDieLibrary = Library

local players = game:GetService("Players")
local plr = players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local Toggles = Library.Toggles
local Options = Library.Options

local function flag(name)
    local element = Toggles[name] or Options[name]
    if element then
        return element.Value
    end
    return nil
end

local Window = Library:CreateWindow({
    Title = "Cryptic x NPC or DIE!",
    Footer = ".gg/XDpsSW7Ybs",
    Icon = 105780021535198,
    NotifySide = "Right",
    Center = true,
    AutoShow = true,
    ToggleKeybind = Enum.KeyCode.RightControl,
    Folder = "CrypticNpcOrDie",
})

local function getCharacter()
    local char = plr.Character or plr.CharacterAdded:Wait()
    local humPart = char:WaitForChild("HumanoidRootPart", 5)
    return char, humPart
end

local char, humPart = getCharacter()

plr.CharacterAdded:Connect(function()
    char, humPart = getCharacter()
    if char and char:WaitForChild("Humanoid", 5) then
        char.Humanoid.UseJumpPower = true
    end
end)

local instantPromptConnection

local function setInstantPrompts(enabled)
    if instantPromptConnection then
        instantPromptConnection:Disconnect()
        instantPromptConnection = nil
    end
    if not enabled then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") and v.HoldDuration ~= 0 then
            v.HoldDuration = 0
        end
    end
    instantPromptConnection = workspace.DescendantAdded:Connect(function(v)
        if v:IsA("ProximityPrompt") then
            v.HoldDuration = 0
        end
    end)
end

local staminaOriginals = setmetatable({}, { __mode = "k" })

local function getStaminaModule()
    local ok, result = pcall(function()
        return require(plr.PlayerGui.Modules.Gameplay.Stamina)
    end)
    if ok and type(result) == "table" then
        return result
    end
    return nil
end

local function setStaminaHook(stamina, enabled)
    local saved = staminaOriginals[stamina]
    if enabled and not saved then
        staminaOriginals[stamina] = { StartBurning = stamina.StartBurning, AttemptChunkBurn = stamina.AttemptChunkBurn }
        stamina.StartBurning = function() end
        stamina.AttemptChunkBurn = function() end
    elseif not enabled and saved then
        stamina.StartBurning = saved.StartBurning
        stamina.AttemptChunkBurn = saved.AttemptChunkBurn
        staminaOriginals[stamina] = nil
    end
end

local espObjects = {}
local tracerStartPoint = "Bottom"
local espTextSize = 14

local function getTracerOrigin()
    local viewportSize = Camera.ViewportSize
    local mode = tracerStartPoint or flag("ESP_TracerStartPoint") or "Bottom"
    if type(mode) == "table" then
        mode = mode[1] or mode.Value or mode.Name or "Bottom"
    end
    if mode == "Top" then
        return Vector2.new(viewportSize.X / 2, 0)
    elseif mode == "Center" then
        return Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
    else
        return Vector2.new(viewportSize.X / 2, viewportSize.Y)
    end
end

local function isValidTargetModel(character)
    if not character or not character:IsA("Model") then return false end
    if character == char or character == plr.Character then return false end
    if character:IsDescendantOf(Camera) then return false end
    if character.Name == "FakeWeapon" or character.Name == "Viewmodel" or character.Name == "Arms" then return false end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local hum = character:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return false end
    return true
end

local function getESPTargets(targetFilterOverride)
    local mode = targetFilterOverride or flag("ESP_TargetFilter") or "Players Only"
    if type(mode) == "table" then mode = mode[1] or "Players Only" end

    local targets = {}
    local seen = {}

    if mode == "Players Only" or mode == "Both" then
        for _, p in ipairs(players:GetPlayers()) do
            if p ~= plr then
                local pChar = p.Character or workspace:FindFirstChild(p.Name)
                if pChar and isValidTargetModel(pChar) and not seen[pChar] then
                    seen[pChar] = true
                    table.insert(targets, { Model = pChar, Player = p })
                end
            end
        end
    end

    if mode == "NPCs Only" or mode == "Both" then
        for _, child in ipairs(workspace:GetChildren()) do
            if child:IsA("Model") and not seen[child] and isValidTargetModel(child) then
                local p = players:GetPlayerFromCharacter(child)
                if p == nil then
                    seen[child] = true
                    table.insert(targets, { Model = child, Player = nil })
                end
            end
        end
    end

    return targets
end

local function getGunFireEvent()
    local backpack = plr:FindFirstChild("Backpack")
    if backpack then
        local gunSource = backpack:FindFirstChild("GunSource")
        if gunSource and gunSource:FindFirstChild("Events") and gunSource.Events:FindFirstChild("Fire") then
            return gunSource.Events.Fire
        end
    end
    if char then
        local gunSource = char:FindFirstChild("GunSource")
        if gunSource and gunSource:FindFirstChild("Events") and gunSource.Events:FindFirstChild("Fire") then
            return gunSource.Events.Fire
        end
    end
    for _, container in ipairs({plr:FindFirstChild("Backpack"), char}) do
        if container then
            local fire = container:FindFirstChild("Fire", true)
            if fire and fire:IsA("RemoteEvent") then return fire end
        end
    end
    return nil
end

local function getClaimRemote()
    local repStorage = game:GetService("ReplicatedStorage")
    local comm = repStorage:FindFirstChild("Communication")
    if comm then
        local collectables = comm:FindFirstChild("CollectableItems")
        if collectables then
            local claimRemote = collectables:FindFirstChild("ClaimCollectableItem")
            if claimRemote and claimRemote:IsA("RemoteFunction") then
                return claimRemote
            end
        end
    end
    return nil
end

local function completePrompt(prompt, allowTeleport)
    if not prompt or not prompt:IsA("ProximityPrompt") then return end

    local targetPart = prompt.Parent
    if not targetPart then return end

    if allowTeleport ~= false and humPart then
        local targetPos = targetPart:IsA("BasePart") and targetPart.Position or (targetPart:IsA("Model") and targetPart:GetPivot().Position or targetPart.Position)
        local dist = (humPart.Position - targetPos).Magnitude
        if dist > 6 then
            local standPos = targetPos + Vector3.new(0, 1.5, 3.5)
            humPart.CFrame = CFrame.lookAt(standPos, targetPos)
            task.wait(0.05)
        end
    end

    pcall(function()
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 999999
        prompt.RequiresLineOfSight = false
    end)

    pcall(function()
        local repStorage = game:GetService("ReplicatedStorage")
        local comm = repStorage:FindFirstChild("Communication")
        local mobileUpdate = comm and comm:FindFirstChild("MobileProximityPromptUpdate")
        if mobileUpdate then
            mobileUpdate:FireServer(prompt, Enum.UserInputState.Begin)
            mobileUpdate:FireServer(prompt, Enum.UserInputState.End)
        end
    end)

    if fireproximityprompt then
        pcall(function()
            fireproximityprompt(prompt)
        end)
    end

    pcall(function()
        prompt:InputHoldBegin()
        prompt:InputHoldEnd()
    end)
end

local taskCache = {}
local lastTaskScan = 0

local function getActiveTaskPrompt()
    local characterModel = plr.Character or char
    if not characterModel then return nil, nil end
    local taskName = characterModel:GetAttribute("TaskName")
    if not taskName or taskName == "" then return nil, nil end

    if taskCache.Name == taskName and taskCache.Prompt and taskCache.Prompt:IsDescendantOf(workspace) then
        return taskCache.Prompt, taskCache.Object
    end

    local CollectionService = game:GetService("CollectionService")

    for _, taskObj in ipairs(CollectionService:GetTagged("Task")) do
        if taskObj.Name == taskName then
            local prompt = taskObj:FindFirstChildOfClass("ProximityPrompt") or taskObj:FindFirstChild("ProximityPrompt", true)
            if prompt then
                taskCache = { Name = taskName, Prompt = prompt, Object = taskObj }
                return prompt, taskObj
            end
        end
    end

    if tick() - lastTaskScan < 2 then return nil, nil end
    lastTaskScan = tick()

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Parent then
            if obj.Parent.Name == taskName or (obj.Parent.Parent and obj.Parent.Parent.Name == taskName) then
                local modelObj = obj.Parent:IsA("Model") and obj.Parent or (obj.Parent.Parent:IsA("Model") and obj.Parent.Parent or obj.Parent)
                taskCache = { Name = taskName, Prompt = obj, Object = modelObj }
                return obj, modelObj
            end
        end
    end

    return nil, nil
end

local function getAllTaskPrompts()
    local CollectionService = game:GetService("CollectionService")
    local prompts = {}
    local seen = {}
    for _, prompt in ipairs(CollectionService:GetTagged("TaskProximityPrompt")) do
        if prompt:IsA("ProximityPrompt") and not seen[prompt] then
            seen[prompt] = true
            table.insert(prompts, prompt)
        end
    end
    for _, taskObj in ipairs(CollectionService:GetTagged("Task")) do
        local prompt = taskObj:FindFirstChildOfClass("ProximityPrompt") or taskObj:FindFirstChild("ProximityPrompt", true)
        if prompt and not seen[prompt] then
            seen[prompt] = true
            table.insert(prompts, prompt)
        end
    end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and not seen[obj] then
            seen[obj] = true
            table.insert(prompts, obj)
        end
    end
    return prompts
end

local function removePlayerESP(key)
    if espObjects[key] then
        local data = espObjects[key]
        if data.Highlight then pcall(function() data.Highlight:Destroy() end) end
        if data.Box then pcall(function() data.Box:Remove() end) end
        if data.Tracer then pcall(function() data.Tracer:Remove() end) end
        if data.NameTag then pcall(function() data.NameTag:Remove() end) end
        if data.Skeleton then
            for _, line in pairs(data.Skeleton) do
                pcall(function() line:Remove() end)
            end
        end
        espObjects[key] = nil
    end
end

local function cleanupAllESP()
    for key, _ in pairs(espObjects) do
        removePlayerESP(key)
    end
end

local renderConnection = RunService.RenderStepped:Connect(function()
    if not flag("ESP_MasterToggle") then
        cleanupAllESP()
        return
    end

    local currentTargets = getESPTargets()
    local activeKeys = {}

    for _, tInfo in ipairs(currentTargets) do
        local character = tInfo.Model
        local p = tInfo.Player
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local maxDistance = flag("ESP_MaxDistance") or 2000
        if hrp and (Camera.CFrame.Position - hrp.Position).Magnitude <= maxDistance then
            activeKeys[character] = true
            local hrpPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

            if not espObjects[character] then
                espObjects[character] = { Skeleton = {} }
            end
            local data = espObjects[character]

            local isSheriff = p and p.Team and p.Team.Name == "Sheriffs"
            local espColor = isSheriff and Color3.fromRGB(0, 120, 255) or (p == nil and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(0, 255, 120))

            if flag("ESP_Highlight") then
                if not data.Highlight or data.Highlight.Parent ~= character then
                    if data.Highlight then pcall(function() data.Highlight:Destroy() end) end
                    local hl = Instance.new("Highlight")
                    hl.Name = "ESPHighlight"
                    hl.Adornee = character
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 0
                    hl.FillColor = espColor
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.Parent = character
                    data.Highlight = hl
                else
                    data.Highlight.FillColor = espColor
                    data.Highlight.Enabled = true
                end
            else
                if data.Highlight then data.Highlight.Enabled = false end
            end

            if onScreen then
                if flag("ESP_Tracer") and Drawing then
                    if not data.Tracer then
                        local line = Drawing.new("Line")
                        line.Thickness = 1.5
                        line.Transparency = 1
                        data.Tracer = line
                    end
                    data.Tracer.From = getTracerOrigin()
                    data.Tracer.To = Vector2.new(hrpPos.X, hrpPos.Y)
                    data.Tracer.Color = espColor
                    data.Tracer.Visible = true
                elseif data.Tracer then
                    data.Tracer.Visible = false
                end

                if flag("ESP_Box") and Drawing then
                    local head = character:FindFirstChild("Head")
                    if head then
                        local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                        local legPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                        local height = math.abs(headPos.Y - legPos.Y)
                        local width = height * 0.65

                        if not data.Box then
                            local box = Drawing.new("Square")
                            box.Thickness = 1.5
                            box.Filled = false
                            box.Transparency = 1
                            data.Box = box
                        end
                        data.Box.Size = Vector2.new(width, height)
                        data.Box.Position = Vector2.new(hrpPos.X - width / 2, headPos.Y)
                        data.Box.Color = espColor
                        data.Box.Visible = true
                    end
                elseif data.Box then
                    data.Box.Visible = false
                end

                local showName = flag("ESP_Names")
                local showDist = flag("ESP_Distance")
                local showTeam = flag("ESP_TeamName")
                local showHealth = flag("ESP_Health")

                if (showName or showDist or showTeam or showHealth) and Drawing then
                    local currentTextSize = espTextSize or flag("ESP_TextSize") or 14
                    if type(currentTextSize) == "table" then
                        currentTextSize = currentTextSize.Value or currentTextSize[1] or 14
                    end

                    if not data.NameTag then
                        local text = Drawing.new("Text")
                        text.Size = currentTextSize
                        text.Center = true
                        text.Outline = true
                        text.OutlineColor = Color3.fromRGB(0, 0, 0)
                        data.NameTag = text
                    end

                    data.NameTag.Size = currentTextSize

                    local labelParts = {}
                    local nameText = p and p.DisplayName or character.Name
                    if showName then table.insert(labelParts, nameText) end
                    if showTeam and p and p.Team then table.insert(labelParts, "[" .. p.Team.Name .. "]") end
                    if showHealth then
                        local humanoid = character:FindFirstChildOfClass("Humanoid")
                        if humanoid then
                            table.insert(labelParts, "[" .. math.floor(humanoid.Health) .. " HP]")
                        end
                    end
                    if showDist then
                        local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
                        table.insert(labelParts, "[" .. math.floor(dist) .. "m]")
                    end

                    data.NameTag.Text = table.concat(labelParts, " ")
                    local head = character:FindFirstChild("Head")
                    local topPos = head and Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1.2, 0)) or hrpPos
                    data.NameTag.Position = Vector2.new(topPos.X, topPos.Y - (currentTextSize + 2))
                    data.NameTag.Color = espColor
                    data.NameTag.Visible = true
                elseif data.NameTag then
                    data.NameTag.Visible = false
                end

                if flag("ESP_Skeleton") and Drawing then
                    local function getBonePos(partName)
                        local part = character:FindFirstChild(partName)
                        if part then
                            local pos, vis = Camera:WorldToViewportPoint(part.Position)
                            if vis then return Vector2.new(pos.X, pos.Y) end
                        end
                        return nil
                    end

                    local connections = {}
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if humanoid and humanoid.RigType == Enum.HumanoidRigType.R6 then
                        connections = {
                            {"Head", "Torso"},
                            {"Torso", "Left Arm"},
                            {"Torso", "Right Arm"},
                            {"Torso", "Left Leg"},
                            {"Torso", "Right Leg"}
                        }
                    else
                        connections = {
                            {"Head", "UpperTorso"},
                            {"UpperTorso", "LowerTorso"},
                            {"UpperTorso", "LeftUpperArm"},
                            {"LeftUpperArm", "LeftLowerArm"},
                            {"LeftLowerArm", "LeftHand"},
                            {"UpperTorso", "RightUpperArm"},
                            {"RightUpperArm", "RightLowerArm"},
                            {"RightLowerArm", "RightHand"},
                            {"LowerTorso", "LeftUpperLeg"},
                            {"LeftUpperLeg", "LeftLowerLeg"},
                            {"LeftLowerLeg", "LeftFoot"},
                            {"LowerTorso", "RightUpperLeg"},
                            {"RightUpperLeg", "RightLowerLeg"},
                            {"RightLowerLeg", "RightFoot"}
                        }
                    end

                    for idx, conn in ipairs(connections) do
                        local p1 = getBonePos(conn[1])
                        local p2 = getBonePos(conn[2])
                        if not data.Skeleton[idx] then
                            local line = Drawing.new("Line")
                            line.Thickness = 1.5
                            line.Transparency = 1
                            data.Skeleton[idx] = line
                        end
                        local line = data.Skeleton[idx]
                        if p1 and p2 then
                            line.From = p1
                            line.To = p2
                            line.Color = espColor
                            line.Visible = true
                        else
                            line.Visible = false
                        end
                    end

                    for idx = #connections + 1, #data.Skeleton do
                        if data.Skeleton[idx] then data.Skeleton[idx].Visible = false end
                    end
                else
                    for _, line in pairs(data.Skeleton) do line.Visible = false end
                end
            else
                if data.Tracer then data.Tracer.Visible = false end
                if data.Box then data.Box.Visible = false end
                if data.NameTag then data.NameTag.Visible = false end
                for _, line in pairs(data.Skeleton) do line.Visible = false end
            end
        end
    end

    for key, _ in pairs(espObjects) do
        if not activeKeys[key] then
            removePlayerESP(key)
        end
    end
end)

players.PlayerRemoving:Connect(function(p)
    removePlayerESP(p)
end)

local function buildESPTab(Tab)
    local ESPControls = Tab:AddGroupbox({ Side = "Left", Name = "ESP Controls", IconName = "eye" })
    local ESPSettings = Tab:AddGroupbox({ Side = "Right", Name = "ESP Settings", IconName = "settings-2" })

    local MasterESPToggle = ESPControls:AddToggle("ESP_MasterToggle", {
        Text = "Toggle ESP",
        Default = false,
        Callback = function(State)
            if not State then
                cleanupAllESP()
            end
        end
    })

    MasterESPToggle:AddKeyPicker("ESP_MasterKeybind", {
        Text = "Toggle ESP",
        Default = "None",
        Mode = "Toggle",
        SyncToggleState = true,
        NoUI = false,
    })

    ESPControls:AddToggle("ESP_Skeleton", {
        Text = "Skeleton ESP",
        Default = false,
        Callback = function(State) end
    })

    ESPControls:AddToggle("ESP_Box", {
        Text = "Box ESP",
        Default = false,
        Callback = function(State) end
    })

    ESPControls:AddToggle("ESP_Highlight", {
        Text = "Highlight ESP",
        Default = false,
        Callback = function(State) end
    })

    ESPControls:AddToggle("ESP_Tracer", {
        Text = "Tracer",
        Default = false,
        Callback = function(State) end
    })

    ESPControls:AddToggle("ESP_Names", {
        Text = "Names",
        Default = false,
        Callback = function(State) end
    })

    ESPControls:AddToggle("ESP_Distance", {
        Text = "Distance",
        Default = false,
        Callback = function(State) end
    })

    ESPControls:AddToggle("ESP_Health", {
        Text = "Health",
        Default = false,
    })

    ESPControls:AddToggle("ESP_TeamName", {
        Text = "Team Name",
        Default = false,
        Callback = function(State) end
    })

    ESPSettings:AddSlider("ESP_MaxDistance", {
        Text = "Max Distance",
        Min = 100,
        Max = 5000,
        Default = 2000,
        Suffix = " m",
        Rounding = 0,
    })

    local TracerStartPointList = {"Bottom", "Top", "Center"}
    ESPSettings:AddDropdown("ESP_TracerStartPoint", {
        Text = "Tracer Start Point",
        Default = "Bottom",
        Values = TracerStartPointList,
        Callback = function(Selected)
            if type(Selected) == "table" then
                tracerStartPoint = Selected[1] or Selected.Value or Selected.Name or "Bottom"
            elseif type(Selected) == "string" then
                tracerStartPoint = Selected
            end
        end
    })

    ESPSettings:AddSlider("ESP_TextSize", {
        Text = "Text Size",
        Min = 8,
        Max = 32,
        Default = 14,
        Suffix = " px",
        Rounding = 0,
        Callback = function(Value)
            espTextSize = Value
        end
    })

    local TargetFilterList = {"Players Only", "NPCs Only", "Both"}
    ESPSettings:AddDropdown("ESP_TargetFilter", {
        Text = "Target Filter",
        Default = "Players Only",
        Values = TargetFilterList,
        Callback = function(Selected) end
    })

    ESPSettings:AddLabel({ Text = "Tip: Enable 'Team Name' to distinguish NPCs from players when using 'Both'.", DoesWrap = true })
end

local function buildTasksTab(Tab)
    local TasksLeft = Tab:AddGroupbox({ Side = "Left", Name = "Automation", IconName = "cog" })
    local TasksRight = Tab:AddGroupbox({ Side = "Right", Name = "Actions & Teleport", IconName = "map-pin" })

    TasksLeft:AddToggle("Tasks_AutoCurrentTask", {
        Text = "Auto Complete Current Task",
        Default = false,
        Callback = function(State)
            if State then
                task.spawn(function()
                    while flag("Tasks_AutoCurrentTask") do
                        pcall(function()
                            local prompt = getActiveTaskPrompt()
                            if prompt then
                                completePrompt(prompt)
                            end
                        end)
                        task.wait(0.2)
                    end
                end)
            end
        end
    })

    TasksLeft:AddToggle("Tasks_InstantPrompts", {
        Text = "Instant Prompts",
        Default = false,
        Callback = setInstantPrompts
    })

    TasksLeft:AddToggle("Tasks_AutoObby", {
        Text = "Auto Complete Obby",
        Default = false,
        Callback = function(State)
            if State then
                task.spawn(function()
                    while flag("Tasks_AutoObby") do
                        pcall(function()
                            if plr and plr.Team and plr.Team.Name == "Lobby" and humPart then
                                local obbyEnd = workspace:FindFirstChild("Lobby") and workspace.Lobby:FindFirstChild("Obby") and workspace.Lobby.Obby:FindFirstChild("ObbyEndPart")
                                if obbyEnd then
                                    firetouchinterest(humPart, obbyEnd, 0)
                                    firetouchinterest(humPart, obbyEnd, 1)
                                end
                            end
                        end)
                        task.wait(1)
                    end
                end)
            end
        end
    })

    TasksLeft:AddToggle("Tasks_WalkbyTrigger", {
        Text = "Walk-by Auto Trigger Task",
        Default = false,
        Callback = function(State)
            if State then
                task.spawn(function()
                    while flag("Tasks_WalkbyTrigger") do
                        pcall(function()
                            local prompt = getActiveTaskPrompt()
                            if prompt and prompt.Parent and humPart then
                                local targetPos = prompt.Parent:IsA("BasePart") and prompt.Parent.Position or (prompt.Parent:IsA("Model") and prompt.Parent:GetPivot().Position or prompt.Parent.Position)
                                local dist = (humPart.Position - targetPos).Magnitude
                                if dist <= 20 then
                                    completePrompt(prompt, false)
                                end
                            end
                        end)
                        task.wait(0.3)
                    end
                end)
            end
        end
    })

    TasksRight:AddLabel({ Text = "Warning: Use Teleport/Auto Task only when unobserved to avoid suspicion!", DoesWrap = true })

    TasksRight:AddButton({
        Text = "Complete Current Task Now",
        Func = function()
            pcall(function()
                local prompt = getActiveTaskPrompt()
                if prompt then
                    completePrompt(prompt)
                end
            end)
        end
    })

    TasksRight:AddButton({
        Text = "Teleport to Current Task",
        Func = function()
            pcall(function()
                local prompt, taskObj = getActiveTaskPrompt()
                if prompt and humPart then
                    local targetPos = (taskObj and taskObj:IsA("Model") and (taskObj.PrimaryPart and taskObj.PrimaryPart.Position or taskObj:GetPivot().Position))
                    if not targetPos then
                        targetPos = prompt.Parent:IsA("BasePart") and prompt.Parent.Position or prompt.Parent:GetPivot().Position
                    end
                    local standPos = targetPos + Vector3.new(0, 1.5, 3.5)
                    humPart.CFrame = CFrame.lookAt(standPos, targetPos)
                end
            end)
        end
    })

    TasksRight:AddButton({
        Text = "Kill Nearest Target",
        Func = function()
            pcall(function()
                local fireEvent = getGunFireEvent()
                local targets = getESPTargets("Both")
                local nearestModel, nearestPart, nearestDist = nil, nil, math.huge
                local ignoreTeam = flag("Combat_IgnoreTeam")

                for _, tInfo in ipairs(targets) do
                    local tModel = tInfo.Model
                    local tPlayer = tInfo.Player
                    local skip = false
                    if ignoreTeam and tPlayer and plr and plr.Team and tPlayer.Team and plr.Team == tPlayer.Team then
                        skip = true
                    end

                    if not skip then
                        local tHrp = tModel:FindFirstChild("HumanoidRootPart")
                        local tHum = tModel:FindFirstChildOfClass("Humanoid")
                        if tHrp and tHum and tHum.Health > 0 then
                            local d = (humPart.Position - tHrp.Position).Magnitude
                            if d < nearestDist then
                                nearestDist = d
                                nearestModel = tModel
                                nearestPart = tModel:FindFirstChild("Head") or tHrp
                            end
                        end
                    end
                end

                if nearestModel and nearestPart and humPart then
                    if fireEvent then
                        local origin = humPart.Position
                        local hitPos = nearestPart.Position
                        local dir = (hitPos - origin).Unit
                        for i = 1, 3 do
                            fireEvent:FireServer(origin, dir, nearestPart, hitPos)
                        end
                    else
                        local tHum = nearestModel:FindFirstChildOfClass("Humanoid")
                        if tHum then
                            tHum.RigType = Enum.HumanoidRigType.R6
                            tHum.Health = 0
                        end
                    end
                end
            end)
        end
    })
end

local function buildPlayerTab(Tab)
    local PlayerLeft = Tab:AddGroupbox({ Side = "Left", Name = "Movement & Attributes", IconName = "user" })
    local PlayerRight = Tab:AddGroupbox({ Side = "Right", Name = "Visuals & Collision", IconName = "sun" })

    PlayerLeft:AddToggle("Player_InfStamina", {
        Text = "Inf Stamina",
        Default = false,
        Callback = function(State)
            if not State then
                local stamina = getStaminaModule()
                if stamina then
                    setStaminaHook(stamina, false)
                end
                return
            end
            task.spawn(function()
                while flag("Player_InfStamina") do
                    local stamina = getStaminaModule()
                    if stamina then
                        setStaminaHook(stamina, true)
                        stamina.StaminaPercentage = 100
                    end
                    task.wait()
                end
            end)
        end
    })

    local speedValue = 22
    PlayerLeft:AddInput("Player_SpeedValue", {
        Text = "Speed Value",
        Default = "22",
        Placeholder = "Value",
        Callback = function(Text)
            speedValue = tonumber(Text) or 22
        end
    })

    PlayerLeft:AddToggle("Player_ToggleSpeed", {
        Text = "Toggle Speed",
        Default = false,
        Callback = function(State)
            if State then
                task.spawn(function()
                    while flag("Player_ToggleSpeed") do
                        if char and char:FindFirstChild("Humanoid") and speedValue > 0 then
                            char.Humanoid.WalkSpeed = speedValue
                        end
                        task.wait()
                    end
                end)
            else
                if char and char:FindFirstChild("Humanoid") then
                    if plr.Team and plr.Team.Name == "Lobby" then
                        char.Humanoid.WalkSpeed = 22
                    elseif plr.Team and plr.Team.Name == "Sheriffs" then
                        char.Humanoid.WalkSpeed = 10
                    elseif plr.Team and plr.Team.Name == "Criminals" then
                        char.Humanoid.WalkSpeed = 6.5
                    end
                end
            end
        end
    })

    local jumpValue = 50
    PlayerLeft:AddInput("Player_JumpValue", {
        Text = "JumpPower Value",
        Default = tostring(char and char:FindFirstChild("Humanoid") and char.Humanoid.JumpPower or 50),
        Placeholder = "Value",
        Callback = function(Text)
            jumpValue = tonumber(Text) or 50
        end
    })

    PlayerLeft:AddToggle("Player_ToggleJump", {
        Text = "Toggle JumpPower",
        Default = false,
        Callback = function(State)
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.UseJumpPower = true
                if State then
                    if jumpValue > 0 then
                        char.Humanoid.JumpPower = jumpValue
                    end
                else
                    char.Humanoid.JumpPower = 50
                end
            end
        end
    })

    getgenv().Noclipping = nil
    PlayerRight:AddToggle("Player_Noclip", {
        Text = "Noclip",
        Default = false,
        Callback = function(State)
            if State then
                local function NoclipLoop()
                    if char then
                        for _, child in pairs(char:GetDescendants()) do
                            if child:IsA("BasePart") and child.CanCollide == true then
                                child.CanCollide = false
                            end
                        end
                    end
                end
                getgenv().Noclipping = RunService.Stepped:Connect(NoclipLoop)
            else
                if getgenv().Noclipping then
                    getgenv().Noclipping:Disconnect()
                    getgenv().Noclipping = nil
                end
            end
        end
    })

    local defaultLighting = {
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        FogEnd = Lighting.FogEnd,
        GlobalShadows = Lighting.GlobalShadows,
        OutdoorAmbient = Lighting.OutdoorAmbient
    }

    PlayerRight:AddToggle("Player_FullBright", {
        Text = "FullBright",
        Default = false,
        Callback = function(State)
            if State then
                Lighting.Brightness = 2
                Lighting.ClockTime = 14
                Lighting.FogEnd = 100000
                Lighting.GlobalShadows = false
                Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
            else
                Lighting.Brightness = defaultLighting.Brightness
                Lighting.ClockTime = defaultLighting.ClockTime
                Lighting.FogEnd = defaultLighting.FogEnd
                Lighting.GlobalShadows = defaultLighting.GlobalShadows
                Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
            end
        end
    })
end

local function buildCombatTab(Tab)
    local KillAuraSection = Tab:AddGroupbox({ Side = "Left", Name = "Kill Aura", IconName = "sword" })
    local GunSettingsSection = Tab:AddGroupbox({ Side = "Right", Name = "Target Settings", IconName = "crosshair" })

    KillAuraSection:AddToggle("Combat_KillAura", {
        Text = "Enable Kill Aura",
        Default = false,
        Callback = function(State)
            if State then
                task.spawn(function()
                    local lastFireTime = 0
                    while flag("Combat_KillAura") do
                        pcall(function()
                            if char and humPart then
                                local range = flag("Combat_AuraRange") or 30
                                if type(range) == "table" then range = range.Value or 30 end
                                local targetMode = flag("Combat_TargetMode") or "Both"
                                if type(targetMode) == "table" then targetMode = targetMode[1] end
                                local killMethod = flag("Combat_KillMethod") or "Auto Both"
                                if type(killMethod) == "table" then killMethod = killMethod[1] end
                                local targetPartName = flag("Combat_TargetPart") or "Head"
                                if type(targetPartName) == "table" then targetPartName = targetPartName[1] end
                                local wallCheck = flag("Combat_WallCheck")

                                local ignoreTeam = flag("Combat_IgnoreTeam")

                                local targets = getESPTargets("Both")
                                local nearestTarget, nearestDist = nil, math.huge

                                for _, tInfo in ipairs(targets) do
                                    local tModel = tInfo.Model
                                    local tPlayer = tInfo.Player
                                    local isNPC = (tPlayer == nil)

                                    local allowTarget = false
                                    if targetMode == "Both" then
                                        allowTarget = true
                                    elseif targetMode == "Players" and not isNPC then
                                        allowTarget = true
                                    elseif targetMode == "NPCs" and isNPC then
                                        allowTarget = true
                                    end

                                    if allowTarget and ignoreTeam and tPlayer and plr and plr.Team and tPlayer.Team then
                                        if plr.Team == tPlayer.Team then
                                            allowTarget = false
                                        end
                                    end

                                    if allowTarget then
                                        local tHrp = tModel:FindFirstChild("HumanoidRootPart")
                                        local tHum = tModel:FindFirstChildOfClass("Humanoid")
                                        if tHrp and tHum and tHum.Health > 0 then
                                            local dist = (humPart.Position - tHrp.Position).Magnitude
                                            if dist <= range and dist < nearestDist then
                                                local canAttack = true
                                                if wallCheck then
                                                    local rayParams = RaycastParams.new()
                                                    rayParams.FilterDescendantsInstances = {char, Camera}
                                                    rayParams.FilterType = Enum.RaycastFilterType.Exclude
                                                    local ray = workspace:Raycast(humPart.Position, tHrp.Position - humPart.Position, rayParams)
                                                    if ray and not ray.Instance:IsDescendantOf(tModel) then
                                                        canAttack = false
                                                    end
                                                end

                                                if canAttack then
                                                    nearestDist = dist
                                                    nearestTarget = tInfo
                                                end
                                            end
                                        end
                                    end
                                end

                                if nearestTarget then
                                    local tModel = nearestTarget.Model
                                    local isNPC = (nearestTarget.Player == nil)
                                    local tHrp = tModel:FindFirstChild("HumanoidRootPart")
                                    local tHum = tModel:FindFirstChildOfClass("Humanoid")
                                    local tPart = tModel:FindFirstChild(targetPartName) or tHrp

                                    local fireEvent = getGunFireEvent()
                                    local now = tick()

                                    if (killMethod == "Gun FireRemote" or killMethod == "Auto Both") and fireEvent and (now - lastFireTime >= 0.02) then
                                        lastFireTime = now
                                        local origin = humPart.Position
                                        local hitPos = tPart.Position
                                        local dir = (hitPos - origin).Unit
                                        for i = 1, 3 do
                                            fireEvent:FireServer(origin, dir, tPart, hitPos)
                                        end
                                    end

                                    if (killMethod == "Direct Health (NPCs)" or killMethod == "Auto Both") and isNPC and tHum then
                                        if tModel:FindFirstChild("testt") == nil and tModel:FindFirstChild("Died") == nil then
                                            tHum.RigType = Enum.HumanoidRigType.R6
                                            tHum.Health = 0
                                            Instance.new("Folder", tModel).Name = "Died"
                                        end
                                    end
                                end
                            end
                        end)
                        local delayVal = flag("Combat_AttackDelay") or 0.05
                        if type(delayVal) == "table" then delayVal = delayVal.Value or 0.05 end
                        task.wait(math.max(0.01, delayVal))
                    end
                end)
            end
        end
    })

    KillAuraSection:AddSlider("Combat_AuraRange", {
        Text = "Aura Range",
        Min = 5,
        Max = 100,
        Default = 30,
        Suffix = " m",
        Rounding = 0,
        Callback = function(Value) end
    })

    local CombatTargetModeList = {"Both", "Players", "NPCs"}
    KillAuraSection:AddDropdown("Combat_TargetMode", {
        Text = "Target Mode",
        Default = "Both",
        Values = CombatTargetModeList,
        Callback = function(Selected) end
    })

    local CombatKillMethodList = {"Auto Both", "Gun FireRemote", "Direct Health (NPCs)"}
    KillAuraSection:AddDropdown("Combat_KillMethod", {
        Text = "Kill Method",
        Default = "Auto Both",
        Values = CombatKillMethodList,
        Callback = function(Selected) end
    })

    KillAuraSection:AddSlider("Combat_AttackDelay", {
        Text = "Attack Delay",
        Min = 0.01,
        Max = 1.0,
        Default = 0.05,
        Suffix = " s",
        Rounding = 2,
        Callback = function(Value) end
    })

    local CombatTargetPartList = {"Head", "HumanoidRootPart"}
    GunSettingsSection:AddDropdown("Combat_TargetPart", {
        Text = "Target Part",
        Default = "Head",
        Values = CombatTargetPartList,
        Callback = function(Selected) end
    })

    GunSettingsSection:AddToggle("Combat_WallCheck", {
        Text = "Wall Check",
        Default = false,
        Callback = function(State) end
    })

    GunSettingsSection:AddToggle("Combat_IgnoreTeam", {
        Text = "Ignore Team",
        Default = true,
        Callback = function(State) end
    })

    GunSettingsSection:AddButton({
        Text = "Instant Shoot Nearest Target",
        Func = function()
            pcall(function()
                local fireEvent = getGunFireEvent()
                if not fireEvent then return end
                local targets = getESPTargets()
                local nearest, nearestDist = nil, math.huge
                for _, tInfo in ipairs(targets) do
                    local tHrp = tInfo.Model:FindFirstChild("HumanoidRootPart")
                    if tHrp then
                        local d = (humPart.Position - tHrp.Position).Magnitude
                        if d < nearestDist then
                            nearestDist = d
                            nearest = tInfo.Model
                        end
                    end
                end
                if nearest then
                    local targetPartName = flag("Combat_TargetPart") or "Head"
                    if type(targetPartName) == "table" then targetPartName = targetPartName[1] end
                    local tPart = nearest:FindFirstChild(targetPartName) or nearest.HumanoidRootPart
                    local origin = humPart.Position
                    local hitPos = tPart.Position
                    local dir = (hitPos - origin).Unit
                    fireEvent:FireServer(origin, dir, tPart, hitPos)
                end
            end)
        end
    })
end

local function buildCollectablesTab(Tab)
    local TweenService = game:GetService("TweenService")
    local CollectControl = Tab:AddGroupbox({ Side = "Left", Name = "Collect Control", IconName = "package" })
    local CollectSettings = Tab:AddGroupbox({ Side = "Right", Name = "Movement Settings", IconName = "sliders-horizontal" })


    CollectControl:AddToggle("Collectables_Start", {
        Text = "Start Auto Collect",
        Default = false,
        Callback = function(State)
            if State then
                task.spawn(function()
                    while flag("Collectables_Start") do
                        pcall(function()
                            local collectablesFolder = workspace:FindFirstChild("CollectableItems")
                            if collectablesFolder and humPart then
                                local items = collectablesFolder:GetChildren()
                                local claimRemote = getClaimRemote()
                                local method = flag("Collectables_Method") or "Teleport"
                                if type(method) == "table" then method = method[1] or "Teleport" end
                                local tweenSpeed = flag("Collectables_TweenSpeed") or 50
                                if type(tweenSpeed) == "table" then tweenSpeed = tweenSpeed.Value or 50 end

                                for _, item in ipairs(items) do
                                    if not flag("Collectables_Start") then break end
                                    if item and item.Parent and humPart then
                                        local itemPos = item:IsA("Model") and (item.PrimaryPart and item.PrimaryPart.Position or item:GetPivot().Position) or item.Position
                                        local targetCFrame = CFrame.new(itemPos + Vector3.new(0, 1.5, 0))

                                        if method == "Tween" then
                                            local dist = (humPart.Position - targetCFrame.Position).Magnitude
                                            local duration = dist / math.max(1, tweenSpeed)
                                            local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
                                            local tween = TweenService:Create(humPart, tweenInfo, {CFrame = targetCFrame})
                                            tween:Play()
                                            tween.Completed:Wait()
                                        else
                                            humPart.CFrame = targetCFrame
                                        end

                                        task.wait(0.05)
                                        if humPart then
                                            humPart.CFrame = humPart.CFrame * CFrame.new(0.3, 0, 0.3)
                                        end
                                        task.wait(0.05)

                                        if claimRemote and item and item.Parent then
                                            claimRemote:InvokeServer(item)
                                        end
                                    end
                                end
                            end
                        end)
                        local delayVal = flag("Collectables_Delay") or 0.3
                        if type(delayVal) == "table" then delayVal = delayVal.Value or 0.3 end
                        task.wait(math.max(0.05, delayVal))
                    end
                end)
            end
        end
    })

    CollectControl:AddButton({
        Text = "Teleport to Nearest Item",
        Func = function()
            pcall(function()
                local collectablesFolder = workspace:FindFirstChild("CollectableItems")
                if collectablesFolder and humPart then
                    local nearest, nearestDist = nil, math.huge
                    for _, item in ipairs(collectablesFolder:GetChildren()) do
                        if item and item.Parent then
                            local pos = item:IsA("Model") and (item.PrimaryPart and item.PrimaryPart.Position or item:GetPivot().Position) or item.Position
                            local d = (humPart.Position - pos).Magnitude
                            if d < nearestDist then
                                nearestDist = d
                                nearest = item
                            end
                        end
                    end
                    if nearest then
                        local pos = nearest:IsA("Model") and (nearest.PrimaryPart and nearest.PrimaryPart.Position or nearest:GetPivot().Position) or nearest.Position
                        humPart.CFrame = CFrame.new(pos + Vector3.new(0, 1.5, 0))
                        task.wait(0.05)
                        humPart.CFrame = humPart.CFrame * CFrame.new(0.3, 0, 0.3)
                    end
                end
            end)
        end
    })

    local CollectMethodList = {"Teleport", "Tween"}
    CollectSettings:AddDropdown("Collectables_Method", {
        Text = "Movement Method",
        Default = "Teleport",
        Values = CollectMethodList,
        Callback = function(Selected) end
    })

    CollectSettings:AddSlider("Collectables_TweenSpeed", {
        Text = "Tween Speed",
        Min = 5,
        Max = 200,
        Default = 50,
        Suffix = " studs/s",
        Rounding = 0,
        Callback = function(Value) end
    })

    CollectSettings:AddSlider("Collectables_Delay", {
        Text = "Collect Delay",
        Min = 0.05,
        Max = 2.0,
        Default = 0.3,
        Suffix = " s",
        Rounding = 2,
        Callback = function(Value) end
    })
end

local Tabs = {
    ESP = Window:AddTab("ESP", "eye"),
    Tasks = Window:AddTab("Tasks", "list-checks"),
    Player = Window:AddTab("Player", "user"),
    Combat = Window:AddTab("Combat", "sword"),
    Collectables = Window:AddTab("Collectables", "package"),
}

buildESPTab(Tabs.ESP)
buildTasksTab(Tabs.Tasks)
buildPlayerTab(Tabs.Player)
buildCombatTab(Tabs.Combat)
buildCollectablesTab(Tabs.Collectables)

Library:OnUnload(function()
    cleanupAllESP()
    setInstantPrompts(false)
    local stamina = getStaminaModule()
    if stamina then
        setStaminaHook(stamina, false)
    end
    if renderConnection then
        renderConnection:Disconnect()
    end
    if getgenv().Noclipping then
        getgenv().Noclipping:Disconnect()
        getgenv().Noclipping = nil
    end
    if getgenv().NpcOrDieLibrary == Library then
        getgenv().NpcOrDieLibrary = nil
    end
end)
