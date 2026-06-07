# Contributing to GMAdmin

Thank you for helping improve GMAdmin. This project is **GPLv3** (see [`LICENSE`](LICENSE)); contributions are accepted under the same license.

Public collaboration happens on **GitHub**: [lolmorrisson/gmadmin](https://github.com/lolmorrisson/gmadmin).

## Reporting bugs

1. Check you are on the latest [release](https://github.com/lolmorrisson/gmadmin/releases) when possible.
2. Open a **[bug report](https://github.com/lolmorrisson/gmadmin/issues/new?template=bug_report.md)**.
3. Include **GMAdmin version**, **WoW client**, and **server core** (e.g. EmuCoach 4.3.4 / TrinityCore). Most issues are parsing or GM-command differences between cores.
4. Add steps to reproduce and, if relevant, **exact server chat text** or screenshots.

## Feature requests

Use the **[feature request template](https://github.com/lolmorrisson/gmadmin/issues/new?template=feature_request.md)**. Say which cores and client versions matter to you — the roadmap includes broader TrinityCore / AzerothCore / EmuCoach support.

## Pull requests

1. Fork [lolmorrisson/gmadmin](https://github.com/lolmorrisson/gmadmin) on GitHub.
2. Create a branch from `main`.
3. Keep changes focused; match existing Lua style and WoW **4.3.4** API constraints (no retail `C_*` APIs unless verified).
4. Test in-game on your server and note the environment in the PR template.
5. Open a pull request against `main`.

Do not commit secrets, personal paths, or server credentials.

## Development notes

- **3.0.0** is tested primarily on **EmuCoach 4.3.4**; other cores may need compatibility profiles later.
- Install from a git checkout by copying the `GMAdmin` folder into `Interface/AddOns/` (same as a release zip).
- See [`README.md`](README.md) and [`CHANGELOG.md`](CHANGELOG.md) for scope and history.

## Questions

Use GitHub **Issues** with the feature request template if you are proposing behavior, or a bug report if something is broken. There is no separate support forum at this time.
