local addonName, ns = ...

ns.RaidTemplates:RegisterCategory("Naxxramas (Naxx)", {
    {
        name = "Naxx - Melee / Hunter",
        mandatoryBuffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_AP", "DMT_STAM" },
        optionalBuffs = { "WARCHIEF", "DMF" },
        items = {
            { itemID = 184937, needed = 2 },  -- Chronoboon Displacer
            { itemID = 13452,  needed = 10 }, -- Elixir of the Mongoose
            { itemID = 12451,  needed = 10 }, -- Juju Power
            { itemID = 12460,  needed = 10 }, -- Juju Might
            { itemID = 12820,  needed = 10 }, -- Winterfall Firewater
            { itemID = 13456,  needed = 10 }, -- Greater Frost Protection Potion
            { itemID = 13459,  needed = 8 },  -- Greater Shadow Protection Potion
            { itemID = 13458,  needed = 4 },  -- Greater Nature Protection Potion
            { itemID = 13457,  needed = 4 },  -- Greater Fire Protection Potion
            { itemID = 3387,   needed = 5 },  -- Limited Invulnerability Potion
            { itemID = 9030,   needed = 5 },  -- Restorative Potion
            { itemID = 13442,  needed = 15 }, -- Mighty Rage Potion
            { itemID = 10646,  needed = 15 }, -- Goblin Sapper Charge
            { itemID = 18641,  needed = 20 }, -- Dense Dynamite
            { itemID = 18262,  needed = 4 },  -- Elemental Sharpening Stone
            { itemID = 20452,  needed = 20 }, -- Smoked Desert Dumplings
            { itemID = 14530,  needed = 40 }, -- Heavy Runecloth Bandage
        }
    },
    {
        name = "Naxx - Tank",
        mandatoryBuffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_AP", "DMT_STAM" },
        optionalBuffs = { "WARCHIEF", "DMF" },
        items = {
            { itemID = 184937, needed = 2 },  -- Chronoboon Displacer
            { itemID = 13510,  needed = 3 },  -- Flask of the Titans
            { itemID = 13445,  needed = 12 }, -- Elixir of Superior Defense
            { itemID = 3825,   needed = 12 }, -- Elixir of Fortitude
            { itemID = 12451,  needed = 10 }, -- Juju Power
            { itemID = 12820,  needed = 10 }, -- Winterfall Firewater
            { itemID = 13456,  needed = 12 }, -- Greater Frost Protection Potion
            { itemID = 13459,  needed = 8 },  -- Greater Shadow Protection Potion
            { itemID = 13458,  needed = 4 },  -- Greater Nature Protection Potion
            { itemID = 13457,  needed = 4 },  -- Greater Fire Protection Potion
            { itemID = 13446,  needed = 15 }, -- Major Healing Potion
            { itemID = 10646,  needed = 15 }, -- Goblin Sapper Charge
            { itemID = 20452,  needed = 20 }, -- Smoked Desert Dumplings
        }
    },
    {
        name = "Naxx - Caster / Healer",
        mandatoryBuffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMT_AP", "DMT_STAM" },
        optionalBuffs = { "DMF" },
        items = {
            { itemID = 184937, needed = 2 },  -- Chronoboon Displacer
            { itemID = 13512,  needed = 2 },  -- Flask of Supreme Power
            { itemID = 13511,  needed = 1 },  -- Flask of Distilled Wisdom
            { itemID = 13454,  needed = 10 }, -- Greater Arcane Elixir
            { itemID = 20007,  needed = 10 }, -- Mageblood Potion
            { itemID = 20749,  needed = 3 },  -- Brilliant Wizard Oil
            { itemID = 20748,  needed = 3 },  -- Brilliant Mana Oil
            { itemID = 13456,  needed = 10 }, -- Greater Frost Protection Potion
            { itemID = 13459,  needed = 8 },  -- Greater Shadow Protection Potion
            { itemID = 13458,  needed = 4 },  -- Greater Nature Protection Potion
            { itemID = 13444,  needed = 25 }, -- Major Mana Potion
            { itemID = 12662,  needed = 20 }, -- Demonic Rune
            { itemID = 10646,  needed = 10 }, -- Goblin Sapper Charge
            { itemID = 13928,  needed = 20 }, -- Nightfin Soup
        }
    },
})
