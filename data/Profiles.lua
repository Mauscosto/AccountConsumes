local addonName, ns = ...
local DB = ns.DB

function DB:GetCurrentProfileName()
    local defaultProf = self:GetDefaultProfileName()
    local charKey = self:GetCharKey()
    local prof = AccountConsumesDB.activeProfile[charKey]
    if not prof or not AccountConsumesDB.profiles[prof] then
        prof = defaultProf
        AccountConsumesDB.activeProfile[charKey] = prof
    end
    return prof
end

function DB:SetActiveProfile(profName)
    AccountConsumesDB.activeProfile[self:GetCharKey()] = profName
end

function DB:CreateProfile(profName)
    if not AccountConsumesDB.profiles[profName] then
        AccountConsumesDB.profiles[profName] = {}
    end
    self:SetActiveProfile(profName)
end

function DB:RenameProfile(oldName, newName)
    if oldName == self:GetDefaultProfileName() then
        return false, "Cannot rename the Default profile."
    end
    if not AccountConsumesDB.profiles[oldName] then
        return false, "Source profile not found."
    end
    if oldName == newName then
        return false, "New name is the same as the current name."
    end
    if AccountConsumesDB.profiles[newName] then
        return false, "A list with that name already exists."
    end

    AccountConsumesDB.profiles[newName] = AccountConsumesDB.profiles[oldName]
    AccountConsumesDB.profiles[oldName] = nil

    for charKey, assignedProf in pairs(AccountConsumesDB.activeProfile) do
        if assignedProf == oldName then
            AccountConsumesDB.activeProfile[charKey] = newName
        end
    end
    return true
end

function DB:DuplicateProfile(sourceProfName, newProfName)
    local source = AccountConsumesDB.profiles[sourceProfName]
    if not source then return false end

    local copy = {}
    for itemID, data in pairs(source) do
        copy[itemID] = { name = data.name, needed = data.needed }
    end

    AccountConsumesDB.profiles[newProfName] = copy
    self:SetActiveProfile(newProfName)
    return true
end

function DB:ResetProfile(profName)
    local target = AccountConsumesDB.profiles[profName]
    if not target then return false end
    wipe(target)
    return true
end

function DB:DeleteProfile(profName)
    local defaultProf = self:GetDefaultProfileName()
    if profName == defaultProf then return false end
    AccountConsumesDB.profiles[profName] = nil
    self:SetActiveProfile(defaultProf)
    return true
end

function DB:GetCurrentProfileItems()
    return AccountConsumesDB.profiles[self:GetCurrentProfileName()]
end
