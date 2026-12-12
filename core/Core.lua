local addonName, ns = ...

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterEvent("BANKFRAME_OPENED")
eventFrame:RegisterEvent("PLAYERBANKSLOTS_CHANGED")
eventFrame:RegisterEvent("MERCHANT_SHOW")
eventFrame:RegisterEvent("AUCTION_HOUSE_SHOW")
eventFrame:RegisterUnitEvent("UNIT_AURA", "player")

eventFrame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        ns.DB:Init()
        if ns.UI.RestoreAllWindowLayouts then
            ns.UI:RestoreAllWindowLayouts()
        end
        ns.Minimap:Init()
        ns.Tooltip:Init()
        ns.DB:ScanCharacterInventory()
        ns.UI:Print("Loaded! Type /ac to manage your consumables.")

    elseif event == "BAG_UPDATE_DELAYED" or event == "BANKFRAME_OPENED" or event == "PLAYERBANKSLOTS_CHANGED" then
        ns.DB:ScanCharacterInventory()
        ns.UI:RefreshAll()

    elseif event == "UNIT_AURA" then
        if ns.WorldBuffsUI and ns.WorldBuffsUI:IsShown() then
            ns.WorldBuffsUI:Refresh()
        end

    elseif event == "MERCHANT_SHOW" or event == "AUCTION_HOUSE_SHOW" then
        if AccountConsumesDB and AccountConsumesDB.autoShop and #ns.DB:GetMissingItems() > 0 then
            ns.ShoppingUI:Show()
        end
    end
end)

SLASH_ACCOUNTCONSUMES1 = "/ac"
SLASH_ACCOUNTCONSUMES2 = "/consumes"

SlashCmdList["ACCOUNTCONSUMES"] = function(msg)
    msg = string.lower(strtrim(msg or ""))

    if msg == "shop" then
        ns.ShoppingUI:Toggle()

    elseif msg == "mats" or msg == "materials" then
        if ns.MaterialsUI then
            ns.MaterialsUI:Toggle()
        end

    elseif msg == "buffs" or msg == "wb" then
        if ns.WorldBuffsUI then
            ns.WorldBuffsUI:Toggle()
        end

    elseif msg == "alt" or msg == "alts" then
        if ns.AltCheckUI then
            ns.AltCheckUI:Toggle()
        end

    elseif msg == "report" then
        ns.ChatReport:Send(nil)

    elseif msg == "minimap" then
        ns.Minimap:ToggleIcon()

    elseif msg == "resetui" then
        if ns.UI.ResetAllWindowLayouts then
            ns.UI:ResetAllWindowLayouts()
        end

    elseif msg == "test" then
        if ns.Tests then
            ns.Tests:RunAll()
        end

    elseif msg == "debugboon" then
        if ns.WorldBuffs and ns.WorldBuffs.DebugPrintBoonLines then
            ns.WorldBuffs:DebugPrintBoonLines()
        end

    elseif msg == "help" then
        ns.UI:Print("Commands:")
        print("  |cffffffff/ac|r - Toggle main consumables tracker window")
        print("  |cffffffff/ac shop|r - Toggle Vendor & AH shopping list")
        print("  |cffffffff/ac mats|r - Toggle raw crafting materials window")
        print("  |cffffffff/ac buffs|r - Toggle World Buffs & Chronoboon checklist")
        print("  |cffffffff/ac alt|r - Check bags/bank of another character")
        print("  |cffffffff/ac report|r - Post missing items & mandatory buffs to chat")
        print("  |cffffffff/ac minimap|r - Show or hide the minimap icon")
        print("  |cffffffff/ac resetui|r - Reset saved window positions and sizes")
        print("  |cffffffff/ac test|r - Run non-destructive in-game unit tests")

    else
        ns.MainUI:Toggle()
    end
end
