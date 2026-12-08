local addonName, ns = ...

ns.RaidTemplates:RegisterCategory("Blackwing Lair (BWL)", {
    {
        name = "BWL - Melee / Hunter",
        buffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_AP", "DMT_STAM" },
        items = {
            { itemID = 13452, needed = 6 },  -- Elixir of the Mongoose
            { itemID = 12451, needed = 6 },  -- Juju Power
            { itemID = 12460, needed = 6 },  -- Juju Might
            { itemID = 12820, needed = 6 },  -- Winterfall Firewater
            { itemID = 13457, needed = 6 },  -- Greater Fire Protection Potion
            { itemID = 13459, needed = 2 },  -- Greater Shadow Protection Potion
            { itemID = 9030,  needed = 5 },  -- Restorative Potion
            { itemID = 13442, needed = 8 },  -- Mighty Rage Potion
            { itemID = 10646, needed = 8 },  -- Goblin Sapper Charge
            { itemID = 18641, needed = 10 }, -- Dense Dynamite
            { itemID = 13931, needed = 10 }, -- Grilled Squid
            { itemID = 14530, needed = 20 }, -- Heavy Runecloth Bandage
        }
    },
    {
        name = "BWL - Tank",
        buffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_AP", "DMT_STAM" },
        items = {
            { itemID = 13510, needed = 2 },  -- Flask of the Titans
            { itemID = 13445, needed = 8 },  -- Elixir of Superior Defense
            { itemID = 3825,  needed = 8 },  -- Elixir of Fortitude
            { itemID = 12451, needed = 6 },  -- Juju Power
            { itemID = 12820, needed = 6 },  -- Winterfall Firewater
            { itemID = 13457, needed = 8 },  -- Greater Fire Protection Potion
            { itemID = 13459, needed = 3 },  -- Greater Shadow Protection Potion
            { itemID = 9030,  needed = 5 },  -- Restorative Potion
            { itemID = 13446, needed = 8 },  -- Major Healing Potion
            { itemID = 10646, needed = 8 },  -- Goblin Sapper Charge
            { itemID = 20452, needed = 10 }, -- Smoked Desert Dumplings
        }
    },
    {
        name = "BWL - Caster / Healer",
        buffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_CRIT", "DMT_STAM" },
        items = {
            { itemID = 13512, needed = 1 },  -- Flask of Supreme Power
            { itemID = 13454, needed = 6 },  -- Greater Arcane Elixir
            { itemID = 20007, needed = 6 },  -- Mageblood Potion
            { itemID = 20749, needed = 2 },  -- Brilliant Wizard Oil
            { itemID = 13457, needed = 6 },  -- Greater Fire Protection Potion
            { itemID = 13459, needed = 2 },  -- Greater Shadow Protection Potion
            { itemID = 9030,  needed = 4 },  -- Restorative Potion
            { itemID = 13444, needed = 15 }, -- Major Mana Potion
            { itemID = 12662, needed = 10 }, -- Demonic Rune
            { itemID = 10646, needed = 6 },  -- Goblin Sapper Charge
            { itemID = 13928, needed = 10 }, -- Nightfin Soup
        }
    },
})
