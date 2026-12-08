local addonName, ns = ...
ns.RecipeEditorUI = {}
local Editor = ns.RecipeEditorUI

local editorFrame = ns.UI:CreateMovableFrame(
    "AccountConsumesRecipeEditor", 430, 390, "Custom Recipe Editor"
)
editorFrame:SetFrameStrata("DIALOG")

local draftMats = {}
local editorRows = {}

-- Target Consumable Row
local targetBox = ns.UI:CreateLabeledEditBox(editorFrame, 240, 24, "Target Consumable (Name, ID, Shift-Click):", false)
targetBox:SetPoint("TOPLEFT", 18, -45)

local yieldBox = ns.UI:CreateLabeledEditBox(editorFrame, 55, 24, "Yield:", true)
yieldBox:SetPoint("LEFT", targetBox, "RIGHT", 14, 0)
yieldBox:SetText("1")

local loadBtn = ns.UI:CreateButton(editorFrame, 75, 24, "Load", function()
    local id = ns.DB:ResolveItemID(strtrim(targetBox:GetText()))
    if not id then
        ns.UI:Print("Enter a valid consumable Item ID or Shift-Click it first.")
        return
    end
    local existing = ns.Recipes:GetRecipe(id)
    wipe(draftMats)
    if existing then
        yieldBox:SetText(tostring(existing.yield or 1))
        for _, m in ipairs(existing.mats) do
            table.insert(draftMats, { itemID = m.itemID, qty = m.qty, name = m.name })
        end
        ns.UI:Print("Loaded recipe for " .. (ns.DB:GetItemInfoSafe(id) or ("Item #" .. id)), "00ccff")
    else
        yieldBox:SetText("1")
        ns.UI:Print("No existing recipe found; starting blank draft.")
    end
    Editor:Refresh()
end)
loadBtn:SetPoint("LEFT", yieldBox, "RIGHT", 10, 0)

-- Reagent Input Row
local matBox = ns.UI:CreateLabeledEditBox(editorFrame, 240, 24, "Reagent / Raw Material (Shift-Click):", false)
matBox:SetPoint("TOPLEFT", 18, -92)

local matQtyBox = ns.UI:CreateLabeledEditBox(editorFrame, 55, 24, "Qty:", true)
matQtyBox:SetPoint("LEFT", matBox, "RIGHT", 14, 0)

local addMatBtn = ns.UI:CreateButton(editorFrame, 75, 24, "Add Mat", function()
    local matID = ns.DB:ResolveItemID(strtrim(matBox:GetText()))
    local qty = tonumber(matQtyBox:GetText()) or 0

    if not matID or qty <= 0 then
        ns.UI:Print("Enter a valid material and quantity > 0.")
        return
    end

    local matName = ns.DB:GetItemInfoSafe(matID) or ("Item #" .. matID)
    local updated = false
    for _, entry in ipairs(draftMats) do
        if entry.itemID == matID then
            entry.qty = math.floor(qty)
            entry.name = matName
            updated = true
            break
        end
    end

    if not updated then
        table.insert(draftMats, { itemID = matID, qty = math.floor(qty), name = matName })
    end

    matBox:SetText("")
    matQtyBox:SetText("")
    matBox:ClearFocus()
    matQtyBox:ClearFocus()
    Editor:Refresh()
end)
addMatBtn:SetPoint("LEFT", matQtyBox, "RIGHT", 10, 0)

hooksecurefunc("ChatEdit_InsertLink", function(text)
    if targetBox:HasFocus() then
        targetBox:Insert(text)
    elseif matBox:HasFocus() then
        matBox:Insert(text)
    end
end)

-- Scrollable Reagent Draft List
local _, editorChild = ns.UI:CreateScrollArea(editorFrame, 16, -126, -34, 46, 370)
ns.UI:MakeResizable(editorFrame, 410, 260, 750, 700, function(width)
    local rowW = math.max(330, width - 60)
    editorChild:SetWidth(rowW)
    for _, row in ipairs(editorRows) do
        row:SetWidth(rowW)
    end
end)

local function GetOrCreateRow(index)
    if editorRows[index] then return editorRows[index] end
    local row = CreateFrame("Frame", nil, editorChild)
    row:SetSize(370, 24)

    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", 4, 0)
    row.text:SetJustifyH("LEFT")

    row.delBtn = ns.UI:CreateButton(row, 22, 20, "X")
    row.delBtn:SetPoint("RIGHT", -2, 0)

    editorRows[index] = row
    return row
end

function Editor:Refresh()
    for _, row in ipairs(editorRows) do row:Hide() end

    if #draftMats == 0 then
        local row = GetOrCreateRow(1)
        row:SetPoint("TOPLEFT", 0, -4)
        row.text:SetText("|cffaaaaaaNo reagents added yet. Add reagents above.|r")
        row.delBtn:Hide()
        row:Show()
        return
    end

    local yOffset = -4
    for index, mat in ipairs(draftMats) do
        local row = GetOrCreateRow(index)
        row:SetPoint("TOPLEFT", 0, yOffset)
        local _, link = ns.DB:GetItemInfoSafe(mat.itemID)
        row.text:SetText(string.format("%dx %s", mat.qty, link or mat.name))
        row.delBtn:Show()
        row.delBtn:SetScript("OnClick", function()
            table.remove(draftMats, index)
            Editor:Refresh()
        end)
        row:Show()
        yOffset = yOffset - 24
    end
end

-- Bottom Action Buttons
local saveBtn = ns.UI:CreateButton(editorFrame, 115, 24, "Save Recipe", function()
    local targetID = ns.DB:ResolveItemID(strtrim(targetBox:GetText()))
    local yield = tonumber(yieldBox:GetText()) or 1

    if not targetID then
        ns.UI:Print("Specify a valid Target Consumable first.", "ff5555")
        return
    end
    if #draftMats == 0 then
        ns.UI:Print("Add at least one reagent before saving.", "ff5555")
        return
    end

    local matsCopy = {}
    for _, m in ipairs(draftMats) do
        table.insert(matsCopy, { itemID = m.itemID, qty = m.qty, name = m.name })
    end

    ns.Recipes:RegisterCustomRecipe(targetID, yield, matsCopy)
    local itemName = ns.DB:GetItemInfoSafe(targetID) or ("Item #" .. targetID)
    ns.UI:Print(string.format("Saved custom recipe for '|cffffffff%s|r' (yield: %d).", itemName, math.max(1, math.floor(yield))), "00ff00")

    ns.DB:ScanCharacterInventory()
    ns.UI:RefreshAll()
    editorFrame:Hide()
end)
saveBtn:SetPoint("BOTTOMLEFT", 18, 12)

local deleteBtn = ns.UI:CreateButton(editorFrame, 125, 24, "Delete Override", function()
    local targetID = ns.DB:ResolveItemID(strtrim(targetBox:GetText()))
    if not targetID or not ns.Recipes:HasCustomRecipe(targetID) then
        ns.UI:Print("No custom recipe override saved for that item.")
        return
    end
    ns.Recipes:DeleteCustomRecipe(targetID)
    ns.UI:Print("Removed custom recipe override for Item #" .. targetID)
    ns.UI:RefreshAll()
    editorFrame:Hide()
end)
deleteBtn:SetPoint("LEFT", saveBtn, "RIGHT", 8, 0)

local closeBtn = ns.UI:CreateButton(editorFrame, 80, 24, "Close", function()
    editorFrame:Hide()
end)
closeBtn:SetPoint("BOTTOMRIGHT", -18, 12)

function Editor:Open(prefillItemID)
    wipe(draftMats)
    yieldBox:SetText("1")
    matBox:SetText("")
    matQtyBox:SetText("")

    if prefillItemID then
        targetBox:SetText(tostring(prefillItemID))
        local existing = ns.Recipes:GetRecipe(prefillItemID)
        if existing then
            yieldBox:SetText(tostring(existing.yield or 1))
            for _, m in ipairs(existing.mats) do
                table.insert(draftMats, { itemID = m.itemID, qty = m.qty, name = m.name })
            end
        end
    else
        targetBox:SetText("")
    end

    self:Refresh()
    editorFrame:Show()
end
