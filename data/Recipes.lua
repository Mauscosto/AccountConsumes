local addonName, ns = ...
ns.Recipes = {}
local Recipes = ns.Recipes

local BUILTIN_RECIPES = {
    -- Flasks
    [13510] = { yield = 1, mats = { { itemID = 8846, qty = 30, name = "Gromsblood" }, { itemID = 13423, qty = 10, name = "Stonescale Oil" }, { itemID = 13468, qty = 1, name = "Black Lotus" }, { itemID = 18256, qty = 1, name = "Imbued Vial" } } }, -- Flask of the Titans
    [13511] = { yield = 1, mats = { { itemID = 13465, qty = 30, name = "Mountain Silversage" }, { itemID = 13466, qty = 10, name = "Sorrowmoss" }, { itemID = 13468, qty = 1, name = "Black Lotus" }, { itemID = 18256, qty = 1, name = "Imbued Vial" } } }, -- Flask of Distilled Wisdom
    [13512] = { yield = 1, mats = { { itemID = 13463, qty = 30, name = "Dreamfoil" }, { itemID = 13465, qty = 10, name = "Mountain Silversage" }, { itemID = 13468, qty = 1, name = "Black Lotus" }, { itemID = 18256, qty = 1, name = "Imbued Vial" } } }, -- Flask of Supreme Power

    -- Combat & Tank Elixirs
    [13452] = { yield = 1, mats = { { itemID = 13465, qty = 2, name = "Mountain Silversage" }, { itemID = 13466, qty = 2, name = "Sorrowmoss" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Elixir of the Mongoose
    [13445] = { yield = 1, mats = { { itemID = 8838, qty = 2, name = "Sungrass" }, { itemID = 3821, qty = 1, name = "Goldthorn" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Elixir of Superior Defense
    [3825]  = { yield = 1, mats = { { itemID = 3820, qty = 1, name = "Stranglekelp" }, { itemID = 3821, qty = 1, name = "Goldthorn" }, { itemID = 3372, qty = 1, name = "Leaded Vial" } } }, -- Elixir of Fortitude
    [9206]  = { yield = 1, mats = { { itemID = 8839, qty = 1, name = "Blindweed" }, { itemID = 8838, qty = 1, name = "Sungrass" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Elixir of Giants
    [13447] = { yield = 1, mats = { { itemID = 13463, qty = 1, name = "Dreamfoil" }, { itemID = 13465, qty = 1, name = "Mountain Silversage" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Elixir of the Sages

    -- Caster Elixirs
    [13454] = { yield = 1, mats = { { itemID = 13463, qty = 3, name = "Dreamfoil" }, { itemID = 13465, qty = 1, name = "Mountain Silversage" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Greater Arcane Elixir
    [9264]  = { yield = 1, mats = { { itemID = 4625, qty = 3, name = "Firebloom" }, { itemID = 8831, qty = 3, name = "Purple Lotus" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Elixir of Shadow Power
    [21546] = { yield = 1, mats = { { itemID = 4625, qty = 3, name = "Firebloom" }, { itemID = 8838, qty = 1, name = "Sungrass" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Elixir of Greater Firepower
    [17708] = { yield = 1, mats = { { itemID = 13467, qty = 2, name = "Icecap" }, { itemID = 8836, qty = 1, name = "Arthas' Tears" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Elixir of Frost Power
    [20007] = { yield = 1, mats = { { itemID = 13463, qty = 1, name = "Dreamfoil" }, { itemID = 13467, qty = 2, name = "Icecap" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Mageblood Potion

    -- Combat & Protection Potions
    [13442] = { yield = 1, mats = { { itemID = 13463, qty = 2, name = "Dreamfoil" }, { itemID = 13465, qty = 1, name = "Mountain Silversage" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Mighty Rage Potion
    [13444] = { yield = 1, mats = { { itemID = 13463, qty = 2, name = "Dreamfoil" }, { itemID = 13467, qty = 2, name = "Icecap" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Major Mana Potion
    [13446] = { yield = 1, mats = { { itemID = 13464, qty = 2, name = "Golden Sansam" }, { itemID = 13465, qty = 1, name = "Mountain Silversage" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Major Healing Potion
    [9030]  = { yield = 1, mats = { { itemID = 7068, qty = 1, name = "Elemental Fire" }, { itemID = 3356, qty = 1, name = "Kingsblood" }, { itemID = 3372, qty = 1, name = "Leaded Vial" } } }, -- Restorative Potion
    [5634]  = { yield = 1, mats = { { itemID = 3820, qty = 2, name = "Stranglekelp" }, { itemID = 6370, qty = 1, name = "Blackmouth Oil" }, { itemID = 3371, qty = 1, name = "Empty Vial" } } }, -- Free Action Potion
    [3387]  = { yield = 1, mats = { { itemID = 3818, qty = 1, name = "Fadeleaf" }, { itemID = 3356, qty = 1, name = "Kingsblood" }, { itemID = 3372, qty = 1, name = "Leaded Vial" } } }, -- Limited Invulnerability Potion
    [13457] = { yield = 1, mats = { { itemID = 7068, qty = 1, name = "Elemental Fire" }, { itemID = 13463, qty = 1, name = "Dreamfoil" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Greater Fire Protection Potion
    [13458] = { yield = 1, mats = { { itemID = 7069, qty = 1, name = "Elemental Earth" }, { itemID = 13463, qty = 1, name = "Dreamfoil" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Greater Nature Protection Potion
    [13459] = { yield = 1, mats = { { itemID = 3824, qty = 1, name = "Shadow Oil" }, { itemID = 13463, qty = 1, name = "Dreamfoil" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Greater Shadow Protection Potion
    [13456] = { yield = 1, mats = { { itemID = 7070, qty = 1, name = "Elemental Water" }, { itemID = 13463, qty = 1, name = "Dreamfoil" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Greater Frost Protection Potion
    [13461] = { yield = 1, mats = { { itemID = 11176, qty = 1, name = "Dream Dust" }, { itemID = 13463, qty = 1, name = "Dreamfoil" }, { itemID = 8925, qty = 1, name = "Crystal Vial" } } }, -- Greater Arcane Protection Potion

    -- Engineering Explosives & Gadgets
    [10646] = { yield = 1, mats = { { itemID = 4399, qty = 1, name = "Mithril Tube" }, { itemID = 10505, qty = 3, name = "Solid Blasting Powder" }, { itemID = 10561, qty = 1, name = "Unstable Trigger" } } }, -- Goblin Sapper Charge
    [18641] = { yield = 2, mats = { { itemID = 15992, qty = 2, name = "Dense Blasting Powder" }, { itemID = 14047, qty = 3, name = "Runecloth" } } }, -- Dense Dynamite
    [18588] = { yield = 1, mats = { { itemID = 12359, qty = 2, name = "Thorium Bar" }, { itemID = 10561, qty = 1, name = "Unstable Trigger" }, { itemID = 15992, qty = 4, name = "Dense Blasting Powder" } } }, -- EZ-Thro Dynamite II
    [16040] = { yield = 1, mats = { { itemID = 16006, qty = 1, name = "Delicate Arcanite Converter" }, { itemID = 15992, qty = 4, name = "Dense Blasting Powder" }, { itemID = 14047, qty = 1, name = "Runecloth" } } }, -- Arcane Bomb

    -- Blacksmithing Weapon Stones & Enchanting Weapon Oils
    [18262] = { yield = 1, mats = { { itemID = 7069, qty = 2, name = "Elemental Earth" }, { itemID = 12365, qty = 1, name = "Dense Stone" } } }, -- Elemental Sharpening Stone
    [12404] = { yield = 1, mats = { { itemID = 12365, qty = 1, name = "Dense Stone" } } }, -- Dense Sharpening Stone
    [12643] = { yield = 1, mats = { { itemID = 12365, qty = 1, name = "Dense Stone" }, { itemID = 14047, qty = 1, name = "Runecloth" } } }, -- Dense Weightstone
    [20749] = { yield = 1, mats = { { itemID = 14344, qty = 2, name = "Large Brilliant Shard" }, { itemID = 4625, qty = 3, name = "Firebloom" }, { itemID = 18256, qty = 1, name = "Imbued Vial" } } }, -- Brilliant Wizard Oil
    [20748] = { yield = 1, mats = { { itemID = 14344, qty = 2, name = "Large Brilliant Shard" }, { itemID = 8831, qty = 3, name = "Purple Lotus" }, { itemID = 18256, qty = 1, name = "Imbued Vial" } } }, -- Brilliant Mana Oil

    -- Winterspring E'ko Turn-ins (3 E'ko -> 3 Juju)
    [12451] = { yield = 3, mats = { { itemID = 12431, qty = 3, name = "Winterfall E'ko" } } }, -- Juju Power
    [12460] = { yield = 3, mats = { { itemID = 12436, qty = 3, name = "Frostmaul E'ko" } } }, -- Juju Might
    [12455] = { yield = 3, mats = { { itemID = 12432, qty = 3, name = "Shardtooth E'ko" } } }, -- Juju Ember
    [12457] = { yield = 3, mats = { { itemID = 12433, qty = 3, name = "Chillwind E'ko" } } }, -- Juju Chill

    -- Raid Food
    [13928] = { yield = 1, mats = { { itemID = 13759, qty = 1, name = "Raw Nightfin Snapper" }, { itemID = 159, qty = 1, name = "Refreshing Spring Water" } } }, -- Nightfin Soup
    [13931] = { yield = 1, mats = { { itemID = 13755, qty = 1, name = "Winter Squid" }, { itemID = 8952, qty = 1, name = "Roasted Quail" } } }, -- Grilled Squid
    [20452] = { yield = 1, mats = { { itemID = 20424, qty = 1, name = "Sandworm Meat" }, { itemID = 2678, qty = 1, name = "Mild Spices" } } }, -- Smoked Desert Dumplings
    [18254] = { yield = 1, mats = { { itemID = 18255, qty = 1, name = "Runn Tum Tuber" }, { itemID = 2678, qty = 1, name = "Mild Spices" } } }, -- Runn Tum Tuber Surprise
}

function Recipes:GetRecipe(consumableItemID)
    if AccountConsumesDB and AccountConsumesDB.customRecipes and AccountConsumesDB.customRecipes[consumableItemID] then
        return AccountConsumesDB.customRecipes[consumableItemID]
    end
    return BUILTIN_RECIPES[consumableItemID]
end

function Recipes:HasCustomRecipe(consumableItemID)
    return AccountConsumesDB
        and AccountConsumesDB.customRecipes
        and AccountConsumesDB.customRecipes[consumableItemID] ~= nil
end

function Recipes:RegisterCustomRecipe(consumableItemID, yield, mats)
    if not AccountConsumesDB then return end
    AccountConsumesDB.customRecipes = AccountConsumesDB.customRecipes or {}
    AccountConsumesDB.customRecipes[consumableItemID] = {
        yield = math.max(1, math.floor(yield or 1)),
        mats = mats
    }
end

function Recipes:DeleteCustomRecipe(consumableItemID)
    if AccountConsumesDB and AccountConsumesDB.customRecipes then
        AccountConsumesDB.customRecipes[consumableItemID] = nil
    end
end
