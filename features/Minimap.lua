local addonName, ns = ...
ns.Minimap = {}
local MinimapMod = ns.Minimap

local ICON_PATH = "Interface\\Icons\\INV_Potion_54"
local standaloneBtn = nil
local usingLibDBIcon = false
local ldbDataObj = nil

local function HandleIconClick(_, button)
    if button == "RightButton" then
        ns.ShoppingUI:Toggle()
    else
        ns.MainUI:Toggle()
    end
end

local function PopulateTooltip(tooltip, includeDragHint)
    tooltip:AddLine("AccountConsumes")
    tooltip:AddLine("Active List: |cffffffff" .. ns.DB:GetCurrentProfileName() .. "|r")
    tooltip:AddLine(" ")
    tooltip:AddLine("|cff00ff00Left-Click:|r Toggle Main Tracker")
    tooltip:AddLine("|cff00ff00Right-Click:|r Toggle Shopping List")
    if includeDragHint then
        tooltip:AddLine("|cffaaaaaaDrag to move around minimap|r")
    end
end

local function UpdateStandalonePosition()
    if not standaloneBtn then return end
    local angle = math.rad(AccountConsumesDB.minimap.minimapPos or 220)
    standaloneBtn:ClearAllPoints()
    standaloneBtn:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * 80, math.sin(angle) * 80)
end

local function CreateStandaloneButton()
    if standaloneBtn then return end

    local btn = CreateFrame("Button", "AccountConsumesMinimapButton", Minimap)
    btn:SetSize(31, 31)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local overlay = btn:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetPoint("TOPLEFT")

    local icon = btn:CreateTexture(nil, "BACKGROUND")
    icon:SetSize(20, 20)
    icon:SetTexture(ICON_PATH)
    icon:SetPoint("TOPLEFT", 7, -6)

    btn:SetScript("OnClick", HandleIconClick)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        PopulateTooltip(GameTooltip, true)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    btn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local px, py = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            AccountConsumesDB.minimap.minimapPos = math.deg(math.atan2((py / scale) - my, (px / scale) - mx))
            UpdateStandalonePosition()
        end)
    end)
    btn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

    standaloneBtn = btn
    UpdateStandalonePosition()
    btn:SetShown(not AccountConsumesDB.minimap.hide)
end

-- Updates live status text on Titan Panel / LDB display bars
function MinimapMod:UpdateBrokerText()
    if not ldbDataObj or not AccountConsumesDB then return end
    local missingList = ns.DB:GetMissingItems()
    if #missingList == 0 then
        ldbDataObj.text = "|cff00ff00Ready|r"
    else
        ldbDataObj.text = string.format("|cffff5555%d Missing|r", #missingList)
    end
end

function MinimapMod:Init()
    local libStub = _G["LibStub"]
    local ldb = libStub and libStub:GetLibrary("LibDataBroker-1.1", true)
    local icon = libStub and libStub:GetLibrary("LibDBIcon-1.0", true)

    if ldb then
        ldbDataObj = ldb:NewDataObject("AccountConsumes", {
            type = "data source",
            label = "Consumes",
            text = "Consumes",
            icon = ICON_PATH,
            OnClick = HandleIconClick,
            OnTooltipShow = function(tooltip) PopulateTooltip(tooltip, false) end,
        })

        self:UpdateBrokerText()

        if icon then
            icon:Register("AccountConsumes", ldbDataObj, AccountConsumesDB.minimap)
            usingLibDBIcon = true
            return
        end
    end

    -- Fallback if libs/ files were not copied yet
    CreateStandaloneButton()
end

function MinimapMod:ToggleIcon()
    AccountConsumesDB.minimap.hide = not AccountConsumesDB.minimap.hide
    local show = not AccountConsumesDB.minimap.hide

    if usingLibDBIcon then
        local libStub = _G["LibStub"]
        local icon = libStub and libStub:GetLibrary("LibDBIcon-1.0", true)
        if icon then
            if show then icon:Show("AccountConsumes") else icon:Hide("AccountConsumes") end
        end
    elseif standaloneBtn then
        standaloneBtn:SetShown(show)
    end
end
