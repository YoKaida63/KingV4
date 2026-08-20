--[[
    KING V4 - CONFIGURATION
    All settings in one place
    Created by: YoKaida63
]]

local Config = {}

-- Auto Level Settings (NEW)
Config.AutoLevel = {
    Enabled = false,
    Range = 60,              -- How far to look for mobs
    MinLevel = 1,            -- Start farming from this level
    MaxLevel = 2550,         -- Stop farming at this level
    TargetMobs = "nearest",  -- "nearest", "lowest", "highest"
    UseFruit = true,         -- Use fruit abilities
    UseSword = true,         -- Use sword
    UseGun = false,          -- Use gun
    HealAt = 30,             -- Heal when health below this %
    AutoCollect = true,      -- Auto collect drops
    AutoBuyItems = true,     -- Auto buy items from shop
}

-- Farm Settings
Config.AutoFarm = {
    Enabled = false,
    Range = 50,
    TargetPlayers = false,   -- true = farm players, false = farm NPCs
    CPS = 15,                -- Clicks per second
    HealAt = 30,             -- Heal when health below this %
}

-- Movement Settings
Config.Movement = {
    Speed = 50,              -- Walk speed
    JumpPower = 75,          -- Jump height
    FlySpeed = 100,          -- Fly speed
}

-- ESP Settings
Config.ESP = {
    Enabled = false,
    Players = false,         -- Show players
    NPCs = true,             -- Show NPCs
    Fruits = true,           -- Show fruits
    Chests = true,           -- Show chests
    Drops = true,            -- Show item drops
}

-- Fruit Sniper
Config.FruitSniper = {
    Enabled = false,
    TeleportToFruit = true,
    AutoPickup = true,
}

-- Combat Settings
Config.Combat = {
    Aimbot = {
        Enabled = false,
        Range = 30,
        HitChance = 85,
    }
}

-- UI Settings
Config.UI = {
    Theme = "Dark",
    Notifications = true,
}

return Config
