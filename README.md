# AccountConsumes (WoW Classic)

**AccountConsumes** is a modular World of Warcraft Classic addon that tracks your needed and available consumables, raw crafting materials, and World Buffs across every character and bank on your account.

---

## Features

* **Account-Wide Inventory Pooling:** Automatically scans bags and banks across every character you log into and calculates total available vs. missing quantities.
* **Multiple Raid & Character Profiles:** Create, rename, duplicate, reset, or delete separate lists per raid tier or per character (`CharName-Realm`), with optional **Auto-Switch on Login**.
* **Curated Raid & World Buff Templates:** Load ready-made preset lists for **World Buffs & Engineering**, **Molten Core**, **Blackwing Lair**, **AQ40**, and **Naxxramas** (by role), or **Shift-Click** any template to merge it into your active list.
* **World Buffs & Chronoboon Checklist:** Tracks **Onyxia/Nefarian**, **Heart of Hakkar (Zandalar)**, **Songflower Serenade**, **Darkmoon Faire (Sayge)**, **Dire Maul Tribute**, and **Warchief's Blessing**—detecting both active player buffs and buffs stored inside a **Supercharged Chronoboon Displacer**. Supports per-buff **Mandatory / Optional / Off** priority rules and raid presets.
* **Raw Crafting Materials Tracker & Custom Recipe Editor:** Aggregates herbs, vials, engineering parts, weapon oils/stones, and cooking ingredients required for your consumables, plus an in-game **Custom Recipe Editor** to define or override recipes.
* **Vendor & Auction House Shopping List:** Automatically pops up at Vendors and the Auction House showing only missing items—click a row to search the AH or buy directly from a vendor.
* **Combined Chat Reporting:** Post missing consumables and missing **Mandatory** World Buffs to `/raid`, `/party`, `/guild`, `/say`, or `/whisper` with automatic 255-character message chunking.
* **Item Tooltip Integration:** Displays `Available / Needed` counts and per-character breakdowns whenever you hover over tracked items in your bags, bank, AH, or chat links.
* **Export & Import (Share Strings & CSV):** Share profiles via compact `AC1:` strings or export/import spreadsheets in CSV format.
* **Resizable UI Windows:** Every tracker, shopping list, materials window, and modal editor includes a bottom-right drag grip with responsive row layouts.
* **Titan Panel & Minimap Support:** Native `LibDataBroker-1.1` (with live `Ready` / `X Missing` Titan bar text) and `LibDBIcon-1.0` integration, plus a standalone draggable minimap button fallback.

---

## Slash Commands

| Command | Description |
| :--- | :--- |
| `/ac` or `/consumes` | Toggle the main AccountConsumes tracker window. |
| `/ac shop` | Toggle the compact Vendor / Auction House Shopping List. |
| `/ac mats` | Toggle the Raw Crafting Materials window. |
| `/ac buffs` or `/ac wb` | Toggle the World Buffs Checklist window. |
| `/ac report` | Post missing consumables and mandatory World Buffs to chat. |
| `/ac minimap` | Show or hide the minimap icon. |
| `/ac test` | Run the non-destructive in-game unit and smoke test suite. |
| `/ac help` | Print available commands in chat. |

---

## Installation & Packaging

### From a Packaged Release (CurseForge / GitHub Releases)
1. Extract the `AccountConsumes` folder into your `World of Warcraft\_classic_era_\Interface\AddOns\` directory.
2. Restart WoW or type `/reload` in-game.

### From Source (Git Repository)
1. Place **LibStub**, **CallbackHandler-1.0**, **LibDataBroker-1.1**, and **LibDBIcon-1.0** inside `AccountConsumes/libs/` (matching `embeds.xml`), **or** package via the [BigWigsMods Packager](https://github.com) using `.pkgmeta`.
2. *(Optional)* If `libs/` is omitted and no other LDB addon is active, AccountConsumes automatically uses its standalone draggable minimap button.

### Enabling on Titan Panel
1. Right-click anywhere on your **Titan Panel** bar.
2. Go to **Plugins -> Information** (or **General**) and check **Consumes**.
3. **Left-Click** the Titan button to toggle the main tracker; **Right-Click** to toggle the Shopping List.

---

## Project Structure

```text
AccountConsumes/
├── AccountConsumes.toc           # Addon manifest & load order
├── embeds.xml                    # Embedded LibStub / LDB / LibDBIcon loader
├── .pkgmeta                      # CurseForge & BigWigs Packager configuration
├── .github/workflows/release.yml # Automated Lua 5.1 CI tests & release builds
├── core/
│   ├── Init.lua                  # Addon namespace & C_Item API wrappers
│   └── Core.lua                  # Event listeners & /ac slash commands
├── data/
│   ├── Database.lua              # SavedVariables initialization & settings
│   ├── Profiles.lua              # Profile creation, renaming, cloning & switching
│   ├── Inventory.lua             # Bag/bank scanning, pooling & material math
│   ├── Recipes.lua               # Built-in Classic recipes & custom overrides
│   ├── RaidTemplates.lua         # Raid template registry & apply/merge helpers
│   ├── WorldBuffs.lua            # Aura & Chronoboon scanning + Mandatory/Optional rules
│   └── templates/
│       ├── WorldBuffsAndEngi.lua # World Buffs, Chronoboons, Engineering & Weapon Kits
│       ├── MoltenCore.lua        # MC role presets
│       ├── BlackwingLair.lua     # BWL role presets
│       ├── AhnQiraj.lua          # AQ40 role presets
│       └── Naxxramas.lua         # Naxxramas role presets
├── features/
│   ├── ChatReport.lua            # 255-char chat splitting & channel menu
│   ├── ExportImport.lua          # AC1 share string & CSV serialization/import
│   ├── Minimap.lua               # Titan Panel (LDB) & standalone minimap button
│   └── Tooltip.lua               # GameTooltip & ItemRefTooltip hooks
├── ui/
│   ├── UIHelpers.lua             # Movable/resizable frame, button & scroll factories
│   ├── MainControls.lua          # Profile dropdown, Manage List menu & Add Item bar
│   ├── MainUI.lua                # Main tracker window, search/sort & inline edit
│   ├── ShoppingUI.lua            # Vendor & Auction House shopping list
│   ├── RecipeEditorUI.lua        # In-game custom recipe modal editor
│   ├── MaterialsUI.lua           # Raw crafting materials tracker window
│   └── WorldBuffsUI.lua          # World Buffs checklist & priority selector
└── tests/
    ├── WoWMocks.lua              # Offline Lua CLI WoW API shims
    ├── TestHelpers.lua           # Assertions, deep-copy & suite registry
    ├── Suite_Core.lua            # Profile, item, pooling & import/export tests
    ├── Suite_Materials.lua       # Recipe aggregation & yield batching tests
    ├── Suite_ChatReport.lua      # Auto-channel & 255-char chunking tests
    ├── Suite_WorldBuffs.lua      # Buff priority cycling, presets & missing filters
    └── Runner.lua                # Unified in-game (/ac test) & CLI test runner
```

---

## Running Unit Tests

* **In-Game:** Type `/ac test` in chat. Your `SavedVariables` are snapshotted before execution and restored afterward so live data is never altered.
* **Offline Terminal (Lua 5.1+):**
  ```bash
  lua tests/Runner.lua
  ```
