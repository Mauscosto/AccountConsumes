local addonName, ns = ...
ns.WorldBuffs = {}
local WB = ns.WorldBuffs

local SUSPENDED_BOON_AURA_ID = 349981 -- Hidden player buff applied when buffs are stored in a Chronoboon

local WORLD_BUFF_DEFS = {
    {
        key = "ONY_NEF",
        name = "Rallying Cry of the Dragonslayer (Ony/Nef)",
        shortName = "Ony/Nef",
        primarySpellID = 22888,
        spellIDs = { [22888] = true },
        matchText = "Rallying Cry of the Dragonslayer",
        icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
    },
    {
        key = "HOH",
        name = "Spirit of Zandalar (Heart of Hakkar)",
        shortName = "HoH / Zandalar",
        primarySpellID = 24425,
        spellIDs = { [24425] = true },
        matchText = "Spirit of Zandalar",
        icon = "Interface\\Icons\\Ability_Creature_Poison_05",
    },
    {
        key = "SONGFLOWER",
        name = "Songflower Serenade",
        shortName = "Songflower",
        primarySpellID = 15366,
        spellIDs = { [15366] = true },
        matchText = "Songflower Serenade",
        icon = "Interface\\Icons\\Spell_Holy_MindVision",
    },
    {
        key = "DMF",
        name = "Sayge's Dark Fortune (Darkmoon Faire)",
        shortName = "DMF",
        primarySpellID = 23768,
        spellIDs = {
            [23768] = true,
            [23769] = true,
            [23767] = true,
            [23766] = true,
            [23738] = true,
            [23737] = true,
            [23735] = true,
            [23736] = true,
        },
        matchText = "Sayge",
        icon = "Interface\\Icons\\INV_Misc_Orb_02",
    },
    {
        key = "DMT_AP",
        name = "Fengus' Ferocity (DM Tribute AP)",
        shortName = "DMT AP",
        primarySpellID = 22817,
        spellIDs = { [22817] = true },
        matchText = "Fengus",
        icon = "Interface\\Icons\\Spell_Nature_UndyingStrength",
    },
    {
        key = "DMT_CRIT",
        name = "Slip'kik's Savvy (DM Tribute Spell Crit)",
        shortName = "DMT Crit",
        primarySpellID = 22820,
        spellIDs = { [22820] = true },
        matchText = "Slip'kik",
        icon = "Interface\\Icons\\Spell_Holy_LesserHeal02",
    },
    {
        key = "DMT_STAM",
        name = "Mol'dar's Moxie (DM Tribute Stamina)",
        shortName = "DMT Stam",
        primarySpellID = 22818,
        spellIDs = { [22818] = true },
        matchText = "Mol'dar",
        icon = "Interface\\Icons\\Spell_Nature_MassTeleport",
    },
    {
        key = "WARCHIEF",
        name = "Warchief's Blessing (Rend)",
        shortName = "Rend / WCB",
        primarySpellID = 16609,
        spellIDs = { [16609] = true },
        matchText = "Warchief's Blessing",
        icon = "Interface\\Icons\\Spell_Arcane_TeleportOrgrimmar",
    },
}

local RAID_BUFF_PRESETS = {
    {
        key       = "MC",
        label     = "Molten Core (Ony/HoH Mandatory)",
        mandatory = { "ONY_NEF", "HOH" },
        optional  = { "SONGFLOWER", "DMT_AP", "DMT_CRIT", "DMT_STAM" },
    },
    {
        key       = "BWL",
        label     = "Blackwing Lair (Ony/HoH/SF Mandatory)",
        mandatory = { "ONY_NEF", "HOH", "SONGFLOWER" },
        optional  = { "DMT_AP", "DMT_CRIT", "DMT_STAM", "DMF" },
    },
    {
        key       = "AQ40",
        label     = "AQ40 (Ony/HoH/SF/DMT Mandatory)",
        mandatory = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_AP", "DMT_CRIT", "DMT_STAM" },
        optional  = { "DMF", "WARCHIEF" },
    },
    {
        key       = "NAXX",
        label     = "Naxxramas (Full World Buffs Mandatory)",
        mandatory = { "ONY_NEF", "HOH", "SONGFLOWER", "DMF", "DMT_AP", "DMT_CRIT", "DMT_STAM" },
        optional  = { "WARCHIEF" },
    },
}

local scanTooltip = CreateFrame("GameTooltip", "AccountConsumesBoonScanTooltip", nil, "GameTooltipTemplate")
scanTooltip:SetOwner(UIParent, "ANCHOR_NONE")

local function GetLocalizedSpellName(spellID)
    if C_Spell and C_Spell.GetSpellName then
        return C_Spell.GetSpellName(spellID)
    end
    local fn = _G["GetSpellInfo"]
    if fn then
        return fn(spellID)
    end
    return nil
end

local function ScanTextIntoBooned(text, booned)
    if not text or text == "" then return end
    local lowerText = string.lower(text)

    for _, def in ipairs(WORLD_BUFF_DEFS) do
        -- Match English substring
        if string.find(lowerText, string.lower(def.matchText), 1, true) then
            booned[def.key] = true
        else
            -- Also match client's localized spell name (e.g., frFR, deDE)
            local localName = GetLocalizedSpellName(def.primarySpellID)
            if localName and string.find(lowerText, string.lower(localName), 1, true) then
                booned[def.key] = true
            end
        end
    end
end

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

-- Scans both the hidden Suspended Chronoboon player aura AND any Chronoboon item in bags
function WB:GetBoonedBuffs()
    local booned = {}

    -- 1. Check hidden player aura 349981 (Suspended Chronoboon Displacer) tooltip
    for i = 1, 40 do
        local spellID, auraInstanceID
        if C_UnitAuras and C_UnitAuras.GetBuffDataByIndex then
            local aura = C_UnitAuras.GetBuffDataByIndex("player", i)
            spellID = aura and aura.spellId
            auraInstanceID = aura and aura.auraInstanceID
        elseif _G["UnitBuff"] then
            spellID = select(10, _G["UnitBuff"]("player", i))
        end

        if not spellID then break end
        if spellID == SUSPENDED_BOON_AURA_ID then
            if C_TooltipInfo and C_TooltipInfo.GetUnitBuffByAuraInstanceID and auraInstanceID then
                local td = C_TooltipInfo.GetUnitBuffByAuraInstanceID("player", auraInstanceID)
                if td and td.lines then
                    for _, line in ipairs(td.lines) do
                        ScanTextIntoBooned(line.leftText, booned)
                    end
                end
            else
                scanTooltip:ClearLines()
                scanTooltip:SetUnitBuff("player", i)
                for lineIdx = 1, scanTooltip:NumLines() do
                    local leftObj = _G["AccountConsumesBoonScanTooltipTextLeft" .. lineIdx]
                    ScanTextIntoBooned(leftObj and leftObj:GetText(), booned)
                end
            end
        end
    end

    -- 2. Scan bags for any item containing "Chronoboon" in its name
    local getContainerNumSlots = (C_Container and C_Container.GetContainerNumSlots) or _G["GetContainerNumSlots"]
    local getContainerItemID = (C_Container and C_Container.GetContainerItemID) or _G["GetContainerItemID"]
    if getContainerNumSlots and getContainerItemID then
        for bag = 0, 4 do
            local numSlots = getContainerNumSlots(bag) or 0
            for slot = 1, numSlots do
                local itemID = getContainerItemID(bag, slot)
                if itemID then
                    local name = ns.DB:GetItemInfoSafe(itemID)
                    if name and string.find(string.lower(name), "chronoboon", 1, true) then
                        if C_TooltipInfo and C_TooltipInfo.GetBagItem then
                            local td = C_TooltipInfo.GetBagItem(bag, slot)
                            if td and td.lines then
                                for _, line in ipairs(td.lines) do
                                    ScanTextIntoBooned(line.leftText, booned)
                                    ScanTextIntoBooned(line.rightText, booned)
                                end
                            end
                        else
                            scanTooltip:ClearLines()
                            scanTooltip:SetBagItem(bag, slot)
                            for lineIdx = 1, scanTooltip:NumLines() do
                                local leftObj = _G["AccountConsumesBoonScanTooltipTextLeft" .. lineIdx]
                                local rightObj = _G["AccountConsumesBoonScanTooltipTextRight" .. lineIdx]
                                ScanTextIntoBooned(leftObj and leftObj:GetText(), booned)
                                ScanTextIntoBooned(rightObj and rightObj:GetText(), booned)
                            end
                        end
                    end
                end
            end
        end
    end
    return booned
end

-- Diagnostic helper (/ac debugboon) to print raw Chronoboon lines in chat
function WB:DebugPrintBoonLines()
    ns.UI:Print("=== Chronoboon Debug Scan ===", "00ccff")
    local getContainerNumSlots = (C_Container and C_Container.GetContainerNumSlots) or _G["GetContainerNumSlots"]
    local getContainerItemID = (C_Container and C_Container.GetContainerItemID) or _G["GetContainerItemID"]
    if getContainerNumSlots and getContainerItemID then
        for bag = 0, 4 do
            for slot = 1, (getContainerNumSlots(bag) or 0) do
                local itemID = getContainerItemID(bag, slot)
                if itemID then
                    local name = ns.DB:GetItemInfoSafe(itemID) or ""
                    if string.find(string.lower(name), "chronoboon", 1, true) then
                        print(string.format("Found bag item: %s (ID: %d, bag %d slot %d)", name, itemID, bag, slot))
                        scanTooltip:ClearLines()
                        scanTooltip:SetBagItem(bag, slot)
                        for idx = 1, scanTooltip:NumLines() do
                            local txt = _G["AccountConsumesBoonScanTooltipTextLeft" .. idx]
                            if txt and txt:GetText() then
                                print("  Line " .. idx .. ": " .. txt:GetText())
                            end
                        end
                    end
                end
            end
        end
    end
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
            priority = priority,
            state = state,
            satisfied = (state == "ACTIVE" or state == "BOONED"),
        })
    end
    return results
end

function WB:GetMissingRequiredBuffs()
    local missing = {}
    for _, entry in ipairs(self:GetStatusSummary()) do
        if entry.priority == "MANDATORY" and not entry.satisfied then
            table.insert(missing, entry.def)
        end
    end
    return missing
end
