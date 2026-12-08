local addonName, ns = ...
local H = ns.TestHelpers

-- Helper to temporarily mock C_ChatInfo.SendChatMessage & group/target globals,
-- restoring everything safely even if an assertion fails.
local function WithChatMocks(mockState, fn)
    local sentMessages = {}

    local origCChat = _G["C_ChatInfo"]
    local origIsInRaid = _G["IsInRaid"]
    local origIsInGroup = _G["IsInGroup"]
    local origIsInGuild = _G["IsInGuild"]
    local origUnitExists = _G["UnitExists"]
    local origUnitIsPlayer = _G["UnitIsPlayer"]
    local origUnitName = _G["UnitName"]
    local origGetItemCountSafe = ns.DB.GetItemCountSafe

    _G["C_ChatInfo"] = {
        SendChatMessage = function(msg, chatType, languageID, target)
            table.insert(sentMessages, {
                msg = msg,
                chatType = chatType,
                languageID = languageID,
                target = target,
            })
        end
    }

    _G["IsInRaid"] = function() return mockState.inRaid or false end
    _G["IsInGroup"] = function() return mockState.inGroup or false end
    _G["IsInGuild"] = function() return mockState.inGuild or false end
    _G["UnitExists"] = function(unit)
        if unit == "target" then return mockState.hasTarget or false end
        return false
    end
    _G["UnitIsPlayer"] = function(unit)
        if unit == "target" then return mockState.targetIsPlayer or false end
        return false
    end
    _G["UnitName"] = function(unit)
        if unit == "target" then return mockState.targetName end
        return "TestChar"
    end

    -- Prevent ScanCharacterInventory() inside GetMissingItems() from zeroing mocked counts
    ns.DB.GetItemCountSafe = function(_, itemID)
        return (mockState.charBagCounts and mockState.charBagCounts[itemID]) or 0
    end

    local ok, err = pcall(fn, sentMessages)

    -- Restore globals & methods
    _G["C_ChatInfo"] = origCChat
    _G["IsInRaid"] = origIsInRaid
    _G["IsInGroup"] = origIsInGroup
    _G["IsInGuild"] = origIsInGuild
    _G["UnitExists"] = origUnitExists
    _G["UnitIsPlayer"] = origUnitIsPlayer
    _G["UnitName"] = origUnitName
    ns.DB.GetItemCountSafe = origGetItemCountSafe

    if not ok then
        error(err, 2)
    end
end

H:Register("ChatReport: Skips Sending When Fully Stocked", function()
    ns.DB:CreateProfile("TestReport_Stocked")
    ns.DB:AddOrUpdateItem(13452, 5)
    AccountConsumesDB.inventory = {}

    WithChatMocks({ inRaid = true, charBagCounts = { [13452] = 5 } }, function(sent)
        ns.ChatReport:Send()
        H:AssertEqual(#sent, 0, "No chat messages sent when stocked")
    end)
end)

H:Register("ChatReport: Auto-Channel Detection & Formatting", function()
    ns.DB:CreateProfile("TestReport_Raid")
    ns.DB:AddOrUpdateItem(13452, 10)
    AccountConsumesDB.inventory = {}

    -- 1. Raid takes priority
    WithChatMocks({ inRaid = true, inGroup = true, inGuild = true, charBagCounts = { [13452] = 3 } }, function(sent)
        ns.ChatReport:Send()
        H:AssertEqual(#sent, 1, "Single line sent for 1 missing item")
        H:AssertEqual(sent[1].chatType, "RAID", "Auto-selected RAID channel")
        H:Assert(string.find(sent[1].msg, "[AccountConsumes - TestReport_Raid] Missing: 7x", 1, true) ~= nil,
            "Formatted header and missing count (10 - 3 = 7)")
    end)

    -- 2. Party when not in raid
    WithChatMocks({ inRaid = false, inGroup = true, inGuild = true }, function(sent)
        ns.ChatReport:Send()
        H:AssertEqual(sent[1].chatType, "PARTY", "Auto-selected PARTY channel")
    end)

    -- 3. Guild when solo in guild
    WithChatMocks({ inRaid = false, inGroup = false, inGuild = true }, function(sent)
        ns.ChatReport:Send()
        H:AssertEqual(sent[1].chatType, "GUILD", "Auto-selected GUILD channel")
    end)

    -- 4. Say fallback when solo & unguilded
    WithChatMocks({ inRaid = false, inGroup = false, inGuild = false }, function(sent)
        ns.ChatReport:Send()
        H:AssertEqual(sent[1].chatType, "SAY", "Auto-selected SAY fallback channel")
    end)
end)

H:Register("ChatReport: 255-Character Message Splitting", function()
    ns.DB:CreateProfile("TestReport_LongList")
    AccountConsumesDB.inventory = {}

    -- Add 25 items so the combined link string exceeds WoW's 255-char chat limit
    for i = 1, 25 do
        ns.DB:AddOrUpdateItem(90000 + i, i * 2)
    end

    WithChatMocks({ inRaid = true }, function(sent)
        ns.ChatReport:Send("RAID")
        H:Assert(#sent >= 3, "Split into header + multiple lines (got " .. #sent .. " messages)")
        H:AssertEqual(sent[1].msg, "[AccountConsumes - TestReport_LongList] Missing: ", "First message is standalone header")

        for idx, packet in ipairs(sent) do
            H:AssertEqual(packet.chatType, "RAID", "Chunk #" .. idx .. " sent to RAID")
            H:Assert(#packet.msg <= 255, string.format("Chunk #%d length (%d) <= 255", idx, #packet.msg))
        end
    end)
end)

H:Register("ChatReport: Whisper Target Validation", function()
    ns.DB:CreateProfile("TestReport_Whisper")
    ns.DB:AddOrUpdateItem(13452, 4)
    AccountConsumesDB.inventory = {}

    -- Without target -> should abort and send nothing
    WithChatMocks({ hasTarget = false }, function(sent)
        ns.ChatReport:Send("WHISPER")
        H:AssertEqual(#sent, 0, "Aborted whisper when no target exists")
    end)

    -- With valid player target -> should whisper targetName
    WithChatMocks({ hasTarget = true, targetIsPlayer = true, targetName = "GuildAlchemist" }, function(sent)
        ns.ChatReport:Send("WHISPER")
        H:AssertEqual(#sent, 1, "Sent whisper message")
        H:AssertEqual(sent[1].chatType, "WHISPER", "Channel is WHISPER")
        H:AssertEqual(sent[1].target, "GuildAlchemist", "Whisper target matches UnitName('target')")
    end)
end)
