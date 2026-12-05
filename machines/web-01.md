# web-01 — Lenovo (pick from the 15) — any i5

**Role:** Website (XAMPP) + Discord bot (scheduled task)  
**Status:** Incoming  
**Build phase:** Phase 5

## What this machine does

Runs your website and Discord bot. It's separate from the game server so a busy game can't slow the site, and it sits on the Public VLAN so a hacked site can't reach the rest of the lab.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — any i5 |
| CPU | TBD |
| RAM | 8–16 GB |
| Storage | TBD |
| Network | Onboard |
| OS | TBD (XAMPP) |
| VLAN | 30 Public |
| IP address | TBD |

> Lock down XAMPP before going public (MariaDB root password, phpMyAdmin local only).

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Veeam Agent (Windows) | Image backups of the Windows boxes | Native (Windows) | Planned | Free edition; saves to a share on bak-01. |
| Website (XAMPP) | Apache + MariaDB + PHP | Bare metal | To migrate | Lock down XAMPP defaults first. |
| Discord bot (discord.py) | Your bot | Scheduled task | To migrate | Start at boot, run without login, restart on failure. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
