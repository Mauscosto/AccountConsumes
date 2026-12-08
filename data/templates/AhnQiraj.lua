local addonName, ns = ...

ns.RaidTemplates:RegisterCategory("Temple of Ahn'Qiraj (AQ40)", {
    {
        name = "AQ40 - Melee / Hunter",
        buffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMF", "DMT_AP", "DMT_STAM" },
        items = {
            { itemID = 13452, needed = 8 },  -- Elixir of the Mongoose
            { itemID = 12451, needed = 8 },  -- Juju Power
            { itemID = 12460, needed = 8 },  -- Juju Might
            { itemID = 12820, needed = 8 },  -- Winterfall Firewater
            { itemID = 13458, needed = 10 }, -- Greater Nature Protection Potion
            { itemID = 13459, needed = 4 },  -- Greater Shadow Protection Potion
            { itemID = 5634,  needed = 4 },  -- Free Action Potion
            { itemID = 3387,  needed = 3 },  -- Limited Invulnerability Potion
            { itemID = 13442, needed = 10 }, -- Mighty Rage Potion
            { itemID = 10646, needed = 10 }, -- Goblin Sapper Charge
            { itemID = 18641, needed = 20 }, -- Dense Dynamite
            { itemID = 20452, needed = 15 }, -- Smoked Desert Dumplings
            { itemID = 14530, needed = 30 }, -- Heavy Runecloth Bandage
        }
    },
    {
        name = "AQ40 - Tank",
        buffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMF", "DMT_AP", "DMT_STAM" },
        items = {
            { itemID = 13510, needed = 2 },  -- Flask of the Titans
            { itemID = 13445, needed = 10 }, -- Elixir of Superior Defense
            { itemID = 3825,  needed = 10 }, -- Elixir of Fortitude
            { itemID = 12451, needed = 8 },  -- Juju Power
            { itemID = 13458, needed = 10 }, -- Greater Nature Protection Potion
            { itemID = 13459, needed = 5 },  -- Greater Shadow Protection Potion
            { itemID = 13456, needed = 4 },  -- Greater Frost Protection Potion
            { itemID = 13446, needed = 10 }, -- Major Healing Potion
            { itemID = 10646, needed = 10 }, -- Goblin Sapper Charge
            { itemID = 20452, needed = 15 }, -- Smoked Desert Dumplings
        }
    },
    {
        name = "AQ40 - Caster / Healer",
        buffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMF", "DMT_CRIT", "DMT_STAM" },
        items = {
            { itemID = 13512, needed = 2 },  -- Flask of Supreme Power
            { itemID = 13454, needed = 8 },  -- Greater Arcane Elixir
            { itemID = 20007, needed = 8 },  -- Mageblood Potion
            { itemID = 20749, needed = 2 },  -- Brilliant Wizard Oil
            { itemID = 13458, needed = 10 }, -- Greater Nature Protection Potion
            { itemID = 13459, needed = 4 },  -- Greater Shadow Protection Potion
            { itemID = 13444, needed = 20 }, -- Major Mana Potion
            { itemID = 12662, needed = 15 }, -- Demonic Rune
            { itemID = 10646, needed = 8 },  -- Goblin Sapper Charge
            { itemID = 13928, needed = 15 }, -- Nightfin Soup
        }
    },
})
