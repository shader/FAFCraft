-- Stat Boost Handler
-- Handles all stat-based enhancements (damage, health, speed, etc.)

local BaseHandler = import('/mods/FAFCraft/lua/handlers/BaseHandler.lua')

local StatBoostHandler = Class(BaseHandler) {
    Apply = function(self, unit, enhancementName, enhancementBP)
        local data = self:GetCustomData(enhancementBP)
        local statName = data.statName
        local level = data.level or 1

        if not statName then
            self:Warn(unit, 'StatBoostHandler: No statName in enhancement data')
            return
        end

        self:Log(unit, 'Applying ' .. statName .. ' boost (level ' .. level .. ')')

        -- Dispatch to specific stat handler
        if statName == 'Damage' then
            self:ApplyDamageBoost(unit, data.multiplier, level)
        elseif statName == 'Health' then
            self:ApplyHealthBoost(unit, data.multiplier, level)
        elseif statName == 'Speed' then
            self:ApplySpeedBoost(unit, data.multiplier, level)
        elseif statName == 'VisionRadius' then
            self:ApplyVisionBoost(unit, data.multiplier, level)
        elseif statName == 'WeaponRange' then
            self:ApplyRangeBoost(unit, data.multiplier, level)
        elseif statName == 'Accuracy' then
            self:ApplyAccuracyBoost(unit, data.multiplier, level)
        elseif statName == 'BuildRate' then
            self:ApplyBuildRateBoost(unit, data.multiplier, level)
        elseif statName == 'Regen' then
            self:ApplyRegenBoost(unit, data.fixedValue, level)
        elseif statName == 'MassProduction' then
            self:ApplyMassProductionBoost(unit, data.multiplier, level)
        elseif statName == 'EnergyProduction' then
            self:ApplyEnergyProductionBoost(unit, data.multiplier, level)
        else
            self:Warn(unit, 'Unknown stat type: ' .. statName)
        end
    end,

    Remove = function(self, unit, enhancementName, enhancementBP)
        local data = self:GetCustomData(enhancementBP)
        self:Log(unit, 'Removing ' .. (data.statName or 'unknown') .. ' boost')

        -- Note: Stat boosts are cumulative and stored in FAFCraftStats
        -- Removal recalculates all stats from scratch
        self:RecalculateStats(unit)
    end,

    -- DAMAGE BOOST
    ApplyDamageBoost = function(self, unit, multiplier, level)
        local totalMultiplier = math.pow(multiplier, level)

        -- Apply to all weapons
        for i = 1, unit:GetWeaponCount() do
            local weapon = unit:GetWeapon(i)
            if weapon then
                local bp = weapon:GetBlueprint()
                if bp.Damage and bp.Damage > 0 then
                    local newDamage = bp.Damage * totalMultiplier
                    weapon:ChangeDamage(newDamage)
                    LOG('FAFCraft: Weapon ' .. i .. ' damage: ' .. bp.Damage .. ' -> ' .. newDamage)
                end
            end
        end

        -- Track the boost
        self:TrackStat(unit, 'Damage', totalMultiplier)
    end,

    -- HEALTH BOOST
    ApplyHealthBoost = function(self, unit, multiplier, level)
        local totalMultiplier = math.pow(multiplier, level)
        local bp = unit:GetBlueprint()
        local baseHealth = bp.Defense.MaxHealth

        local newMaxHealth = baseHealth * totalMultiplier
        unit:SetMaxHealth(newMaxHealth)

        -- Also increase current health proportionally
        local currentPercent = unit:GetHealth() / unit:GetMaxHealth()
        unit:SetHealth(unit, newMaxHealth * currentPercent)

        LOG('FAFCraft: Max health: ' .. baseHealth .. ' -> ' .. newMaxHealth)
        self:TrackStat(unit, 'Health', totalMultiplier)
    end,

    -- SPEED BOOST
    ApplySpeedBoost = function(self, unit, multiplier, level)
        local totalMultiplier = math.pow(multiplier, level)
        local bp = unit:GetBlueprint()
        local baseSpeed = bp.Physics.MaxSpeed or 0

        if baseSpeed > 0 then
            local newSpeed = baseSpeed * totalMultiplier
            unit:SetSpeedMult(totalMultiplier)
            LOG('FAFCraft: Speed: ' .. baseSpeed .. ' -> ' .. newSpeed)
            self:TrackStat(unit, 'Speed', totalMultiplier)
        end
    end,

    -- VISION BOOST
    ApplyVisionBoost = function(self, unit, multiplier, level)
        local totalMultiplier = math.pow(multiplier, level)
        local bp = unit:GetBlueprint()
        local baseVision = bp.Intel.VisionRadius or 10

        local newVision = baseVision * totalMultiplier
        unit:SetIntelRadius('Vision', newVision)
        LOG('FAFCraft: Vision: ' .. baseVision .. ' -> ' .. newVision)
        self:TrackStat(unit, 'VisionRadius', totalMultiplier)
    end,

    -- WEAPON RANGE BOOST
    ApplyRangeBoost = function(self, unit, multiplier, level)
        local totalMultiplier = math.pow(multiplier, level)

        -- Apply to all weapons
        for i = 1, unit:GetWeaponCount() do
            local weapon = unit:GetWeapon(i)
            if weapon then
                local bp = weapon:GetBlueprint()
                if bp.MaxRadius and bp.MaxRadius > 0 then
                    local newRange = bp.MaxRadius * totalMultiplier
                    weapon:ChangeMaxRadius(newRange)
                    LOG('FAFCraft: Weapon ' .. i .. ' range: ' .. bp.MaxRadius .. ' -> ' .. newRange)
                end
            end
        end

        self:TrackStat(unit, 'WeaponRange', totalMultiplier)
    end,

    -- ACCURACY BOOST
    ApplyAccuracyBoost = function(self, unit, multiplier, level)
        -- Accuracy is implemented as reduced randomness in projectile spread
        -- This is more complex and may require weapon blueprint modifications
        LOG('FAFCraft: Accuracy boost not yet fully implemented')
        self:TrackStat(unit, 'Accuracy', multiplier * level)
    end,

    -- BUILD RATE BOOST
    ApplyBuildRateBoost = function(self, unit, multiplier, level)
        local totalMultiplier = math.pow(multiplier, level)
        local bp = unit:GetBlueprint()
        local baseBuildRate = bp.Economy.BuildRate or 0

        if baseBuildRate > 0 then
            local newBuildRate = baseBuildRate * totalMultiplier
            unit:SetBuildRate(newBuildRate)
            LOG('FAFCraft: Build rate: ' .. baseBuildRate .. ' -> ' .. newBuildRate)
            self:TrackStat(unit, 'BuildRate', totalMultiplier)
        end
    end,

    -- REGENERATION BOOST
    ApplyRegenBoost = function(self, unit, fixedValue, level)
        local regenRate = fixedValue * level
        unit:SetRegen(regenRate)
        LOG('FAFCraft: Regen rate: +' .. regenRate .. ' HP/sec')
        self:TrackStat(unit, 'Regen', regenRate)
    end,

    -- MASS PRODUCTION BOOST
    ApplyMassProductionBoost = function(self, unit, multiplier, level)
        local totalMultiplier = math.pow(multiplier, level)
        local bp = unit:GetBlueprint()
        local baseMass = bp.Economy.ProductionPerSecondMass or 0

        if baseMass > 0 then
            local newMass = baseMass * totalMultiplier
            unit:SetProductionPerSecondMass(newMass)

            -- Add energy drain (10% of production value in energy)
            local energyDrain = newMass * 10
            unit:SetConsumptionPerSecondEnergy(energyDrain)

            LOG('FAFCraft: Mass production: ' .. baseMass .. ' -> ' .. newMass .. ' (drain: ' .. energyDrain .. ' E)')
            self:TrackStat(unit, 'MassProduction', totalMultiplier)
        end
    end,

    -- ENERGY PRODUCTION BOOST
    ApplyEnergyProductionBoost = function(self, unit, multiplier, level)
        local totalMultiplier = math.pow(multiplier, level)
        local bp = unit:GetBlueprint()
        local baseEnergy = bp.Economy.ProductionPerSecondEnergy or 0

        if baseEnergy > 0 then
            local newEnergy = baseEnergy * totalMultiplier
            unit:SetProductionPerSecondEnergy(newEnergy)
            LOG('FAFCraft: Energy production: ' .. baseEnergy .. ' -> ' .. newEnergy)
            self:TrackStat(unit, 'EnergyProduction', totalMultiplier)
        end
    end,

    -- Track stat modification for later reference/removal
    TrackStat = function(self, unit, statName, value)
        if not unit.FAFCraftStats then
            unit.FAFCraftStats = {}
        end
        if not unit.FAFCraftStats[statName] then
            unit.FAFCraftStats[statName] = {}
        end
        table.insert(unit.FAFCraftStats[statName], value)
    end,

    -- Recalculate all stats (used when removing enhancements)
    RecalculateStats = function(self, unit)
        -- This would require tracking all installed enhancements
        -- and reapplying them from scratch
        -- For now, we'll just log a warning
        LOG('FAFCraft: Stat recalculation not yet fully implemented')
        -- TODO: Iterate through all installed enhancements and reapply
    end,
}

return StatBoostHandler
