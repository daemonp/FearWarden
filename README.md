# FearWarden

A priority-based Fear Ward management addon for Priests in World of Warcraft 1.12 (Vanilla).

FearWarden automatically shows when fear mobs are active and helps you efficiently manage Fear Ward on your priority targets. The frame stays hidden until needed, then provides one-click casting on your assigned targets.

## Features

- **Smart Visibility** - Frame only appears when fear mobs are detected or in test mode
- **Priority List** - Define which players get Fear Ward first (tanks, melee, etc.)
- **One-Click Casting** - Click a name to cast Fear Ward directly on that player
- **Buff Tracking** - Real-time Fear Ward status with time remaining
- **Visual Alerts** - Flashing names and sound alerts when rebuffs are needed
- **Fear Mob Detection** - Automatic detection via model loading, combat log, and BigWigs sync
- **Learning System** - Automatically learns new fear mobs from combat and saves them
- **Addon Integration** - Works with BigWigs, Rinse, Nampower, and UnitXP

## Requirements

- **SuperWoW** (Required) - For buff detection on raid members
  - https://github.com/balakethelock/SuperWoW

### Optional Dependencies

- **Nampower** - Enhanced buff tracking with precise add/remove events
- **UnitXP** - Accurate distance and line-of-sight checks
- **Rinse** - Sync priority list from Rinse's tank list
- **BigWigs** - Receive fear mob alerts and Fear Ward cast syncs

## Installation

1. Download and extract to `Interface/AddOns/FearWarden`
2. Ensure SuperWoW is installed and working
3. Restart WoW or `/reload`

## Usage

### Slash Commands

| Command | Description |
|---------|-------------|
| `/fw` | Toggle options panel |
| `/fw priority` | Open priority list editor |
| `/fw add [name]` | Add player to priority list (or current target) |
| `/fw remove <name>` | Remove player from priority list |
| `/fw clear` | Clear the entire priority list |
| `/fw sync` | Sync priority list from Rinse |
| `/fw test` | Toggle test mode (always show frame) |
| `/fw debug` | Toggle debug messages |
| `/fw status` | Show current priority list status |
| `/fw learned` | List all learned fear mobs |
| `/fw forget <name>` | Forget a learned mob |
| `/fw clearlearned` | Clear all learned mobs |

### Priority List

If your priority list is empty, FearWarden will automatically show all Warriors, Paladins, and Druids in your group.

To set up a custom priority list:
1. Use `/fw priority` to open the editor
2. Add players by:
   - **Target** - Add your current target
   - **Group** - Add all members of a raid group (1-8)
   - **Class** - Add all members of a specific class
3. Click names in the list to remove them
4. Order matters - higher in the list = higher priority

### Keybindings

Two keybindings are available in the Key Bindings menu under "FearWarden":

- **Cast Fear Ward on Priority Target** - Casts on the highest priority target that needs it
- **Toggle Options** - Opens/closes the options panel

## Options

### Display
- **Scale** - Adjust frame size (0.5 - 1.5)
- **Opacity** - Adjust frame transparency (0.3 - 1.0)
- **Show Backdrop** - Toggle the frame background
- **Show Header** - Toggle the title bar
- **Lock Frame Position** - Prevent accidental dragging

### Behavior
- **Play Sound Alert** - Play a sound when someone needs Fear Ward
- **Flash Names Needing FW** - Flash the names of players who need rebuffing
- **Scan Raid Targets for Fear Mobs** - Automatically detect fear mobs from raid targets
- **Hide Targets with Fear Ward** - Only show players who need the buff
- **Rebuff Time** - Time remaining (in seconds) when a target shows as "warning" (60-300s)

### Debug
- **Test Mode** - Always show the frame (for positioning/testing)
- **Debug Messages** - Show detailed debug output in chat

## Known Fear Mobs

FearWarden includes a database of bosses and mobs with fear abilities:

### Raids
- **Molten Core**: Magmadar (Panic)
- **Blackwing Lair**: Nefarian (Bellowing Roar), Lord Victor Nefarius (Fear)
- **Onyxia's Lair**: Onyxia (Bellowing Roar)
- **Zul'Gurub**: High Priestess Jeklik, Bloodlord Mandokir, Gurubashi Berserker
- **Temple of Ahn'Qiraj**: Princess Yauj (Panic)
- **Naxxramas**: Gluth (Terrifying Roar)

### Dungeons
- **Blackrock Spire**: The Beast
- **Stratholme**: Balnazzar
- **Scholomance**: Illucia Barov, Ras Frostwhisper
- **Blackrock Depths**: High Interrogator Gerstahn
- **Dire Maul**: Captain Kromcrush
- **Sunken Temple**: Jammal'an the Prophet
- **Scarlet Monastery**: High Inquisitor Fairbanks

### World Bosses
- Taerar (Nightmare Dragon)

### Custom Content (Turtle WoW)
- **Lower Karazhan Halls**: Clawlord Howlfang, Shadowbane Alpha

New fear mobs are automatically learned when you see them cast fear abilities in combat!

## Status Indicators

- **OK** (Green) - Has Fear Ward with plenty of time remaining
- **LOW** (Yellow) - Fear Ward will expire soon (within rebuff time)
- **NEED** (Red) - No Fear Ward or about to expire

Players who are out of range or not in line of sight will appear dimmed.

## BigWigs Integration

FearWarden can receive and broadcast Fear Ward casts via BigWigs' CommonAuras sync system. This allows multiple priests to coordinate without overwriting each other's buffs.

## Rinse Integration

If you use Rinse for tank healing assignments, FearWarden can import your tank list directly:
- Click "Sync Rinse" in options, or
- Use `/fw sync`

## File Structure

```
FearWarden/
  FearWarden.toc       - Addon metadata
  FearWarden.lua       - Main addon logic
  FearWarden-UI.lua    - Modern UI styling system
  FearWarden-Utils.lua - Utility functions and colors
  FearMobs.lua         - Fear mob database
  FearWarden.xml       - Frame definitions
  Bindings.xml         - Keybinding definitions
```

## Saved Variables

- `FearWarden_Config` - Per-character settings (position, options, priority list)
- `FearWarden_LearnedMobs` - Account-wide learned fear mob database

## Version History

### 1.3.0
- Modern flat UI styling
- UnitXP integration for accurate distance/LoS
- Improved fear mob detection
- Learning system for new fear mobs

## Credits

- Developed for Vanilla WoW 1.12 private servers

## License

This addon is provided as-is for personal use.
