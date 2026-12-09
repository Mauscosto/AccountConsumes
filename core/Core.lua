local addonName, ns = ...

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterEvent("BANKFRAME_OPENED")
eventFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
eventFrame:RegisterEvent("MERCHANT_SHOW")
eventFrame:RegisterEvent("MERCHANT_CLOSED")
eventFrame:RegisterEvent("AUCTION_HOUSE_SHOW")
eventFrame:RegisterEvent("AUCTION_HOUSE_CLOSED")
eventFrame:RegisterUnitEvent("UNIT_AURA", "player")

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        ns.DB:Init()
        ns.Minimap:Init()
    elseif event == "BAG_UPDATE_DELAYED" or event == "BANKFRAME_OPENED" then
        ns.DB:ScanCharacterInventory()
        ns.UI:RefreshAll()
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        ns.UI:RefreshAll()
    elseif event == "MERCHANT_SHOW" or event == "AUCTION_HOUSE_SHOW" then
        if AccountConsumesDB and AccountConsumesDB.autoShop then
            ns.ShoppingUI:Show()
        end
    elseif event == "UNIT_AURA" then
        if ns.WorldBuffsUI and ns.WorldBuffsUI:IsShown() then
            ns.WorldBuffsUI:Refresh()
        end
    elseif event == "MERCHANT_CLOSED" or event == "AUCTION_HOUSE_CLOSED" then
        ns.ShoppingUI:Hide()
    end
end)

SLASH_ACCOUNTCONSUMES1 = "/ac"
SLASH_ACCOUNTCONSUMES2 = "/consumes"
SlashCmdList["ACCOUNTCONSUMES"] = function(msg)
    msg = strtrim(string.lower(msg or ""))
    if msg == "shop" then
        ns.ShoppingUI:Toggle()
    elseif msg == "buffs" or msg == "wb" then
        ns.WorldBuffsUI:Toggle()
    elseif msg == "mats" or msg == "materials" then
        ns.MaterialsUI:Toggle()
    elseif msg == "minimap" then
        ns.Minimap:ToggleIcon()
    elseif msg == "report" then
        ns.ChatReport:Send()
    elseif msg == "alt" or msg == "alts" then
        ns.AltCheckUI:Toggle()
    elseif msg == "test" then
        ns.Tests:RunAll()
    elseif msg == "debugboon" then
        ns.WorldBuffs:DebugPrintBoonLines()
    elseif msg == "help" then
        ns.UI:Print(
        "Commands: |cffffffff/ac|r (toggle tracker), |cffffffff/ac shop|r (shopping list), |cffffffff/ac report|r (post missing to chat), |cffffffff/ac minimap|r (toggle icon), |cffffffff/ac test|r (run smoke tests)")
    else
        ns.MainUI:Toggle()
    end
end
