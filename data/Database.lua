local addonName, ns = ...
local DB = ns.DB

local DEFAULT_PROFILE = "Default (Account)"
local VIEW_ORDER = { "MISSING_FIRST", "MISSING_ONLY", "NAME" }

function DB:Init()
    if not AccountConsumesDB then
        AccountConsumesDB = {
            profiles = { [DEFAULT_PROFILE] = {} },
            activeProfile = {},
            inventory = {},
            minimap = { hide = false },
            autoShop = true,
            autoSwitchChar = true,
            viewMode = "MISSING_FIRST",
        }
    end

    if AccountConsumesDB.autoSwitchChar == nil then
        AccountConsumesDB.autoSwitchChar = true
    end
    AccountConsumesDB.viewMode = AccountConsumesDB.viewMode or "MISSING_FIRST"

    local charKey = self:GetCharKey()
    if AccountConsumesDB.autoSwitchChar and AccountConsumesDB.profiles[charKey] then
        AccountConsumesDB.activeProfile[charKey] = charKey
    elseif not AccountConsumesDB.activeProfile[charKey] then
        AccountConsumesDB.activeProfile[charKey] = DEFAULT_PROFILE
    end
end

function DB:GetCharKey()
    return UnitName("player") .. "-" .. GetRealmName()
end

function DB:GetDefaultProfileName()
    return DEFAULT_PROFILE
end

function DB:IsAutoSwitchCharEnabled()
    return AccountConsumesDB and AccountConsumesDB.autoSwitchChar
end

function DB:ToggleAutoSwitchChar()
    AccountConsumesDB.autoSwitchChar = not AccountConsumesDB.autoSwitchChar
    if AccountConsumesDB.autoSwitchChar then
        local charKey = self:GetCharKey()
        if AccountConsumesDB.profiles[charKey] then
            self:SetActiveProfile(charKey)
        end
    end
    return AccountConsumesDB.autoSwitchChar
end

function DB:GetViewMode()
    return (AccountConsumesDB and AccountConsumesDB.viewMode) or "MISSING_FIRST"
end

function DB:CycleViewMode()
    local current = self:GetViewMode()
    for i, mode in ipairs(VIEW_ORDER) do
        if mode == current then
            AccountConsumesDB.viewMode = VIEW_ORDER[(i % #VIEW_ORDER) + 1]
            return AccountConsumesDB.viewMode
        end
    end
    AccountConsumesDB.viewMode = "MISSING_FIRST"
    return "MISSING_FIRST"
end
