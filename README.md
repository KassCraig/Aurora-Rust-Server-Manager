# Aurora Rust Server Manager

**A free, modern server-management experience for Rust community server owners.**

Aurora Rust Server Manager is an independent project exploring a better way to create, configure, operate, and maintain custom Rust servers through one clear graphical interface.

Our goal is simple: make powerful custom-server administration easier to understand and easier to operate—without forcing server owners to live in scattered configuration files, terminal windows, and disconnected tools.

> **Project status: Early concept / planning.** This repository currently contains the public project vision, design concepts, and roadmap. The manager is not yet a functional released application. Features described below are planned goals, not claims of completed functionality.

## Interface concepts

The image below is an **AI-generated design concept** created to communicate the direction of the interface. It is not a screenshot of a working application, and the example server metrics, plugin names, controls, and map are illustrative only.

![Aurora Rust Server Manager — AI-generated interface concept](assets/aurora-rust-manager-concept.jpg)

## First utility: read-only server inventory

The repository now includes a small Windows PowerShell diagnostic helper: [Get-RustServerInventory.ps1](tools/Get-RustServerInventory.ps1).

It checks for RustDedicated.exe, server identity folders, server.cfg presence, common Oxide/Carbon plugin folders, backup directories, and available disk space. It can emit JSON. It reports duplicate config keys and sensitive setting names without including configuration values. It does not start or stop servers, modify files, install plugins, or change settings.

Example:

```powershell
.\tools\Get-RustServerInventory.ps1 -ServerRoot "D:\RustServer"
.\tools\Get-RustServerInventory.ps1 -ServerRoot "D:\RustServer" -Identity "myserver" -Json
```

Requires Windows PowerShell 5.1 or PowerShell 7+. See [tools/README.md](tools/README.md) and [the test harness](tests/Test-InventoryScript.ps1).

## What we're aiming to build

A unified desktop control center for custom Rust servers, with planned capabilities such as:

- **Server control:** start, stop, restart, graceful shutdown, and server process status.
- **Configuration editor:** manage server identity, gameplay rules, rates, world settings, and launch options with clear validation.
- **Plugin and mod management:** discover, install, update, enable, disable, and configure supported plugin frameworks where their APIs and licenses permit.
- **Live console and logs:** readable event streams, searchable logs, error visibility, and useful diagnostics.
- **Players and administration:** player activity, moderation workflows, permissions, and admin tools.
- **World and map tools:** map selection, wipe planning, world metadata, and custom-map workflows.
- **Backups and recovery:** scheduled backups, restore points, and safer update procedures.
- **Monitoring:** server health, CPU and memory usage, player counts, network activity, uptime, and performance history.
- **Extensible design:** a modular foundation so additional tools and integrations can be added without turning the manager into an unmaintainable collection of buttons.

The exact feature set will be refined through development and community feedback.

## Why we're starting this

We operate and develop custom Rust server experiences ourselves. Working on Aurora Prim has made the friction of server administration very tangible: owners need a practical way to manage custom rules, plugins, maps, player activity, updates, and recovery without juggling a dozen separate workflows.

We want to turn those lessons into a tool that can help the wider Rust server community—not just our own server.

Aurora Prim is a private development and testing environment. This public repository is a separate project. We will not publish proprietary server code, private configurations, credentials, player data, or other internal Aurora technology here.

## Free and open-source commitment

Our intention is to make the completed manager **free to download and use**, with its source code made available to the community under an open-source license before the first release. We do not plan to put the core server-management application behind a paid download or subscription.

The exact license and distribution details will be selected and documented before the first software release. Until a license is added, this repository is a public project page and its contents remain subject to the default copyright rules.

## Development status

This project is at the concept and planning stage. There is no production-ready installer or functional manager available yet.

See [ROADMAP.md](ROADMAP.md) for the intended development phases and [CONTRIBUTING.md](CONTRIBUTING.md) for how to follow the project and provide feedback.

## Community input

Rust server owners know their workflows best. We want feedback on the repetitive, confusing, or fragile parts of running a modded or custom server.

- Open a GitHub Issue to suggest a feature or report a problem with this project page.
- Share your server-management workflow and the tools you currently rely on.
- Be specific about which Rust server version and plugin framework your suggestion concerns.

## Project independence

Aurora Rust Server Manager is an independent community project and is not affiliated with, endorsed by, or sponsored by Facepunch Studios. Rust is a trademark of its respective owner.

---

**Built from real custom-server experience. Intended for the wider Rust community. Free to use when released.**
