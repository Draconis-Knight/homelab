# web-01 — Lenovo (pick from the 15) — any i5

**Role:** Public sites: Dracon-Gaming website (forum, wiki), book site, DJ site (XAMPP) + Discord bot, via Cloudflare  
**Status:** Incoming  
**Build phase:** Phase 5

**Playbook:** [web-01-public-sites](../playbooks/web-01-public-sites.md)

## What this machine does

Runs your public sites: the Dracon-Gaming website with its wiki and forum, the book site and the DJ site (each on its own address), plus the Discord bot. Cloudflare Tunnel publishes them without opening ports, and it sits on the Public VLAN so a hacked site can't reach the rest of the lab.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — any i5 |
| CPU | TBD |
| RAM | 8–16 GB |
| Storage | Large: 250 GB SSD (sites + forum database) |
| Network | Onboard |
| OS | TBD (XAMPP) |
| VLAN | 30 Public |
| IP address | TBD |

> Lock down XAMPP before going public (MariaDB root password, phpMyAdmin local only).

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Veeam Agent (Windows) | Image backups of the Windows boxes | Native (Windows) | Planned | Free edition; saves to a share on bak-01. |
| Website (XAMPP) | Dracon-Gaming site: Apache + MariaDB + PHP | XAMPP | To migrate | Repo: Dracon-Gaming. Lock down XAMPP defaults first. |
| Book + DJ sites | Your book site and DJ site, each on its own address | Apache virtual hosts (XAMPP) | Planned | Static pages built by their Python tools. Repos: book-site, Dj-Draconis. For now books.dracongaming.ca + dj.dracongaming.ca; own domain later. |
| Cloudflare Tunnel (cloudflared) | Publishes the websites without opening ports | Native (.deb / Windows service) | Planned | Your domain's DNS stays at Cloudflare. |
| Discord bot (discord.py) | Your bot | Scheduled task | To migrate | Start at boot, run without login, restart on failure. |
| Ghost | Blog | Native (ghost-cli) | Decide | From the plan doc — still want a blog? |
| Wiki (existing) | Wiki | Native | To migrate | Part of the Dracon-Gaming site. Which wiki software? (Open Questions) |
| Forum (existing) | Forum | PHP (XAMPP) | To migrate | In Dracon-Gaming/forum — its layout looks like phpBB. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
