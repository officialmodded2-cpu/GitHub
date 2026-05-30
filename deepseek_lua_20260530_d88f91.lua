-- ☄️ ASTEROID HUB FINAL (ARCADE SECTION + ALL SYSTEMS) - CRASH-PROOF

repeat task.wait() until game:IsLoaded()

-------------------------------------------------
-- LOAD UI WITH SAFETY
-------------------------------------------------

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
if not Rayfield then warn("Rayfield failed to load") return end

local Window = Rayfield:CreateWindow({
    Name = "Asteroid Hub ☄️",
    LoadingTitle = "Asteroid Hub",
    LoadingSubtitle = "Complete Combat + Arcade Suite",
    ConfigurationSaving = {Enabled = false}
})
if not Window then warn("Window failed to create") return end

-------------------------------------------------
-- SERVICES WITH NIL GUARDS
-------------------------------------------------

local rs = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lplr = players and players.LocalPlayer
local camera = workspace and workspace.CurrentCamera

if not lplr then warn("LocalPlayer is nil") return end
if not camera then warn("Camera is nil") return end

-------------------------------------------------
-- MODULES WITH FULL NIL GUARDS
-------------------------------------------------

local enums = nil
local fighter = nil
local Items = {}

pcall(function()
    if rs and rs:FindFirstChild("Modules") then
        enums = require(rs.Modules.EnumLibrary)
    end
end)

pcall(function()
    if lplr and lplr.PlayerScripts and lplr.PlayerScripts:FindFirstChild("Controllers") then
        fighter = require(lplr.PlayerScripts.Controllers.FighterController)
    end
end)

pcall(function()
    if rs and rs:FindFirstChild("Modules") then
        local ItemLib = require(rs.Modules.ItemLibrary)
        if ItemLib and ItemLib.Items then
            Items = ItemLib.Items
        end
    end
end)

-------------------------------------------------
-- TABS
-------------------------------------------------

local CombatTab = Window:CreateTab("☄️ Combat")
local RagebotTab = Window:CreateTab("🎯 Ragebot")
local ArcadeTab = Window:CreateTab("🕹️ Arcade")
local TPacksTab = Window:CreateTab("🛰️ TP Packs")
local ControlsTab = Window:CreateTab("🎮 Controls")
local InfoTab = Window:CreateTab("📘 Info")

if not (CombatTab and RagebotTab and ArcadeTab and TPacksTab and ControlsTab and InfoTab) then
    warn("Failed to create tabs")
    return
end

-------------------------------------------------
-- SETTINGS (ALL SYSTEMS RESTORED)
-------------------------------------------------

local Settings = {
    -- Combat
    Aim = false,
    RapidFire = false,
    VisibilityCheck = false,
    AutoCombo = false,
    TeleportUnder = false,
    ComboSpeed = 0.12,
    FOV = 150,
    
    -- Ragebot
    RagebotEnabled = false,
    RagebotHitChance = 85,
    RagebotPrediction = 0.04,
    RagebotTargetPart = "Head",
    RagebotShotsPerBurst = 3,
    RagebotBurstDelay = 0.01,
    
    -- Void Spam
    VoidSpamEnabled = false,
    VoidHeight = -500,
    BlinkBehindEnemy = true,
    BlinkDistance = 3,
    VoidStayTime = 0.03,
    
    -- Deflect Protection
    KatanaDeflectDetection = true,
    AutoSwitchTarget = true,
    DodgeDeflect = true,
    DodgePosition = "Above",
    WaitForDeflectEnd = true,
    DeflectCooldown = 1.5,
    
    -- Arcade Section
    AutoHealth = true,
    AutoAmmo = true,
    AutoRespawn = true,
    ArcadeEnabled = true,
    CollectDistance = 50,
    
    -- TP Packs
    TeleportFront = false,
    TeleportBehind = false,
    TeleportAbove = false,
    TeleportLeft = false,
    TeleportRight = false,
    TeleportOrbit = false,
    OrbitSpeed = 3,
    OrbitRadius = 6,
    FrontDistance = 3,
    BehindDistance = 3,
    SideDistance = 3,
    AboveDistance = 8,
    UnderDistance = 6
}

-------------------------------------------------
-- AUTO DESYNC (ALWAYS ON)
-------------------------------------------------

local desyncConnection = nil

local function StartAutoDesync()
    if desyncConnection then desyncConnection:Disconnect() end
    
    desyncConnection = RunService.RenderStepped:Connect(function()
        pcall(function()
            local char = lplr.Character
            if not char then return end
            
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            
            if hum:GetState() ~= Enum.HumanoidStateType.GettingUp then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            
            hrp.Velocity = Vector3.new(0, 0, 0)
            hrp.RotVelocity = Vector3.new(0, 0, 0)
        end)
    end)
end

StartAutoDesync()
lplr.CharacterAdded:Connect(function() task.wait(0.5) StartAutoDesync() end)

-------------------------------------------------
-- DEFLECT DETECTION SYSTEM
-------------------------------------------------

local lastDeflectTime = 0
local currentDeflectTarget = nil
local isDeflecting = false
local deflectDetectionConnection = nil

local deflectAnimations = {
    "Deflect", "Parry", "Block", "KatanaDeflect", "SwordDeflect", "Reflect", "Counter", "Guard", "Shield", "Barrier"
}

local deflectItems = {
    "Katana", "Sword", "Blade", "Deflector", "Reflector", "Parry"
}

local function hasDeflectAbility(character)
    if not character then return false end
    
    pcall(function()
        if fighter and fighter.LocalFighter then
            local f = fighter.LocalFighter
            if f and f.EquippedItem and f.EquippedItem.Info then
                local itemName = f.EquippedItem.Info.Name or ""
                for _, deflectItem in ipairs(deflectItems) do
                    if itemName:lower():find(deflectItem:lower()) then
                        return true
                    end
                end
            end
        end
    end)
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        local animTrack = humanoid:FindFirstChild("Animator")
        if animTrack then
            for _, anim in pairs(animTrack:GetPlayingAnimationTracks()) do
                local animName = anim.Animation and anim.Animation.Name or ""
                for _, deflectAnim in ipairs(deflectAnimations) do
                    if animName:lower():find(deflectAnim:lower()) then
                        return true
                    end
                end
            end
        end
    end
    
    return false
end

local function getDodgePosition(enemyHRP)
    if not enemyHRP then return nil end
    
    if Settings.DodgePosition == "Above" then
        return enemyHRP.CFrame * CFrame.new(0, 15, 0)
    elseif Settings.DodgePosition == "Behind" then
        return enemyHRP.CFrame * CFrame.new(0, 0, 5)
    elseif Settings.DodgePosition == "Left" then
        return enemyHRP.CFrame * CFrame.new(-8, 5, 0)
    elseif Settings.DodgePosition == "Right" then
        return enemyHRP.CFrame * CFrame.new(8, 5, 0)
    end
    
    return enemyHRP.CFrame * CFrame.new(0, 15, 0)
end

local function StartDeflectDetection()
    if deflectDetectionConnection then deflectDetectionConnection:Disconnect() end
    
    deflectDetectionConnection = RunService.Heartbeat:Connect(function()
        if not Settings.KatanaDeflectDetection then return end
        
        pcall(function()
            local enemies = players:GetPlayers()
            local currentTime = tick()
            
            for _, enemy in ipairs(enemies) do
                if enemy ~= lplr and enemy.Character then
                    local enemyChar = enemy.Character
                    
                    if hasDeflectAbility(enemyChar) then
                        if not isDeflecting then
                            isDeflecting = true
                            currentDeflectTarget = enemy
                            lastDeflectTime = currentTime
                            
                            if Rayfield and Rayfield.Notify then
                                Rayfield:Notify({
                                    Title = "⚠️ Deflect Detected",
                                    Content = enemy.Name .. " is using deflect! Evading...",
                                    Duration = 2
                                })
                            end
                        end
                        
                        if Settings.DodgeDeflect then
                            local char = lplr.Character
                            if char then
                                local hrp = char:FindFirstChild("HumanoidRootPart")
                                local enemyHRP = enemyChar:FindFirstChild("HumanoidRootPart")
                                
                                if hrp and enemyHRP then
                                    local dodgePos = getDodgePosition(enemyHRP)
                                    if dodgePos then
                                        hrp.CFrame = dodgePos
                                        hrp.Velocity = Vector3.new(0, 0, 0)
                                        
                                        if Settings.WaitForDeflectEnd then
                                            task.wait(0.5)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            
            if isDeflecting and (currentTime - lastDeflectTime) > Settings.DeflectCooldown then
                isDeflecting = false
                currentDeflectTarget = nil
                
                if Rayfield and Rayfield.Notify then
                    Rayfield:Notify({
                        Title = "✅ Deflect Ended",
                        Content = "Resuming normal attacks",
                        Duration = 2
                    })
                end
            end
        end)
    end)
end

local function StopDeflectDetection()
    if deflectDetectionConnection then
        deflectDetectionConnection:Disconnect()
        deflectDetectionConnection = nil
    end
end

-------------------------------------------------
-- ARCADE SECTION - AUTO RESPAWN
-------------------------------------------------

local function StartAutoRespawn()
    lplr.CharacterAdded:Connect(function(character)
        task.wait(0.5)
        local humanoid = character:WaitForChild("Humanoid")
        
        humanoid.Died:Connect(function()
            if not Settings.AutoRespawn then return end
            
            task.spawn(function()
                while Settings.AutoRespawn do
                    local char = lplr.Character
                    if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                        break
                    end
                    pcall(function()
                        keypress(0x20)
                        task.wait(0.1)
                        keyrelease(0x20)
                        task.wait(0.1)
                    end)
                end
            end)
        end)
    end)
end

-------------------------------------------------
-- ARCADE SECTION - AUTO COLLECT AMMO & HEALTH
-------------------------------------------------

local collectConnection = nil
local bounceTime = 0

local function StartAutoCollect()
    if collectConnection then collectConnection:Disconnect() end
    
    collectConnection = RunService.RenderStepped:Connect(function(dt)
        if not Settings.ArcadeEnabled then return end
        
        pcall(function()
            local character = lplr.Character
            if not character then return end
            
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            bounceTime = bounceTime + dt * 8
            local bounce = math.sin(bounceTime) * 4
            
            for _, obj in pairs(workspace:GetChildren()) do
                if obj.Name == "_drop" and obj:IsA("BasePart") then
                    
                    local isAmmo = obj:FindFirstChild("Ammo") ~= nil
                    local isHealth = obj:FindFirstChild("Health") ~= nil
                    
                    if (Settings.AutoAmmo and isAmmo) or (Settings.AutoHealth and isHealth) then
                        
                        local distance = (hrp.Position - obj.Position).Magnitude
                        if distance <= (Settings.CollectDistance or 50) then
                            
                            obj.Anchored = true
                            obj.CFrame = CFrame.new(hrp.Position + Vector3.new(0, bounce, 0))
                            obj.Transparency = 1
                            
                            for _, child in pairs(obj:GetDescendants()) do
                                if child:IsA("BasePart") or child:IsA("UnionOperation") or child:IsA("MeshPart") or child:IsA("SpecialMesh") then
                                    pcall(function() child.Transparency = 1 end)
                                end
                                if child:IsA("BillboardGui") or child:IsA("SurfaceGui") or child:IsA("ParticleEmitter") or child:IsA("SelectionBox") then
                                    pcall(function() child.Enabled = false end)
                                end
                            end
                        end
                    end
                end
            end
        end)
    end)
end

local function StopAutoCollect()
    if collectConnection then
        collectConnection:Disconnect()
        collectConnection = nil
    end
end

-------------------------------------------------
-- TEAM CHECK
-------------------------------------------------

local function sameTeam(p)
    if not p then return false end
    if lplr.Team and p.Team and lplr.Team == p.Team then return true end
    local my = pcall(function() return lplr:GetAttribute("TeamID") end) and lplr:GetAttribute("TeamID")
    local th = pcall(function() return p:GetAttribute("TeamID") end) and p:GetAttribute("TeamID")
    return my and th and my == th
end

-------------------------------------------------
-- VALID PLAYER
-------------------------------------------------

local function validPlayer(p)
    if not p then return false end
    if p == lplr then return false end
    if sameTeam(p) then return false end
    
    local char = p.Character
    if not char then return false end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    
    if Settings.AutoSwitchTarget and Settings.KatanaDeflectDetection and hasDeflectAbility(char) then
        return false
    end
    
    return true
end

-------------------------------------------------
-- GET TARGET BODY PART
-------------------------------------------------

local function getTargetPart(character, partName)
    if not character then return nil end
    if partName == "Head" then
        return character:FindFirstChild("Head")
    elseif partName == "HumanoidRootPart" then
        return character:FindFirstChild("HumanoidRootPart")
    elseif partName == "UpperTorso" then
        return character:FindFirstChild("UpperTorso")
    else
        return character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
    end
end

-------------------------------------------------
-- TARGET SYSTEM
-------------------------------------------------

local function getTarget()
    local char = lplr.Character
    if not char then return nil end
    
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    
    local best, bestDist = nil, math.huge
    local allPlayers = players:GetPlayers()
    if not allPlayers then return nil end
    
    for _, p in ipairs(allPlayers) do
        if validPlayer(p) then
            local character = p.Character
            if character then
                local targetPart = getTargetPart(character, Settings.RagebotTargetPart)
                if targetPart and targetPart.Position then
                    local d = (root.Position - targetPart.Position).Magnitude
                    if d < bestDist and d <= (Settings.FOV or 150) then
                        bestDist = d
                        best = targetPart
                    end
                end
            end
        end
    end
    
    return best
end

-------------------------------------------------
-- VISIBILITY CHECK
-------------------------------------------------

local params = nil
pcall(function()
    params = RaycastParams.new()
    if params then
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
    end
end)

local function visible(targetPart)
    if not targetPart or not camera or not lplr.Character then return false end
    if not params then return false end
    
    local success, result = pcall(function()
        params.FilterDescendantsInstances = {lplr.Character}
        return workspace:Raycast(camera.CFrame.Position, targetPart.Position - camera.CFrame.Position, params)
    end)
    
    if not success then return false end
    
    if result and result.Instance then
        local hitChar = result.Instance:FindFirstAncestorWhichIsA("Model")
        local targetChar = targetPart.Parent
        return hitChar == targetChar
    end
    
    return false
end

-------------------------------------------------
-- RAGEBOT HITCHANCE
-------------------------------------------------

local function hitChanceCheck()
    local chance = Settings.RagebotHitChance or 85
    local random = math.random(1, 100)
    return random <= chance
end

-------------------------------------------------
-- PREDICTIVE AIM
-------------------------------------------------

local function getPredictedPosition(targetPart)
    if not targetPart then return nil end
    
    local prediction = Settings.RagebotPrediction or 0.04
    local velocity = targetPart.Velocity or Vector3.new(0, 0, 0)
    
    return targetPart.Position + (velocity * prediction)
end

-------------------------------------------------
-- AIM DATA BUILDER
-------------------------------------------------

local function buildData(pos, targetPart)
    if not pos or not targetPart then return {} end
    
    local predicted = getPredictedPosition(targetPart)
    if not predicted then return {} end
    
    local look = CFrame.lookAt(pos, predicted)
    local x, y, z = look:ToOrientation()
    
    return {
        Data = {
            Position = {X = pos.X, Y = pos.Y, Z = pos.Z, Pitch = x, Yaw = y, Roll = z},
            Target = targetPart
        }
    }
end

-------------------------------------------------
-- INSTANT TELEPORT
-------------------------------------------------

local function instantTP(position, lookAt)
    if not position then return false end
    
    local char = lplr.Character
    if not char then return false end
    
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
    
    pcall(function()
        if lookAt then
            hrp.CFrame = CFrame.new(position, lookAt)
        else
            hrp.CFrame = CFrame.new(position)
        end
        hrp.Velocity = Vector3.new(0, 0, 0)
        hrp.RotVelocity = Vector3.new(0, 0, 0)
    end)
    
    return true
end

-------------------------------------------------
-- AUTO SHOOT FUNCTION
-------------------------------------------------

local function AutoShoot(targetPart)
    if not targetPart then return false end
    
    if Settings.KatanaDeflectDetection and isDeflecting then
        return false
    end
    
    pcall(function()
        if not fighter or not fighter.LocalFighter then return end
        
        local f = fighter.LocalFighter
        if not f then return end
        
        local i = f.EquippedItem
        if not i or not i.Info then return end
        
        local oid = i.Get and i:Get("ObjectID")
        local se = enums and enums.ToEnum and enums:ToEnum("StartShooting")
        
        if oid and se and rs and rs.Remotes and rs.Remotes.Replication and rs.Remotes.Replication.Fighter then
            local useItemRemote = rs.Remotes.Replication.Fighter.UseItem
            if useItemRemote then
                useItemRemote:FireServer(oid, se, buildData(camera.CFrame.Position, targetPart), nil)
            end
        end
    end)
    
    return true
end

-------------------------------------------------
-- VOID SPAM POSITIONS
-------------------------------------------------

local function getEnemyTeleportPosition(enemyChar)
    if not enemyChar then return nil end
    
    local enemyHRP = enemyChar:FindFirstChild("HumanoidRootPart")
    if not enemyHRP then return nil end
    
    if Settings.BlinkBehindEnemy then
        local behindPos = enemyHRP.CFrame * CFrame.new(0, 0, Settings.BlinkDistance or 3)
        return behindPos.Position, enemyHRP.Position
    else
        return enemyHRP.Position, enemyHRP.Position
    end
end

local function getVoidPosition()
    local char = lplr.Character
    if not char then return Vector3.new(0, Settings.VoidHeight, 0) end
    
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return Vector3.new(0, Settings.VoidHeight, 0) end
    
    return Vector3.new(hrp.Position.X, Settings.VoidHeight, hrp.Position.Z)
end

-------------------------------------------------
-- VOID SPAM ENGINE
-------------------------------------------------

local voidSpamConnection = nil

local function StartVoidSpam()
    if voidSpamConnection then voidSpamConnection:Disconnect() end
    
    voidSpamConnection = RunService.Heartbeat:Connect(function()
        if not Settings.VoidSpamEnabled then return end
        if Settings.KatanaDeflectDetection and isDeflecting then return end
        
        pcall(function()
            local enemyChar = nil
            local targetPart = getTarget()
            if targetPart then
                enemyChar = targetPart.Parent
            end
            if not enemyChar then return end
            
            local enemyHRP = enemyChar:FindFirstChild("HumanoidRootPart")
            if not enemyHRP then return end
            
            local enemyHead = enemyChar:FindFirstChild("Head")
            
            local teleportPos, lookAt = getEnemyTeleportPosition(enemyChar)
            if teleportPos then
                instantTP(teleportPos, lookAt)
                
                if enemyHead then
                    if Settings.RagebotEnabled then
                        local chance = Settings.RagebotHitChance or 85
                        if math.random(1, 100) <= chance then
                            for _ = 1, (Settings.RagebotShotsPerBurst or 3) do
                                AutoShoot(enemyHead)
                                task.wait(Settings.RagebotBurstDelay or 0.01)
                            end
                        end
                    end
                end
            end
            
            task.wait(Settings.VoidStayTime or 0.03)
            
            local voidPos = getVoidPosition()
            if voidPos then
                instantTP(voidPos, nil)
            end
        end)
    end)
end

local function StopVoidSpam()
    if voidSpamConnection then
        voidSpamConnection:Disconnect()
        voidSpamConnection = nil
    end
end

-------------------------------------------------
-- TP PACKS ENGINE
-------------------------------------------------

local orbitTick = 0
local lastTPTime = 0
local TP_COOLDOWN = 0.01

RunService.Stepped:Connect(function()
    if Settings.VoidSpamEnabled then return end
    
    pcall(function()
        local char = lplr.Character
        if not char then return end
        
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        local targetPart = getTarget()
        if not targetPart then return end
        
        local enemyChar = targetPart.Parent
        if not enemyChar then return end
        
        local enemyHRP = enemyChar:FindFirstChild("HumanoidRootPart")
        if not enemyHRP then return end
        
        local now = tick()
        if now - lastTPTime < TP_COOLDOWN then return end
        lastTPTime = now
        
        if Settings.TeleportOrbit then
            orbitTick = orbitTick + (Settings.OrbitSpeed or 3) * 0.1
            local x = math.cos(orbitTick) * (Settings.OrbitRadius or 6)
            local z = math.sin(orbitTick) * (Settings.OrbitRadius or 6)
            local pos = enemyHRP.Position + Vector3.new(x, 2, z)
            instantTP(pos, enemyHRP.Position)
        elseif Settings.TeleportFront then
            local pos = enemyHRP.CFrame * CFrame.new(0, 0, -(Settings.FrontDistance or 3))
            if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
        elseif Settings.TeleportBehind then
            local pos = enemyHRP.CFrame * CFrame.new(0, 0, Settings.BehindDistance or 3)
            if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
        elseif Settings.TeleportAbove then
            local pos = enemyHRP.CFrame * CFrame.new(0, Settings.AboveDistance or 8, 0)
            if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
        elseif Settings.TeleportLeft then
            local pos = enemyHRP.CFrame * CFrame.new(-(Settings.SideDistance or 3), 0, 0)
            if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
        elseif Settings.TeleportRight then
            local pos = enemyHRP.CFrame * CFrame.new(Settings.SideDistance or 3, 0, 0)
            if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
        end
    end)
end)

-------------------------------------------------
-- AUTO COMBO LOOP
-------------------------------------------------

local comboIndex = 1
local lastSwitch = 0

RunService.Stepped:Connect(function()
    if not Settings.AutoCombo then return end
    if Settings.VoidSpamEnabled then return end
    
    pcall(function()
        local char = lplr.Character
        if not char then return end
        
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        local targetPart = getTarget()
        if not targetPart then return end
        
        local enemyChar = targetPart.Parent
        if not enemyChar then return end
        
        local enemyHRP = enemyChar:FindFirstChild("HumanoidRootPart")
        if not enemyHRP then return end
        
        local now = tick()
        if now - lastSwitch > (Settings.ComboSpeed or 0.12) then
            comboIndex = (comboIndex % 5) + 1
            lastSwitch = now
        end
        
        local positions = {
            enemyHRP.CFrame * CFrame.new(0, 3, Settings.BehindDistance or 3),
            enemyHRP.CFrame * CFrame.new(0, 2, -(Settings.FrontDistance or 3)),
            enemyHRP.CFrame * CFrame.new(0, -(Settings.UnderDistance or 6), Settings.BehindDistance or 3),
            enemyHRP.CFrame * CFrame.new(0, -(Settings.UnderDistance or 6), -(Settings.FrontDistance or 3)),
            enemyHRP.CFrame * CFrame.new(0, Settings.AboveDistance or 8, 0)
        }
        
        local pos = positions[comboIndex]
        if pos and pos.Position then
            instantTP(pos.Position, enemyHRP.Position)
        end
    end)
end)

-------------------------------------------------
-- TELEPORT UNDER LOOP
-------------------------------------------------

RunService.Heartbeat:Connect(function()
    if not Settings.TeleportUnder or Settings.AutoCombo then return end
    if Settings.VoidSpamEnabled then return end
    
    pcall(function()
        local char = lplr.Character
        if not char then return end
        
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        local targetPart = getTarget()
        if not targetPart then return end
        
        local enemyChar = targetPart.Parent
        if not enemyChar then return end
        
        local enemyHRP = enemyChar:FindFirstChild("HumanoidRootPart")
        if not enemyHRP then return end
        
        local pos = enemyHRP.CFrame * CFrame.new(0, -(Settings.UnderDistance or 6), Settings.BehindDistance or 3)
        if pos and pos.Position then
            instantTP(pos.Position, enemyHRP.Position)
        end
    end)
end)

-------------------------------------------------
-- AIM LOOP
-------------------------------------------------

task.spawn(function()
    while task.wait(0.05) do
        if Settings.Aim and not Settings.VoidSpamEnabled then
            pcall(function()
                local targetPart = getTarget()
                if targetPart and camera and targetPart.Position then
                    if Settings.VisibilityCheck and not visible(targetPart) then return end
                    camera.CFrame = CFrame.new(camera.CFrame.Position, targetPart.Position)
                    
                    if Settings.RapidFire then
                        AutoShoot(targetPart)
                    end
                end
            end)
        end
    end
end)

-------------------------------------------------
-- UI FUNCTIONS
-------------------------------------------------

local function safeCreateToggle(tab, name, callback)
    if tab and tab.CreateToggle then
        tab:CreateToggle({Name = name, Callback = callback})
    end
end

local function safeCreateSlider(tab, name, range, increment, current, callback)
    if tab and tab.CreateSlider then
        tab:CreateSlider({
            Name = name,
            Range = range,
            Increment = increment,
            CurrentValue = current,
            Callback = callback
        })
    end
end

local function safeCreateDropdown(tab, name, options, current, callback)
    if tab and tab.CreateDropdown then
        tab:CreateDropdown({
            Name = name,
            Options = options,
            CurrentOption = {current},
            Callback = callback
        })
    end
end

local function safeCreateParagraph(tab, title, content)
    if tab and tab.CreateParagraph then
        tab:CreateParagraph({Title = title, Content = content})
    end
end

-------------------------------------------------
-- COMBAT TAB UI
-------------------------------------------------

safeCreateToggle(CombatTab, "Enable Aim", function(v) Settings.Aim = v end)
safeCreateToggle(CombatTab, "Rapid Fire", function(v) Settings.RapidFire = v end)
safeCreateToggle(CombatTab, "Visibility Check", function(v) Settings.VisibilityCheck = v end)
safeCreateToggle(CombatTab, "Auto Kill Combo", function(v) Settings.AutoCombo = v end)
safeCreateToggle(CombatTab, "Teleport Under Enemy", function(v) Settings.TeleportUnder = v end)
safeCreateSlider(CombatTab, "Combo Speed", {0.05, 0.5}, 0.05, 0.12, function(v) Settings.ComboSpeed = v end)
safeCreateSlider(CombatTab, "Aim FOV", {30, 360}, 10, 150, function(v) Settings.FOV = v end)

-------------------------------------------------
-- RAGEBOT TAB UI
--------------------------------------------------

safeCreateToggle(RagebotTab, "Enable Ragebot", function(v) 
    Settings.RagebotEnabled = v
    if v and Rayfield then
        Rayfield:Notify({Title = "Ragebot", Content = "Auto Shoot Enabled!", Duration = 2})
    end
end)

safeCreateSlider(RagebotTab, "Hit Chance (%)", {1, 100}, 1, 85, function(v) Settings.RagebotHitChance = v end)
safeCreateSlider(RagebotTab, "Prediction Amount", {0.01, 0.2}, 0.01, 0.04, function(v) Settings.RagebotPrediction = v end)
safeCreateSlider(RagebotTab, "Shots Per Burst", {1, 10}, 1, 3, function(v) Settings.RagebotShotsPerBurst = v end)
safeCreateSlider(RagebotTab, "Burst Delay (s)", {0.005, 0.05}, 0.005, 0.01, function(v) Settings.RagebotBurstDelay = v end)

safeCreateDropdown(RagebotTab, "Target Body Part", {"Head", "HumanoidRootPart", "UpperTorso"}, "Head", function(option)
    if option and option[1] then Settings.RagebotTargetPart = option[1] end
end)

safeCreateToggle(RagebotTab, "Enable Void Spam", function(v)
    Settings.VoidSpamEnabled = v
    if v then
        StartVoidSpam()
        if Rayfield then Rayfield:Notify({Title = "Void Spam", Content = "Activated! Teleporting to enemy → void", Duration = 2}) end
    else
        StopVoidSpam()
        if Rayfield then Rayfield:Notify({Title = "Void Spam", Content = "Deactivated", Duration = 2}) end
    end
end)

safeCreateToggle(RagebotTab, "Blink Behind Enemy", function(v) Settings.BlinkBehindEnemy = v end)
safeCreateSlider(RagebotTab, "Blink Distance", {1, 10}, 0.5, 3, function(v) Settings.BlinkDistance = v end)
safeCreateSlider(RagebotTab, "Void Height", {-1000, -100}, 10, -500, function(v) Settings.VoidHeight = v end)
safeCreateSlider(RagebotTab, "Void Stay Time", {0.01, 0.1}, 0.01, 0.03, function(v) Settings.VoidStayTime = v end)

safeCreateToggle(RagebotTab, "Detect Katana Deflect", function(v)
    Settings.KatanaDeflectDetection = v
    if v then StartDeflectDetection() else StopDeflectDetection() end
end)

safeCreateToggle(RagebotTab, "Auto Switch Target", function(v) Settings.AutoSwitchTarget = v end)
safeCreateToggle(RagebotTab, "Dodge Deflect", function(v) Settings.DodgeDeflect = v end)
safeCreateToggle(RagebotTab, "Wait for Deflect to End", function(v) Settings.WaitForDeflectEnd = v end)
safeCreateSlider(RagebotTab, "Deflect Cooldown", {0.5, 5}, 0.1, 1.5, function(v) Settings.DeflectCooldown = v end)

safeCreateDropdown(RagebotTab, "Dodge Position", {"Above", "Behind", "Left", "Right"}, "Above", function(option)
    if option and option[1] then Settings.DodgePosition = option[1] end
end)

-------------------------------------------------
-- ARCADE TAB UI
-------------------------------------------------

safeCreateToggle(ArcadeTab, "Enable Arcade Features", function(v)
    Settings.ArcadeEnabled = v
    if v then
        StartAutoCollect()
        StartAutoRespawn()
        if Rayfield then Rayfield:Notify({Title = "Arcade", Content = "Auto Collect & Respawn Started!", Duration = 2}) end
    else
        StopAutoCollect()
        if Rayfield then Rayfield:Notify({Title = "Arcade", Content = "Auto Collect Stopped", Duration = 2}) end
    end
end)

safeCreateToggle(ArcadeTab, "Auto Health", function(v) Settings.AutoHealth = v end)
safeCreateToggle(ArcadeTab, "Auto Ammo", function(v) Settings.AutoAmmo = v end)
safeCreateToggle(ArcadeTab, "Auto Respawn", function(v) Settings.AutoRespawn = v end)
safeCreateSlider(ArcadeTab, "Collect Distance", {10, 200}, 5, 50, function(v) Settings.CollectDistance = v end)

safeCreateParagraph(ArcadeTab, "📖 How Arcade Works", [[
AUTO HEALTH: Automatically pulls health packs to you
AUTO AMMO: Automatically pulls ammo packs to you  
AUTO RESPAWN: Automatically respawns when you die (presses spacebar)

The items will fly to your character with a bouncing effect!
]])

-------------------------------------------------
-- TP PACKS TAB
-------------------------------------------------

safeCreateToggle(TPacksTab, "Teleport Front", function(v) Settings.TeleportFront = v end)
safeCreateToggle(TPacksTab, "Teleport Behind", function(v) Settings.TeleportBehind = v end)
safeCreateToggle(TPacksTab, "Teleport Above", function(v) Settings.TeleportAbove = v end)
safeCreateToggle(TPacksTab, "Teleport Left", function(v) Settings.TeleportLeft = v end)
safeCreateToggle(TPacksTab, "Teleport Right", function(v) Settings.TeleportRight = v end)
safeCreateToggle(TPacksTab, "Orbit Enemy", function(v) Settings.TeleportOrbit = v end)
safeCreateSlider(TPacksTab, "Orbit Speed", {1, 10}, 0.5, 3, function(v) Settings.OrbitSpeed = v end)
safeCreateSlider(TPacksTab, "Orbit Radius", {3, 15}, 1, 6, function(v) Settings.OrbitRadius = v end)

-------------------------------------------------
-- CONTROLS TAB
-------------------------------------------------

local function SetControl(controlType)
    pcall(function()
        local FighterRemote = rs and rs.Remotes and rs.Remotes.Replication and rs.Remotes.Replication.Fighter and rs.Remotes.Replication.Fighter.SetControls
        if FighterRemote then
            FighterRemote:FireServer(controlType)
            if Rayfield and Rayfield.Notify then
                Rayfield:Notify({Title = "Controls Changed", Content = "Switched to " .. tostring(controlType), Duration = 3})
            end
        end
    end)
end

safeCreateDropdown(ControlsTab, "Select Control Type", {"Mobile", "PC", "Controller", "VR"}, "PC", function(option)
    if option and option[1] then
        local map = {Mobile = "Touch", PC = "MouseKeyboard", Controller = "Gamepad", VR = "VR"}
        SetControl(map[option[1]])
    end
end)

-------------------------------------------------
-- INFO TAB
-------------------------------------------------

safeCreateParagraph(InfoTab, "☄️ Asteroid Hub - Complete Edition", [[
ALL SYSTEMS INCLUDED:

COMBAT:
- Aim Assist
- Rapid Fire
- Auto Combo
- Teleport Under

RAGEBOT:
- Auto Shoot Ragebot
- Hit Chance System
- Void Spam (Blink TP)
- Deflect Protection

ARCADE:
- Auto Health
- Auto Ammo
- Auto Respawn

TP PACKS:
- Teleport Front/Behind/Above/Left/Right
- Orbit Enemy

CONTROLS:
- Mobile/PC/Controller/VR support

AUTO DESYNC:
- Always active
- Anti-rubberband
]])

safeCreateParagraph(InfoTab, "⚙️ Recommended Settings", [[
RAGEBOT:
- Hit Chance: 85%
- Shots Per Burst: 3
- Target: Head

VOID SPAM:
- Blink Behind Enemy: ON
- Blink Distance: 3
- Void Height: -500

ARCADE:
- Collect Distance: 50
- Auto Health: ON
- Auto Ammo: ON
]])

safeCreateToggle(InfoTab, "Join Support Discord", function(v)
    if v then
        pcall(setclipboard, "https://discord.gg/RMZPVTzZKT")
        if Rayfield and Rayfield.Notify then
            Rayfield:Notify({Title = "Discord Copied", Content = "Invite copied to clipboard", Duration = 4})
        end
    end
end)

-------------------------------------------------
-- START ARCADE SYSTEMS
-------------------------------------------------

StartAutoCollect()
StartAutoRespawn()
StartDeflectDetection()

-------------------------------------------------
-- LOAD NOTIFICATION
-------------------------------------------------

if Rayfield and Rayfield.Notify then
    Rayfield:Notify({
        Title = "Asteroid Hub ☄️",
        Content = "All Systems Loaded! Arcade Mode Active",
        Duration = 5
    })
end

print("Asteroid Hub loaded - All systems running")