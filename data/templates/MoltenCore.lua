local addonName, ns = ...

ns.RaidTemplates:RegisterCategory("Molten Core (MC)", {
    {
        name = "MC - Melee / Hunter",
        optionalbuffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_AP" },
        items = {
            { itemID = 13452, needed = 5 },  -- Elixir of the Mongoose
            { itemID = 9206,  needed = 5 },  -- Elixir of Giants
            { itemID = 12820, needed = 5 },  -- Winterfall Firewater
            { itemID = 13457, needed = 5 },  -- Greater Fire Protection Potion
            { itemID = 5634,  needed = 3 },  -- Free Action Potion
            { itemID = 9030,  needed = 3 },  -- Restorative Potion
            { itemID = 13442, needed = 5 },  -- Mighty Rage Potion
            { itemID = 10646, needed = 5 },  -- Goblin Sapper Charge
            { itemID = 13931, needed = 10 }, -- Grilled Squid
            { itemID = 14530, needed = 20 }, -- Heavy Runecloth Bandage
        }
    },
    {
        name = "MC - Tank",
        optionalbuffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_AP", "DMT_STAM" },
        items = {
            { itemID = 13510, needed = 1 },  -- Flask of the Titans
            { itemID = 13445, needed = 6 },  -- Elixir of Superior Defense
            { itemID = 3825,  needed = 6 },  -- Elixir of Fortitude
            { itemID = 12451, needed = 5 },  -- Juju Power
            { itemID = 13457, needed = 6 },  -- Greater Fire Protection Potion
            { itemID = 13446, needed = 5 },  -- Major Healing Potion
            { itemID = 13442, needed = 5 },  -- Mighty Rage Potion
            { itemID = 10646, needed = 5 },  -- Goblin Sapper Charge
            { itemID = 20452, needed = 10 }, -- Smoked Desert Dumplings
            { itemID = 14530, needed = 20 }, -- Heavy Runecloth Bandage
        }
    },
    {
        name = "MC - Caster DPS",
        optionalbuffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_CRIT" },
        items = {
            { itemID = 13512, needed = 1 },  -- Flask of Supreme Power
            { itemID = 13454, needed = 5 },  -- Greater Arcane Elixir
            { itemID = 21546, needed = 5 },  -- Elixir of Greater Firepower
            { itemID = 20749, needed = 2 },  -- Brilliant Wizard Oil
            { itemID = 13457, needed = 5 },  -- Greater Fire Protection Potion
            { itemID = 13444, needed = 10 }, -- Major Mana Potion
            { itemID = 12662, needed = 5 },  -- Demonic Rune
            { itemID = 13928, needed = 10 }, -- Nightfin Soup
        }
    },
    {
        name = "MC - Healer",
        optionalbuffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_CRIT" },
        items = {
            { itemID = 13511, needed = 1 },  -- Flask of Distilled Wisdom
            { itemID = 20007, needed = 5 },  -- Mageblood Potion
            { itemID = 13447, needed = 5 },  -- Elixir of the Sages
            { itemID = 20748, needed = 2 },  -- Brilliant Mana Oil
            { itemID = 13457, needed = 5 },  -- Greater Fire Protection Potion
            { itemID = 13444, needed = 15 }, -- Major Mana Potion
            { itemID = 12662, needed = 10 }, -- Demonic Rune
            { itemID = 13928, needed = 10 }, -- Nightfin Soup
        }
    },
})
