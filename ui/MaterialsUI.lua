local addonName, ns = ...
ns.MaterialsUI = {}
local MaterialsUI = ns.MaterialsUI

local matRows = {}
local onlyForMissing = true

local matFrame = ns.UI:CreateMovableFrame(
    "AccountConsumesMaterialsFrame", 400, 385, "Raw Crafting Materials",
    "CENTER", UIParent, "CENTER", 260, 0
)

local modeBtn = ns.UI:CreateButton(matFrame, 210, 22, "For: Missing Consumables", function(self)
    onlyForMissing = not onlyForMissing
    self:SetText(onlyForMissing and "For: Missing Consumables" or "For: Full Profile List")
    MaterialsUI:Refresh()
end)
modeBtn:SetPoint("TOPLEFT", 16, -32)

local customRecipeBtn = ns.UI:CreateButton(matFrame, 130, 22, "+ Custom Recipe", function()
    ns.RecipeEditorUI:Open()
end)
customRecipeBtn:SetPoint("TOPRIGHT", -16, -32)

local _, matChild = ns.UI:CreateScrollArea(matFrame, 14, -62, -32, 18, 345)

local function ResizeMatRows()
    local rowWidth = math.max(290, matFrame:GetWidth() - 50)
    matChild:SetWidth(rowWidth)
    for _, row in ipairs(matRows) do
        row:SetWidth(rowWidth)
        row.text:SetWidth(rowWidth - 10)
    end
end

ns.UI:MakeResizable(matFrame, 365, 260, 750, 800, ResizeMatRows)

local function GetOrCreateMatRow(index)
    if matRows[index] then return matRows[index] end

    local rowWidth = math.max(290, matFrame:GetWidth() - 50)
    local row = CreateFrame("Frame", nil, matChild)
    row:SetSize(rowWidth, 26)
    row:EnableMouse(true)

    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", 4, 0)
    row.text:SetWidth(rowWidth - 10)
    row.text:SetJustifyH("LEFT")

    matRows[index] = row
    return row
end

function MaterialsUI:Refresh()
    ns.DB:ScanCharacterInventory()
    local matList = ns.DB:GetRawMaterialsSummary(onlyForMissing)
    matFrame.TitleText:SetText("Materials: " .. ns.DB:GetCurrentProfileName())

    for _, row in ipairs(matRows) do row:Hide() end

    if #matList == 0 then
        local row = GetOrCreateMatRow(1)
        row:SetPoint("TOPLEFT", 0, -5)
        row.text:SetText(onlyForMissing
            and "|cff00ff00No raw materials needed for missing consumables!|r"
            or "|cffaaaaaaNo craftable consumables in this profile.|r")
        row:SetScript("OnEnter", nil)
        row:Show()
        ResizeMatRows()
        return
    end

    local yOffset = -5
    for index, entry in ipairs(matList) do
        local row = GetOrCreateMatRow(index)
        row:SetPoint("TOPLEFT", 0, yOffset)

        local _, itemLink = ns.DB:GetItemInfoSafe(entry.itemID)
        local displayName = itemLink or entry.name
        local statusColor = (entry.available >= entry.needed) and "|cff00ff00" or "|cffff5555"

        row.text:SetText(string.format("%s — %s%d / %d|r (Need: %d)",
            displayName, statusColor, entry.available, entry.needed, entry.missing))

        ns.UI:AttachItemTooltip(row, entry.itemID, "ANCHOR_RIGHT", function(tooltip)
            tooltip:AddLine(" ")
            tooltip:AddLine("Used For:", 1, 0.82, 0)
            for _, usage in ipairs(entry.usedIn) do
                tooltip:AddLine("  • " .. usage, 1, 1, 1)
            end

            tooltip:AddLine(" ")
            tooltip:AddLine("Account Breakdown:", 1, 0.82, 0)
            if #entry.breakdown > 0 then
                for _, line in ipairs(entry.breakdown) do
                    tooltip:AddLine("  " .. line, 0.85, 0.85, 0.85)
                end
            else
                tooltip:AddLine("  None found on any character", 0.7, 0.7, 0.7)
            end
        end)

        row:Show()
        yOffset = yOffset - 26
    end

    ResizeMatRows()
end

function MaterialsUI:IsShown() return matFrame:IsShown() end
function MaterialsUI:Show() self:Refresh(); matFrame:Show() end
function MaterialsUI:Hide() matFrame:Hide() end
function MaterialsUI:Toggle() if matFrame:IsShown() then self:Hide() else self:Show() end end
