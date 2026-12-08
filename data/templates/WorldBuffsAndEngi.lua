local addonName, ns = ...

ns.RaidTemplates:RegisterCategory("World Buffs & Engineering", {
    {
        name = "World Buffs - General",
        buffs = { "ONY_NEF", "HOH", "SONGFLOWER", "DMF", "DMT_AP", "DMT_CRIT", "DMT_STAM" },
        items = {
            { itemID = 184937, needed = 2 },  -- Chronoboon Displacer
            { itemID = 12820,  needed = 5 },  -- Winterfall Firewater
            { itemID = 12451,  needed = 5 },  -- Juju Power
            { itemID = 12460,  needed = 5 },  -- Juju Might
            { itemID = 8410,   needed = 3 },  -- R.O.I.D.S.
            { itemID = 8412,   needed = 3 },  -- Ground Scorpok Assay
            { itemID = 8423,   needed = 3 },  -- Cerebral Cortex Compound
        }
    },
    {
        name = "Engineering & Weapon Kits (Melee/Tank)",
        items = {
            { itemID = 10646, needed = 10 }, -- Goblin Sapper Charge
            { itemID = 18641, needed = 20 }, -- Dense Dynamite
            { itemID = 18262, needed = 4 },  -- Elemental Sharpening Stone
            { itemID = 12404, needed = 4 },  -- Dense Sharpening Stone
            { itemID = 12643, needed = 4 },  -- Dense Weightstone
        }
    },
    {
        name = "Engineering & Weapon Oils (Caster/Healer)",
        items = {
            { itemID = 10646, needed = 10 }, -- Goblin Sapper Charge
            { itemID = 18641, needed = 20 }, -- Dense Dynamite
            { itemID = 20749, needed = 2 },  -- Brilliant Wizard Oil
            { itemID = 20748, needed = 2 },  -- Brilliant Mana Oil
        }
    },
})
