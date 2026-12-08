local addonName, ns = ...
local DB = ns.DB

function DB:ResolveItemID(input)
    local itemID = tonumber(input) or tonumber(string.match(input, "item:(%d+)"))
    if not itemID then
        local _, link = self:GetItemInfoSafe(input)
        if link then
            itemID = tonumber(string.match(link, "item:(%d+)"))
        end
    end
    return itemID
end

function DB:AddOrUpdateItem(itemID, needed)
    local items = self:GetCurrentProfileItems()
    items[itemID] = {
        name = self:GetItemInfoSafe(itemID) or ("Item #" .. itemID),
        needed = math.max(1, math.floor(needed))
    }
end

function DB:UpdateItemNeeded(itemID, newNeeded)
    local items = self:GetCurrentProfileItems()
    if items[itemID] then
        items[itemID].needed = math.max(1, math.floor(newNeeded))
    end
end

function DB:RemoveItem(itemID)
    local items = self:GetCurrentProfileItems()
    items[itemID] = nil
end

function DB:ReplaceProfileItems(profName, entries)
    if profName then
        self:CreateProfile(profName)
    end
    local targetItems = self:GetCurrentProfileItems()
    wipe(targetItems)

    for _, entry in ipairs(entries) do
        targetItems[entry.itemID] = {
            name = self:GetItemInfoSafe(entry.itemID) or ("Item #" .. entry.itemID),
            needed = math.max(1, math.floor(entry.needed))
        }
    end
    return #entries, self:GetCurrentProfileName()
end

function DB:ScanCharacterInventory()
    if not AccountConsumesDB then return end
    local charKey = self:GetCharKey()
    AccountConsumesDB.inventory[charKey] = {}

    local allTrackedIDs = {}
    for _, items in pairs(AccountConsumesDB.profiles) do
        for itemID in pairs(items) do
            allTrackedIDs[itemID] = true
            if ns.Recipes then
                local recipe = ns.Recipes:GetRecipe(itemID)
                if recipe then
                    for _, mat in ipairs(recipe.mats) do
                        allTrackedIDs[mat.itemID] = true
                    end
                end
            end
        end
    end

    for itemID in pairs(allTrackedIDs) do
        local count = self:GetItemCountSafe(itemID, true)
        if count > 0 then
            AccountConsumesDB.inventory[charKey][itemID] = count
        end
    end
end

function DB:GetTotalAvailable(itemID)
    local total = 0
    local breakdown = {}
    for charKey, inv in pairs(AccountConsumesDB.inventory) do
        local count = inv[itemID] or 0
        if count > 0 then
            total = total + count
            table.insert(breakdown, charKey .. ": " .. count)
        end
    end
    return total, breakdown
end

function DB:GetMissingItems()
    self:ScanCharacterInventory()
    local items = self:GetCurrentProfileItems()
    local missingList = {}

    for itemID, data in pairs(items) do
        local available = self:GetTotalAvailable(itemID)
        local missing = data.needed - available
        if missing > 0 then
            table.insert(missingList, {
                itemID = itemID,
                name = data.name,
                needed = data.needed,
                available = available,
                missing = missing
            })
        end
    end
    return missingList
end

function DB:GetRawMaterialsSummary(onlyForMissingConsumables)
    local items = self:GetCurrentProfileItems()
    local aggregated = {}

    for itemID, data in pairs(items) do
        local recipe = ns.Recipes and ns.Recipes:GetRecipe(itemID)
        if recipe then
            local availableConsume = self:GetTotalAvailable(itemID)
            local targetCrafts = onlyForMissingConsumables
                and math.max(0, data.needed - availableConsume)
                or data.needed

            if targetCrafts > 0 then
                local craftBatches = math.ceil(targetCrafts / (recipe.yield or 1))
                for _, mat in ipairs(recipe.mats) do
                    local reqQty = mat.qty * craftBatches
                    if not aggregated[mat.itemID] then
                        aggregated[mat.itemID] = {
                            itemID = mat.itemID,
                            name = self:GetItemInfoSafe(mat.itemID) or mat.name,
                            needed = 0,
                            usedIn = {}
                        }
                    end
                    aggregated[mat.itemID].needed = aggregated[mat.itemID].needed + reqQty
                    table.insert(aggregated[mat.itemID].usedIn, string.format("%s (%dx)", data.name, reqQty))
                end
            end
        end
    end

    local list = {}
    for _, info in pairs(aggregated) do
        local available, breakdown = self:GetTotalAvailable(info.itemID)
        info.available = available
        info.breakdown = breakdown
        info.missing = math.max(0, info.needed - available)
        table.insert(list, info)
    end

    table.sort(list, function(a, b)
        if a.missing ~= b.missing then return a.missing > b.missing end
        return string.lower(a.name) < string.lower(b.name)
    end)

    return list
end
