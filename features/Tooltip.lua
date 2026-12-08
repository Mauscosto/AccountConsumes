local addonName, ns = ...
ns.Tooltip = {}
local TooltipMod = ns.Tooltip

local function OnTooltipSetItem(tooltip)
    if not AccountConsumesDB then return end

    local _, itemLink = tooltip:GetItem()
    if not itemLink then return end

    local itemID = tonumber(string.match(itemLink, "item:(%d+)"))
    if not itemID then return end

    local items = ns.DB:GetCurrentProfileItems()
    local tracked = items and items[itemID]
    if not tracked then return end

    local available, breakdown = ns.DB:GetTotalAvailable(itemID)
    local missing = math.max(0, tracked.needed - available)
    local profName = ns.DB:GetCurrentProfileName()
    local color = (available >= tracked.needed) and "|cff00ff00" or "|cffff5555"

    tooltip:AddLine(" ")
    tooltip:AddDoubleLine(
        string.format("|cffffcc00AccountConsumes (%s):|r", profName),
        string.format("%s%d / %d|r (Need: %d)", color, available, tracked.needed, missing)
    )

    if #breakdown > 0 then
        for _, line in ipairs(breakdown) do
            tooltip:AddLine("  " .. line, 0.85, 0.85, 0.85)
        end
    end

    tooltip:Show()
end

GameTooltip:HookScript("OnTooltipSetItem", OnTooltipSetItem)
if ItemRefTooltip then
    ItemRefTooltip:HookScript("OnTooltipSetItem", OnTooltipSetItem)
end
