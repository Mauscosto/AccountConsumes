local addonName, ns = ...
local H = ns.TestHelpers

H:Register("AltCheck: Character & Selectable List Discovery", function()
    ns.DB:CreateProfile("CustomAltRaid")
    AccountConsumesDB.inventory = {
        ["ZebraAlt-Realm"] = { [13452] = 2 },
        ["AlphaMain-Realm"] = { [13452] = 10 },
    }

    local chars = ns.AltCheck:GetTrackedCharacters()
    H:AssertEqual(#chars, 2, "Found 2 tracked characters")
    H:AssertEqual(chars[1], "AlphaMain-Realm", "Sorted alphabetically (1st)")
    H:AssertEqual(chars[2], "ZebraAlt-Realm", "Sorted alphabetically (2nd)")

    -- Register a temporary raid template category to verify template discovery
    ns.RaidTemplates:RegisterCategory("TestRaidCat", {
        {
            name = "TestRaid - Melee",
            items = {
                { itemID = 13452, needed = 8 },
                { itemID = 13445, needed = 4 },
            }
        }
    })

    local options = ns.AltCheck:GetAvailableLists()
    local foundProfile, foundTemplate = false, false
    for _, opt in ipairs(options) do
        if opt.id == "PROFILE:CustomAltRaid" then foundProfile = true end
        if opt.kind == "TEMPLATE" and opt.template.name == "TestRaid - Melee" then foundTemplate = true end
    end

    H:Assert(foundProfile, "Custom profile listed in GetAvailableLists")
    H:Assert(foundTemplate, "Raid template listed in GetAvailableLists")
end)

H:Register("AltCheck: Missing Items Against Custom Profile (Isolated per Character)", function()
    ns.DB:CreateProfile("GuildNaxxList")
    ns.DB:AddOrUpdateItem(13452, 10) -- Need 10 Mongoose
    ns.DB:AddOrUpdateItem(13445, 6)  -- Need 6 Superior Defense
    ns.DB:AddOrUpdateItem(3825, 4)   -- Need 4 Fortitude

    -- Main has plenty, but RaidAlt only has 3 Mongoose and 6 Superior Defense
    AccountConsumesDB.inventory = {
        ["Main-Realm"] = {
            [13452] = 50,
            [13445] = 50,
            [3825]  = 50,
        },
        ["RaidAlt-Realm"] = {
            [13452] = 3, -- Missing 7
            [13445] = 6, -- Stocked (missing 0)
            -- 3825 absent -> missing 4
        },
    }

    local missing, full, err = ns.AltCheck:CheckCharacter("RaidAlt-Realm", "PROFILE:GuildNaxxList")
    H:AssertEqual(err, nil, "No error returned for valid character")
    H:AssertEqual(#full, 3, "Full report includes all 3 profile items")
    H:AssertEqual(#missing, 2, "Only 2 items missing on RaidAlt-Realm")

    -- Sorted by highest missing count first: Mongoose (7) before Fortitude (4)
    H:AssertEqual(missing[1].itemID, 13452, "Highest missing item first (Mongoose)")
    H:AssertEqual(missing[1].available, 3, "Alt has 3 Mongoose")
    H:AssertEqual(missing[1].missing, 7, "Alt missing 7 Mongoose")

    H:AssertEqual(missing[2].itemID, 3825, "Second missing item (Fortitude)")
    H:AssertEqual(missing[2].available, 0, "Alt has 0 Fortitude")
    H:AssertEqual(missing[2].missing, 4, "Alt missing 4 Fortitude")
end)

H:Register("AltCheck: Missing Items Against Raid Template & Unknown Character Guard", function()
    AccountConsumesDB.inventory = {
        ["WarriorAlt-Realm"] = {
            [13452] = 5, -- Needs 8 from TestRaid - Melee -> missing 3
        }
    }

    ns.RaidTemplates:RegisterCategory("CheckTestRaid", {
        {
            name = "CheckTest - DPS",
            items = {
                { itemID = 13452, needed = 8 },
                { itemID = 13445, needed = 2 },
            }
        }
    })

    local missing, full, err = ns.AltCheck:CheckCharacter("WarriorAlt-Realm", "CheckTest - DPS")
    H:AssertEqual(err, nil, "Template name lookup succeeded")
    H:AssertEqual(#full, 2, "Both template items evaluated")
    H:AssertEqual(#missing, 2, "Both template items missing")
    H:AssertEqual(missing[1].itemID, 13452, "Mongoose missing 3")
    H:AssertEqual(missing[1].missing, 3, "Mongoose deficit is 3")
    H:AssertEqual(missing[2].itemID, 13445, "Superior Defense missing 2")
    H:AssertEqual(missing[2].missing, 2, "Superior Defense deficit is 2")

    -- Unknown character returns error message cleanly
    local _, _, missingCharErr = ns.AltCheck:CheckCharacter("UnknownAlt-Realm", "CheckTest - DPS")
    H:Assert(missingCharErr ~= nil, "Returns error message when character has no cached inventory")
end)
