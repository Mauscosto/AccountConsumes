local addonName, ns = ...
ns.DB = {}
local DB = ns.DB

function DB:GetItemInfoSafe(query)
    if C_Item and C_Item.GetItemInfo then
        return C_Item.GetItemInfo(query)
    end
    local fn = _G["GetItemInfo"]
    if fn then return fn(query) end
    return nil
end

function DB:GetItemCountSafe(itemID, includeBank)
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, includeBank)
    end
    local fn = _G["GetItemCount"]
    if fn then return fn(itemID, includeBank) end
    return 0
end
