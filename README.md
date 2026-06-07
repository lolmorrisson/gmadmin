# GMAdmin

GMAdmin is a GM/staff interface addon for **WoW 4.3.4 (Cataclysm)** TrinityCore servers. It was built and tested primarily for **[EmuCoach](https://www.emucoach.com/)**; it may work on other TrinityCore 4.3.4 realms, but command output, security levels, and core patches can differ—expect to verify GM commands and chat parsing on any non-EmuCoach server.

This project is a modernization of **TrinityAdmin** (itself a fork of MangAdmin). See [`CREDITS.md`](CREDITS.md) for upstream authors.

## Highlights

- **Tabbed GM toolkit** — GM cheats/modes, character tools, NPC/GOB editors, teleports, tickets, server status, action log, online list, search, bots, and settings.
- **ChatBridge parsing** — Server, WHO, ticket, and lookup output is routed through structured handlers instead of one giant chat hook.
- **EmuCoach-aware Server tab** — Revision/diff metrics, uptime, online counts, event list, reload controls, and weather.
- **Tickets workflow** — Email-style ticket list, multi-line detail parsing, and minimap alert when new tickets arrive.
- **Search & lookup** — Dedicated SEARCH tab for items, NPCs, gameobjects, quests, spells, skills, and events (with start/stop).
- **Teleports** — Expanded Cataclysm locations, custom teleports, and a location recorder.
- **Live status buttons** — Cheat and GM setting toggles highlight green/red based on actual server state.
- **Themes & layout** — Configurable colors, draggable window, text branding, and a dedicated Settings tab.

**[Full list of changes in `CHANGELOG.md`](CHANGELOG.md)** — includes every major improvement in this fork.

## Requirements

- WoW client **4.3.4** (Interface 40300) — primary target
- **TrinityCore** server (EmuCoach recommended; not MaNGOS, Arc, etc.)
- WoW **3.3.5a** may partially work but is not the focus of this fork

## Installation

1. Copy the `GMAdmin` folder into your client's `Interface/AddOns/` directory.
2. On the server, review GM command security levels if needed (for example, `.account onlinelist` may require a higher GM level than your staff have).
3. Log in and open GMAdmin from the side minimenu (**GM** button at the top) or the main window.
4. If Tickets or Who tabs error on first open, click the tab again, then use **Settings → Change Language** to reload once.

## Tabs

| Tab | Purpose |
|-----|---------|
| **GM** | GM modes, cheats, moderation shortcuts, GM level display |
| **CHAR** | Character modify, level, money, model viewer, ban/kick/delete (with confirmations) |
| **NPC** | Spawn, modify, waypoint, and emote tools |
| **GOB** | Nearby objects, target info, D-pad placement, model viewer |
| **TELE** | Zone/area teleports, custom locations, location recorder |
| **TICKETS** | Open tickets, assign, respond, teleport to player |
| **SERVER** | Core revision, uptime, player counts, diff graph, events, reload, weather |
| **LOG** | Filterable action log with category colors and persistence |
| **WHO** | Online list with search and **Show GMs** filter |
| **SEARCH** | Lookup items, NPCs, GOs, quests, spells, skills, and events |
| **BOTS** | Bot aggressive/passive and related controls |
| **SETTINGS** | Language, theme colors, version, minimenu toggle |

## License

GPLv3 — see file headers and [`CREDITS.md`](CREDITS.md).
