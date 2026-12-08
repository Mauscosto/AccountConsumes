local addonName, ns = ...
ns.WorldBuffs = {}
local WB = ns.WorldBuffs

local CHRONOBOON_ACTIVE_ID = 184938

local WORLD_BUFF_DEFS = {
    {
        key = "ONY_NEF",
        name = "Rallying Cry of the Dragonslayer (Ony/Nef)",
        shortName = "Ony/Nef",
        spellIDs = { [22888] = true },
        matchText = "Rallying Cry of the Dragonslayer",
        icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
    },
    {
        key = "HOH",
        name = "Spirit of Zandalar (Heart of Hakkar)",
        shortName = "HoH / Zandalar",
        spellIDs = { [24425] = true },
        matchText = "Spirit of Zandalar",
        icon = "Interface\\Icons\\Ability_Creature_Poison_05",
    },
    {
        key = "SONGFLOWER",
        name = "Songflower Serenade",
        shortName = "Songflower",
        spellIDs = { [15366] = true },
        matchText = "Songflower Serenade",
        icon = "Interface\\Icons\\Spell_Holy_MindVision",
    },
    {
        key = "DMF",
        name = "Sayge's Dark Fortune (Darkmoon Faire)",
        shortName = "DMF",
        spellIDs = {
            [23768] = true, [23769] = true, [23767] = true, [23766] = true,
            [23738] = true, [23737] = true, [23735] = true, [23736] = true,
        },
        matchText = "Sayge's Dark Fortune",
        icon = "Interface\\Icons\\INV_Misc_Orb_02",
    },
    {
        key = "DMT_AP",
        name = "Fengus' Ferocity (DM Tribute AP)",
        shortName = "DMT AP",
        spellIDs = { [22817] = true },
        matchText = "Fengus' Ferocity",
        icon = "Interface\\Icons\\Spell_Nature_UndyingStrength",
    },
    {
        key = "DMT_CRIT",
        name = "Slip'kik's Savvy (DM Tribute Spell Crit)",
        shortName = "DMT Crit",
        spellIDs = { [22820] = true },
        matchText = "Slip'kik's Savvy",
        icon = "Interface\\Icons\\Spell_Holy_LesserHeal02",
    },
    {
        key = "DMT_STAM",
        name = "Mol'dar's Moxie (DM Tribute Stamina)",
        shortName = "DMT Stam",
        spellIDs = { [22818] = true },
        matchText = "Mol'dar's Moxie",
        icon = "Interface\\Icons\\Spell_Nature_MassTeleport",
    },
    {
        key = "WARCHIEF",
        name = "Warchief's Blessing (Rend)",
        shortName = "Rend / WCB",
        spellIDs = { [16609] = true },
        matchText = "Warchief's Blessing",
        icon = "Interface\\Icons\\Spell_Arcane_TeleportOrgrimmar",
    },
}

-- Raid-specific Mandatory vs Optional presets
local RAID_BUFF_PRESETS = {
    {
        key = "MC",
        label = "Molten Core (Ony/HoH Mandatory)",
        mandatory = { "ONY_NEF", "HOH" },
        optional  = { "SONGFLOWER", "DMT_AP", "DMT_CRIT", "DMT_STAM" },
    },
    {
        key = "BWL",
        label = "Blackwing Lair (Ony/HoH/SF Mandatory)",
        mandatory = { "ONY_NEF", "HOH", "SONGFLOWER" },
        optional  = { "DMT_AP", "DMT_CRIT", "DMT_STAM", "DMF" },
    },
    {
        key = "AQ40",
        label = "AQ40 (Ony/HoH/SF/DMT Mandatory)",
        mandatory = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_AP", "DMT_CRIT", "DMT_STAM" },
        optional  = { "DMF", "WARCHIEF" },
    },
    {
        key = "NAXX",
        label = "Naxxramas (Full World Buffs Mandatory)",
        mandatory = { "ONY_NEF", "HOH", "SONGFLOWER", "DMF", "DMT_AP", "DMT_CRIT", "DMT_STAM" },
        optional  = { "WARCHIEF" },
    },
}

local scanTooltip = CreateFrame("GameTooltip", "AccountConsumesBoonScanTooltip", nil, "GameTooltipTemplate")
scanTooltip:SetOwner(UIParent, "ANCHOR_NONE")

function WB:GetDefinitions()
    return WORLD_BUFF_DEFS
end

function WB:GetRaidPresets()
    return RAID_BUFF_PRESETS
end

function WB:GetProfileBuffConfig()
    if not AccountConsumesDB then return {} end
    AccountConsumesDB.profileBuffs = AccountConsumesDB.profileBuffs or {}
    local profName = ns.DB:GetCurrentProfileName()
    if not AccountConsumesDB.profileBuffs[profName] then
        AccountConsumesDB.profileBuffs[profName] = {}
    end
    return AccountConsumesDB.profileBuffs[profName]
end

-- Returns "MANDATORY", "OPTIONAL", or "OFF"
function WB:GetBuffPriority(buffKey)
    local val = self:GetProfileBuffConfig()[buffKey]
    if val == "MANDATORY" or val == true then
        return "MANDATORY"
    elseif val == "OPTIONAL" then
        return "OPTIONAL"
    end
    return "OFF"
end

function WB:SetBuffPriority(buffKey, priority)
    local cfg = self:GetProfileBuffConfig()
    if priority == "MANDATORY" or priority == "OPTIONAL" then
        cfg[buffKey] = priority
    else
        cfg[buffKey] = nil
    end
end

-- Cycles: OFF -> MANDATORY -> OPTIONAL -> OFF
function WB:CycleBuffPriority(buffKey)
    local current = self:GetBuffPriority(buffKey)
    local nextState = (current == "OFF" and "MANDATORY")
        or (current == "MANDATORY" and "OPTIONAL")
        or "OFF"
    self:SetBuffPriority(buffKey, nextState)
    return nextState
end

function WB:ApplyRaidPreset(presetKey)
    for _, preset in ipairs(RAID_BUFF_PRESETS) do
        if preset.key == presetKey then
            local cfg = self:GetProfileBuffConfig()
            wipe(cfg)
            for _, k in ipairs(preset.mandatory or {}) do
                cfg[k] = "MANDATORY"
            end
            for _, k in ipairs(preset.optional or {}) do
                cfg[k] = "OPTIONAL"
            end
            return true
        end
    end
    return false
end

function WB:GetActivePlayerBuffs()
    local active = {}
    local bySpellID = {}
    for _, def in ipairs(WORLD_BUFF_DEFS) do
        for id in pairs(def.spellIDs) do
            bySpellID[id] = def.key
        end
    end

    for i = 1, 40 do
        local spellID
        if C_UnitAuras and C_UnitAuras.GetBuffDataByIndex then
            local aura = C_UnitAuras.GetBuffDataByIndex("player", i)
            spellID = aura and aura.spellId
        elseif _G["UnitBuff"] then
            spellID = select(10, _G["UnitBuff"]("player", i))
        end

        if not spellID then break end
        if bySpellID[spellID] then
            active[bySpellID[spellID]] = true
        end
    end

    return active
end

function WB:GetBoonedBuffs()
    local booned = {}
    local getContainerNumSlots = (C_Container and C_Container.GetContainerNumSlots) or _G["GetContainerNumSlots"]
    local getContainerItemID = (C_Container and C_Container.GetContainerItemID) or _G["GetContainerItemID"]
    if not getContainerNumSlots or not getContainerItemID then
        return booned
    end

    for bag = 0, 4 do
        local numSlots = getContainerNumSlots(bag) or 0
        for slot = 1, numSlots do
            if getContainerItemID(bag, slot) == CHRONOBOON_ACTIVE_ID then
                scanTooltip:ClearLines()
                scanTooltip:SetBagItem(bag, slot)
                for lineIdx = 1, scanTooltip:NumLines() do
                    local lineObj = _G["AccountConsumesBoonScanTooltipTextLeft" .. lineIdx]
                    local text = lineObj and lineObj:GetText()
                    if text then
                        for _, def in ipairs(WORLD_BUFF_DEFS) do
                            if string.find(text, def.matchText, 1, true) then
                                booned[def.key] = true
                            end
                        end
                    end
                end
            end
        end
    end

    return booned
end

function WB:GetStatusSummary()
    local active = self:GetActivePlayerBuffs()
    local booned = self:GetBoonedBuffs()
    local results = {}

    for _, def in ipairs(WORLD_BUFF_DEFS) do
        local priority = self:GetBuffPriority(def.key)
        local state = "MISSING"
        if active[def.key] then
            state = "ACTIVE"
        elseif booned[def.key] then
            state = "BOONED"
        end

        table.insert(results, {
            def = def,
            priority = priority, -- "MANDATORY" | "OPTIONAL" | "OFF"
            state = state,       -- "ACTIVE" | "BOONED" | "MISSING"
            satisfied = (state == "ACTIVE" or state == "BOONED"),
        })
    end

    return results
end

-- Returns only MANDATORY buffs that are neither active nor booned
function WB:GetMissingRequiredBuffs()
    local missing = {}
    for _, entry in ipairs(self:GetStatusSummary()) do
        if entry.priority == "MANDATORY" and not entry.satisfied then
            table.insert(missing, entry.def)
        end
    end
    return missing
end
