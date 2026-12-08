local addonName, ns = ...
ns.RaidTemplates = {}
local Templates = ns.RaidTemplates

local CATEGORIES = {}

function Templates:RegisterCategory(categoryName, lists)
    table.insert(CATEGORIES, {
        category = categoryName,
        lists = lists
    })
end

function Templates:GetCategories()
    return CATEGORIES
end

local function ApplyTemplateBuffs(templateEntry, mergeMode)
    if not ns.WorldBuffs then return end

    local cfg = ns.WorldBuffs:GetProfileBuffConfig()
    if not mergeMode then
        wipe(cfg)
    end

    if templateEntry.mandatoryBuffs then
        for _, buffKey in ipairs(templateEntry.mandatoryBuffs) do
            cfg[buffKey] = "MANDATORY"
        end
    end

    if templateEntry.optionalBuffs then
        for _, buffKey in ipairs(templateEntry.optionalBuffs) do
            if not (mergeMode and cfg[buffKey] == "MANDATORY") then
                cfg[buffKey] = "OPTIONAL"
            end
        end
    end

    -- Backward compatibility if a template uses flat `buffs = { ... }`
    if templateEntry.buffs then
        for _, buffKey in ipairs(templateEntry.buffs) do
            cfg[buffKey] = "MANDATORY"
        end
    end
end


-- Creates (or overwrites) a dedicated profile from the chosen template
function Templates:ApplyAsNewProfile(templateEntry)
    ns.DB:ReplaceProfileItems(templateEntry.name, templateEntry.items)
    ApplyTemplateBuffs(templateEntry, false)
    ns.DB:ScanCharacterInventory()

    local buffCount = templateEntry.buffs and #templateEntry.buffs or 0
    if buffCount > 0 then
        ns.UI:Print(string.format("Loaded raid template '|cffffffff%s|r' (%d items, %d world buffs).",
            templateEntry.name, #templateEntry.items, buffCount), "00ff00")
    else
        ns.UI:Print(string.format("Loaded raid template '|cffffffff%s|r' (%d items).",
            templateEntry.name, #templateEntry.items), "00ff00")
    end

    ns.UI:RefreshAll()
end

-- Merges template items & buffs into the currently active profile
function Templates:MergeIntoCurrentProfile(templateEntry)
    local currentItems = ns.DB:GetCurrentProfileItems()
    for _, entry in ipairs(templateEntry.items) do
        local existing = currentItems[entry.itemID]
        local targetQty = existing and math.max(existing.needed, entry.needed) or entry.needed
        ns.DB:AddOrUpdateItem(entry.itemID, targetQty)
    end
    ApplyTemplateBuffs(templateEntry, true)
    ns.DB:ScanCharacterInventory()

    ns.UI:Print(string.format("Merged '|cffffffff%s|r' into '|cffffffff%s|r'.",
        templateEntry.name, ns.DB:GetCurrentProfileName()), "00ff00")
    ns.UI:RefreshAll()
end
