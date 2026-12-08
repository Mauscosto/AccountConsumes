local addonName, ns = ...
local H = ns.TestHelpers

H:Register("Materials: Built-In Recipe Aggregation & Pooling", function()
    ns.DB:CreateProfile("TestMats_Builtin")
    -- Elixir of the Mongoose (13452): 2x Mountain Silversage (13465), 2x Sorrowmoss (13466), 1x Crystal Vial (8925)
    -- Elixir of Fortitude (3825): 1x Stranglekelp (3820), 1x Goldthorn (3821), 1x Leaded Vial (3372)
    ns.DB:AddOrUpdateItem(13452, 5)
    ns.DB:AddOrUpdateItem(3825, 4)

    AccountConsumesDB.inventory = {
        ["Main-Realm"] = {
            [13465] = 4, -- 4 Mountain Silversage on Main
            [8925]  = 5, -- All 5 Crystal Vials stocked
        },
        ["HerbAlt-Realm"] = {
            [13465] = 3, -- 3 Mountain Silversage on Alt (total = 7, need = 10 -> missing 3)
        },
    }

    local fullMats = ns.DB:GetRawMaterialsSummary(false)
    local byID = {}
    for _, entry in ipairs(fullMats) do
        byID[entry.itemID] = entry
    end

    H:Assert(byID[13465] ~= nil, "Mountain Silversage present in summary")
    H:AssertEqual(byID[13465].needed, 10, "Mountain Silversage needed (5 * 2)")
    H:AssertEqual(byID[13465].available, 7, "Mountain Silversage pooled across 2 chars")
    H:AssertEqual(byID[13465].missing, 3, "Mountain Silversage missing")
    H:AssertEqual(#byID[13465].breakdown, 2, "Breakdown lists 2 characters")

    H:AssertEqual(byID[8925].needed, 5, "Crystal Vial needed")
    H:AssertEqual(byID[8925].missing, 0, "Crystal Vial fully stocked")

    H:AssertEqual(byID[3820].needed, 4, "Stranglekelp needed for Fortitude")
    H:AssertEqual(byID[3820].missing, 4, "Stranglekelp missing")
end)

H:Register("Materials: Missing-Only Consumables Filter", function()
    ns.DB:CreateProfile("TestMats_MissingOnly")
    ns.DB:AddOrUpdateItem(13452, 10) -- Need 10 Mongoose

    -- Already have 6 crafted Mongoose across account -> only need to craft 4 more
    AccountConsumesDB.inventory = {
        ["Main-Realm"] = {
            [13452] = 6,
            [13465] = 2, -- Have 2 Mountain Silversage
        },
    }

    local missingOnlyMats = ns.DB:GetRawMaterialsSummary(true)
    local byID = {}
    for _, entry in ipairs(missingOnlyMats) do
        byID[entry.itemID] = entry
    end

    -- 4 missing Mongoose * 2 Silversage = 8 needed; 2 available -> 6 missing
    H:AssertEqual(byID[13465].needed, 8, "Silversage needed for 4 missing Mongoose")
    H:AssertEqual(byID[13465].available, 2, "Silversage available")
    H:AssertEqual(byID[13465].missing, 6, "Silversage missing")

    -- If all 10 Mongoose are already crafted, missing-only materials list should be empty
    AccountConsumesDB.inventory["Main-Realm"][13452] = 10
    local emptyMats = ns.DB:GetRawMaterialsSummary(true)
    H:AssertEqual(#emptyMats, 0, "No raw materials needed when consumables are fully stocked")
end)

H:Register("Materials: Custom Recipes, Yield Batching & Overrides", function()
    ns.DB:CreateProfile("TestMats_Custom")
    AccountConsumesDB.inventory = {}

    -- Register custom recipe for item 99001 with yield = 3 (requires 2x herb 99010 per batch)
    ns.Recipes:RegisterCustomRecipe(99001, 3, {
        { itemID = 99010, qty = 2, name = "Test Herb" },
    })
    H:Assert(ns.Recipes:HasCustomRecipe(99001), "Custom recipe registered")

    -- Need 7 of item 99001 -> ceil(7 / 3) = 3 craft batches -> 3 * 2 = 6 Test Herb needed
    ns.DB:AddOrUpdateItem(99001, 7)
    local mats = ns.DB:GetRawMaterialsSummary(false)
    H:AssertEqual(#mats, 1, "Single custom reagent returned")
    H:AssertEqual(mats[1].itemID, 99010, "Custom reagent ID matches")
    H:AssertEqual(mats[1].needed, 6, "Batch yield rounding (ceil(7/3) * 2 = 6)")

    -- Test overriding a built-in recipe (13452) and deleting override to restore built-in
    ns.Recipes:RegisterCustomRecipe(13452, 1, {
        { itemID = 99010, qty = 1, name = "Test Herb" },
    })
    H:AssertEqual(#ns.Recipes:GetRecipe(13452).mats, 1, "Custom override replaced built-in recipe")

    ns.Recipes:DeleteCustomRecipe(13452)
    H:AssertEqual(ns.Recipes:HasCustomRecipe(13452), false, "Custom override deleted")
    H:AssertEqual(#ns.Recipes:GetRecipe(13452).mats, 3, "Built-in Mongoose recipe restored (3 mats)")
end)
