# pve-02 — Lenovo (pick from the 15) — fastest i5/i7

**Role:** Proxmox node: AdGuard #2, Forgejo, Ghost, wiki, forum  
**Status:** Incoming  
**Build phase:** Phase 2

## What this machine does

Proxmox node 2. It runs the second DNS filter, plus code hosting (Forgejo), the blog, the wiki and the forum.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — fastest i5/i7 |
| CPU | TBD |
| RAM | 32 GB |
| Storage | SSD |
| Network | Onboard |
| OS | Proxmox VE |
| VLAN | 20 Servers |
| IP address | TBD |

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Proxmox VE cluster | Runs every VM + container | Bare metal | Planned | Read-only access for Cortana. |
| AdGuard Home (×2) | Ad + tracker blocking DNS | LXC | Planned | Unbound on OPNsense as upstream. |
| Forgejo | Git for site, bot, playbooks | LXC | Planned | Cortana proposes playbook changes here. |
| Ghost | Blog | LXC (Docker) | Planned |  |
| Wiki (existing) | Wiki | LXC | To migrate | Which software? (Open Questions) |
| Forum (existing) | Forum | LXC | To migrate | Which software? (Open Questions) |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
