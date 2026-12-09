local addonName, ns = ...
ns.MainUI = {}
local MainUI = ns.MainUI

local rows = {}

local VIEW_LABELS = {
    MISSING_FIRST = "Sort: Missing First",
    MISSING_ONLY  = "Filter: Missing Only",
    NAME          = "Sort: Name (A-Z)",
}

local frame = ns.UI:CreateMovableFrame("AccountConsumesFrame", 520, 515, "Account Consumables Tracker")
ns.MainControls:Build(frame)

-- Search Filter Bar & Item Count Badge
local searchLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
searchLabel:SetPoint("TOPLEFT", 20, -132)
searchLabel:SetText("Search:")

local searchBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
searchBox:SetSize(155, 22)
searchBox:SetPoint("LEFT", searchLabel, "RIGHT", 10, 0)
searchBox:SetAutoFocus(false)

local clearSearchBtn = ns.UI:CreateButton(frame, 22, 22, "X", function()
    searchBox:SetText("")
    searchBox:ClearFocus()
    MainUI:Refresh()
end)
clearSearchBtn:SetPoint("LEFT", searchBox, "RIGHT", 4, 0)
clearSearchBtn:Hide()

local matsBtn = ns.UI:CreateButton(frame, 80, 22, "Materials", function()
    ns.MaterialsUI:Toggle()
end)
matsBtn:SetPoint("LEFT", clearSearchBtn, "RIGHT", 6, 0)

local buffsBtn = ns.UI:CreateButton(frame, 60, 22, "Buffs", function()
    ns.WorldBuffsUI:Toggle()
end)
buffsBtn:SetPoint("LEFT", matsBtn, "RIGHT", 4, 0)

local altsBtn = ns.UI:CreateButton(frame, 48, 22, "Alts", function()
    if ns.AltCheckUI then
        ns.AltCheckUI:Toggle()
    end
end)
altsBtn:SetPoint("LEFT", buffsBtn, "RIGHT", 4, 0)


local countBadge = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
countBadge:SetPoint("RIGHT", frame, "RIGHT", -22, 0)
countBadge:SetPoint("TOP", searchLabel, "TOP", 0, 0)
countBadge:SetJustifyH("RIGHT")

searchBox:SetScript("OnTextChanged", function(self)
    clearSearchBtn:SetShown(strtrim(self:GetText()) ~= "")
    MainUI:Refresh()
end)
searchBox:SetScript("OnEscapePressed", function(self)
    self:SetText("")
    self:ClearFocus()
end)

-- Bottom Bar Buttons
local eiBtn = ns.UI:CreateButton(frame, 115, 24, "Export / Import", function()
    ns.ExportImport:Open()
end)
eiBtn:SetPoint("BOTTOMLEFT", 18, 14)

local viewBtn = ns.UI:CreateButton(frame, 145, 24, "Sort: Missing First", function()
    ns.DB:CycleViewMode()
    MainUI:Refresh()
end)
viewBtn:SetPoint("BOTTOM", 0, 14)
viewBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine("Sort & Filter View")
    GameTooltip:AddLine("Click to cycle: Missing First -> Missing Only -> Name (A-Z)", 1, 1, 1)
    GameTooltip:Show()
end)
viewBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local reportBtn = ns.ChatReport:CreateButton(frame)
reportBtn:SetPoint("BOTTOMRIGHT", -22, 14)

-- Scroll Area
local _, scrollChild = ns.UI:CreateScrollArea(frame, 15, -162, -35, 44, 460)

local function ResizeRows()
    local rowWidth = math.max(380, frame:GetWidth() - 55)
    local textWidth = math.max(180, rowWidth - 135)
    scrollChild:SetWidth(rowWidth)
    for _, row in ipairs(rows) do
        row:SetWidth(rowWidth)
        row.text:SetWidth(textWidth)
    end
end

ns.UI:MakeResizable(frame, 495, 350, 900, 850, ResizeRows)

local function GetOrCreateRow(index)
    if rows[index] then return rows[index] end

    local rowWidth = math.max(380, frame:GetWidth() - 55)
    local row = CreateFrame("Frame", nil, scrollChild)
    row:SetSize(rowWidth, 28)
    row:EnableMouse(true)

    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.text:SetPoint("LEFT", 5, 0)
    row.text:SetWidth(math.max(180, rowWidth - 135))
    row.text:SetJustifyH("LEFT")

    row.delBtn = ns.UI:CreateButton(row, 22, 22, "X")
    row.delBtn:SetPoint("RIGHT", -2, 0)

    row.plusBtn = ns.UI:CreateButton(row, 20, 22, "+")
    row.plusBtn:SetPoint("RIGHT", row.delBtn, "LEFT", -6, 0)

    row.qtyBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    row.qtyBox:SetSize(38, 20)
    row.qtyBox:SetPoint("RIGHT", row.plusBtn, "LEFT", -4, 0)
    row.qtyBox:SetAutoFocus(false)
    row.qtyBox:SetNumeric(true)
    row.qtyBox:SetJustifyH("CENTER")

    row.minusBtn = ns.UI:CreateButton(row, 20, 22, "-")
    row.minusBtn:SetPoint("RIGHT", row.qtyBox, "LEFT", -4, 0)

    rows[index] = row
    return row
end

local function BuildSortedEntries(items, viewMode, searchQuery)
    local entries = {}
    local totalCount = 0
    local query = string.lower(strtrim(searchQuery or ""))

    for itemID, data in pairs(items) do
        totalCount = totalCount + 1
        local available, breakdown = ns.DB:GetTotalAvailable(itemID)
        local missing = math.max(0, data.needed - available)
        local itemName, itemLink = ns.DB:GetItemInfoSafe(itemID)
        local displayName = itemName or data.name

        local passesView = (viewMode ~= "MISSING_ONLY" or missing > 0)
        local passesSearch = (query == "")
            or (string.find(string.lower(displayName), query, 1, true) ~= nil)
            or (tostring(itemID) == query)

        if passesView and passesSearch then
            table.insert(entries, {
                itemID = itemID,
                data = data,
                available = available,
                breakdown = breakdown,
                missing = missing,
                displayName = displayName,
                itemLink = itemLink or displayName,
            })
        end
    end

    table.sort(entries, function(a, b)
        if viewMode == "MISSING_FIRST" and a.missing ~= b.missing then
            return a.missing > b.missing
        end
        return string.lower(a.displayName) < string.lower(b.displayName)
    end)

    return entries, totalCount
end

function MainUI:Refresh()
    ns.DB:ScanCharacterInventory()
    local items = ns.DB:GetCurrentProfileItems()
    local viewMode = ns.DB:GetViewMode()

    ns.MainControls:UpdateDropdownText()
    viewBtn:SetText(VIEW_LABELS[viewMode] or VIEW_LABELS.MISSING_FIRST)

    for _, row in ipairs(rows) do row:Hide() end

    local entries, totalCount = BuildSortedEntries(items, viewMode, searchBox:GetText())
    local shownCount = #entries

    if shownCount < totalCount then
        countBadge:SetText(string.format("|cffffcc00Showing %d / %d items|r", shownCount, totalCount))
    else
        countBadge:SetText(string.format("|cffaaaaaa%d %s|r", totalCount, totalCount == 1 and "item" or "items"))
    end

    local yOffset = -5
    for index, entry in ipairs(entries) do
        local row = GetOrCreateRow(index)
        row:SetPoint("TOPLEFT", 0, yOffset)

        local itemID = entry.itemID
        local data = entry.data
        local statusColor = (entry.available >= data.needed) and "|cff00ff00" or "|cffff5555"

        row.text:SetText(string.format("%s (%s%d|r avail, %d miss)", entry.itemLink, statusColor, entry.available, entry.missing))
        row.qtyBox:SetText(tostring(data.needed))

        row.minusBtn:SetScript("OnClick", function()
            ns.DB:UpdateItemNeeded(itemID, data.needed - (IsShiftKeyDown() and 5 or 1))
            ns.UI:RefreshAll()
        end)

        row.plusBtn:SetScript("OnClick", function()
            ns.DB:UpdateItemNeeded(itemID, data.needed + (IsShiftKeyDown() and 5 or 1))
            ns.UI:RefreshAll()
        end)

        row.qtyBox:SetScript("OnEnterPressed", function(self)
            local val = tonumber(self:GetText())
            if val and val > 0 then
                ns.DB:UpdateItemNeeded(itemID, val)
                ns.UI:RefreshAll()
            else
                self:SetText(tostring(data.needed))
            end
            self:ClearFocus()
        end)

        row.qtyBox:SetScript("OnEscapePressed", function(self)
            self:SetText(tostring(data.needed))
            self:ClearFocus()
        end)

        ns.UI:AttachItemTooltip(row, itemID, "ANCHOR_RIGHT", function(tooltip)
            tooltip:AddLine(" ")
            tooltip:AddLine("Account Breakdown:", 1, 0.82, 0)
            if #entry.breakdown > 0 then
                for _, line in ipairs(entry.breakdown) do tooltip:AddLine("  " .. line, 1, 1, 1) end
            else
                tooltip:AddLine("  None found on any character", 0.7, 0.7, 0.7)
            end
            tooltip:AddLine(" ")
            tooltip:AddLine("|cffaaaaaaTip: Shift-click +/- to adjust by 5|r")
        end)

        row.delBtn:SetScript("OnClick", function()
            ns.DB:RemoveItem(itemID)
            ns.UI:RefreshAll()
        end)

        row:Show()
        yOffset = yOffset - 30
    end

    ResizeRows()
end

function MainUI:IsShown() return frame:IsShown() end

function MainUI:Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        self:Refresh()
        frame:Show()
    end
end
