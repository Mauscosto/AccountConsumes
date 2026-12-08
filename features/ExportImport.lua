local addonName, ns = ...
ns.ExportImport = ns.ExportImport or {}
local EI = ns.ExportImport

local eiFrame = ns.UI:CreateMovableFrame(
    "AccountConsumesEIFrame", 450, 275, "Export / Import Consumables List"
)
eiFrame:SetFrameStrata("DIALOG")

local infoText = eiFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
infoText:SetPoint("TOPLEFT", 18, -32)
infoText:SetWidth(410)
infoText:SetJustifyH("LEFT")
infoText:SetText("Copy to share/export, or paste an AC1 string or CSV rows and click Import:")

local _, scrollChild = ns.UI:CreateScrollArea(eiFrame, 18, -62, -36, 45, 385)
local editBox = CreateFrame("EditBox", nil, scrollChild)
editBox:SetMultiLine(true)
editBox:SetFontObject("ChatFontNormal")
editBox:SetWidth(385)
editBox:SetAutoFocus(false)
editBox:SetScript("OnEscapePressed", function() eiFrame:Hide() end)
scrollChild:GetParent():SetScrollChild(editBox)
ns.UI:MakeResizable(eiFrame, 410, 220, 800, 700, function(width)
    local innerW = math.max(320, width - 65)
    infoText:SetWidth(math.max(340, width - 40))
    editBox:SetWidth(innerW)
end)

local function SetBoxTextAndSelect(text)
    editBox:SetText(text)
    editBox:SetFocus()
    editBox:HighlightText()
end

local importBtn = ns.UI:CreateButton(eiFrame, 95, 24, "Import", function()
    if EI:Import(editBox:GetText()) then eiFrame:Hide() end
end)
importBtn:SetPoint("BOTTOMLEFT", 18, 12)

local shareBtn = ns.UI:CreateButton(eiFrame, 100, 24, "Share String", function()
    SetBoxTextAndSelect(EI:SerializeCurrentProfile())
end)
shareBtn:SetPoint("LEFT", importBtn, "RIGHT", 6, 0)

local csvBtn = ns.UI:CreateButton(eiFrame, 95, 24, "Export CSV", function()
    SetBoxTextAndSelect(EI:SerializeToCSV())
end)
csvBtn:SetPoint("LEFT", shareBtn, "RIGHT", 6, 0)

local closeBtn = ns.UI:CreateButton(eiFrame, 75, 24, "Close", function()
    eiFrame:Hide()
end)
closeBtn:SetPoint("BOTTOMRIGHT", -18, 12)

function EI:SerializeCurrentProfile()
    local profName = ns.DB:GetCurrentProfileName()
    local items = ns.DB:GetCurrentProfileItems()
    local parts = {}

    for itemID, data in pairs(items) do
        table.insert(parts, tostring(itemID) .. "=" .. tostring(data.needed))
    end

    local safeName = string.gsub(profName, "[|:]", "-")
    return "AC1:" .. safeName .. "|" .. table.concat(parts, ",")
end

if not EI.SerializeToCSV then
    function EI:SerializeToCSV()
        ns.DB:ScanCharacterInventory()
        local profName = ns.DB:GetCurrentProfileName()
        local items = ns.DB:GetCurrentProfileItems()
        local lines = { "Profile,ItemID,ItemName,Needed,Available,Missing" }

        for itemID, data in pairs(items) do
            local available = ns.DB:GetTotalAvailable(itemID)
            local missing = math.max(0, data.needed - available)
            local itemName = GetItemInfo(itemID) or data.name

            local safeProf = '"' .. string.gsub(profName, '"', '""') .. '"'
            local safeItem = '"' .. string.gsub(itemName, '"', '""') .. '"'
            table.insert(lines, string.format("%s,%d,%s,%d,%d,%d",
                safeProf, itemID, safeItem, data.needed, available, missing))
        end

        return table.concat(lines, "\n")
    end
end

local function ParseCSVLine(line)
    local fields = {}
    local pos, len = 1, #line

    while pos <= len do
        if string.sub(line, pos, pos) == '"' then
            local value = ""
            pos = pos + 1
            while pos <= len do
                local c = string.sub(line, pos, pos)
                if c == '"' then
                    if string.sub(line, pos + 1, pos + 1) == '"' then
                        value = value .. '"'
                        pos = pos + 2
                    else
                        pos = pos + 1
                        break
                    end
                else
                    value = value .. c
                    pos = pos + 1
                end
            end
            table.insert(fields, strtrim(value))
            if string.sub(line, pos, pos) == "," then pos = pos + 1 end
        else
            local nextComma = string.find(line, ",", pos, true)
            if nextComma then
                table.insert(fields, strtrim(string.sub(line, pos, nextComma - 1)))
                pos = nextComma + 1
            else
                table.insert(fields, strtrim(string.sub(line, pos)))
                break
            end
        end
    end
    return fields
end

function EI:ImportCSV(rawText)
    local parsedRows = {}
    local detectedProfile = nil

    for line in string.gmatch(rawText, "[^\r\n]+") do
        line = strtrim(line)
        if line ~= "" then
            local cols = ParseCSVLine(line)
            local itemID, needed, rowProfile

            if tonumber(cols[2]) and tonumber(cols[4]) then
                rowProfile = (cols[1] ~= "") and cols[1] or nil
                itemID, needed = tonumber(cols[2]), tonumber(cols[4])
            elseif tonumber(cols[1]) and tonumber(cols[3]) then
                itemID, needed = tonumber(cols[1]), tonumber(cols[3])
            elseif tonumber(cols[1]) and tonumber(cols[2]) then
                itemID, needed = tonumber(cols[1]), tonumber(cols[2])
            end

            if itemID and needed and needed > 0 then
                detectedProfile = detectedProfile or rowProfile
                table.insert(parsedRows, { itemID = itemID, needed = needed })
            end
        end
    end

    if #parsedRows == 0 then
        ns.UI:Print("No valid CSV rows found. Expected 'Profile,ItemID,ItemName,Needed' or 'ItemID,Needed'.", "ff5555")
        return false
    end

    local count, activeName = ns.DB:ReplaceProfileItems(detectedProfile, parsedRows)
    ns.UI:Print(string.format("Imported %d items from CSV into '|cffffffff%s|r'.", count, activeName), "00ff00")
    ns.UI:RefreshAll()
    return true
end

function EI:ImportString(rawText)
    local profName, body = string.match(rawText, "^AC1:([^|]+)|(.*)$")
    if not profName or not body then return false end

    local parsedRows = {}
    for entry in string.gmatch(body, "([^,]+)") do
        local idStr, qtyStr = string.match(entry, "^(%d+)=(%d+)$")
        local itemID, needed = tonumber(idStr), tonumber(qtyStr)
        if itemID and needed and needed > 0 then
            table.insert(parsedRows, { itemID = itemID, needed = needed })
        end
    end

    local count, activeName = ns.DB:ReplaceProfileItems(profName, parsedRows)
    ns.UI:Print(string.format("Imported %d items into list '|cffffffff%s|r'.", count, activeName), "00ff00")
    ns.UI:RefreshAll()
    return true
end

function EI:Import(rawText)
    rawText = strtrim(rawText or "")
    if rawText == "" then
        ns.UI:Print("Paste an AC1 share string or CSV data first.")
        return false
    end
    return string.match(rawText, "^AC1:") and self:ImportString(rawText) or self:ImportCSV(rawText)
end

function EI:Open()
    eiFrame:Show()
    SetBoxTextAndSelect(self:SerializeCurrentProfile())
end
