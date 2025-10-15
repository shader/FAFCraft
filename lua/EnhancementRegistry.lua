-- Enhancement Registry
-- Central database of all available enhancements

local Utils = import('/lua/utilities.lua')

-- Load enhancement definitions
local UniversalEnhancements = import('/mods/FAFCraft/data/enhancements/universal.lua')

-- Global registry
local EnhancementRegistry = {}
local EnhancementDefinitions = {}

-- Initialize registry with universal enhancements
function EnhancementRegistry.Init()
    LOG('FAFCraft: Initializing Enhancement Registry')

    -- Load universal enhancements
    for enhName, enhDef in UniversalEnhancements do
        EnhancementDefinitions[enhName] = enhDef
        LOG('FAFCraft: Registered enhancement: ' .. enhName)
    end

    -- TODO: Load faction-specific enhancements
    -- local UEF = import('/mods/FAFCraft/data/enhancements/uef.lua')
    -- local Aeon = import('/mods/FAFCraft/data/enhancements/aeon.lua')
    -- etc...

    LOG('FAFCraft: Registry initialized with ' .. table.getsize(EnhancementDefinitions) .. ' enhancements')
end

-- Get enhancement definition by name
function EnhancementRegistry.GetDefinition(enhancementName)
    -- Strip level suffix if present (e.g., "DamageIncreaseLevel3" -> "DamageIncrease")
    local baseName = string.match(enhancementName, '(.+)Level%d+$') or enhancementName
    return EnhancementDefinitions[baseName]
end

-- Get level number from enhancement name
function EnhancementRegistry.GetLevel(enhancementName)
    local level = string.match(enhancementName, 'Level(%d+)$')
    return tonumber(level) or 1
end

-- Get all enhancements
function EnhancementRegistry.GetAll()
    return EnhancementDefinitions
end

-- Check if enhancement applies to a unit blueprint
function EnhancementRegistry.AppliesTo(enhancementName, unitBP)
    local enhDef = EnhancementRegistry.GetDefinition(enhancementName)
    if not enhDef then return false end

    -- Check faction
    local faction = EnhancementRegistry.GetFaction(unitBP)
    if not table.find(enhDef.factions, faction) then
        return false
    end

    -- Check unit filter
    if enhDef.appliesToUnit then
        return enhDef.appliesToUnit(unitBP)
    end

    return true
end

-- Get faction from unit blueprint
function EnhancementRegistry.GetFaction(unitBP)
    if table.find(unitBP.Categories, 'UEF') then return 'UEF' end
    if table.find(unitBP.Categories, 'AEON') then return 'AEON' end
    if table.find(unitBP.Categories, 'CYBRAN') then return 'CYBRAN' end
    if table.find(unitBP.Categories, 'SERAPHIM') then return 'SERAPHIM' end
    return 'UNKNOWN'
end

-- Get tech level from unit blueprint
function EnhancementRegistry.GetTechLevel(unitBP)
    if table.find(unitBP.Categories, 'TECH1') then return 1 end
    if table.find(unitBP.Categories, 'TECH2') then return 2 end
    if table.find(unitBP.Categories, 'TECH3') then return 3 end
    if table.find(unitBP.Categories, 'EXPERIMENTAL') then return 4 end
    return 0
end

-- Calculate enhancement cost based on unit
function EnhancementRegistry.CalculateCost(enhancementName, unitBP)
    local enhDef = EnhancementRegistry.GetDefinition(enhancementName)
    if not enhDef then
        WARN('FAFCraft: No definition for enhancement: ' .. enhancementName)
        return {Mass = 100, Energy = 100, Time = 100}
    end

    local level = EnhancementRegistry.GetLevel(enhancementName)
    local baseMass = unitBP.Economy.BuildCostMass or 100
    local baseEnergy = unitBP.Economy.BuildCostEnergy or 1000
    local baseTime = unitBP.Economy.BuildTime or 100

    return {
        Mass = math.floor(baseMass * enhDef.massRatio * level),
        Energy = math.floor(baseEnergy * enhDef.energyRatio * level),
        Time = math.floor(baseTime * enhDef.timeRatio * level),
    }
end

-- Generate blueprint definition for an enhancement
function EnhancementRegistry.GenerateBlueprint(enhancementName, unitBP, level)
    local enhDef = EnhancementRegistry.GetDefinition(enhancementName)
    if not enhDef then return nil end

    level = level or 1
    local cost = EnhancementRegistry.CalculateCost(enhancementName .. 'Level' .. level, unitBP)

    -- Generate name and description
    local name = enhDef.nameTemplate
    local desc = enhDef.descTemplate

    if enhDef.levels and enhDef.levels > 1 then
        local percent = math.floor((math.pow(enhDef.multiplier or 1.0, level) - 1) * 100)
        name = string.format(enhDef.nameTemplate, level)
        desc = string.format(enhDef.descTemplate, percent)
    end

    -- Build blueprint
    local bp = {
        Slot = enhDef.slot,
        BuildCostMass = cost.Mass,
        BuildCostEnergy = cost.Energy,
        BuildTime = cost.Time,
        Icon = enhDef.icon or 'upgrade',
        Name = name,
        Description = desc,

        -- Custom data for our handler
        FAFCraft = {
            type = enhDef.type,
            handler = enhDef.handler,
            statName = enhDef.statName,
            multiplier = enhDef.multiplier,
            fixedValue = enhDef.fixedValue,
            level = level,
            baseName = enhancementName,
        },
    }

    -- Add prerequisite for multi-level enhancements
    if level > 1 then
        bp.Prerequisite = enhancementName .. 'Level' .. (level - 1)
    end

    return bp
end

-- Initialize on load
EnhancementRegistry.Init()

return EnhancementRegistry
