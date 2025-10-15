-- FAFCraft: Universal Enhancement System for all units
-- Uses modular handler architecture for maintainability

-- Import handlers
local StatBoostHandler = import('/mods/FAFCraft/lua/handlers/StatBoostHandler.lua')

-- Handler registry
local Handlers = {
    StatBoostHandler = StatBoostHandler(),
    -- Add more handlers as we implement them:
    -- CloakHandler = CloakHandler(),
    -- ShieldHandler = ShieldHandler(),
    -- etc.
}

-- Store original functions
local oldOnCreate = Unit.OnCreate
local oldOnStopBeingBuilt = Unit.OnStopBeingBuilt
local oldCreateEnhancement = Unit.CreateEnhancement

-- Hook OnCreate to initialize enhancement tracking
Unit.OnCreate = function(self)
    oldOnCreate(self)

    local bp = self:GetBlueprint()
    if not bp or not bp.Enhancements then
        return
    end

    -- Check if this is an ACU/SACU (they use original system)
    local isCommander = table.find(bp.Categories, 'COMMAND') or table.find(bp.Categories, 'SUBCOMMANDER')
    if isCommander then
        return
    end

    -- Initialize enhancement tracking for FAFCraft-enhanced units
    self.FAFCraftEnhancements = {}
    self.FAFCraftSlots = {}
    self.FAFCraftStats = {}

    LOG('FAFCraft: Initialized enhancement tracking for ' .. self:GetUnitId())
end

-- Hook CreateEnhancement - called by engine when enhancement completes
Unit.CreateEnhancement = function(self, enh)
    local bp = self:GetBlueprint()

    -- ACUs/SACUs use original method
    if table.find(bp.Categories, 'COMMAND') or table.find(bp.Categories, 'SUBCOMMANDER') then
        if oldCreateEnhancement then
            return oldCreateEnhancement(self, enh)
        end
        return
    end

    -- Must be FAFCraft-initialized unit
    if not self.FAFCraftEnhancements then
        WARN('FAFCraft: Unit not initialized for enhancements: ' .. self:GetUnitId())
        return
    end

    if not bp.Enhancements or not bp.Enhancements[enh] then
        WARN('FAFCraft: Enhancement "' .. enh .. '" not found in blueprint for ' .. self:GetUnitId())
        return
    end

    local enhBP = bp.Enhancements[enh]

    -- Handle removal
    if string.sub(enh, -6) == 'Remove' then
        local baseEnh = string.sub(enh, 1, -7)
        LOG('FAFCraft: Removing enhancement "' .. baseEnh .. '" from ' .. self:GetUnitId())

        -- Get the handler
        local installedData = self.FAFCraftEnhancements[baseEnh]
        if not installedData then
            WARN('FAFCraft: Trying to remove non-installed enhancement: ' .. baseEnh)
            return
        end

        local handlerName = installedData.handlerName
        local handler = Handlers[handlerName]

        if handler then
            -- Call handler's Remove method
            local success, err = pcall(function()
                handler:Remove(self, baseEnh, installedData.blueprint)
            end)

            if not success then
                WARN('FAFCraft: Error removing enhancement: ' .. tostring(err))
            end
        end

        -- Remove from tracking
        self.FAFCraftEnhancements[baseEnh] = nil
        if enhBP.Slot and self.FAFCraftSlots then
            self.FAFCraftSlots[enhBP.Slot] = nil
        end

        -- Remove any enhancements that depended on this one
        if enhBP.RemoveEnhancements then
            for _, removeEnh in enhBP.RemoveEnhancements do
                if self.FAFCraftEnhancements[removeEnh] then
                    LOG('FAFCraft: Also removing dependent enhancement: ' .. removeEnh)
                    self.FAFCraftEnhancements[removeEnh] = nil
                end
            end
        end

        return
    end

    -- Check for duplicates - IMPORTANT FIX!
    if self.FAFCraftEnhancements[enh] then
        WARN('FAFCraft: Enhancement "' .. enh .. '" already installed on ' .. self:GetUnitId())
        return  -- Prevent duplicate installation
    end

    -- Check slot conflicts
    if enhBP.Slot and self.FAFCraftSlots[enhBP.Slot] then
        local conflictEnh = self.FAFCraftSlots[enhBP.Slot]
        WARN('FAFCraft: Slot conflict - ' .. enhBP.Slot .. ' occupied by "' .. conflictEnh .. '"')
        return
    end

    -- Check prerequisites
    if enhBP.Prerequisite and not self.FAFCraftEnhancements[enhBP.Prerequisite] then
        WARN('FAFCraft: Missing prerequisite "' .. enhBP.Prerequisite .. '" for "' .. enh .. '"')
        return
    end

    LOG('FAFCraft: Applying enhancement "' .. enh .. '" to ' .. self:GetUnitId())

    -- Get handler info from custom data
    local customData = enhBP.FAFCraft or {}
    local handlerName = customData.handler or 'StatBoostHandler'
    local handler = Handlers[handlerName]

    if not handler then
        WARN('FAFCraft: No handler found for: ' .. handlerName)
        return
    end

    -- Apply the enhancement via handler
    local success, err = pcall(function()
        handler:Apply(self, enh, enhBP)
    end)

    if not success then
        WARN('FAFCraft: Error applying enhancement: ' .. tostring(err))
        return
    end

    -- Track installation (AFTER successful application)
    self.FAFCraftEnhancements[enh] = {
        blueprint = enhBP,
        handlerName = handlerName,
        customData = customData,
    }

    if enhBP.Slot then
        self.FAFCraftSlots[enhBP.Slot] = enh
    end

    LOG('FAFCraft: Successfully applied "' .. enh .. '"')
end

-- Note: We removed the cloak-specific toggle handling since that will be in CloakHandler
-- When we implement CloakHandler, it will handle OnScriptBitSet/Clear for cloak toggle
