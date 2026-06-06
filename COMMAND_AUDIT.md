# GMAdmin Command Audit

Reconciliation of TrinityCore 4.3.4 server commands against what the addon currently implements.

---

## Fully Implemented

These commands are wired up and functional in the addon.

### Account
| Command | Addon Location |
|---------|---------------|
| `.account` | `GMAdmin.lua` (OnEnable) |
| `.account create` | `Commands_Main.lua` (paramCommands) |
| `.account delete` | `Commands_Main.lua` (paramCommands) |
| `.account lock` | `Commands_Main.lua` (ToggleAccountlock) |
| `.account onlinelist` | `GMAdmin.lua` (OnEnable, WHO tab) |
| `.account set addon` | `Commands_Main.lua` (AcctAddon) |
| `.account set gmlevel` | `Commands_Main.lua` (AcctGMLvl) |
| `.account set password` | `Commands_Main.lua` (AcctPasswd) |

### GM Tools
| Command | Addon Location |
|---------|---------------|
| `.gm on/off` | `Commands_Main.lua` (ToggleGMMode) |
| `.gm chat` | `Commands_Main.lua` (ToggleGMMode/ToggleChat) |
| `.gm fly` | `Commands_Main.lua` (ToggleFlyMode) |
| `.gm ingame` | `Commands_Main.lua` (GMInGame) |
| `.gm list` | `Commands_Main.lua` (GMList) |
| `.gm visible` | `Commands_Main.lua` (ToggleVisible) |
| `.bank` | `Commands_Main.lua` (ShowBank) |
| `.die` | `Commands_Main.lua` / `Commands_NPC.lua` |
| `.dismount` | `Commands_Main.lua` (DismountPlayer) |
| `.distance` | `Commands_NPC.lua` / `Commands_Char.lua` |
| `.gps` | `GMAdmin.lua` / `Commands_GO.lua` |
| `.guid` | `Commands_NPC.lua` / `Commands_Char.lua` |
| `.pinfo` | `Commands_Char.lua` (Pinfo) |
| `.gmnotify` | `Commands_Main.lua` (GMNotify) |

### Communication
| Command | Addon Location |
|---------|---------------|
| `.announce` | `Commands_Server.lua` (Announce) |
| `.notify` | `Commands_Who.lua` / `Commands_Char.lua` (jail notifications) |

### Bans
| Command | Addon Location |
|---------|---------------|
| `.ban` (account) | `Commands_Char.lua` (BanButton) |
| `.ban character` | `Commands_Who.lua` (Who) |
| `.baninfo` | `Commands_Char.lua` (BanInfoButton) |
| `.banlist` | `Commands_Char.lua` (BanlistButton) |
| `.unban` | `Commands_Char.lua` (UnBanButton) |

### Casting
| Command | Addon Location |
|---------|---------------|
| `.cast` | `Commands_Main.lua` (paramCommands) |
| `.cast back` | `Commands_Main.lua` (paramCommands) |
| `.cast dist` | `Commands_Main.lua` (paramCommands) |
| `.cast self` | `Commands_Main.lua` (paramCommands) |
| `.cast target` | `Commands_Main.lua` (paramCommands) |

### Character
| Command | Addon Location |
|---------|---------------|
| `.character customize` | `Commands_Char.lua` |
| `.character rename` | `Commands_Char.lua` |
| `.character changerace` | `Commands_Char.lua` |
| `.character changefaction` | `Commands_Char.lua` |
| `.combatstop` | `Commands_Char.lua` |
| `.cooldown` | `Commands_Char.lua` |
| `.damage` | `Commands_Char.lua` (DamageButton) |
| `.demorph` | `Commands_Char.lua` / `Commands_NPC.lua` |
| `.freeze` / `.unfreeze` / `.listfreeze` | `Commands_Char.lua` |
| `.kick` | `Commands_Char.lua` / `Commands_Who.lua` |
| `.maxskill` | `Commands_Char.lua` |
| `.mute` / `.unmute` | `Commands_Char.lua` |
| `.recall` | `Commands_Char.lua` / `Commands_Who.lua` |
| `.repairitems` | `Commands_Char.lua` |
| `.revive` | `Commands_Main.lua` / `GMAdmin.lua` |
| `.save` | `Commands_Char.lua` |
| `.levelup` | `Commands_Char.lua` (via Modify) |
| `.aura` / `.unaura` | `Commands_Char.lua` / `Commands_NPC.lua` |
| `.bindsight` / `.unbindsight` | `Commands_Char.lua` / `Commands_NPC.lua` |
| `.possess` / `.unpossess` | `Commands_Char.lua` / `Commands_NPC.lua` |

### Items
| Command | Addon Location |
|---------|---------------|
| `.additem` | `Commands_Domain.lua` / `MangLinkifier.lua` |
| `.additem set` (`.additemset`) | `Commands_Domain.lua` |

### Teleport
| Command | Addon Location |
|---------|---------------|
| `.appear` | `Commands_Char.lua` / `Commands_Who.lua` / `Commands_Ticket.lua` |
| `.summon` | `Commands_Char.lua` / `Commands_Who.lua` / `Commands_Ticket.lua` |
| `.groupsummon` | `Commands_Char.lua` (GroupGoButton) |
| `.go creature` | `Commands_NPC.lua` / `MangLinkifier.lua` |
| `.go object` | `Commands_GO.lua` / `MangLinkifier.lua` |
| `.go taxinode` | `Commands_Main.lua` (paramCommands) |
| `.go ticket` | `Commands_Ticket.lua` |
| `.go trigger` | `Commands_Main.lua` (paramCommands) |
| `.go xy` | `Commands_Main.lua` (GridNavigate, GoXY) |
| `.go xyz` | `Commands_Main.lua` / `GOBParserService.lua` |
| `.go zonexy` | `Commands_Main.lua` (paramCommands) |
| `.tele` | `SearchService.lua` / `MangLinkifier.lua` |
| `.tele add` / `.tele del` | `Commands_Main.lua` |
| `.tele name` | `Commands_Char.lua` (TeleNameButton) |
| `.tele group` | `Commands_Char.lua` (TeleGroupButton) |

### Guild
| Command | Addon Location |
|---------|---------------|
| `.guild create` | `Commands_Char.lua` |
| `.guild delete` | `Commands_Char.lua` |
| `.guild invite` | `Commands_Char.lua` |
| `.guild rank` | `Commands_Char.lua` |
| `.guild uninvite` | `Commands_Char.lua` |

### NPC
| Command | Addon Location |
|---------|---------------|
| `.npc add` | `Commands_NPC.lua` / `MangLinkifier.lua` |
| `.npc delete` | `Commands_NPC.lua` |
| `.npc info` | `Commands_NPC.lua` |
| `.npc move` | `Commands_NPC.lua` |
| `.npc playemote` | `Commands_NPC.lua` |
| `.npc say` | `Commands_NPC.lua` |
| `.npc yell` | `Commands_NPC.lua` |
| `.npc set model` | `Commands_NPC.lua` |
| `.npc set movetype` | `Commands_NPC2.lua` |
| `.npc set spawndist` | `Commands_NPC2.lua` |
| `.cometome` | `Commands_NPC.lua` |
| `.respawn` | `Commands_NPC.lua` / `Commands_NPC2.lua` |
| `.movegens` | `Commands_NPC2.lua` |

### Gameobject
| Command | Addon Location |
|---------|---------------|
| `.gobject activate` | `Commands_GO.lua` |
| `.gobject add` | `Commands_GO.lua` / `MangLinkifier.lua` |
| `.gobject add temp` | `Commands_GO.lua` |
| `.gobject delete` | `Commands_GO.lua` / `MangLinkifier.lua` |
| `.gobject info` | `Commands_GO.lua` |
| `.gobject move` | `Commands_GO.lua` |
| `.gobject near` | `Commands_GO.lua` |
| `.gobject set phase` | `Commands_GO.lua` |
| `.gobject target` | `Commands_GO.lua` |
| `.gobject turn` | `Commands_GO.lua` |

### Modify
| Command | Addon Location |
|---------|---------------|
| `.modify speed` / `.modify fly` / `.modify swim` / `.modify bwalk` | `Commands_Main.lua` |
| `.modify scale` | `Commands_Main.lua` |
| `.modify mount` | `Commands_Char.lua` (Modify) |
| `.modify morph` | `Commands_Char.lua` / `Commands_NPC.lua` |
| `.modify hp` / `.modify mana` / `.modify energy` / `.modify rage` / `.modify runicpower` | `Commands_Char.lua` (Modify) |
| `.modify money` / `.modify honor` / `.modify drunk` | `Commands_Char.lua` (Modify) |
| `.modify phase` / `.modify standstate` / `.modify gender` | `Commands_Char.lua` (Modify) |
| `.modify arena` (points) | `Commands_Char.lua` (Modify) |

### Pets
| Command | Addon Location |
|---------|---------------|
| `.pet create` | `Commands_Main.lua` (paramCommands) |
| `.pet learn` | `Commands_Main.lua` (paramCommands) |
| `.pet unlearn` | `Commands_Main.lua` (paramCommands) |
| `.pet tp` | `Commands_Main.lua` (paramCommands) |

### Learning
| Command | Addon Location |
|---------|---------------|
| `.learn` (by spell ID) | `Commands_Char.lua` / `MangLinkifier.lua` |
| `.unlearn` | `MangLinkifier.lua` |

### Quests
| Command | Addon Location |
|---------|---------------|
| `.quest add` | `Commands_Domain.lua` / `Commands_Char.lua` |
| `.quest complete` | `Commands_Char.lua` |
| `.quest remove` | `Commands_Char.lua` |

### Exploration / Honor
| Command | Addon Location |
|---------|---------------|
| `.explorecheat` | `Commands_Main.lua` (ToggleMaps/ToggleMapsChar) |
| `.hidearea` / `.showarea` | `Commands_Char.lua` |
| `.honor add` / `.honor update` | `Commands_Char.lua` |

### Lookups
| Command | Addon Location |
|---------|---------------|
| `.lookup area` | `Commands_Main.lua` (LookupZone) |
| `.lookup creature` | `SearchService.lua` |
| `.lookup item` / `.lookup itemset` | `SearchService.lua` |
| `.lookup object` | `SearchService.lua` |
| `.lookup quest` | `SearchService.lua` |
| `.lookup skill` | `SearchService.lua` |
| `.lookup spell` | `SearchService.lua` |
| `.lookup tele` | `SearchService.lua` |
| `.lookup taxinode` | `Commands_Main.lua` (paramCommands) |

### Lists
| Command | Addon Location |
|---------|---------------|
| `.list creature` | `MangLinkifier.lua` |
| `.list item` | `MangLinkifier.lua` |
| `.list object` | `MangLinkifier.lua` |

### Server
| Command | Addon Location |
|---------|---------------|
| `.server info` | `GMAdmin.lua` / `MangFrames_SectionServer.lua` |
| `.server shutdown` | `Commands_Server.lua` (Shutdown) |
| `.server shutdown cancel` | `Commands_Server.lua` (ShutdownCancel) |
| `.server restart` | `Commands_Server.lua` (ServerRestart) |
| `.server restart cancel` | `Commands_Server.lua` (ServerRestartCancel) |
| `.server idlerestart` | `Commands_Server.lua` (IdleRestart) |
| `.server idlerestart cancel` | `Commands_Server.lua` (IdleRestartCancel) |
| `.server idleshutdown` | `Commands_Server.lua` (IdleShutdown) |
| `.server idleshutdown cancel` | `Commands_Server.lua` (IdleShutdownCancel) |
| `.server set closed on/off` | `Commands_Server.lua` (SetClosed) |
| `.server corpses` | `Commands_Server.lua` (CleanCorpses) |
| `.server motd` | `Commands_Server.lua` (ShowMotd) |
| `.server set motd` | `Commands_Server.lua` (SetMotd) |
| `.server plimit` | `Commands_Server.lua` (SetPlayerLimit) |
| `.wchange` | `Commands_Misc.lua` (ChangeWeather) / Server tab Maintenance panel |
| `.reload` (generic) | `Commands_Server.lua` (dropdown) |
| `.reload smart_scripts` | `Commands_Server.lua` (ReloadScripts) |

### Tickets
| Command | Addon Location |
|---------|---------------|
| `.ticket close` | `Commands_Ticket.lua` |
| `.ticket list` | `Commands_Ticket.lua` / `GMAdmin.lua` |
| `.ticket onlinelist` | `Commands_Ticket.lua` |
| `.ticket viewid` | `Commands_Ticket.lua` |

### Waypoints
| Command | Addon Location |
|---------|---------------|
| `.wp add` | `Commands_NPC2.lua` |
| `.wp modify add` / `.wp modify del` | `Commands_NPC2.lua` |
| `.wp show on` / `.wp show off` | `Commands_NPC2.lua` |

### Bots
| Command | Addon Location |
|---------|---------------|
| `.bots aggressive on/off` | `Commands_Bots.lua` |
| `.bots follow on/off` | `Commands_Bots.lua` |
| `.bots attack` | `Commands_Bots.lua` |
| `.bots role` | `Commands_Bots.lua` |
| `.bots addRoleBotsToGroup` | `Commands_Bots.lua` |
| `.bot add` | `Commands_Bots.lua` |

### Reset
| Command | Addon Location |
|---------|---------------|
| `.reset` (generic) | `Commands_Char.lua` |

### Misc
| Command | Addon Location |
|---------|---------------|
| `.waterwalk` | `Commands_Main.lua` |
| `.whispers` | `Commands_Main.lua` |
| `.taxicheat` | `Commands_Main.lua` |
| `.hover` | `Commands_Main.lua` |
| `.setskill` | `Commands_Domain.lua` |
| `.send mail` | `Commands_Domain.lua` |

---

## Partially Implemented

Commands where we have some subcommands but not all.

| Command Family | We Have | Missing |
|---------------|---------|---------|
| `.ban` | account, character | `ip`, `playeraccount` |
| `.baninfo` | account, character | `ip` |
| `.banlist` | account, character | `ip` |
| `.npc set` | model, movetype, spawndist | `factionid`, `flag`, `level`, `entry`, `link`, `phase`, `spawntime`, `data`, `enablemove` |
| `.npc add` | creature spawn | `item` (vendor), `formation`, `move`, `temp` |
| `.npc` misc | say, yell, playemote | `textemote`, `whisper`, `follow start/stop`, `delete item` |
| `.learn all` | some bulk paths | `my talents`, `my spells`, `my class`, `recipes`, `crafts`, `default` |
| `.modify` | most stats | `bit`, `faction`, `talentpoints`, `reputation` |
| `.character` | rename, customize, changerace, changefaction | `erase`, `level`, `reputation`, `titles` |
| `.go` | creature, object, taxinode, ticket, trigger, xyz, zonexy | `graveyard`, `grid` |
| `.send` | `mail` | `items`, `money`, `message` |
| `.reload` | generic dropdown | many specific tables not listed in dropdown |

---

## Not Implemented (Gaps)

### High Priority -- Common GM Operations

- [ ] `.gmannounce` -- Announce only to GMs
- [ ] `.nameannounce` / `.gmnameannounce` -- Announce showing sender name
- [ ] `.saveall` -- Save all online players
- [ ] `.sendglobalmail` -- Send mail to all online players
- [ ] `.send items` / `.send money` / `.send message` -- Additional send subcommands
- [ ] `.cheat cooldown on/off` -- Toggle infinite cooldowns
- [ ] `.cheat power on/off` -- Toggle infinite mana/energy
- [ ] `.event activelist` -- List active server events
- [ ] `.event start #id` / `.event stop #id` -- Start/stop events (holidays, etc.)
- [ ] `.group leader` / `.group disband` / `.group remove` -- Group management
- [ ] `.instance listbinds` / `.instance unbind` / `.instance stats` -- Instance management
- [ ] `.achievement add` -- Grant achievements
- [ ] `.quest reward` -- Grant quest reward directly
- [ ] `.ticket reset` -- Reset ticket counter
- [ ] `.dev on/off` -- Toggle dev mode
- [ ] `.playall #soundid` -- Play sound server-wide
- [ ] `.list auras` -- Inspect auras on target
- [ ] `.npc set level` -- Set creature level
- [ ] `.npc set factionid` -- Set creature faction
- [ ] `.npc set phase` -- Set creature phase
- [ ] `.npc add temp` -- Spawn temporary NPC
- [ ] `.npc follow start/stop` -- NPC follow toggle

### Medium Priority -- Useful but Less Frequent

- [ ] `.arena ...` -- Arena management (flush, rename, captain, etc.)
- [ ] `.phasing ...` -- Phasing commands (add/remove NPC/player phases)
- [ ] `.lfg ...` -- LFG system management
- [ ] `.console ...` -- Remote console commands
- [ ] `.debug play cinematic #id` -- Play cinematic
- [ ] `.debug play movie #id` -- Play movie
- [ ] `.debug play sound #id` -- Play sound locally
- [ ] `.debug arena` / `.debug bg` -- Start arenas/BGs with fewer players
- [ ] `.lookup event` -- Search events by name
- [ ] `.lookup faction` -- Search factions by name
- [ ] `.lookup map` -- Search maps by name
- [ ] `.lookup player account/email/ip` -- Search players by account info
- [ ] `.lookup spellid` -- Reverse lookup spell by ID
- [ ] `.pdump write/load/copy` -- Character dump import/export
- [ ] `.neargrave` / `.linkgrave` -- Graveyard management
- [ ] `.go graveyard` / `.go grid` -- Additional teleport targets
- [ ] `.npc set entry` -- Change creature template
- [ ] `.npc set flag` / `.npc set spawntime` -- NPC property editing
- [ ] `.npc add item` / `.npc delete item` -- Vendor item management
- [ ] `.npc textemote` / `.npc whisper` -- Additional NPC communication
- [ ] `.modify reputation` -- Set reputation with faction
- [ ] `.modify talentpoints` -- Set free talent points
- [ ] `.modify bit` -- Toggle field bits
- [ ] `.character erase` -- Permanently delete character
- [ ] `.character level` -- Set exact level
- [ ] `.character reputation` -- View reputation
- [ ] `.character titles` -- View known titles
- [ ] `.ban ip` / `.baninfo ip` / `.banlist ip` -- IP-based bans
- [ ] `.disable add/remove` (quest, map, spell, etc.) -- Disable content
- [ ] `.bf start/stop/enable/switch/timer` -- Battlefield control

### Low Priority -- Niche or Rarely Used

- [ ] `.account password` -- Change own password (player-facing)
- [ ] `.commands` / `.help` -- Redundant with addon UI
- [ ] `.flusharenapoints` -- Weekly arena maintenance
- [ ] `.server set log level` -- Server debug logging
- [ ] `.wpgps` -- Developer SQL waypoint output
- [ ] `.itemmove` -- Not implemented server-side
- [ ] `.debug Mod32Value` / `.debug moveflags` / `.debug areatriggers` -- Deep debugging
- [ ] `.instance savedata` -- Save instance data
- [ ] `.learn all Blizzard` -- Default GM spells
- [ ] `.learn all my pettalents` -- Hunter pet talents
- [ ] `.npc add formation` -- Formation management
- [ ] `.npc set link` -- Linked respawns
- [ ] `.npc set enablemove` -- Not implemented server-side
- [ ] `.honor add kill` -- Simulate PvP kill honor
- [ ] `.wp reload` -- Reload waypoint path

---

## Weather Expansion (Server Tab)

Current weather dropdown has 5 options. Could expand with intensity variants:

- [ ] Fine (clear) -- `.wchange 0 0`
- [x] Fog -- `.wchange 0 1`
- [ ] Light Rain -- `.wchange 1 0.5`
- [x] Rain -- `.wchange 1 1`
- [ ] Downpour -- `.wchange 1 2`
- [ ] Light Snow -- `.wchange 2 0.5`
- [x] Snow -- `.wchange 2 1`
- [ ] Blizzard -- `.wchange 2 2`
- [x] Sandstorm -- `.wchange 3 1`
- [ ] Heavy Sandstorm -- `.wchange 3 2`
- [ ] Thunderstorm -- `.wchange 4 1` (if supported by core)

---

*Last updated: 2026-03-29*
