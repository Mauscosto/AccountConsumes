local addonName, ns = ...
ns.AltCheck = {}
local AltCheck = ns.AltCheck

-- Returns sorted list of all characters stored in AccountConsumesDB.inventory
function AltCheck:GetTrackedCharacters()
    local chars = {}
    if not AccountConsumesDB or not AccountConsumesDB.inventory then
        return chars
    end
    for charKey in pairs(AccountConsumesDB.inventory) do
        table.insert(chars, charKey)
    end
    table.sort(chars)
    return chars
end

-- Returns an array of selectable targets: both Custom Profiles and Raid Templates
function AltCheck:GetAvailableLists()
    local options = {}

    if AccountConsumesDB and AccountConsumesDB.profiles then
        local profNames = {}
        for profName in pairs(AccountConsumesDB.profiles) do
            table.insert(profNames, profName)
        end
        table.sort(profNames)

        for _, profName in ipairs(profNames) do
            table.insert(options, {
                id = "PROFILE:" .. profName,
                label = "[List] " .. profName,
                kind = "PROFILE",
                key = profName,
            })
        end
    end

    if ns.RaidTemplates then
        for catIdx, cat in ipairs(ns.RaidTemplates:GetCategories()) do
            for listIdx, tpl in ipairs(cat.lists) do
                table.insert(options, {
                    id = string.format("TEMPLATE:%d:%d", catIdx, listIdx),
                    label = "[Raid] " .. tpl.name,
                    kind = "TEMPLATE",
                    template = tpl,
                })
            end
        end
    end

    return options
end

-- Resolves a list descriptor ("PROFILE:<name>" or "TEMPLATE:<catIdx>:<listIdx>") into { [itemID] = { name, needed } }
local function ResolveTargetItems(targetSpec)
    local resolved = {}
    if not targetSpec then return resolved end

    if type(targetSpec) == "table" and targetSpec.items then
        for _, entry in ipairs(targetSpec.items) do
            resolved[entry.itemID] = {
                name = ns.DB:GetItemInfoSafe(entry.itemID) or ("Item #" .. entry.itemID),
                needed = entry.needed,
            }
        end
        return resolved
    end

    if type(targetSpec) == "string" then
        local profName = string.match(targetSpec, "^PROFILE:(.+)$")
        if profName and AccountConsumesDB and AccountConsumesDB.profiles[profName] then
            for itemID, data in pairs(AccountConsumesDB.profiles[profName]) do
                resolved[itemID] = {
                    name = ns.DB:GetItemInfoSafe(itemID) or data.name,
                    needed = data.needed,
                }
            end
            return resolved
        end

        local catStr, listStr = string.match(targetSpec, "^TEMPLATE:(%d+):(%d+)$")
        if catStr and listStr and ns.RaidTemplates then
            local cat = ns.RaidTemplates:GetCategories()[tonumber(catStr)]
            local tpl = cat and cat.lists[tonumber(listStr)]
            if tpl then
                for _, entry in ipairs(tpl.items) do
                    resolved[entry.itemID] = {
                        name = ns.DB:GetItemInfoSafe(entry.itemID) or ("Item #" .. entry.itemID),
                        needed = entry.needed,
                    }
                end
            end
            return resolved
        end

        -- Allow direct profile name or exact raid template name lookup
        if AccountConsumesDB and AccountConsumesDB.profiles[targetSpec] then
            return ResolveTargetItems("PROFILE:" .. targetSpec)
        end
        if ns.RaidTemplates then
            for _, cat in ipairs(ns.RaidTemplates:GetCategories()) do
                for _, tpl in ipairs(cat.lists) do
                    if string.lower(tpl.name) == string.lower(targetSpec) then
                        return ResolveTargetItems(tpl)
                    end
                end
            end
        end
    end

    return resolved
end

-- Checks a specific character's cached bags & bank against a raid template or custom profile.
-- Returns: missingList (sorted), fullReport (all items), errorMsg (if character not found)
function AltCheck:CheckCharacter(charKey, targetSpec)
    if not AccountConsumesDB or not AccountConsumesDB.inventory then
        return {}, {}, "Database not initialized."
    end

    local charInv = AccountConsumesDB.inventory[charKey]
    if not charInv then
        return {}, {}, string.format("No cached inventory found for '%s'. Log into that character first.", tostring(charKey))
    end

    local requiredItems = ResolveTargetItems(targetSpec)
    local missingList = {}
    local fullReport = {}

    for itemID, data in pairs(requiredItems) do
        local have = charInv[itemID] or 0
        local missing = math.max(0, data.needed - have)
        local entry = {
            itemID = itemID,
            name = data.name,
            needed = data.needed,
            available = have,
            missing = missing,
        }
        table.insert(fullReport, entry)
        if missing > 0 then
            table.insert(missingList, entry)
        end
    end

    local sortFn = function(a, b)
        if a.missing ~= b.missing then
            return a.missing > b.missing
        end
        return string.lower(a.name) < string.lower(b.name)
    end

    table.sort(missingList, sortFn)
    table.sort(fullReport, sortFn)

    return missingList, fullReport, nil
end
