local addonName, ns = ...
ns.UI = {}
local UI = ns.UI

local trackedFrames = {}

function UI:Print(msg, colorHex)
    print(string.format("|cff%sAccountConsumes:|r %s", colorHex or "ffcc00", msg))
end

function UI:SaveWindowLayout(frame)
    local name = frame and frame:GetName()
    if not name or not AccountConsumesDB then return end

    AccountConsumesDB.windowLayouts = AccountConsumesDB.windowLayouts or {}
    local point, _, relPoint, x, y = frame:GetPoint(1)
    AccountConsumesDB.windowLayouts[name] = {
        point = point or "CENTER",
        relPoint = relPoint or "CENTER",
        x = math.floor((x or 0) + 0.5),
        y = math.floor((y or 0) + 0.5),
        width = math.floor((frame:GetWidth() or 400) + 0.5),
        height = math.floor((frame:GetHeight() or 350) + 0.5),
    }
end

function UI:RestoreWindowLayout(frame)
    local name = frame and frame:GetName()
    if not name or not AccountConsumesDB or not AccountConsumesDB.windowLayouts then return end

    local saved = AccountConsumesDB.windowLayouts[name]
    if not saved then return end

    if saved.width and saved.height and saved.width > 50 and saved.height > 50 then
        frame:SetSize(saved.width, saved.height)
    end

    if saved.point and saved.relPoint and saved.x and saved.y then
        frame:ClearAllPoints()
        frame:SetPoint(saved.point, UIParent, saved.relPoint, saved.x, saved.y)
    end

    if frame._onResizeCallback then
        frame._onResizeCallback(frame:GetWidth(), frame:GetHeight())
    end
end

function UI:RestoreAllWindowLayouts()
    for _, frame in ipairs(trackedFrames) do
        self:RestoreWindowLayout(frame)
    end
end

function UI:ResetAllWindowLayouts()
    if AccountConsumesDB then
        AccountConsumesDB.windowLayouts = {}
    end
    for _, frame in ipairs(trackedFrames) do
        local def = frame._defaultLayout
        if def then
            frame:SetSize(def.width, def.height)
            frame:ClearAllPoints()
            frame:SetPoint(def.point, def.relFrame, def.relPoint, def.x, def.y)
            if frame._onResizeCallback then
                frame._onResizeCallback(def.width, def.height)
            end
        end
    end
    self:Print("Reset all window positions and sizes to defaults.", "00ccff")
end

function UI:MakeResizable(frame, minW, minH, maxW, maxH, onResize)
    frame:SetResizable(true)
    frame._onResizeCallback = onResize

    if frame.SetResizeBounds then
        frame:SetResizeBounds(minW or 300, minH or 220, maxW or 950, maxH or 900)
    else
        if frame.SetMinResize then frame:SetMinResize(minW or 300, minH or 220) end
        if frame.SetMaxResize then frame:SetMaxResize(maxW or 950, maxH or 900) end
    end

    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -4, 4)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")

    grip:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            frame:StartSizing("BOTTOMRIGHT")
        end
    end)
    grip:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        UI:SaveWindowLayout(frame)
        if onResize then
            onResize(frame:GetWidth(), frame:GetHeight())
        end
    end)

    frame:SetScript("OnSizeChanged", function(_, width, height)
        if onResize then
            onResize(width, height)
        end
    end)

    frame.resizeGrip = grip
    return grip
end

function UI:CreateMovableFrame(name, width, height, title, point, relFrame, relPoint, x, y)
    local f = CreateFrame("Frame", name, UIParent, "BasicFrameTemplateWithInset")
    local defPoint = point or "CENTER"
    local defRelFrame = relFrame or UIParent
    local defRelPoint = relPoint or "CENTER"
    local defX = x or 0
    local defY = y or 0

    f._defaultLayout = {
        width = width,
        height = height,
        point = defPoint,
        relFrame = defRelFrame,
        relPoint = defRelPoint,
        x = defX,
        y = defY,
    }

    f:SetSize(width, height)
    f:SetPoint(defPoint, defRelFrame, defRelPoint, defX, defY)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        UI:SaveWindowLayout(self)
    end)
    f:Hide()
    f.TitleText:SetText(title)

    if name then
        table.insert(trackedFrames, f)
    end

    return f
end

function UI:CreateButton(parent, width, height, text, onClick)
    local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    btn:SetSize(width, height)
    btn:SetText(text)
    if onClick then
        btn:SetScript("OnClick", onClick)
    end
    return btn
end

function UI:CreateLabeledEditBox(parent, width, height, labelText, numeric)
    local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    box:SetSize(width, height)
    box:SetAutoFocus(false)
    if numeric then box:SetNumeric(true) end

    local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("BOTTOMLEFT", box, "TOPLEFT", 0, 2)
    label:SetText(labelText)
    return box, label
end

function UI:CreateScrollArea(parent, left, top, right, bottom, childWidth)
    local scrollFrame = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", left, top)
    scrollFrame:SetPoint("BOTTOMRIGHT", right, bottom)

    local scrollChild = CreateFrame("Frame")
    scrollFrame:SetScrollChild(scrollChild)
    scrollChild:SetSize(childWidth, 1)

    scrollFrame:SetScript("OnSizeChanged", function(_, width)
        if width and width > 10 then
            scrollChild:SetWidth(width)
        end
    end)

    return scrollFrame, scrollChild
end

function UI:AttachItemTooltip(frame, itemID, anchor, extraLinesFn)
    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, anchor or "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(itemID)
        if extraLinesFn then
            extraLinesFn(GameTooltip)
        end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

function UI:RefreshAll()
    if ns.Minimap and ns.Minimap.UpdateBrokerText then
        ns.Minimap:UpdateBrokerText()
    end
    if ns.MainUI and ns.MainUI:IsShown() then
        ns.MainUI:Refresh()
    end
    if ns.ShoppingUI and ns.ShoppingUI:IsShown() then
        ns.ShoppingUI:Refresh()
    end
    if ns.MaterialsUI and ns.MaterialsUI:IsShown() then
        ns.MaterialsUI:Refresh()
    end
    if ns.WorldBuffsUI and ns.WorldBuffsUI:IsShown() then
        ns.WorldBuffsUI:Refresh()
    end
    if ns.AltCheckUI and ns.AltCheckUI:IsShown() then
        ns.AltCheckUI:Refresh()
    end
end
