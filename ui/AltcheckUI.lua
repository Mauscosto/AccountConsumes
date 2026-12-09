local addonName, ns = ...
ns.AltCheckUI = {}
local AltCheckUI = ns.AltCheckUI

local selectedChar = nil
local selectedListID = nil
local onlyMissing = true
local altRows = {}

local altFrame = ns.UI:CreateMovableFrame(
    "AccountConsumesAltCheckFrame", 460, 420, "Character / Alt Consumables Check",
    "CENTER", UIParent, "CENTER", 0, 0
)

-- Character Dropdown
local charLabel = altFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
charLabel:SetPoint("TOPLEFT", 18, -32)
charLabel:SetText("Character (Bags + Bank):")

local charDropdown = CreateFrame("Frame", "AccountConsumesAltCharDropdown", altFrame, "UIDropDownMenuTemplate")
charDropdown:SetPoint("TOPLEFT", 4, -45)
UIDropDownMenu_SetWidth(charDropdown, 175)

-- Target List / Raid Template Dropdown
local listLabel = altFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
listLabel:SetPoint("TOPLEFT", 220, -32)
listLabel:SetText("Raid Template or Custom List:")

local listDropdown = CreateFrame("Frame", "AccountConsumesAltListDropdown", altFrame, "UIDropDownMenuTemplate")
listDropdown:SetPoint("TOPLEFT", 206, -45)
UIDropDownMenu_SetWidth(listDropdown, 205)

-- Filter Toggle Button
local filterBtn = ns.UI:CreateButton(altFrame, 155, 22, "Show: Missing Only", function(self)
    onlyMissing = not onlyMissing
    self:SetText(onlyMissing and "Show: Missing Only" or "Show: Full Checklist")
    AltCheckUI:Refresh()
end)
filterBtn:SetPoint("TOPLEFT", 18, -82)

local summaryText = altFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
summaryText:SetPoint("RIGHT", altFrame, "RIGHT", -20, 0)
summaryText:SetPoint("TOP", filterBtn, "TOP", 0, -5)
summaryText:SetJustifyH("RIGHT")

local _, altChild = ns.UI:CreateScrollArea(altFrame, 15, -112, -33, 18, 405)

local function ResizeRows()
    local rowWidth = math.max(350, altFrame:GetWidth() - 50)
    altChild:SetWidth(rowWidth)
    for _, row in ipairs(altRows) do
        row:SetWidth(rowWidth)
        row.text:SetWidth(rowWidth - 10)
    end
end

ns.UI:MakeResizable(altFrame, 440, 300, 800, 750, ResizeRows)

local function GetOrCreateRow(index)
    if altRows[index] then return altRows[index] end

    local rowWidth = math.max(350, altFrame:GetWidth() - 50)
    local row = CreateFrame("Frame", nil, altChild)
    row:SetSize(rowWidth, 26)
    row:EnableMouse(true)

    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", 4, 0)
    row.text:SetWidth(rowWidth - 10)
    row.text:SetJustifyH("LEFT")

    altRows[index] = row
    return row
end

local function InitDropdowns()
    local chars = ns.AltCheck:GetTrackedCharacters()
    if not selectedChar or not AccountConsumesDB.inventory[selectedChar] then
        -- Default to an alt if one exists, otherwise current character
        local current = ns.DB:GetCharKey()
        selectedChar = chars[1]
        for _, c in ipairs(chars) do
            if c ~= current then
                selectedChar = c
                break
            end
        end
    end

    local lists = ns.AltCheck:GetAvailableLists()
    if not selectedListID and #lists > 0 then
        selectedListID = lists[1].id
    end

    UIDropDownMenu_Initialize(charDropdown, function(_, level)
        for _, cKey in ipairs(ns.AltCheck:GetTrackedCharacters()) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = cKey
            info.checked = (cKey == selectedChar)
            info.func = function()
                selectedChar = cKey
                UIDropDownMenu_SetText(charDropdown, cKey)
                AltCheckUI:Refresh()
            end
            UIDropDownMenu_AddButton(info, level or 1)
        end
    end)

    UIDropDownMenu_Initialize(listDropdown, function(_, level)
        for _, opt in ipairs(ns.AltCheck:GetAvailableLists()) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = opt.label
            info.checked = (opt.id == selectedListID)
            info.func = function()
                selectedListID = opt.id
                UIDropDownMenu_SetText(listDropdown, opt.label)
                AltCheckUI:Refresh()
            end
            UIDropDownMenu_AddButton(info, level or 1)
        end
    end)

    UIDropDownMenu_SetText(charDropdown, selectedChar or "Select Character")
    for _, opt in ipairs(lists) do
        if opt.id == selectedListID then
            UIDropDownMenu_SetText(listDropdown, opt.label)
            break
        end
    end
end

function AltCheckUI:Refresh()
    ns.DB:ScanCharacterInventory()
    InitDropdowns()

    for _, row in ipairs(altRows) do row:Hide() end

    if not selectedChar or not selectedListID then
        summaryText:SetText("")
        return
    end

    local missingList, fullReport, err = ns.AltCheck:CheckCharacter(selectedChar, selectedListID)
    if err then
        summaryText:SetText("|cffff5555" .. err .. "|r")
        return
    end

    local displayList = onlyMissing and missingList or fullReport
    summaryText:SetText(string.format("|cffffcc00Missing: %d / %d items|r", #missingList, #fullReport))

    if #displayList == 0 then
        local row = GetOrCreateRow(1)
        row:SetPoint("TOPLEFT", 0, -5)
        row.text:SetText(string.format("|cff00ff00%s has all required consumables stocked!|r", selectedChar))
        row:SetScript("OnEnter", nil)
        row:Show()
        ResizeRows()
        return
    end

    local yOffset = -5
    for index, entry in ipairs(displayList) do
        local row = GetOrCreateRow(index)
        row:SetPoint("TOPLEFT", 0, yOffset)

        local _, itemLink = ns.DB:GetItemInfoSafe(entry.itemID)
        local displayName = itemLink or entry.name
        local statusColor = (entry.missing == 0) and "|cff00ff00" or "|cffff5555"

        row.text:SetText(string.format("%s — %s%d / %d|r (Missing: %d)",
            displayName, statusColor, entry.available, entry.needed, entry.missing))

        ns.UI:AttachItemTooltip(row, entry.itemID, "ANCHOR_RIGHT", function(tooltip)
            local totalAccount, breakdown = ns.DB:GetTotalAvailable(entry.itemID)
            tooltip:AddLine(" ")
            tooltip:AddLine(string.format("Account Total Available: %d", totalAccount), 1, 0.82, 0)
            for _, line in ipairs(breakdown) do
                tooltip:AddLine("  " .. line, 1, 1, 1)
            end
        end)

        row:Show()
        yOffset = yOffset - 26
    end

    ResizeRows()
end

function AltCheckUI:IsShown() return altFrame:IsShown() end
function AltCheckUI:Show() self:Refresh(); altFrame:Show() end
function AltCheckUI:Hide() altFrame:Hide() end
function AltCheckUI:Toggle() if altFrame:IsShown() then self:Hide() else self:Show() end end
