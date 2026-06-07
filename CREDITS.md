# GMAdmin — Credits & Lineage

**GMAdmin** (2026–present) is a fork and rebrand maintained by Lawrence Morrisson. It continues the **TrinityAdmin** lineage for WoW **4.3.4 (Cataclysm)**, itself derived from **MangAdmin**. All of these projects are open source under **GPL-3.0**.

Attribution here is based on upstream READMEs, archived releases, and public repositories. History spans nearly twenty years and many community mirrors — **if someone is missing or credited incorrectly, please [open an issue](https://github.com/lolmorrisson/gmadmin/issues) and we will fix it.**

---

## Lineage (direct ancestors)

```
MangAdmin (~2007)
  └── TrinityAdmin (~2009, TrinityCore port)
        └── TrinityAdmin v2 — NixAJ (~2013)
              └── TrinityAdmin v2.5 — SuperStyro (2018–2020)
                    └── GMAdmin 3.0 — this project (2026)
```

### MangAdmin

The root GM admin addon for [MaNGOS](https://www.getmangos.eu/) private servers.

| | |
|---|---|
| **Primary developer** | [jmeinke](https://github.com/jmeinke) (Johannes Meinke) |
| **Original idea** | Athrus (mangosproject.org forums) |
| **Repository** | [github.com/jmeinke/mangadmin](https://github.com/jmeinke/mangadmin) |
| **Archive** | [code.google.com/archive/p/mangadmin](https://code.google.com/archive/p/mangadmin) |

### TrinityAdmin (original)

Port of MangAdmin to [TrinityCore](https://trinitycore.org/).

| | |
|---|---|
| **Project owner** | Josh |
| **Developers** | iotech, infamousblob, Atreus420, killat200623, dragonfrost, Necroblack, SuperStyro |
| **Translations & locales** | iotech, Ravenheart, Gimp, Dracula70, MrLakeC, Namida, Amok, Lyrr123, borgotech, Morpheux, Georgios, Kitharo |
| **Other code** | Glitchy (GOB spawn/move code, from Object Playground for ArcEmu) |
| **Archive** | [code.google.com/archive/p/trinityadmin](https://code.google.com/archive/p/trinityadmin) |
| **Forum** | [talk.trinitycore.org — TrinityAdmin](https://talk.trinitycore.org/t/addon-trinityadmin/12942) |

### TrinityAdmin v2 — NixAJ

Bridge from the Google Code era to GitHub.

| | |
|---|---|
| **Maintainer** | [NixAJ](https://github.com/NixAJ) |
| **Repository** | [github.com/NixAJ/trinityadmin](https://github.com/NixAJ/trinityadmin) |

### TrinityAdmin v2.5 — SuperStyro

The immediate upstream this fork grew from (3.x and 4.x branches, including 4.3.4 work).

| | |
|---|---|
| **Maintainer** | [SuperStyro](https://github.com/superstyro) |
| **Repository** | [github.com/superstyro/TrinityAdmin](https://github.com/superstyro/TrinityAdmin) (archived) |

---

## Related projects (same family, not direct upstream)

These share MangAdmin / TrinityAdmin DNA or the same problem space. GMAdmin is **not** a fork of them, but they are worth knowing about:

| Project | Author | Server | Repository |
|---|---|---|---|
| **AzerothCoreAdmin (ACAdmin)** | [LightDestory](https://github.com/LightDestory) | AzerothCore | [AzerothCoreAdmin](https://github.com/LightDestory/AzerothCoreAdmin) |
| **AzerothAdmin** | SuperStyro | AzerothCore (3.3.5) | [AzerothAdmin](https://github.com/superstyro/AzerothAdmin) |
| **GM Genie** | [chocochaos](https://github.com/chocochaos) | TrinityCore (independent lineage) | [GMGenie](https://github.com/chocochaos/GMGenie) |
| **FireAdmin** | unknown | TrinityCore (mentioned in MangAdmin README) | no known public repository |
| **Maddin's MangAdmin** | zogga99 | MaNGOS | [Maddin-s-MangAdmin](https://github.com/zogga99/Maddin-s-MangAdmin) |

LightDestory's [AzerothCoreAdmin](https://github.com/LightDestory/AzerothCoreAdmin) credits the same chain: *MangAdmin → TrinityAdmin v2 (iotech) → TrinityAdmin v2.5 (SuperStyro)*, plus Pryd, Gimp, and Shocker for specific upstream contributions.

---

## GMAdmin (this fork)

| | |
|---|---|
| **Maintainer** | Lawrence Morrisson ([@lolmorrisson](https://github.com/lolmorrisson)) |
| **Repository** | [github.com/lolmorrisson/gmadmin](https://github.com/lolmorrisson/gmadmin) |
| **Releases** | [github.com/lolmorrisson/gmadmin/releases](https://github.com/lolmorrisson/gmadmin/releases) |

Major changes in 3.0.0 include the GMAdmin rebrand, self-contained tab UI, ChatBridge architecture, EmuCoach-focused Server tab, and Cataclysm teleport/search/ticket work. See [CHANGELOG.md](CHANGELOG.md) for detail.

---

## License

GMAdmin is licensed under **GNU General Public License v3.0**, consistent with MangAdmin, TrinityAdmin, and the forks listed above. See [LICENSE](LICENSE) and file headers. When distributing copies or derivatives, preserve copyright notices, state changes, and pass on the same license.
