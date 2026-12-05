# web-01 — Lenovo (pick from the 15) — any i5

**Role:** Public sites: website (XAMPP) + Discord bot, wiki, forum, via Cloudflare  
**Status:** Incoming  
**Build phase:** Phase 5

## What this machine does

Runs your public sites: the main website (XAMPP) and Discord bot, plus the wiki and forum. Cloudflare Tunnel publishes them without opening ports, and it sits on the Public VLAN so a hacked site can't reach the rest of the lab.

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
| Website (XAMPP) | Apache + MariaDB + PHP | XAMPP | To migrate | Lock down XAMPP defaults first. |
| Cloudflare Tunnel (cloudflared) | Publishes the websites without opening ports | Native (.deb / Windows service) | Planned | Your domain's DNS stays at Cloudflare. |
| Discord bot (discord.py) | Your bot | Scheduled task | To migrate | Start at boot, run without login, restart on failure. |
| Ghost | Blog | Native (ghost-cli) | Decide | From the plan doc — still want a blog? |
| Wiki (existing) | Wiki | Native | To migrate | Which software? (Open Questions) |
| Forum (existing) | Forum | Native | To migrate | Which software? (Open Questions) |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
