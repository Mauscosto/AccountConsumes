local addonName, ns = ...
local isCLI = (type(ns) ~= "table")

if isCLI then
    local dofileFn = _G["dofile"]
    local loadfileFn = _G["loadfile"]
    local testDir = string.match(arg and arg[0] or "", "^(.*[/\\])") or ""
    local addonDir = (testDir == "") and "../" or string.gsub(testDir, "tests[/\\]$", "")

    local Mocks = dofileFn(testDir .. "WoWMocks.lua")
    addonName = "AccountConsumes"
    ns = Mocks:Bootstrap(addonDir)

    local suiteFiles = {
        "TestHelpers.lua",
        "Suite_Core.lua",
        "Suite_Materials.lua",
        "Suite_ChatReport.lua",
        "Suite_WorldBuffs.lua",
        "Suite_AltCheck.lua",
    }
    for _, file in ipairs(suiteFiles) do
        local chunk, err = loadfileFn(testDir .. file)
        if not chunk then error("CLI failed to load " .. file .. ": " .. tostring(err)) end
        chunk(addonName, ns)
    end
end

ns.Tests = {}
local Tests = ns.Tests

function Tests:RunAll()
    local H = ns.TestHelpers
    local backupDB = H:DeepCopy(AccountConsumesDB)
    local suites = H.RegisteredSuites
    local passed, failed = 0, 0

    ns.UI:Print("Running " .. #suites .. " test suites...", "00ccff")

    for _, test in ipairs(suites) do
        local ok, err = pcall(test.fn)
        if ok then
            passed = passed + 1
            if isCLI then
                _G["io"].write("\27[32m  [PASS]\27[0m " .. test.name .. "\n")
            else
                print("  |cff00ff00[PASS]|r " .. test.name)
            end
        else
            failed = failed + 1
            if isCLI then
                _G["io"].write("\27[31m  [FAIL]\27[0m " .. test.name .. " -> " .. tostring(err) .. "\n")
            else
                print("  |cffff5555[FAIL]|r " .. test.name .. " -> " .. tostring(err))
            end
        end
    end

    AccountConsumesDB = backupDB
    if not isCLI then
        ns.DB:ScanCharacterInventory()
        ns.UI:RefreshAll()
    end

    local summaryColor = (failed == 0) and "00ff00" or "ff5555"
    ns.UI:Print(string.format("Tests complete: %d passed, %d failed.", passed, failed), summaryColor)
    return failed == 0
end

if isCLI then
    local success = Tests:RunAll()
    if _G["os"] and _G["os"].exit then
        _G["os"].exit(success and 0 or 1)
    end
end
