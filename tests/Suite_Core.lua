local addonName, ns = ...
local H = ns.TestHelpers

H:Register("Profile Lifecycle (Create, Rename, Duplicate, Reset, Delete)", function()
    local defaultProf = ns.DB:GetDefaultProfileName()
    H:AssertEqual(ns.DB:DeleteProfile(defaultProf), false, "Default profile cannot be deleted")

    ns.DB:CreateProfile("TestRaid_A")
    H:AssertEqual(ns.DB:GetCurrentProfileName(), "TestRaid_A", "Created profile active")

    ns.DB:AddOrUpdateItem(13452, 20)
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[13452].needed, 20, "Item stored in TestRaid_A")

    H:Assert(ns.DB:RenameProfile("TestRaid_A", "TestRaid_Renamed"), "Rename succeeded")
    H:AssertEqual(ns.DB:GetCurrentProfileName(), "TestRaid_Renamed", "Active profile updated after rename")
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[13452].needed, 20, "Items preserved after rename")

    H:Assert(ns.DB:DuplicateProfile("TestRaid_Renamed", "TestRaid_Copy"), "Duplicate succeeded")
    H:AssertEqual(ns.DB:GetCurrentProfileName(), "TestRaid_Copy", "Switched to duplicated profile")
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[13452].needed, 20, "Items cloned to copy")

    ns.DB:ResetProfile("TestRaid_Copy")
    H:AssertEqual(next(ns.DB:GetCurrentProfileItems()), nil, "Reset wiped all items")

    H:Assert(ns.DB:DeleteProfile("TestRaid_Copy"), "Delete copy succeeded")
    H:AssertEqual(ns.DB:GetCurrentProfileName(), defaultProf, "Reverted to Default after delete")
end)

H:Register("Item Resolution & Quantity Mutations", function()
    ns.DB:CreateProfile("TestItems")
    H:AssertEqual(ns.DB:ResolveItemID("13445"), 13445, "Numeric string ID")
    H:AssertEqual(ns.DB:ResolveItemID("item:13452:0:0:0"), 13452, "Raw item string")
    H:AssertEqual(
        ns.DB:ResolveItemID("|cffffffff|Hitem:3825::::::::60:::::::|h[Elixir of Fortitude]|h|r"),
        3825, "Full colored item link"
    )

    ns.DB:AddOrUpdateItem(13445, 10)
    ns.DB:UpdateItemNeeded(13445, 15)
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[13445].needed, 15, "Updated quantity")

    ns.DB:UpdateItemNeeded(13445, -5)
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[13445].needed, 1, "Clamped minimum quantity to 1")

    ns.DB:RemoveItem(13445)
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[13445], nil, "Removed item")
end)

H:Register("Cross-Character Inventory Pooling & Missing Math", function()
    ns.DB:CreateProfile("TestPool")
    ns.DB:AddOrUpdateItem(13452, 25)
    ns.DB:AddOrUpdateItem(13445, 10)

    AccountConsumesDB.inventory = {
        ["Main-Realm"] = { [13452] = 12, [13445] = 10 },
        ["BankAlt-Realm"] = { [13452] = 8 },
    }

    local totalMongoose, breakdown = ns.DB:GetTotalAvailable(13452)
    H:AssertEqual(totalMongoose, 20, "Pooled Mongoose count across 2 chars")
    H:AssertEqual(#breakdown, 2, "Breakdown lists 2 characters")

    local items = ns.DB:GetCurrentProfileItems()
    H:AssertEqual(items[13452].needed - ns.DB:GetTotalAvailable(13452), 5, "Missing Mongoose calculation")
    H:AssertEqual(items[13445].needed - ns.DB:GetTotalAvailable(13445), 0, "Stocked Defense calculation")
end)

H:Register("AC1 Share String Export & Import Round-Trip", function()
    ns.DB:CreateProfile("TestShare")
    ns.DB:AddOrUpdateItem(13452, 18)
    ns.DB:AddOrUpdateItem(3825, 6)

    local exported = ns.ExportImport:SerializeCurrentProfile()
    H:Assert(string.match(exported, "^AC1:TestShare|") ~= nil, "Has AC1 header")

    ns.DB:ResetProfile("TestShare")
    H:AssertEqual(next(ns.DB:GetCurrentProfileItems()), nil, "Cleared before import")

    H:Assert(ns.ExportImport:Import(exported), "Import returned true")
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[13452].needed, 18, "Restored item 13452")
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[3825].needed, 6, "Restored item 3825")
end)

H:Register("CSV Export & Multi-Format Import (Quoted Commas)", function()
    ns.DB:CreateProfile("TestCSV")
    ns.DB:AddOrUpdateItem(13452, 14)

    local csvOut = ns.ExportImport:SerializeToCSV()
    H:Assert(string.find(csvOut, "Profile,ItemID,ItemName,Needed,Available,Missing", 1, true) ~= nil, "CSV header present")

    local mixedCSV = table.concat({
        'Profile,ItemID,ItemName,Needed,Available,Missing',
        '"ImportedCSVRaid",13452,"Elixir, of the Mongoose",22,0,22',
        '3825,"Elixir of Fortitude",9',
        '13445,4'
    }, "\n")

    H:Assert(ns.ExportImport:Import(mixedCSV), "CSV Import succeeded")
    H:AssertEqual(ns.DB:GetCurrentProfileName(), "ImportedCSVRaid", "Detected profile from CSV")
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[13452].needed, 22, "Parsed quoted comma row")
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[3825].needed, 9, "Parsed 3-column row")
    H:AssertEqual(ns.DB:GetCurrentProfileItems()[13445].needed, 4, "Parsed 2-column row")
end)
