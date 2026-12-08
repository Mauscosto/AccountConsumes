local addonName, ns = ...
ns.WorldBuffsUI = {}
local WBUI = ns.WorldBuffsUI

local buffRows = {}
local presetMenuFrame = CreateFrame("Frame", "AccountConsumesWBPresetMenu", UIParent, "UIDropDownMenuTemplate")

local wbFrame = ns.UI:CreateMovableFrame(
    "AccountConsumesWorldBuffsFrame", 460, 405, "World Buffs Checklist",
    "CENTER", UIParent, "CENTER", -250, 0
)

-- Raid Preset Selector Button
local presetBtn = ns.UI:CreateButton(wbFrame, 195, 22, "Apply Raid Buff Rules...", function(self)
    UIDropDownMenu_Initialize(presetMenuFrame, function(_, level)
        for _, preset in ipairs(ns.WorldBuffs:GetRaidPresets()) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = preset.label
            info.notCheckable = true
            info.func = function()
                ns.WorldBuffs:ApplyRaidPreset(preset.key)
                ns.UI:Print("Applied raid buff rules: |cffffffff" .. preset.label .. "|r", "00ccff")
                WBUI:Refresh()
            end
            UIDropDownMenu_AddButton(info, level or 1)
        end
    end, "MENU")
    ToggleDropDownMenu(1, nil, presetMenuFrame, self, 0, 0)
end)
presetBtn:SetPoint("TOPLEFT", 16, -32)

local hintLabel = wbFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
hintLabel:SetPoint("RIGHT", wbFrame, "RIGHT", -18, 0)
hintLabel:SetPoint("TOP", presetBtn, "TOP", 0, -4)
hintLabel:SetText("|cffaaaaaaClick badge to cycle priority|r")

local _, wbChild = ns.UI:CreateScrollArea(wbFrame, 14, -62, -32, 18, 405)

local function ResizeRows()
    local rowWidth = math.max(350, wbFrame:GetWidth() - 50)
    wbChild:SetWidth(rowWidth)
    for _, row in ipairs(buffRows) do
        row:SetWidth(rowWidth)
        row.nameText:SetWidth(math.max(150, rowWidth - 195))
    end
end

ns.UI:MakeResizable(wbFrame, 430, 290, 750, 650, ResizeRows)

local function GetOrCreateRow(index)
    if buffRows[index] then return buffRows[index] end

    local rowWidth = math.max(350, wbFrame:GetWidth() - 50)
    local row = CreateFrame("Frame", nil, wbChild)
    row:SetSize(rowWidth, 30)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20)
    row.icon:SetPoint("LEFT", 6, 0)

    row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.nameText:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
    row.nameText:SetWidth(math.max(150, rowWidth - 195))
    row.nameText:SetJustifyH("LEFT")

    -- Live Status Badge (ACTIVE / BOONED / MISSING)
    row.statusText = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.statusText:SetPoint("RIGHT", -6, 0)
    row.statusText:SetWidth(68)
    row.statusText:SetJustifyH("RIGHT")

    -- Clickable Priority Button (Mandatory / Optional / Off)
    row.prioBtn = ns.UI:CreateButton(row, 86, 22, "Off")
    row.prioBtn:SetPoint("RIGHT", row.statusText, "LEFT", -8, 0)

    buffRows[index] = row
    return row
end

local PRIORITY_LABELS = {
    MANDATORY = "|cffffcc00Mandatory|r",
    OPTIONAL  = "|cff66ccffOptional|r",
    OFF       = "|cff777777Off|r",
}

local STATUS_BADGES = {
    ACTIVE  = "|cff00ff00ACTIVE|r",
    BOONED  = "|cff00ccffBOONED|r",
    MISSING = "|cffff5555MISSING|r",
}

function WBUI:Refresh()
    wbFrame.TitleText:SetText("World Buffs: " .. ns.DB:GetCurrentProfileName())
    local summary = ns.WorldBuffs:GetStatusSummary()

    for _, row in ipairs(buffRows) do row:Hide() end

    local yOffset = -4
    for index, entry in ipairs(summary) do
        local row = GetOrCreateRow(index)
        row:SetPoint("TOPLEFT", 0, yOffset)

        local def = entry.def
        local prio = entry.priority
        row.icon:SetTexture(def.icon)
        row.prioBtn:SetText(PRIORITY_LABELS[prio] or PRIORITY_LABELS.OFF)

        if prio == "OFF" then
            row.nameText:SetText("|cff777777" .. def.name .. "|r")
            row.statusText:SetText(entry.satisfied and STATUS_BADGES[entry.state] or "|cff555555—|r")
        elseif prio == "OPTIONAL" then
            row.nameText:SetText("|cffcccccc" .. def.name .. "|r")
            row.statusText:SetText(entry.satisfied and STATUS_BADGES[entry.state] or "|cff66ccffOptional|r")
        else
            row.nameText:SetText("|cffffffff" .. def.name .. "|r")
            row.statusText:SetText(STATUS_BADGES[entry.state] or STATUS_BADGES.MISSING)
        end

        row.prioBtn:SetScript("OnClick", function()
            ns.WorldBuffs:CycleBuffPriority(def.key)
            WBUI:Refresh()
        end)

        row:Show()
        yOffset = yOffset - 32
    end

    ResizeRows()
end

function WBUI:IsShown() return wbFrame:IsShown() end
function WBUI:Show() self:Refresh(); wbFrame:Show() end
function WBUI:Hide() wbFrame:Hide() end
function WBUI:Toggle() if wbFrame:IsShown() then self:Hide() else self:Show() end end
