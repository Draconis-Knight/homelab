# pve-03 — Lenovo (pick from the 15) — fastest i5/i7

**Role:** Proxmox node: Immich, Nextcloud  
**Status:** Incoming  
**Build phase:** Phase 2

## What this machine does

Proxmox node 3, the personal-data node: photo backup (Immich) and files, calendar and contacts (Nextcloud).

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
| Immich | Phone photo + video backup | VM (Docker) | Planned |  |
| Nextcloud | Files, calendar, contacts | VM | Planned |  |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
