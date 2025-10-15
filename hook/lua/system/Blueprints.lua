-- Hook blueprint loading to inject enhancements

local BlueprintInjector = import('/mods/FAFCraft/lua/BlueprintInjector.lua')

-- Hook the ModBlueprints function
local oldModBlueprints = ModBlueprints

function ModBlueprints(all_bps)
    -- Call original function first
    if oldModBlueprints then
        oldModBlueprints(all_bps)
    end

    LOG('FAFCraft: Blueprint hook active - injecting enhancements')

    -- Inject enhancements into all unit blueprints
    BlueprintInjector.ProcessAllBlueprints(all_bps)

    LOG('FAFCraft: Blueprint injection complete')
end
