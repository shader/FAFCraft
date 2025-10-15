-- Universal Enhancements available to all factions
-- These are stat-based upgrades that can be applied to most units

return {
    -- DAMAGE UPGRADES
    DamageIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 5,  -- 5 levels of upgrade

        -- Stat modification (multiplicative per level)
        statName = 'Damage',
        multiplier = 1.20,  -- 20% increase per level

        -- Cost ratios (relative to unit base cost)
        massRatio = 0.25,
        energyRatio = 0.5,
        timeRatio = 0.2,

        -- Unit filter function
        appliesToUnit = function(bp)
            -- Must have weapons and not be a wall
            if not bp.Weapon then return false end
            if table.find(bp.Categories, 'WALL') then return false end
            return true
        end,

        -- UI configuration
        slot = 'RCH',  -- Right slot
        icon = 'damage',
        nameTemplate = 'Damage +%d',  -- Level number will be inserted
        descTemplate = 'Increases weapon damage by %d%% (stacks multiplicatively)',
    },

    -- HEALTH UPGRADES
    HealthIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 5,

        statName = 'Health',
        multiplier = 1.20,  -- 20% increase per level

        massRatio = 0.5,
        energyRatio = 1.0,
        timeRatio = 0.25,

        appliesToUnit = function(bp)
            -- All units and structures
            return true
        end,

        slot = 'LCH',  -- Left slot
        icon = 'health',
        nameTemplate = 'Health +%d',
        descTemplate = 'Increases max health by %d%% (applied before veterancy)',
    },

    -- SPEED UPGRADES
    SpeedIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 5,

        statName = 'Speed',
        multiplier = 1.10,  -- 10% increase per level

        massRatio = 0.5,
        energyRatio = 1.0,
        timeRatio = 0.2,

        appliesToUnit = function(bp)
            -- Only mobile units
            return table.find(bp.Categories, 'MOBILE')
        end,

        slot = 'Back',
        icon = 'speed',
        nameTemplate = 'Speed +%d',
        descTemplate = 'Increases movement speed by %d%%',
    },

    -- VISION RANGE UPGRADES
    VisionIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 5,

        statName = 'VisionRadius',
        multiplier = 1.10,  -- 10% increase per level

        massRatio = 0.25,
        energyRatio = 1.5,
        timeRatio = 0.15,

        appliesToUnit = function(bp)
            -- All units
            return true
        end,

        slot = 'LCH',
        icon = 'vision',
        nameTemplate = 'Vision +%d',
        descTemplate = 'Increases sight range by %d%%',
    },

    -- WEAPON RANGE UPGRADES (Artillery)
    ArtilleryRangeIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 5,

        statName = 'WeaponRange',
        multiplier = 1.20,  -- 20% increase per level

        massRatio = 1.0,
        energyRatio = 1.0,
        timeRatio = 0.3,

        appliesToUnit = function(bp)
            -- Only artillery units
            return table.find(bp.Categories, 'ARTILLERY')
        end,

        slot = 'RCH',
        icon = 'range',
        nameTemplate = 'Artillery Range +%d',
        descTemplate = 'Increases artillery range by %d%%',
    },

    -- WEAPON RANGE UPGRADES (Non-Artillery)
    WeaponRangeIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 5,

        statName = 'WeaponRange',
        multiplier = 1.10,  -- 10% increase per level

        massRatio = 0.5,
        energyRatio = 1.0,
        timeRatio = 0.25,

        appliesToUnit = function(bp)
            -- Has weapons but not artillery
            if not bp.Weapon then return false end
            if table.find(bp.Categories, 'ARTILLERY') then return false end
            return true
        end,

        slot = 'RCH',
        icon = 'range',
        nameTemplate = 'Weapon Range +%d',
        descTemplate = 'Increases weapon range by %d%%',
    },

    -- ACCURACY UPGRADES
    AccuracyIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 3,  -- Only 3 levels (caps at 50% better)

        statName = 'Accuracy',
        multiplier = 0.5,  -- 50% improvement (reduces randomness)

        massRatio = 0.5,
        energyRatio = 1.0,
        timeRatio = 0.2,

        appliesToUnit = function(bp)
            -- Only artillery (they have accuracy issues)
            return table.find(bp.Categories, 'ARTILLERY')
        end,

        slot = 'LCH',
        icon = 'aim',
        nameTemplate = 'Accuracy +%d',
        descTemplate = 'Improves weapon accuracy by %d%%',
    },

    -- BUILD RATE UPGRADES
    BuildRateIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 5,

        statName = 'BuildRate',
        multiplier = 1.20,  -- 20% increase per level

        massRatio = 0.5,
        energyRatio = 2.0,
        timeRatio = 0.3,

        appliesToUnit = function(bp)
            -- Factories and engineers
            if table.find(bp.Categories, 'FACTORY') then return true end
            if table.find(bp.Categories, 'ENGINEER') then return true end
            if bp.Economy and bp.Economy.BuildRate and bp.Economy.BuildRate > 0 then return true end
            return false
        end,

        slot = 'Back',
        icon = 'build',
        nameTemplate = 'Build Rate +%d',
        descTemplate = 'Increases build rate by %d%%',
    },

    -- REGENERATION
    Regeneration = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 1,  -- Single upgrade

        statName = 'Regen',
        fixedValue = 5,  -- +5 HP/sec (scales with level for multi-tier units)

        massRatio = 0.3,
        energyRatio = 0.5,
        timeRatio = 0.15,

        appliesToUnit = function(bp)
            -- All units and structures
            return true
        end,

        slot = 'LCH',
        icon = 'regen',
        nameTemplate = 'Regeneration',
        descTemplate = 'Adds passive health regeneration (+5 HP/sec base)',
    },

    -- MASS EXTRACTION UPGRADES
    MassExtractionIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 5,

        statName = 'MassProduction',
        multiplier = 1.10,  -- 10% increase per level
        energyDrain = true,  -- Requires ongoing energy

        massRatio = 0.5,
        energyRatio = 1.0,
        timeRatio = 0.2,

        appliesToUnit = function(bp)
            -- Mass extractors only
            return table.find(bp.Categories, 'MASSEXTRACTION')
        end,

        slot = 'Back',
        icon = 'mass',
        nameTemplate = 'Mass Extraction +%d',
        descTemplate = 'Increases mass production by %d%% (requires energy)',
    },

    -- ENERGY PRODUCTION UPGRADES
    EnergyProductionIncrease = {
        type = 'StatBoost',
        handler = 'StatBoostHandler',
        factions = { 'UEF', 'AEON', 'CYBRAN', 'SERAPHIM' },
        levels = 5,

        statName = 'EnergyProduction',
        multiplier = 1.20,  -- 20% increase per level

        massRatio = 0.5,
        energyRatio = 1.0,
        timeRatio = 0.25,

        appliesToUnit = function(bp)
            -- Power generators only
            return table.find(bp.Categories, 'ENERGYPRODUCTION')
        end,

        slot = 'Back',
        icon = 'energy',
        nameTemplate = 'Energy Production +%d',
        descTemplate = 'Increases energy production by %d%%',
    },
}
