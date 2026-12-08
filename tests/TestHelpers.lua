local addonName, ns = ...
ns.TestHelpers = {}
local H = ns.TestHelpers

H.RegisteredSuites = {}

function H:Register(name, fn)
    table.insert(self.RegisteredSuites, { name = name, fn = fn })
end

function H:DeepCopy(orig)
    if type(orig) ~= "table" then return orig end
    local copy = {}
    for k, v in pairs(orig) do
        copy[self:DeepCopy(k)] = self:DeepCopy(v)
    end
    return copy
end

function H:Assert(condition, message)
    if not condition then
        error(message or "Assertion failed", 2)
    end
end

function H:AssertEqual(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: expected '%s', got '%s'",
            label or "Mismatch", tostring(expected), tostring(actual)), 2)
    end
end
