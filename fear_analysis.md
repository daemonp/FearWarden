# Fear Ward Helper - Complete Fear Mob Database

Comprehensive overview about mobs with fear abilities in Turtle WoW, gathered from extensive research.

---

## Raid Bosses

### Molten Core

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Magmadar** | Panic | 19408 | 30s | AoE fear, high priority for Fear Ward |

### Blackwing Lair

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Lord Victor Nefarius** | Fear | 22678 | 15-25s | Phase 1 only, single target random player |
| **Nefarian** | Bellowing Roar | 22686 | 23-30s | 1.5s cast time, AoE fear |

### Onyxia's Lair

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Onyxia** | Bellowing Roar | 22686 | 15s | Phase 3 only, AoE fear |

### Zul'Gurub

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Gurubashi Berserker** | Intimidating Roar | 16508 | 25s | Trash mob |
| **High Priestess Jeklik** | Terrifying Screech | 6605 | 30s | Bat boss |
| **Bloodlord Mandokir** | Fear | 19134 | 24s | Cast after Charge ability |

### Temple of Ahn'Qiraj (AQ40)

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Princess Yauj** | Panic | 19408 | 20s | Bug Trio encounter, uses same spell as Magmadar |

### Naxxramas

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Gluth** | Terrifying Roar | 29685 | 20s | AoE fear |

### World Bosses (Nightmare Dragons)

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Taerar** | Bellowing Roar | 22686 | 20-28s | Spawns in Ashenvale (Emerald Dream portal) |

---

## Dungeon Bosses

### Sunken Temple

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Jammal'an the Prophet** | Hex of Jammal'an | 12479 | - | Transforms target, causes them to attack allies (fear-like CC) |
| **Shade of Eranikus** | War Stomp | - | - | AoE stun (not technically fear but similar CC) |

### Blackrock Spire

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **The Beast** | Terrifying Roar | 14100 | 15s | UBRS |

### Dire Maul

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Captain Kromcrush** | Intimidating Shout | - | 25s | Dire Maul North |

### Stratholme

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Balnazzar** | Psychic Scream | 13704 | 20s | Only in transformed Dreadlord phase, AoE |

**Note:** The Plagued Bats in Stratholme UD do NOT have a fear ability according to the codebase. They have other abilities but no coded fear mechanic was found.

### Blackrock Depths

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **High Interrogator Gerstahn** | Psychic Scream | 13704 | 30s | AoE fear |

### Scholomance

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Illucia Barov** | Fear | 6215 | 30s | Single target |
| **Ras Frostwhisper** | Fear | 26070 | 30-45s | Single target, initial cooldown 45s |

### Scarlet Monastery

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **High Inquisitor Fairbanks** | Fear | 12096 | 40s | Single target, random non-tank |

---

## Turtle WoW Custom Content

### Lower Karazhan Halls

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Clawlord Howlfang** | Terrifying Presence | 57083 | ~2s | Frequent aura-like application |
| **Shadowbane Alpha** | Shadowbane Roar | 57079 | 14-20s | Trash mob, AoE fear |

---

## PvP / Event Mobs

### Alterac Valley

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Various AV NPCs** | Frightening Shout | 19134 | 24-32s | Multiple AV mobs use this |

### Scourge Invasion Event

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Shadow of Doom** | Aura of Fear | 28313 | - | Persistent fear aura, event mob |

### Silithus (Hunter Epic Quest)

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Solenor the Slayer** | Dreadful Fright | 23275 | 15-20s | Hunter epic quest demon, fear + damage |

### Silithus Field Duty

| Mob | Ability | Spell ID | Cooldown | Notes |
|-----|---------|----------|----------|-------|
| **Hive'Regal Hunterkiller** | Dreadful Fright | 23275 | 58-63s | Field Duty event mob |

---

## Trash Mobs with Fear (Notable)

| Mob | Zone | Ability | Spell ID | Notes |
|-----|------|---------|----------|-------|
| **Son of Hakkar** | Sunken Temple | Fear | - | Temple trash |
| **Nightmare Wanderer** | Sunken Temple | Fear | - | Temple trash near Eranikus |

---

## Complete Lua Database

```lua
-- FearWardHelper: Fear Mob Database
-- This file contains information about mobs that have fear abilities

FearWardHelper_FearMobs = {
    -- ============================================
    -- MOLTEN CORE
    -- ============================================
    ["Magmadar"] = {
        ability = "Panic",
        spellId = 19408,
        cooldown = 30,
        zone = "Molten Core",
        bigwigsModule = "Magmadar",
    },
    
    -- ============================================
    -- BLACKWING LAIR
    -- ============================================
    ["Lord Victor Nefarius"] = {
        ability = "Fear",
        spellId = 22678,
        cooldown = 20,
        phase = 1,
        zone = "Blackwing Lair",
        bigwigsModule = "Nefarian",
        notes = "Single target, random player",
    },
    ["Nefarian"] = {
        ability = "Bellowing Roar",
        spellId = 22686,
        cooldown = 23,
        castTime = 1.5,
        zone = "Blackwing Lair",
        bigwigsModule = "Nefarian",
    },
    
    -- ============================================
    -- ONYXIA'S LAIR
    -- ============================================
    ["Onyxia"] = {
        ability = "Bellowing Roar",
        spellId = 22686,
        cooldown = 15,
        phase = 3,
        zone = "Onyxia's Lair",
        bigwigsModule = "Onyxia",
    },
    
    -- ============================================
    -- ZUL'GURUB
    -- ============================================
    ["Gurubashi Berserker"] = {
        ability = "Intimidating Roar",
        spellId = 16508,
        cooldown = 25,
        zone = "Zul'Gurub",
        bigwigsModule = "Gurubashi Berserker",
    },
    ["High Priestess Jeklik"] = {
        ability = "Terrifying Screech",
        spellId = 6605,
        cooldown = 30,
        zone = "Zul'Gurub",
        bigwigsModule = "High Priestess Jeklik",
    },
    ["Bloodlord Mandokir"] = {
        ability = "Fear",
        spellId = 19134,
        cooldown = 24,
        zone = "Zul'Gurub",
        bigwigsModule = "Bloodlord Mandokir",
        notes = "Cast after Charge ability",
    },
    
    -- ============================================
    -- TEMPLE OF AHN'QIRAJ (AQ40)
    -- ============================================
    ["Princess Yauj"] = {
        ability = "Panic",
        spellId = 19408,
        cooldown = 20,
        zone = "Temple of Ahn'Qiraj",
        bigwigsModule = "The Bug Family",
        notes = "Same spell as Magmadar",
    },
    
    -- ============================================
    -- NAXXRAMAS
    -- ============================================
    ["Gluth"] = {
        ability = "Terrifying Roar",
        spellId = 29685,
        cooldown = 20,
        zone = "Naxxramas",
        bigwigsModule = "Gluth",
    },
    
    -- ============================================
    -- WORLD BOSSES
    -- ============================================
    ["Taerar"] = {
        ability = "Bellowing Roar",
        spellId = 22686,
        cooldown = 20,
        zone = "Ashenvale",
        bigwigsModule = "Taerar",
        notes = "Nightmare Dragon",
    },
    
    -- ============================================
    -- SUNKEN TEMPLE
    -- ============================================
    ["Jammal'an the Prophet"] = {
        ability = "Hex of Jammal'an",
        spellId = 12479,
        cooldown = 0,
        zone = "Sunken Temple",
        notes = "Transforms target, causes them to attack allies",
    },
    
    -- ============================================
    -- BLACKROCK SPIRE
    -- ============================================
    ["The Beast"] = {
        ability = "Terrifying Roar",
        spellId = 14100,
        cooldown = 15,
        zone = "Blackrock Spire",
        bigwigsModule = "The Beast",
    },
    
    -- ============================================
    -- DIRE MAUL
    -- ============================================
    ["Captain Kromcrush"] = {
        ability = "Intimidating Shout",
        cooldown = 25,
        zone = "Dire Maul",
        bigwigsModule = "Captain Kromcrush",
    },
    
    -- ============================================
    -- STRATHOLME
    -- ============================================
    ["Balnazzar"] = {
        ability = "Psychic Scream",
        spellId = 13704,
        cooldown = 20,
        zone = "Stratholme",
        notes = "Only in Dreadlord form, AoE",
    },
    
    -- ============================================
    -- BLACKROCK DEPTHS
    -- ============================================
    ["High Interrogator Gerstahn"] = {
        ability = "Psychic Scream",
        spellId = 13704,
        cooldown = 30,
        zone = "Blackrock Depths",
        notes = "AoE fear",
    },
    
    -- ============================================
    -- SCHOLOMANCE
    -- ============================================
    ["Illucia Barov"] = {
        ability = "Fear",
        spellId = 6215,
        cooldown = 30,
        zone = "Scholomance",
        notes = "Single target",
    },
    ["Ras Frostwhisper"] = {
        ability = "Fear",
        spellId = 26070,
        cooldown = 30,
        zone = "Scholomance",
        notes = "Single target, initial cooldown 45s",
    },
    
    -- ============================================
    -- SCARLET MONASTERY
    -- ============================================
    ["High Inquisitor Fairbanks"] = {
        ability = "Fear",
        spellId = 12096,
        cooldown = 40,
        zone = "Scarlet Monastery",
        notes = "Single target, random non-tank",
    },
    
    -- ============================================
    -- SILITHUS (HUNTER EPIC QUEST)
    -- ============================================
    ["Solenor the Slayer"] = {
        ability = "Dreadful Fright",
        spellId = 23275,
        cooldown = 15,
        zone = "Silithus",
        notes = "Hunter epic quest demon",
    },
    
    -- ============================================
    -- TURTLE WOW: LOWER KARAZHAN HALLS
    -- ============================================
    ["Clawlord Howlfang"] = {
        ability = "Terrifying Presence",
        spellId = 57083,
        cooldown = 2,
        zone = "Lower Karazhan Halls",
        notes = "Frequent aura-like fear, Turtle WoW custom",
    },
    ["Shadowbane Alpha"] = {
        ability = "Shadowbane Roar",
        spellId = 57079,
        cooldown = 15,
        zone = "Lower Karazhan Halls",
        notes = "Trash mob, AoE fear, Turtle WoW custom",
    },
}

-- BigWigs sync patterns that indicate fear abilities
-- Maps sync pattern prefix to mob name
FearWardHelper_FearSyncs = {
    -- Molten Core
    ["MagmadarPanic"] = "Magmadar",
    
    -- Blackwing Lair
    ["NefarianFear"] = "Nefarian",
    
    -- Onyxia's Lair
    ["OnyBellowingRoar"] = "Onyxia",
    
    -- Zul'Gurub
    ["BerserkerDebuff"] = "Gurubashi Berserker",
    ["JeklikTerrifyingScreech"] = "High Priestess Jeklik",
    ["MandokirFear"] = "Bloodlord Mandokir",
    
    -- AQ40
    ["YaujFear"] = "Princess Yauj",
    ["BugTrioYaujPanic"] = "Princess Yauj",
    
    -- Naxxramas
    ["GluthFear"] = "Gluth",
    
    -- World Bosses
    ["TaerarFear"] = "Taerar",
    
    -- Dungeons
    ["TheBeastFear"] = "The Beast",
}

-- BigWigs module names that have fear mechanics
FearWardHelper_FearModules = {
    -- Raids
    ["Magmadar"] = true,
    ["Nefarian"] = true,
    ["Onyxia"] = true,
    ["Gurubashi Berserker"] = true,
    ["High Priestess Jeklik"] = true,
    ["Bloodlord Mandokir"] = true,
    ["The Bug Family"] = true,
    ["Gluth"] = true,
    ["Taerar"] = true,
    
    -- Dungeons
    ["The Beast"] = true,
    ["Captain Kromcrush"] = true,
}
```

---

## Spell ID Reference

| Spell ID | Spell Name | Type | Used By |
|----------|------------|------|---------|
| 6215 | Fear | Single Target | Illucia Barov |
| 6605 | Terrifying Screech | AoE | High Priestess Jeklik |
| 8715 | Terrifying Howl | AoE | Various beasts (not boss-specific) |
| 12096 | Fear | Single Target | High Inquisitor Fairbanks |
| 12479 | Hex of Jammal'an | Single Target (MC) | Jammal'an the Prophet |
| 12480 | Hex of Jammal'an (Effect) | Transform | Triggered by 12479 |
| 13704 | Psychic Scream | AoE | Balnazzar, High Interrogator Gerstahn |
| 14100 | Terrifying Roar | AoE | The Beast |
| 16508 | Intimidating Roar | AoE | Gurubashi Berserker |
| 18431 | Bellowing Roar | AoE | Used by some dragons |
| 19134 | Intimidating Shout / Fear | AoE | Bloodlord Mandokir, AV NPCs |
| 19408 | Panic | AoE | Magmadar, Princess Yauj |
| 22678 | Fear | Single Target | Lord Victor Nefarius |
| 22686 | Bellowing Roar | AoE | Nefarian, Onyxia, Taerar |
| 23275 | Dreadful Fright | Single Target | Solenor the Slayer, Hive'Regal mobs |
| 26070 | Fear | Single Target | Ras Frostwhisper |
| 28313 | Aura of Fear | AoE Aura | Shadow of Doom (Scourge Invasion) |
| 29685 | Terrifying Roar | AoE | Gluth |
| 57079 | Shadowbane Roar | AoE | Shadowbane Alpha (Turtle WoW) |
| 57083 | Terrifying Presence | AoE | Clawlord Howlfang (Turtle WoW) |

---

## Priority Ranking for Fear Ward

### Tier 1 - Critical (Raid Wipes)
1. **Magmadar** - First MC boss with fear, essential
2. **Nefarian** - BWL end boss, AoE fear
3. **Onyxia** - Phase 3 fear can wipe raids
4. **Princess Yauj** - AQ40 Bug Trio, must control
5. **Gluth** - Naxxramas, fear into zombie packs

### Tier 2 - Important (Raid Progression)
6. **Bloodlord Mandokir** - ZG, fear after charge
7. **High Priestess Jeklik** - ZG first boss
8. **Taerar** - World boss
9. **Lord Victor Nefarius** - BWL Phase 1

### Tier 3 - Useful (Dungeons/Trash)
10. **The Beast** - UBRS
11. **Balnazzar** - Stratholme
12. **Captain Kromcrush** - Dire Maul
13. **Gurubashi Berserker** - ZG trash
14. **Jammal'an the Prophet** - Sunken Temple (Hex is fear-like MC)

### Tier 4 - Minor (Low Priority)
15. **High Interrogator Gerstahn** - BRD
16. **Illucia Barov** - Scholomance
17. **Ras Frostwhisper** - Scholomance
18. **High Inquisitor Fairbanks** - SM

### Turtle WoW Custom
19. **Clawlord Howlfang** - Lower Karazhan Halls
20. **Shadowbane Alpha** - Lower Karazhan Halls


