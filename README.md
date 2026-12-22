# Disable Sandbox (Creative)

Help kids learn to build production lines instead of unlocking everything at once. This is a tool for families who agree to play through the game, not protection against deliberate bypass. Players can read the settings, change them or simply remove the mod.

## Family access

- Under Mod settings > Startup, list unrestricted player names separated by spaces. Names must match exactly, including case.
- The family code defaults to 31415. Use a game-only code, never a real password. Startup settings are visible.
- In Mod settings > Per player, enter the family code and apply. No automatic dialog appears. The input clears after each attempt. A correct code unlocks only that player in this save, including after reconnecting. Changing the startup code resets saved grants.

## Gameplay

- The built-in Sandbox scenario pauses while a connected player lacks access. If play resumes without authorization, the mod pauses it again at the next 300-tick check (every five seconds of simulation). The timer stops once everyone has access. The pause is shared in multiplayer. This behavior can be switched off in Startup.
- In ordinary play the mod turns off cheat mode and exits the map editor for restricted players. It does not clear surfaces or undo research.
- [Blueprint Sandboxes](https://mods.factorio.com/mod/blueprint-sandboxes) is optional. Choose one of three policies for its personal and team labs:
  - Block entry (default): return the player to normal play without pausing. After unlocking, try entering again.
  - Restricted building: keep production tools, fish and trees. Remove newly placed cars, tanks, spider vehicles, enemy units, nests, worms, pentapods and demolishers on build, revival or spawn events. Existing objects are not scanned. In a shared lab, creations without an identifiable owner are restricted while a restricted player is present.
  - No lab restrictions: leave laboratory play alone.

## Proposed ideas

[Scheduled mod check for a family PC](docs/proposed/scheduled-mod-check.md) is a proposal for a separate Windows task, not a feature of this mod.

Factorio 2.1. Released under the Unlicense.
