--[[
    KING V4 - BLOX FRUITS SCRIPT
    Open Source | Educational Purposes Only
    Created by: YoKaida63
    GitHub: https://github.com/YoKaida63/KingV4
    
    ALL FEATURES IN ONE FILE
]]

-- ============================================
-- SERVICES & INITIALIZATION
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- ============================================
-- CONFIGURATION
-- ============================================
local Config = {
    -- Auto Level Settings
    AutoLevel = {
        Enabled = false,
        Range = 60,
        MinLevel = 1,
        MaxLevel = 2550,
        TargetMobs = "nearest", -- "nearest", "lowest", "highest"
        UseFruit = true,
        UseSword = true,
        UseGun = false,
        HealAt = 30,
        AutoCollect = true,
        AutoBuyItems = true,
    },
    -- Auto Farm Settings
    AutoFarm = {
        Enabled = false,
        Range = 50,
        TargetPlayers = false,
        CPS = 15,
        HealAt = 30,
    },
    -- Movement Settings
    Movement = {
        Speed = 50,
        JumpPower = 75,
        FlySpeed = 100,
        Fly = false,
    },
    -- ESP Settings
    ESP = {
        Enabled = false,
        Players = false,
        NPCs = true,
        Fruits = true,
        Chests = true,
        Drops = true,
    },
    -- Fruit Sniper Settings
    FruitSniper = {
        Enabled = false,
        TeleportToFruit = true,
        AutoPickup = true,
    },
    -- Combat Settings
    Combat = {
        Aimbot = {
            Enabled = false,
            Range = 30,
            HitChance = 85,
        }
    }
}

-- ============================================
-- UTILITY MODULE
-- ============================================
local Utility = {}

function Utility:GetNearestEnemy(range, targetPlayers)
    range = range or 50
    local closest, closestDist = nil, math.huge
    local myPos = RootPart.Position
    
    for _, v in pairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v ~= Character then
            if not targetPlayers and Players:GetPlayerFromCharacter(v) then
                continue
            end
            
            local hum = v:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local root = v:FindFirstChild("HumanoidRootPart")
                if root then
                    local dist = (root.Position - myPos).Magnitude
                    if dist < closestDist and dist <= range then
                        closestDist = dist
                        closest = v
                    end
                end
            end
        end
    end
    return closest
end

function Utility:AutoClick(cps)
    cps = cps or 15
    task.spawn(function()
        while task.wait(1/cps) do
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            task.wait()
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        end
    end)
end

function Utility:TeleportTo(position)
    if RootPart then
        RootPart.CFrame = CFrame.new(position)
    end
end

function Utility:GetLevel()
    local success, level = pcall(function()
        return Player.Data.Level.Value
    end)
    return success and level or 1
end

function Utility:GetLevelProgress()
    local success, progress = pcall(function()
        return Player.Data.LevelProgress.Value
    end)
    return success and progress or 0
end

function Utility:FindFruits()
    local fruits = {}
    for _, v in pairs(Workspace:GetChildren()) do
        if v.Name == "Fruit" or v:FindFirstChild("Fruit") then
            table.insert(fruits, v)
        end
    end
    return fruits
end

function Utility:GetNearestIsland()
    local islands = {}
    for _, v in pairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Spawn") then
            table.insert(islands, v)
        end
    end
    
    table.sort(islands, function(a, b)
        return (a.Position - RootPart.Position).Magnitude < (b.Position - RootPart.Position).Magnitude
    end)
    
    return islands[1]
end

-- ============================================
-- AUTO LEVEL MODULE
-- ============================================
local AutoLevel = {}
local isAutoLevelRunning = false
local currentTarget = nil

local MobLevels = {
    -- First Sea
    ["Bandit"] = 5,
    ["Brute"] = 15,
    ["Gorilla"] = 25,
    ["Pirate"] = 35,
    ["Captain"] = 50,
    ["Saber Expert"] = 100,
    -- Second Sea
    ["Trainee"] = 150,
    ["Mercenary"] = 200,
    ["Swan"] = 250,
    ["Chief"] = 300,
    ["Dragon"] = 350,
    ["Turtle"] = 400,
    -- Third Sea
    ["Mob Leader"] = 500,
    ["Bandit Leader"] = 600,
    ["Musician"] = 700,
    ["Zombie"] = 800,
    ["Skeleton"] = 900,
    ["Demon"] = 1000,
}

local function getMobLevel(mob)
    local mobName = mob.Name
    if MobLevels[mobName] then
        return MobLevels[mobName]
    end
    
    local level = mob:GetAttribute("Level")
    if level then return level end
    
    local hum = mob:FindFirstChild("Humanoid")
    if hum then
        local levelAttr = hum:GetAttribute("Level")
        if levelAttr then return levelAttr end
    end
    
    return 0
end

local function isMobInRange(mob)
    local mobLevel = getMobLevel(mob)
    local playerLevel = Utility:GetLevel()
    
    if mobLevel > playerLevel + 50 then return false end
    if mobLevel < playerLevel - 30 then return false end
    
    return true
end

local function getMobsByDistance(range)
    range = range or Config.AutoLevel.Range
    local mobs = {}
    local myPos = RootPart.Position
    
    for _, v in pairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v ~= Character then
            if Players:GetPlayerFromCharacter(v) then continue end
            
            local hum = v:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                if not isMobInRange(v) then continue end
                
                local root = v:FindFirstChild("HumanoidRootPart")
                if root then
                    local dist = (root.Position - myPos).Magnitude
                    if dist <= range then
                        table.insert(mobs, {
                            mob = v,
                            distance = dist,
                            level = getMobLevel(v)
                        })
                    end
                end
            end
        end
    end
    
    table.sort(mobs, function(a, b)
        if Config.AutoLevel.TargetMobs == "nearest" then
            return a.distance < b.distance
        elseif Config.AutoLevel.TargetMobs == "lowest" then
            return a.level < b.level
        elseif Config.AutoLevel.TargetMobs == "highest" then
            return a.level > b.level
        end
        return a.distance < b.distance
    end)
    
    return mobs
end

local function collectDrops()
    if not Config.AutoLevel.AutoCollect then return end
    
    local myPos = RootPart.Position
    for _, v in pairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Handle") then
            local dist = (v.Position - myPos).Magnitude
            if dist < 15 then
                Utility:TeleportTo(v.Position)
                task.wait(0.1)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end
        end
    end
end

local function attackMob(mob)
    if not mob or not mob.Parent then return false end
    
    local targetRoot = mob:FindFirstChild("HumanoidRootPart")
    if not targetRoot then return false end
    
    RootPart.CFrame = CFrame.new(RootPart.Position, targetRoot.Position)
    
    if Config.AutoLevel.UseFruit then
        for _, tool in pairs(Character:GetChildren()) do
            if tool:IsA("Tool") and tool:FindFirstChild("RemoteEvent") then
                pcall(function()
                    tool:Activate()
                end)
                task.wait(0.1)
            end
        end
    end
    
    if Config.AutoLevel.UseSword or Config.AutoLevel.UseGun then
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(0.1)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end
    
    return true
end

function AutoLevel:Start()
    if isAutoLevelRunning then return end
    isAutoLevelRunning = true
    
    task.spawn(function()
        while isAutoLevelRunning and Config.AutoLevel.Enabled do
            local currentLevel = Utility:GetLevel()
            if currentLevel >= Config.AutoLevel.MaxLevel then
                print("Max level reached! Stopping...")
                AutoLevel:Stop()
                break
            end
            
            local mobs = getMobsByDistance(Config.AutoLevel.Range)
            
            if #mobs > 0 then
                local target = mobs[1].mob
                currentTarget = target
                
                attackMob(target)
                collectDrops()
                
                local healthPercent = (Humanoid.Health / Humanoid.MaxHealth) * 100
                if healthPercent < Config.AutoLevel.HealAt then
                    for _, tool in pairs(Character:GetChildren()) do
                        if tool:IsA("Tool") and tool.Name:find("Heal") then
                            tool:Activate()
                            task.wait(1)
                        end
                    end
                end
                
                if Config.AutoLevel.AutoBuyItems then
                    pcall(function()
                        ReplicatedStorage.Remotes.BuyItem:FireServer("Sword", 1)
                    end)
                end
                
                task.wait(0.1)
            else
                task.wait(0.5)
            end
        end
    end)
end

function AutoLevel:Stop()
    isAutoLevelRunning = false
    currentTarget = nil
end

function AutoLevel:GetStats()
    return {
        CurrentLevel = Utility:GetLevel(),
        TargetLevel = Config.AutoLevel.MaxLevel,
        IsRunning = isAutoLevelRunning,
        MobsInRange = #getMobsByDistance(Config.AutoLevel.Range)
    }
end

-- ============================================
-- COMBAT / AUTO FARM MODULE
-- ============================================
local Combat = {}
local isFarming = false

function Combat:AutoFarm()
    if not Config.AutoFarm.Enabled then return end
    
    local target = Utility:GetNearestEnemy(Config.AutoFarm.Range, Config.AutoFarm.TargetPlayers)
    
    if target then
        local targetRoot = target:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            RootPart.CFrame = CFrame.new(RootPart.Position, targetRoot.Position)
            Utility:AutoClick(Config.AutoFarm.CPS)
        end
    end
end

function Combat:AutoHeal()
    local healthPercent = (Humanoid.Health / Humanoid.MaxHealth) * 100
    if healthPercent < Config.AutoFarm.HealAt then
        for _, tool in pairs(Character:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:find("Heal") then
                tool:Activate()
                task.wait(1)
            end
        end
    end
end

function Combat:StartFarming()
    if isFarming then return end
    isFarming = true
    
    task.spawn(function()
        while isFarming and Config.AutoFarm.Enabled do
            Combat:AutoFarm()
            Combat:AutoHeal()
            task.wait()
        end
    end)
end

function Combat:StopFarming()
    isFarming = false
end

-- ============================================
-- MOVEMENT MODULE
-- ============================================
local Movement = {}
local flyEnabled = false
local flyConnection = nil

function Movement:SetSpeed(speed)
    speed = speed or Config.Movement.Speed
    Humanoid.WalkSpeed = speed
end

function Movement:SetJump(jumpPower)
    jumpPower = jumpPower or Config.Movement.JumpPower
    Humanoid.JumpPower = jumpPower
end

function Movement:ToggleFly()
    flyEnabled = not flyEnabled
    
    if flyEnabled then
        flyConnection = RunService.Heartbeat:Connect(function()
            if Character and RootPart then
                RootPart.Velocity = Vector3.new(
                    Humanoid.MoveDirection.X * Config.Movement.FlySpeed,
                    RootPart.Velocity.Y + 5,
                    Humanoid.MoveDirection.Z * Config.Movement.FlySpeed
                )
            end
        end)
    else
        if flyConnection then
            flyConnection:Disconnect()
            flyConnection = nil
        end
    end
end

function Movement:Teleport(pos)
    if RootPart then
        RootPart.CFrame = CFrame.new(pos)
    end
end

function Movement:TeleportToIsland(islandName)
    for _, v in pairs(Workspace:GetChildren()) do
        if v.Name:lower():find(islandName:lower()) then
            local pos = v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("Spawn") or v.Position
            Movement:Teleport(pos)
            return true
        end
    end
    return false
end

-- ============================================
-- ESP MODULE
-- ============================================
local ESP = {}
local highlights = {}

local function createHighlight(model, color, transparency)
    if highlights[model] then
        highlights[model]:Destroy()
    end
    
    local highlight = Instance.new("Highlight")
    highlight.Parent = model
    highlight.FillColor = color or Color3.fromRGB(255, 0, 0)
    highlight.FillTransparency = transparency or 0.5
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    
    highlights[model] = highlight
    return highlight
end

function ESP:Update()
    if not Config.ESP.Enabled then return end
    
    for model, highlight in pairs(highlights) do
        if not model.Parent then
            highlight:Destroy()
            highlights[model] = nil
        end
    end
    
    if Config.ESP.NPCs then
        for _, v in pairs(Workspace:GetChildren()) do
            if v:IsA("Model") and v:FindFirstChild("Humanoid") and not Players:GetPlayerFromCharacter(v) then
                if not highlights[v] then
                    createHighlight(v, Color3.fromRGB(255, 100, 0), 0.4)
                end
            end
        end
    end
    
    if Config.ESP.Players then
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= Player and v.Character then
                local char = v.Character
                if not highlights[char] then
                    local color = v.Team and v.Team.Color or Color3.fromRGB(0, 100, 255)
                    createHighlight(char, color, 0.3)
                end
            end
        end
    end
    
    if Config.ESP.Fruits then
        for _, v in pairs(Workspace:GetChildren()) do
            if v.Name == "Fruit" or v:FindFirstChild("Fruit") then
                if not highlights[v] then
                    createHighlight(v, Color3.fromRGB(0, 255, 0), 0.3)
                end
            end
        end
    end
end

function ESP:Start()
    task.spawn(function()
        while Config.ESP.Enabled do
            ESP:Update()
            task.wait(0.5)
        end
        
        for _, highlight in pairs(highlights) do
            highlight:Destroy()
        end
        table.clear(highlights)
    end)
end

-- ============================================
-- FRUIT SNIPER MODULE
-- ============================================
local FruitSniper = {}

local function teleportToFruit(fruit)
    local handle = fruit:FindFirstChild("Handle")
    if not handle then return end
    
    Utility:TeleportTo(handle.Position)
    task.wait(0.5)
    
    if Config.FruitSniper.AutoPickup then
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(0.1)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end
end

function FruitSniper:Start()
    task.spawn(function()
        while Config.FruitSniper.Enabled do
            local fruits = Utility:FindFruits()
            for _, fruit in pairs(fruits) do
                if Config.FruitSniper.TeleportToFruit then
                    teleportToFruit(fruit)
                end
            end
            task.wait(2)
        end
    end)
end

-- ============================================
-- UI MODULE (Using Orion Library)
-- ============================================
local UI = {}

-- Load Orion Library
local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/shlexware/Orion/main/source')))()
if not OrionLib then
    warn("Failed to load Orion Library!")
end

function UI:Create()
    if not OrionLib then return end
    
    local Window = OrionLib:MakeWindow({
        Name = "King V4 | Blox Fruits",
        HidePremium = false,
        SaveConfig = true,
        ConfigFolder = "KingV4"
    })
    
    -- ============================================
    -- TAB 1: AUTO LEVEL
    -- ============================================
    local LevelTab = Window:MakeTab({
        Name = "Auto Level",
        Icon = "rbxassetid://4483345998",
        PremiumOnly = false
    })
    
    LevelTab:AddToggle({
        Name = "Auto Level Farm",
        Default = false,
        Callback = function(Value)
            Config.AutoLevel.Enabled = Value
            if Value then
                AutoLevel:Start()
            else
                AutoLevel:Stop()
            end
        end
    })
    
    LevelTab:AddSlider({
        Name = "Farm Range",
        Min = 10,
        Max = 200,
        Default = 60,
        Color = Color3.fromRGB(255, 100, 100),
        Increment = 5,
        ValueName = "studs",
        Callback = function(Value)
            Config.AutoLevel.Range = Value
        end
    })
    
    LevelTab:AddSlider({
        Name = "Heal At %",
        Min = 10,
        Max = 80,
        Default = 30,
        Color = Color3.fromRGB(100, 255, 100),
        Increment = 5,
        ValueName = "%",
        Callback = function(Value)
            Config.AutoLevel.HealAt = Value
        end
    })
    
    LevelTab:AddDropdown({
        Name = "Target Priority",
        Default = "nearest",
        Options = {"nearest", "lowest", "highest"},
        Callback = function(Value)
            Config.AutoLevel.TargetMobs = Value
        end
    })
    
    LevelTab:AddToggle({
        Name = "Use Fruit Abilities",
        Default = true,
        Callback = function(Value)
            Config.AutoLevel.UseFruit = Value
        end
    })
    
    LevelTab:AddToggle({
        Name = "Use Sword",
        Default = true,
        Callback = function(Value)
            Config.AutoLevel.UseSword = Value
        end
    })
    
    LevelTab:AddToggle({
        Name = "Auto Collect Drops",
        Default = true,
        Callback = function(Value)
            Config.AutoLevel.AutoCollect = Value
        end
    })
    
    LevelTab:AddToggle({
        Name = "Auto Buy Items",
        Default = true,
        Callback = function(Value)
            Config.AutoLevel.AutoBuyItems = Value
        end
    })
    
    LevelTab:AddLabel("--- Level Info ---")
    LevelTab:AddLabel("Current Level: " .. Utility:GetLevel())
    LevelTab:AddLabel("Target Level: " .. Config.AutoLevel.MaxLevel)
    
    -- ============================================
    -- TAB 2: AUTO FARM
    -- ============================================
    local FarmTab = Window:MakeTab({
        Name = "Auto Farm",
        Icon = "rbxassetid://4483345998",
        PremiumOnly = false
    })
    
    FarmTab:AddToggle({
        Name = "Auto Farm",
        Default = false,
        Callback = function(Value)
            Config.AutoFarm.Enabled = Value
            if Value then
                Combat:StartFarming()
            else
                Combat:StopFarming()
            end
        end
    })
    
    FarmTab:AddSlider({
        Name = "Farm Range",
        Min = 10,
        Max = 100,
        Default = 50,
        Color = Color3.fromRGB(255, 100, 100),
        Increment = 5,
        ValueName = "studs",
        Callback = function(Value)
            Config.AutoFarm.Range = Value
        end
    })
    
    FarmTab:AddSlider({
        Name = "CPS",
        Min = 5,
        Max = 20,
        Default = 15,
        Color = Color3.fromRGB(100, 255, 100),
        Increment = 1,
        ValueName = "cps",
        Callback = function(Value)
            Config.AutoFarm.CPS = Value
        end
    })
    
    FarmTab:AddToggle({
        Name = "Target Players",
        Default = false,
        Callback = function(Value)
            Config.AutoFarm.TargetPlayers = Value
        end
    })
    
    -- ============================================
    -- TAB 3: MOVEMENT
    -- ============================================
    local MovementTab = Window:MakeTab({
        Name = "Movement",
        Icon = "rbxassetid://4483345998",
        PremiumOnly = false
    })
    
    MovementTab:AddSlider({
        Name = "Walk Speed",
        Min = 16,
        Max = 100,
        Default = 50,
        Color = Color3.fromRGB(100, 200, 255),
        Increment = 1,
        ValueName = "speed",
        Callback = function(Value)
            Config.Movement.Speed = Value
            if Character then
                Character.Humanoid.WalkSpeed = Value
            end
        end
    })
    
    MovementTab:AddSlider({
        Name = "Jump Power",
        Min = 50,
        Max = 200,
        Default = 75,
        Color = Color3.fromRGB(255, 200, 100),
        Increment = 5,
        ValueName = "power",
        Callback = function(Value)
            Config.Movement.JumpPower = Value
            if Character then
                Character.Humanoid.JumpPower = Value
            end
        end
    })
    
    MovementTab:AddToggle({
        Name = "Fly",
        Default = false,
        Callback = function(Value)
            Config.Movement.Fly = Value
            Movement:ToggleFly()
        end
    })
    
    -- ============================================
    -- TAB 4: ESP
    -- ============================================
    local ESPTab = Window:MakeTab({
        Name = "ESP",
        Icon = "rbxassetid://4483345998",
        PremiumOnly = false
    })
    
    ESPTab:AddToggle({
        Name = "ESP Enabled",
        Default = false,
        Callback = function(Value)
            Config.ESP.Enabled = Value
            if Value then
                ESP:Start()
            end
        end
    })
    
    ESPTab:AddToggle({
        Name = "Players",
        Default = false,
        Callback = function(Value)
            Config.ESP.Players = Value
        end
    })
    
    ESPTab:AddToggle({
        Name = "NPCs",
        Default = true,
        Callback = function(Value)
            Config.ESP.NPCs = Value
        end
    })
    
    ESPTab:AddToggle({
        Name = "Fruits",
        Default = true,
        Callback = function(Value)
            Config.ESP.Fruits = Value
        end
    })
    
    ESPTab:AddToggle({
        Name = "Drops",
        Default = true,
        Callback = function(Value)
            Config.ESP.Drops = Value
        end
    })
    
    -- ============================================
    -- TAB 5: FRUIT SNIPER
    -- ============================================
    local FruitTab = Window:MakeTab({
        Name = "Fruit Sniper",
        Icon = "rbxassetid://4483345998",
        PremiumOnly = false
    })
    
    FruitTab:AddToggle({
        Name = "Fruit Sniper",
        Default = false,
        Callback = function(Value)
            Config.FruitSniper.Enabled = Value
            if Value then
                FruitSniper:Start()
            end
        end
    })
    
    FruitTab:AddToggle({
        Name = "Auto Pickup",
        Default = true,
        Callback = function(Value)
            Config.FruitSniper.AutoPickup = Value
        end
    })
end

-- ============================================
-- INITIALIZATION
-- ============================================
print("Loading KingV4...")

-- Create UI
UI:Create()

-- Start features based on config
if Config.AutoFarm.Enabled then
    Combat:StartFarming()
end

if Config.ESP.Enabled then
    ESP:Start()
end

if Config.FruitSniper.Enabled then
    FruitSniper:Start()
end

if Config.AutoLevel.Enabled then
    AutoLevel:Start()
end

print("KingV4 Loaded Successfully!")
print("Created by YoKaida63")
