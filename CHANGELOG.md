# AccountConsumes Changelog

## [v3.1.6] - 2026-12-09

### Added
- Window size & position persistence

### Changed

## [v3.1.5] - 2026-12-08

### Added
- documentation for devs
- AltCheck module

### Changed
- Basic cleanup to make the publish workflow work

## [v3.1.0] - 2026-12-08

### Added
- **World Buffs & Chronoboon Checklist (`/ac buffs`):** Tracks Onyxia/Nefarian, Heart of Hakkar (Zandalar), Songflower Serenade, Darkmoon Faire (Sayge), Dire Maul Tribute, and Warchief's Blessing across active player auras and stored Supercharged Chronoboon Displacers.
- **Per-Raid World Buff Priority Rules:** Cycle individual buffs between **Mandatory**, **Optional**, and **Off**, or apply one-click raid presets (MC, BWL, AQ40, Naxxramas).
- **Built-In Raid & Engineering Templates:** Added role-based presets for World Buffs & Engineering, Molten Core, Blackwing Lair, AQ40, and Naxxramas (click to load as a new list, Shift-click to merge).
- **Raw Crafting Materials & Custom Recipe Editor (`/ac mats`):** Aggregates required herbs, vials, engineering parts, weapon oils/stones, and cooking ingredients across characters, with an in-game editor for custom recipes.
- **Resizable Windows:** Added bottom-right resize grips and responsive row layouts to all tracker, shopping, materials, world buff, and modal windows.
- **Embedded Libraries & CI/CD Pipeline:** Added `embeds.xml`, `.pkgmeta`, and a GitHub Actions workflow running Lua 5.1 unit tests before packaging releases.

### Changed
- **Combined Chat Reporting (`/ac report`):** Now includes missing **Mandatory** World Buffs alongside missing consumables with automatic 255-character message splitting.
- **Titan Panel Integration:** Displays live `Ready` or `X Missing` status text directly on `LibDataBroker` bars.
- **Modern Classic API Compatibility:** Replaced deprecated global item/chat calls with `C_Item` and `C_ChatInfo` namespaces.

### Fixed
- Fixed `StaticPopup` `EditBox` resolution on Classic Era `1.15.x` when creating, renaming, or duplicating profiles.
- Replaced removed `CloseDropDownMenus()` call with a safe menu manager helper when selecting nested raid templates.

---

## [v2.0.0] - 2026-12-01

### Added
- **Character & Raid Profiles:** Support for multiple account-wide lists with rename, duplicate, reset, delete, and auto-switch on login (`CharName-Realm`).
- **Vendor & Auction House Shopping List (`/ac shop`):** Auto-opens at vendors and the AH with click-to-search and click-to-buy support.
- **Export & Import:** Added `AC1:` share strings and multi-format CSV export/import.
- **Item Tooltip Integration:** Displays account-wide `Available / Needed` counts and per-character breakdowns on hovered items.
- **Inline Quick Edit & Search Filter:** Added `[-]` / `[+]` buttons, direct quantity boxes, live search filtering, and sort/filter toggles.
