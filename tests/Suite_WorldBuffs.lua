local addonName, ns = ...
local H = ns.TestHelpers

-- Helper to temporarily mock player auras & Chronoboon bag contents
local function WithBuffMocks(mockState, fn)
    local origCUnitAuras = _G["C_UnitAuras"]
    local origUnitBuff = _G["UnitBuff"]
    local origGetActive = ns.WorldBuffs.GetActivePlayerBuffs
    local origGetBooned = ns.WorldBuffs.GetBoonedBuffs

    if mockState.activeKeys then
        ns.WorldBuffs.GetActivePlayerBuffs = function()
            local set = {}
            for _, k in ipairs(mockState.activeKeys) do set[k] = true end
            return set
        end
    end

    if mockState.boonedKeys then
        ns.WorldBuffs.GetBoonedBuffs = function()
            local set = {}
            for _, k in ipairs(mockState.boonedKeys) do set[k] = true end
            return set
        end
    end

    local ok, err = pcall(fn)

    _G["C_UnitAuras"] = origCUnitAuras
    _G["UnitBuff"] = origUnitBuff
    ns.WorldBuffs.GetActivePlayerBuffs = origGetActive
    ns.WorldBuffs.GetBoonedBuffs = origGetBooned

    if not ok then
        error(err, 2)
    end
end

H:Register("WorldBuffs: Priority Cycling (OFF -> MANDATORY -> OPTIONAL -> OFF)", function()
    ns.DB:CreateProfile("TestWB_Cycle")

    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("ONY_NEF"), "OFF", "Starts as OFF")

    local s1 = ns.WorldBuffs:CycleBuffPriority("ONY_NEF")
    H:AssertEqual(s1, "MANDATORY", "First cycle sets MANDATORY")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("ONY_NEF"), "MANDATORY", "Stored MANDATORY")

    local s2 = ns.WorldBuffs:CycleBuffPriority("ONY_NEF")
    H:AssertEqual(s2, "OPTIONAL", "Second cycle sets OPTIONAL")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("ONY_NEF"), "OPTIONAL", "Stored OPTIONAL")

    local s3 = ns.WorldBuffs:CycleBuffPriority("ONY_NEF")
    H:AssertEqual(s3, "OFF", "Third cycle resets to OFF")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("ONY_NEF"), "OFF", "Stored OFF")

    -- Legacy boolean true compatibility
    ns.WorldBuffs:GetProfileBuffConfig()["SONGFLOWER"] = true
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("SONGFLOWER"), "MANDATORY", "Legacy boolean true treated as MANDATORY")
end)

H:Register("WorldBuffs: Raid Presets (MC vs Naxx)", function()
    ns.DB:CreateProfile("TestWB_Presets")

    H:Assert(ns.WorldBuffs:ApplyRaidPreset("MC"), "Applied MC preset")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("ONY_NEF"), "MANDATORY", "MC: Ony/Nef is MANDATORY")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("HOH"), "MANDATORY", "MC: HoH is MANDATORY")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("SONGFLOWER"), "OPTIONAL", "MC: Songflower is OPTIONAL")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("DMF"), "OFF", "MC: DMF is OFF")

    H:Assert(ns.WorldBuffs:ApplyRaidPreset("NAXX"), "Applied Naxx preset")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("SONGFLOWER"), "MANDATORY", "Naxx: Songflower is MANDATORY")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("DMF"), "MANDATORY", "Naxx: DMF is MANDATORY")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("WARCHIEF"), "OPTIONAL", "Naxx: Warchief is OPTIONAL")
end)

H:Register("WorldBuffs: Active/Booned Detection & GetMissingRequiredBuffs Filtering", function()
    ns.DB:CreateProfile("TestWB_Missing")
    ns.WorldBuffs:SetBuffPriority("ONY_NEF", "MANDATORY")
    ns.WorldBuffs:SetBuffPriority("HOH", "MANDATORY")
    ns.WorldBuffs:SetBuffPriority("SONGFLOWER", "MANDATORY")
    ns.WorldBuffs:SetBuffPriority("DMF", "OPTIONAL")

    -- ONY_NEF is ACTIVE, HOH is BOONED, SONGFLOWER & DMF are missing
    WithBuffMocks({ activeKeys = { "ONY_NEF" }, boonedKeys = { "HOH" } }, function()
        local missing = ns.WorldBuffs:GetMissingRequiredBuffs()
        H:AssertEqual(#missing, 1, "Only 1 mandatory buff missing (Optional DMF excluded)")
        H:AssertEqual(missing[1].key, "SONGFLOWER", "Songflower identified as missing mandatory buff")

        -- Verify status summary states
        local summaryByKey = {}
        for _, entry in ipairs(ns.WorldBuffs:GetStatusSummary()) do
            summaryByKey[entry.def.key] = entry
        end
        H:AssertEqual(summaryByKey["ONY_NEF"].state, "ACTIVE", "Ony/Nef state is ACTIVE")
        H:AssertEqual(summaryByKey["HOH"].state, "BOONED", "HoH state is BOONED")
        H:AssertEqual(summaryByKey["SONGFLOWER"].state, "MISSING", "Songflower state is MISSING")
    end)
end)

H:Register("WorldBuffs: Raid Template Buff Loading & Merge Rules", function()
    ns.DB:CreateProfile("TestWB_Template")
    ns.WorldBuffs:SetBuffPriority("DMF", "MANDATORY")

    -- Template with omitted mandatoryBuffs & only optionalBuffs
    local casualTemplate = {
        name = "TestCasualRun",
        optionalBuffs = { "ONY_NEF", "HOH" },
        items = { { itemID = 13444, needed = 5 } }
    }

    ns.RaidTemplates:ApplyAsNewProfile(casualTemplate)
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("DMF"), "OFF", "Previous mandatory buff cleared on new template load")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("ONY_NEF"), "OPTIONAL", "Optional buff applied from template")

    -- Merging a template with mandatory ONY_NEF upgrades OPTIONAL -> MANDATORY without clearing HOH
    local strictTemplate = {
        name = "TestStrictRun",
        mandatoryBuffs = { "ONY_NEF" },
        items = { { itemID = 13452, needed = 5 } }
    }

    ns.RaidTemplates:MergeIntoCurrentProfile(strictTemplate)
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("ONY_NEF"), "MANDATORY", "Merge upgraded ONY_NEF to MANDATORY")
    H:AssertEqual(ns.WorldBuffs:GetBuffPriority("HOH"), "OPTIONAL", "Merge preserved existing OPTIONAL buff")
end)
