local addonName, ns = ...
ns.MainControls = {}
local Controls = ns.MainControls

local manageMenuFrame = CreateFrame("Frame", "AccountConsumesManageMenu", UIParent, "UIDropDownMenuTemplate")

-- ==========================================
-- StaticPopup Helpers & Dialogs
-- ==========================================
local function GetPopupEditBox(popup)
    if popup.GetEditBox then
        return popup:GetEditBox()
    end
    return popup.editBox or _G[popup:GetName() .. "EditBox"]
end

local function RegisterPopup(key, config)
    config.timeout = 0
    config.whileDead = true
    config.hideOnEscape = true
    config.preferredIndex = 3

    if config.hasEditBox then
        local origOnShow = config.OnShow
        config.OnShow = function(self, ...)
            local editBox = GetPopupEditBox(self)
            if editBox then
                editBox:SetText("")
                editBox:SetFocus()
            end
            if origOnShow then
                origOnShow(self, ...)
            end
        end

        config.EditBoxOnEnterPressed = function(editBox)
            local parent = editBox:GetParent()
            if config.OnAccept then
                config.OnAccept(parent)
            end
            parent:Hide()
        end

        config.EditBoxOnEscapePressed = function(editBox)
            editBox:GetParent():Hide()
        end
    end

    StaticPopupDialogs[key] = config
end

RegisterPopup("ACCOUNTCONSUMES_NEW_PROFILE", {
    text = "Enter name for new Character or Raid list (e.g., 'Naxxramas' or 'Warrior Main'):",
    button1 = "Create",
    button2 = "Cancel",
    hasEditBox = true,
    OnAccept = function(self)
        local editBox = GetPopupEditBox(self)
        local text = editBox and strtrim(editBox:GetText()) or ""
        if text ~= "" then
            ns.DB:CreateProfile(text)
            ns.UI:Print(string.format("Created & switched to list '|cffffffff%s|r'.", text), "00ff00")
            ns.UI:RefreshAll()
        end
    end,
})

RegisterPopup("ACCOUNTCONSUMES_RENAME_PROFILE", {
    text = "Rename '|cffffcc00%s|r' to:",
    button1 = "Rename",
    button2 = "Cancel",
    hasEditBox = true,
    OnShow = function(self)
        local editBox = GetPopupEditBox(self)
        if editBox then
            editBox:SetText(ns.DB:GetCurrentProfileName())
            editBox:HighlightText()
        end
    end,
    OnAccept = function(self)
        local editBox = GetPopupEditBox(self)
        local newName = editBox and strtrim(editBox:GetText()) or ""
        local oldName = ns.DB:GetCurrentProfileName()
        if newName ~= "" then
            local ok, err = ns.DB:RenameProfile(oldName, newName)
            if ok then
                ns.UI:Print(string.format("Renamed '|cffffffff%s|r' to '|cffffffff%s|r'.", oldName, newName), "00ff00")
                ns.UI:RefreshAll()
            else
                ns.UI:Print(err or "Could not rename profile.", "ff5555")
            end
        end
    end,
})

RegisterPopup("ACCOUNTCONSUMES_DUPLICATE_PROFILE", {
    text = "Clone '|cffffcc00%s|r' into a new list named:",
    button1 = "Duplicate",
    button2 = "Cancel",
    hasEditBox = true,
    OnShow = function(self)
        local editBox = GetPopupEditBox(self)
        if editBox then
            editBox:SetText(ns.DB:GetCurrentProfileName() .. " (Copy)")
            editBox:HighlightText()
        end
    end,
    OnAccept = function(self)
        local editBox = GetPopupEditBox(self)
        local newName = editBox and strtrim(editBox:GetText()) or ""
        local sourceName = ns.DB:GetCurrentProfileName()
        if newName ~= "" and ns.DB:DuplicateProfile(sourceName, newName) then
            ns.UI:Print(string.format("Cloned '|cffffffff%s|r' into '|cffffffff%s|r'.", sourceName, newName), "00ff00")
            ns.UI:RefreshAll()
        end
    end,
})

RegisterPopup("ACCOUNTCONSUMES_RESET_PROFILE", {
    text = "Remove all items from '|cffffcc00%s|r'?\n\nThis cannot be undone.",
    button1 = "Reset List",
    button2 = "Cancel",
    OnAccept = function()
        local current = ns.DB:GetCurrentProfileName()
        if ns.DB:ResetProfile(current) then
            ns.UI:Print(string.format("Cleared all items from '|cffffffff%s|r'.", current))
            ns.UI:RefreshAll()
        end
    end,
})

-- ==========================================
-- Dropdown Menu Helpers
-- ==========================================
local function AddMenuOption(level, text, opts)
    local info = UIDropDownMenu_CreateInfo()
    info.text = text
    info.notCheckable = (opts.checked == nil)
    info.checked = opts.checked
    info.disabled = opts.disabled
    info.keepShownOnClick = opts.keepShownOnClick
    info.hasArrow = opts.hasArrow
    info.menuList = opts.menuList
    info.tooltipTitle = opts.tooltipTitle
    info.tooltipText = opts.tooltipText
    info.tooltipOnButton = opts.tooltipOnButton
    info.func = opts.func
    UIDropDownMenu_AddButton(info, level or 1)
end

local function CloseAllMenus()
    if Menu and Menu.GetManager then
        local mgr = Menu.GetManager()
        if mgr and mgr.CloseMenus then
            mgr:CloseMenus()
            return
        end
    end
    local closeFn = _G["CloseDropDownMenus"]
    if type(closeFn) == "function" then
        closeFn()
    end
end

local function InitManageMenu(_, level, menuList)
    level = level or 1

    -- Level 2: Raid Categories (MC, BWL, AQ40, Naxx)
    if level == 2 and menuList == "RAID_TEMPLATES" then
        if not ns.RaidTemplates then return end
        for idx, cat in ipairs(ns.RaidTemplates:GetCategories()) do
            AddMenuOption(level, cat.category, {
                hasArrow = true,
                menuList = "RAID_CAT_" .. idx,
            })
        end
        return
    end

    -- Level 3: Role Templates inside selected Raid Category
    if level == 3 and type(menuList) == "string" then
        local catIdx = tonumber(string.match(menuList, "^RAID_CAT_(%d+)$"))
        local cat = catIdx and ns.RaidTemplates and ns.RaidTemplates:GetCategories()[catIdx]
        if cat then
            for _, tpl in ipairs(cat.lists) do
                AddMenuOption(level, tpl.name, {
                    tooltipTitle = tpl.name,
                    tooltipText = "Click: Create/Switch to this raid list\nShift-Click: Merge into current list",
                    tooltipOnButton = true,
                    func = function()
                        if IsShiftKeyDown() then
                            ns.RaidTemplates:MergeIntoCurrentProfile(tpl)
                        else
                            ns.RaidTemplates:ApplyAsNewProfile(tpl)
                        end
                        CloseAllMenus()
                    end,
                })
            end
        end
        return
    end

    -- Level 1: Main Manage List Menu
    local current = ns.DB:GetCurrentProfileName()
    local charKey = ns.DB:GetCharKey()
    local isDefault = (current == ns.DB:GetDefaultProfileName())
    local charListExists = (AccountConsumesDB.profiles[charKey] ~= nil)

    AddMenuOption(level,
        charListExists and ("Switch to " .. charKey) or ("Create Character List (" .. charKey .. ")"),
        {
            disabled = (current == charKey),
            func = function()
                ns.DB:CreateProfile(charKey)
                ns.UI:Print(string.format("Active list set to '|cffffffff%s|r'.", charKey), "00ff00")
                ns.UI:RefreshAll()
            end,
        }
    )

    AddMenuOption(level, "Auto-Switch on Login", {
        checked = ns.DB:IsAutoSwitchCharEnabled(),
        keepShownOnClick = true,
        func = function()
            local state = ns.DB:ToggleAutoSwitchChar()
            ns.UI:Print("Auto-switch to character list on login: " .. (state and "|cff00ff00ON|r" or "|cffff5555OFF|r"))
            ns.UI:RefreshAll()
        end,
    })

    if ns.RaidTemplates then
        AddMenuOption(level, "|cff00ccffLoad Raid Template|r", {
            hasArrow = true,
            menuList = "RAID_TEMPLATES",
        })
    end

    AddMenuOption(level, "New Empty List...", {
        func = function() StaticPopup_Show("ACCOUNTCONSUMES_NEW_PROFILE") end,
    })

    AddMenuOption(level, "Rename Current List...", {
        disabled = isDefault,
        func = function() StaticPopup_Show("ACCOUNTCONSUMES_RENAME_PROFILE", current) end,
    })

    AddMenuOption(level, "Duplicate Current List...", {
        func = function() StaticPopup_Show("ACCOUNTCONSUMES_DUPLICATE_PROFILE", current) end,
    })

    AddMenuOption(level, "|cffffcc00Reset Current List...|r", {
        func = function() StaticPopup_Show("ACCOUNTCONSUMES_RESET_PROFILE", current) end,
    })

    AddMenuOption(level, "|cffff5555Delete Current List|r", {
        disabled = isDefault,
        func = function()
            if ns.DB:DeleteProfile(current) then
                ns.UI:RefreshAll()
            end
        end,
    })
end

-- ==========================================
-- Build Top Controls
-- ==========================================
function Controls:Build(parent)
    local profileLabel = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    profileLabel:SetPoint("TOPLEFT", 20, -32)
    profileLabel:SetText("Active List / Raid Profile:")

    local dropdown = CreateFrame("Frame", "AccountConsumesProfileDropdown", parent, "UIDropDownMenuTemplate")
    dropdown:SetPoint("TOPLEFT", 5, -45)
    UIDropDownMenu_SetWidth(dropdown, 210)
    self.dropdown = dropdown

    UIDropDownMenu_Initialize(dropdown, function(_, level)
        if not AccountConsumesDB or not AccountConsumesDB.profiles then return end
        local currentProf = ns.DB:GetCurrentProfileName()

        local names = {}
        for profName in pairs(AccountConsumesDB.profiles) do
            table.insert(names, profName)
        end
        table.sort(names)

        for _, profName in ipairs(names) do
            AddMenuOption(level, profName, {
                checked = (profName == currentProf),
                func = function()
                    ns.DB:SetActiveProfile(profName)
                    UIDropDownMenu_SetText(dropdown, profName)
                    ns.UI:RefreshAll()
                end,
            })
        end
    end)

    local manageBtn = ns.UI:CreateButton(parent, 105, 22, "Manage List", function(self)
        UIDropDownMenu_Initialize(manageMenuFrame, InitManageMenu, "MENU")
        ToggleDropDownMenu(1, nil, manageMenuFrame, self, 0, 0)
    end)
    manageBtn:SetPoint("LEFT", dropdown, "RIGHT", -5, 2)
    local shopBtn = ns.UI:CreateButton(parent, 110, 22, "Shopping List", function()
        ns.ShoppingUI:Toggle()
    end)
    shopBtn:SetPoint("LEFT", manageBtn, "RIGHT", 8, 0)
    -- Add Item Inputs
    local itemBox = ns.UI:CreateLabeledEditBox(parent, 250, 25, "Item Name, ID, or Shift-Click:", false)
    itemBox:SetPoint("TOPLEFT", 20, -95)
    local countBox = ns.UI:CreateLabeledEditBox(parent, 65, 25, "Needed:", true)
    countBox:SetPoint("LEFT", itemBox, "RIGHT", 15, 0)
    hooksecurefunc("ChatEdit_InsertLink", function(text)
        if itemBox:HasFocus() then
            itemBox:Insert(text)
        end
    end)
    local addBtn = ns.UI:CreateButton(parent, 100, 25, "Add / Set", function()
        local input = strtrim(itemBox:GetText())
        local needed = tonumber(countBox:GetText()) or 0
        if input == "" or needed <= 0 then
            ns.UI:Print("Enter a valid item and a needed amount > 0.")
            return
        end
        local itemID = ns.DB:ResolveItemID(input)
        if not itemID then
            ns.UI:Print("Item not found in cache. Shift-Click from bags or use Item ID.")
            return
        end
        ns.DB:AddOrUpdateItem(itemID, needed)
        itemBox:SetText("")
        countBox:SetText("")
        itemBox:ClearFocus()
        countBox:ClearFocus()
        ns.UI:RefreshAll()
    end)
    addBtn:SetPoint("LEFT", countBox, "RIGHT", 15, 0)
end

function Controls:UpdateDropdownText()
    if self.dropdown then
        UIDropDownMenu_SetText(self.dropdown, ns.DB:GetCurrentProfileName())
    end
end
