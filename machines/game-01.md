# game-01 — Intel SR2612URR #1

**Role:** Game server — stays where it is  
**Status:** Running  
**Build phase:** Phase 6

## What this machine does

The game server. Today it also runs the website and Discord bot; once those move to web-01 it only hosts games for you and your friends.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Intel SR2612URR #1 |
| CPU | 2× Xeon (TBD) |
| RAM | 16–32 GB (confirm) |
| Storage | TBD |
| Network | TBD |
| OS | Windows Server 2019 DC |
| VLAN | 30 Public |
| IP address | TBD |

> Website + bot move off to web-01 in Phase 5.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Veeam Agent (Windows) | Image backups of the Windows boxes | Native (Windows) | Planned | Free edition; saves to a share on bak-01. |
| Game server(s) | Your game server | Bare metal | Running | Public VLAN, only game ports forwarded. |
| Website (XAMPP) | Dracon-Gaming site: Apache + MariaDB + PHP | — | Moving to web-01 | Repo: Dracon-Gaming. Lock down XAMPP defaults first. |
| Discord bot (discord.py) | Your bot | — | Moving to web-01 | Start at boot, run without login, restart on failure. |
| Wiki (existing) | Wiki | — | Moving to web-01 | Part of the Dracon-Gaming site. Which wiki software? (Open Questions) |
| Forum (existing) | Forum | — | Moving to web-01 | In Dracon-Gaming/forum — its layout looks like phpBB. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### Before 2026-11-29

- Running Windows Server 2019 Datacenter: game servers, website and the discord.py bot.
