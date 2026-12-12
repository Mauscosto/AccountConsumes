local addonName, ns = ...
if type(ns) == "table" then return end

local unpackFn = _G["unpack"] or table["unpack"]
local loadfileFn = _G["loadfile"]

local function DefineMock(name, fn)
    rawset(_G, name, fn)
end

DefineMock("strtrim", _G["strtrim"] or function(s)
    return (string.gsub(s or "", "^%s*(.-)%s*$", "%1"))
end)

DefineMock("wipe", _G["wipe"] or function(t)
    for k in pairs(t) do t[k] = nil end
    return t
end)

DefineMock("UnitName", function() return "TestChar" end)
DefineMock("GetRealmName", function() return "TestRealm" end)
DefineMock("GetItemCount", function() return 0 end)

local MOCK_ITEMS = {
    [13445] = "Elixir of Superior Defense",
    [13452] = "Elixir of the Mongoose",
    [3825]  = "Elixir of Fortitude",
}

DefineMock("GetItemInfo", function(query)
    local id = tonumber(query)
    if not id and type(query) == "string" then
        id = tonumber(string.match(query, "item:(%d+)"))
        if not id then
            for k, v in pairs(MOCK_ITEMS) do
                if string.lower(v) == string.lower(query) then id = k; break end
            end
        end
    end
    if id and MOCK_ITEMS[id] then
        local name = MOCK_ITEMS[id]
        return name, string.format("|cffffffff|Hitem:%d::::::::60:::::::|h[%s]|h|r", id, name)
    end
    return nil
end)

local function CreateMockFrame(name)
    local f = {
        _name = name,
        _width = 400,
        _height = 350,
    }
    local noop = function() end
    local methods = {
        "SetPoint", "ClearAllPoints", "SetMovable", "EnableMouse", "RegisterForDrag",
        "RegisterForClicks", "SetScript", "Show", "Hide", "SetFrameStrata",
        "SetJustifyH", "SetText", "SetMultiLine", "SetFontObject",
        "SetAutoFocus", "SetNumeric", "SetScrollChild", "SetFocus", "HighlightText",
        "SetOwner", "SetClampedToScreen", "SetResizable", "SetResizeBounds",
        "SetMinResize", "SetMaxResize", "SetNormalTexture", "SetHighlightTexture",
        "SetPushedTexture", "StartMoving", "StartSizing", "StopMovingOrSizing"
    }
    for _, m in ipairs(methods) do f[m] = noop end

    f.SetSize = function(self, w, h)
        self._width = w or self._width
        self._height = h or self._height
    end
    f.SetWidth = function(self, w) self._width = w or self._width end
    f.SetHeight = function(self, h) self._height = h or self._height end
    f.GetWidth = function(self) return self._width end
    f.GetHeight = function(self) return self._height end
    f.GetName = function(self) return self._name end
    f.GetPoint = function() return "CENTER", nil, "CENTER", 0, 0 end
    f.IsShown = function() return false end
    f.GetText = function() return "" end
    f.GetParent = function() return f end
    f.TitleText = { SetText = noop }
    f.CreateFontString = function() return CreateMockFrame() end
    return f
end

DefineMock("UIParent", CreateMockFrame("UIParent"))
DefineMock("CreateFrame", function(_, name) return CreateMockFrame(name) end)

local origPrint = print
DefineMock("print", function(...)
    local args = { ... }
    for i, v in ipairs(args) do
        if type(v) == "string" then
            args[i] = string.gsub(string.gsub(v, "|cff%x%x%x%x%x%x", ""), "|r", "")
        end
    end
    origPrint(unpackFn(args))
end)

local Mocks = {}
function Mocks:Bootstrap(addonDir)
    local newNS = {}
    local modules = {
        "core/Init.lua",
        "data/Database.lua",
        "data/Profiles.lua",
        "data/Inventory.lua",
        "data/Recipes.lua",
        "data/RaidTemplates.lua",
        "data/WorldBuffs.lua",
        "data/AltCheck.lua",
        "ui/UIHelpers.lua",
        "features/ChatReport.lua",
        "features/ExportImport.lua",
    }
    for _, file in ipairs(modules) do
        local chunk, err = loadfileFn(addonDir .. file)
        if not chunk then error("CLI failed to load " .. file .. ": " .. tostring(err)) end
        chunk("AccountConsumes", newNS)
    end
    newNS.DB:Init()
    return newNS
end

return Mocks
