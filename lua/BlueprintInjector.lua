-- Blueprint Injector
-- Automatically injects enhancements into unit blueprints at load time

local EnhancementRegistry = import('/mods/FAFCraft/lua/EnhancementRegistry.lua')

local BlueprintInjector = {}

-- Check if unit should have enhancements
function BlueprintInjector.ShouldEnhanceUnit(unitBP)
    -- Skip walls (too cheap, would be OP)
    if table.find(unitBP.Categories, 'WALL') then return false end

    -- Skip ACUs and SACUs (they have their own system)
    if table.find(unitBP.Categories, 'COMMAND') then return false end
    if table.find(unitBP.Categories, 'SUBCOMMANDER') then return false end

    -- Skip projectiles and effects
    if table.find(unitBP.Categories, 'PROJECTILE') then return false end

    -- Must be mobile OR a structure
    local isMobile = table.find(unitBP.Categories, 'MOBILE')
    local isStructure = table.find(unitBP.Categories, 'STRUCTURE')

    return isMobile or isStructure
end

-- Calculate default build rate for unit
function BlueprintInjector.CalculateDefaultBuildRate(unitBP)
    -- Base rate on unit tier
    local tier = EnhancementRegistry.GetTechLevel(unitBP)

    if tier == 1 then return 5 end
    if tier == 2 then return 10 end
    if tier == 3 then return 20 end
    return 30  -- Experimental
end

-- Generate default enhancement slots
function BlueprintInjector.GenerateDefaultSlots()
    return {
        Back = {
            name = 'Back',
            x = 0,
            y = -10,
        },
        LCH = {
            name = 'Left',
            x = -20,
            y = -10,
        },
        RCH = {
            name = 'Right',
            x = 20,
            y = -10,
        },
    }
end

-- Inject enhancements into a unit blueprint
function BlueprintInjector.InjectEnhancements(unitBP)
    if not BlueprintInjector.ShouldEnhanceUnit(unitBP) then
        return
    end

    -- Get all enhancement definitions
    local allEnhancements = EnhancementRegistry.GetAll()
    local applicableEnhancements = {}

    -- Filter enhancements that apply to this unit
    for enhName, enhDef in allEnhancements do
        if EnhancementRegistry.AppliesTo(enhName, unitBP) then
            table.insert(applicableEnhancements, enhName)
        end
    end

    if table.getn(applicableEnhancements) == 0 then
        return  -- No enhancements for this unit
    end

    LOG('FAFCraft: Injecting ' .. table.getn(applicableEnhancements) .. ' enhancements into ' .. (unitBP.BlueprintId or 'unknown'))

    -- Add SHOWQUEUE category to display enhancement UI
    if not table.find(unitBP.Categories, 'SHOWQUEUE') then
        table.insert(unitBP.Categories, 'SHOWQUEUE')
    end

    -- Add build capability if missing
    if not unitBP.Economy.BuildRate or unitBP.Economy.BuildRate == 0 then
        unitBP.Economy.BuildRate = BlueprintInjector.CalculateDefaultBuildRate(unitBP)
    end

    -- Initialize enhancements table
    if not unitBP.Enhancements then
        unitBP.Enhancements = {}
    end

    -- Generate enhancement definitions
    for _, enhName in applicableEnhancements do
        local enhDef = EnhancementRegistry.GetDefinition(enhName)

        if enhDef.levels and enhDef.levels > 1 then
            -- Multi-level enhancement
            for level = 1, enhDef.levels do
                local fullName = enhName .. 'Level' .. level
                unitBP.Enhancements[fullName] = EnhancementRegistry.GenerateBlueprint(enhName, unitBP, level)

                -- Add remove option for each level
                unitBP.Enhancements[fullName .. 'Remove'] = {
                    Slot = enhDef.slot,
                    BuildCostMass = 1,
                    BuildCostEnergy = 1,
                    BuildTime = 1,
                    Icon = enhDef.icon or 'upgrade',
                    Name = 'Remove ' .. string.format(enhDef.nameTemplate, level),
                    Description = 'Remove this enhancement',
                    RemoveEnhancements = { fullName },
                    Prerequisite = fullName,
                }
            end
        else
            -- Single-level enhancement
            unitBP.Enhancements[enhName] = EnhancementRegistry.GenerateBlueprint(enhName, unitBP, 1)

            -- Add remove option
            unitBP.Enhancements[enhName .. 'Remove'] = {
                Slot = enhDef.slot,
                BuildCostMass = 1,
                BuildCostEnergy = 1,
                BuildTime = 1,
                Icon = enhDef.icon or 'upgrade',
                Name = 'Remove ' .. enhDef.nameTemplate,
                Description = 'Remove this enhancement',
                RemoveEnhancements = { enhName },
                Prerequisite = enhName,
            }
        end
    end

    -- Generate default slots if not defined
    if not unitBP.Enhancements.Slots then
        unitBP.Enhancements.Slots = BlueprintInjector.GenerateDefaultSlots()
    end

    -- Add command caps for enhancements
    if not unitBP.General then
        unitBP.General = {}
    end
    if not unitBP.General.CommandCaps then
        unitBP.General.CommandCaps = {}
    end
    unitBP.General.CommandCaps.RULEUCC_Pause = true
end

-- Process all unit blueprints
function BlueprintInjector.ProcessAllBlueprints(all_bps)
    if not all_bps.Unit then
        LOG('FAFCraft: No unit blueprints found')
        return
    end

    local count = 0
    for id, unitBP in all_bps.Unit do
        BlueprintInjector.InjectEnhancements(unitBP)
        if unitBP.Enhancements and table.getsize(unitBP.Enhancements) > 1 then  -- > 1 because of Slots
            count = count + 1
        end
    end

    LOG('FAFCraft: Enhanced ' .. count .. ' unit types')
end

return BlueprintInjector
