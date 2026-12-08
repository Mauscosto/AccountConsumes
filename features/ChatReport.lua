local addonName, ns = ...
ns.ChatReport = {}
local ChatReport = ns.ChatReport

local menuFrame = CreateFrame("Frame", "AccountConsumesReportMenu", UIParent, "UIDropDownMenuTemplate")

local function PostChatLine(msg, channel, target)
    if C_ChatInfo and C_ChatInfo.SendChatMessage then
        C_ChatInfo.SendChatMessage(msg, channel, nil, target)
    end
end

local function SendChunkedSection(header, chunks, channel, target)
    local fullLine = header .. table.concat(chunks, ", ")
    if #fullLine <= 255 then
        PostChatLine(fullLine, channel, target)
        return
    end

    PostChatLine(header, channel, target)
    local line = ""
    for _, chunk in ipairs(chunks) do
        if #line + #chunk + 2 > 250 then
            PostChatLine(line, channel, target)
            line = chunk
        else
            line = (line == "") and chunk or (line .. ", " .. chunk)
        end
    end
    if line ~= "" then
        PostChatLine(line, channel, target)
    end
end

function ChatReport:Send(channel)
    local missingItems = ns.DB:GetMissingItems()
    local missingBuffs = (ns.WorldBuffs and ns.WorldBuffs:GetMissingRequiredBuffs()) or {}
    local profName = ns.DB:GetCurrentProfileName()

    if #missingItems == 0 and #missingBuffs == 0 then
        ns.UI:Print("All consumables and required world buffs are ready! Nothing to report.", "00ff00")
        return
    end

    if not channel then
        if IsInRaid() then channel = "RAID"
        elseif IsInGroup() then channel = "PARTY"
        elseif IsInGuild() then channel = "GUILD"
        else channel = "SAY" end
    end

    local target = nil
    if channel == "WHISPER" then
        if UnitExists("target") and UnitIsPlayer("target") then
            target = UnitName("target")
        else
            ns.UI:Print("Target a friendly player first to whisper your missing list.")
            return
        end
    end

    local itemChunks = {}
    for _, entry in ipairs(missingItems) do
        local link = select(2, ns.DB:GetItemInfoSafe(entry.itemID)) or entry.name
        table.insert(itemChunks, string.format("%dx %s", entry.missing, link))
    end

    local buffNames = {}
    for _, def in ipairs(missingBuffs) do
        table.insert(buffNames, def.shortName or def.name)
    end

    local prefix = string.format("[AccountConsumes - %s] ", profName)

    -- Case 1: Both missing items and missing buffs -> try fitting into one message first
    if #itemChunks > 0 and #buffNames > 0 then
        local combined = prefix
            .. "Missing: " .. table.concat(itemChunks, ", ")
            .. " | Missing Buffs: " .. table.concat(buffNames, ", ")

        if #combined <= 255 then
            PostChatLine(combined, channel, target)
        else
            SendChunkedSection(prefix .. "Missing: ", itemChunks, channel, target)
            SendChunkedSection(prefix .. "Missing Buffs: ", buffNames, channel, target)
        end

    -- Case 2: Only missing consumables
    elseif #itemChunks > 0 then
        SendChunkedSection(prefix .. "Missing: ", itemChunks, channel, target)

    -- Case 3: Only missing World Buffs
    else
        SendChunkedSection(prefix .. "Missing Buffs: ", buffNames, channel, target)
    end
end

function ChatReport:CreateButton(parent)
    local btn = ns.UI:CreateButton(parent, 130, 24, "Report Missing")
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    btn:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            UIDropDownMenu_Initialize(menuFrame, function(_, level)
                local channels = {
                    { text = "Auto (Raid / Party / Guild)", val = nil },
                    { text = "Raid (/raid)", val = "RAID" },
                    { text = "Party (/party)", val = "PARTY" },
                    { text = "Guild (/guild)", val = "GUILD" },
                    { text = "Say (/say)", val = "SAY" },
                    { text = "Whisper Current Target", val = "WHISPER" },
                }
                for _, ch in ipairs(channels) do
                    local info = UIDropDownMenu_CreateInfo()
                    info.text = ch.text
                    info.notCheckable = true
                    info.func = function() ChatReport:Send(ch.val) end
                    UIDropDownMenu_AddButton(info, level)
                end
            end, "MENU")
            ToggleDropDownMenu(1, nil, menuFrame, self, 0, 0)
        else
            ChatReport:Send(nil)
        end
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Report Missing Consumables & Buffs")
        GameTooltip:AddLine("|cff00ff00Left-Click:|r Auto-post to Raid / Party / Guild", 1, 1, 1)
        GameTooltip:AddLine("|cff00ff00Right-Click:|r Choose specific chat channel", 1, 1, 1)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    return btn
end
