--[[
    KING V4 - BLOX FRUITS SCRIPT
    Open Source | Educational Purposes Only
    Created by: YoKaida63
    GitHub: https://github.com/YoKaida63/KingV4
]]

-- Load Configuration
local Config = loadstring(game:HttpGet("https://raw.githubusercontent.com/YoKaida63/KingV4/main/Config.lua"))()

-- Load Modules
local Utility = loadstring(game:HttpGet("https://raw.githubusercontent.com/YoKaida63/KingV4/main/Modules/Utility.lua"))()
local Combat = loadstring(game:HttpGet("https://raw.githubusercontent.com/YoKaida63/KingV4/main/Modules/Combat.lua"))()
local Movement = loadstring(game:HttpGet("https://raw.githubusercontent.com/YoKaida63/KingV4/main/Modules/Movement.lua"))()
local ESP = loadstring(game:HttpGet("https://raw.githubusercontent.com/YoKaida63/KingV4/main/Modules/ESP.lua"))()
local FruitSniper = loadstring(game:HttpGet("https://raw.githubusercontent.com/YoKaida63/KingV4/main/Modules/FruitSniper.lua"))()
local AutoLevel = loadstring(game:HttpGet("https://raw.githubusercontent.com/YoKaida63/KingV4/main/Modules/AutoLevel.lua"))()
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/YoKaida63/KingV4/main/Modules/UI.lua"))()

-- Initialize
print("Loading KingV4...")

-- Create UI
UI:Create()

-- Start Features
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
