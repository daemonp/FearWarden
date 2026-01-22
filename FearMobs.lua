-- FearWarden: Fear Mob Database
-- This file contains information about mobs that have fear abilities
-- Detection is done via UNIT_MODEL_CHANGED when mobs load in
-- New fear mobs are learned automatically via combat log and stored in SavedVariables

FearWarden_FearMobs = {
    -- ============================================
    -- MOLTEN CORE
    -- ============================================
    ["Magmadar"] = {
        ability = "Panic",
        spellId = 19408,
        cooldown = 30,
        zone = "Molten Core",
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
        notes = "Single target, random player",
    },
    ["Nefarian"] = {
        ability = "Bellowing Roar",
        spellId = 22686,
        cooldown = 23,
        castTime = 1.5,
        zone = "Blackwing Lair",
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
    },

    -- ============================================
    -- ZUL'GURUB
    -- ============================================
    ["Gurubashi Berserker"] = {
        ability = "Intimidating Roar",
        spellId = 16508,
        cooldown = 25,
        zone = "Zul'Gurub",
    },
    ["High Priestess Jeklik"] = {
        ability = "Terrifying Screech",
        spellId = 6605,
        cooldown = 30,
        zone = "Zul'Gurub",
    },
    ["Bloodlord Mandokir"] = {
        ability = "Fear",
        spellId = 19134,
        cooldown = 24,
        zone = "Zul'Gurub",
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
    },

    -- ============================================
    -- WORLD BOSSES
    -- ============================================
    ["Taerar"] = {
        ability = "Bellowing Roar",
        spellId = 22686,
        cooldown = 20,
        zone = "Ashenvale",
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
    },

    -- ============================================
    -- DIRE MAUL
    -- ============================================
    ["Captain Kromcrush"] = {
        ability = "Intimidating Shout",
        cooldown = 25,
        zone = "Dire Maul",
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

-- BigWigs sync patterns for receiving Fear Ward cast syncs from other priests
-- This allows tracking Fear Ward casts across the raid
-- Note: Fear mob activation syncs are kept for compatibility but detection
-- is now primarily done via UNIT_MODEL_CHANGED
FearWarden_FearSyncs = {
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
