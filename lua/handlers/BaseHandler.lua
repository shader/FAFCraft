-- Base Enhancement Handler
-- Abstract base class for all enhancement handlers

local BaseHandler = Class({
    -- Called when enhancement is applied to a unit
    -- @param unit: The unit receiving the enhancement
    -- @param enhancementName: Full name of enhancement (e.g., "DamageIncreaseLevel3")
    -- @param enhancementBP: Blueprint data for this enhancement
    Apply = function(self, unit, enhancementName, enhancementBP)
        error('BaseHandler.Apply must be overridden in subclass')
    end,

    -- Called when enhancement is removed from a unit
    -- @param unit: The unit losing the enhancement
    -- @param enhancementName: Full name of enhancement being removed
    -- @param enhancementBP: Blueprint data for this enhancement
    Remove = function(self, unit, enhancementName, enhancementBP)
        error('BaseHandler.Remove must be overridden in subclass')
    end,

    -- Optional: Called every frame if enhancement needs updates
    -- @param unit: The unit with this enhancement
    -- @param enhancementName: Full name of enhancement
    OnFrame = function(self, unit, enhancementName)
        -- Default: do nothing
    end,

    -- Helper: Check if unit already has this enhancement installed
    HasEnhancement = function(self, unit, enhancementName)
        if not unit.FAFCraftEnhancements then return false end
        return unit.FAFCraftEnhancements[enhancementName] ~= nil
    end,

    -- Helper: Get custom data from enhancement blueprint
    GetCustomData = function(self, enhancementBP)
        return enhancementBP.FAFCraft or {}
    end,

    -- Helper: Log with unit context
    Log = function(self, unit, message)
        local unitId = unit:GetUnitId() or 'unknown'
        LOG('FAFCraft [' .. unitId .. ']: ' .. message)
    end,

    -- Helper: Warn with unit context
    Warn = function(self, unit, message)
        local unitId = unit:GetUnitId() or 'unknown'
        WARN('FAFCraft [' .. unitId .. ']: ' .. message)
    end,
})

return BaseHandler
