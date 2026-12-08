local addonName, ns = ...
ns.ShoppingUI = {}
local ShoppingUI = ns.ShoppingUI

local shopRows = {}

local shopFrame = ns.UI:CreateMovableFrame(
    "AccountConsumesShopFrame", 310, 320, "Shopping List (Missing)",
    "TOPLEFT", UIParent, "TOPLEFT", 40, -140
)
local _, shopChild = ns.UI:CreateScrollArea(shopFrame, 12, -32, -30, 16, 255)

local function ResizeShopRows()
    local rowWidth = math.max(200, shopFrame:GetWidth() - 50)
    shopChild:SetWidth(rowWidth)
    for _, row in ipairs(shopRows) do
        row:SetWidth(rowWidth)
        row.text:SetWidth(rowWidth - 8)
    end
end

ns.UI:MakeResizable(shopFrame, 260, 220, 650, 750, ResizeShopRows)

local function GetOrCreateShopRow(index)
    if shopRows[index] then return shopRows[index] end

    local rowWidth = math.max(200, shopFrame:GetWidth() - 50)
    local row = CreateFrame("Button", nil, shopChild)
    row:SetSize(rowWidth, 24)
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", 4, 0)
    row.text:SetWidth(rowWidth - 8)
    row.text:SetJustifyH("LEFT")

    shopRows[index] = row
    return row
end

function ShoppingUI:Refresh()
    local missingList = ns.DB:GetMissingItems()
    shopFrame.TitleText:SetText("Shop: " .. ns.DB:GetCurrentProfileName())

    for _, row in ipairs(shopRows) do row:Hide() end

    if #missingList == 0 then
        local row = GetOrCreateShopRow(1)
        row:SetPoint("TOPLEFT", 0, -5)
        row.text:SetText("|cff00ff00All consumables stocked!|r")
        row:SetScript("OnClick", nil)
        row:SetScript("OnEnter", nil)
        row:Show()
        ResizeShopRows()
        return
    end

    local yOffset = -5
    for index, entry in ipairs(missingList) do
        local row = GetOrCreateShopRow(index)
        row:SetPoint("TOPLEFT", 0, yOffset)

        local itemName, itemLink = ns.DB:GetItemInfoSafe(entry.itemID)
        local displayName = itemLink or entry.name
        row.text:SetText(string.format("|cffff5555%dx|r %s", entry.missing, displayName))

        row:SetScript("OnClick", function()
            local searchName = itemName or entry.name
            local browseName = _G["BrowseName"]
            local browseSearch = _G["AuctionFrameBrowse_Search"]

            if browseName and browseName:IsVisible() then
                browseName:SetText(searchName)
                if type(browseSearch) == "function" then
                    browseSearch()
                end
            elseif MerchantFrame and MerchantFrame:IsVisible() then
                for i = 1, GetMerchantNumItems() do
                    local link = GetMerchantItemLink(i)
                    if link and tonumber(string.match(link, "item:(%d+)")) == entry.itemID then
                        local maxStack = GetMerchantItemMaxStack(i)
                        local toBuy = math.min(entry.missing, maxStack)
                        BuyMerchantItem(i, toBuy)
                        ns.UI:Print(string.format("Bought %dx %s", toBuy, displayName), "00ff00")
                        return
                    end
                end
            end
        end)

        ns.UI:AttachItemTooltip(row, entry.itemID, "ANCHOR_RIGHT", function(tooltip)
            tooltip:AddLine(" ")
            tooltip:AddLine("Click to search AH or buy from Vendor", 0, 1, 0)
        end)

        row:Show()
        yOffset = yOffset - 26
    end

    ResizeShopRows()
end

function ShoppingUI:IsShown() return shopFrame:IsShown() end
function ShoppingUI:Show() self:Refresh(); shopFrame:Show() end
function ShoppingUI:Hide() shopFrame:Hide() end
function ShoppingUI:Toggle() if shopFrame:IsShown() then self:Hide() else self:Show() end end
