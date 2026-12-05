# cloud-01 — Lenovo (pick from the 15) — fastest i5/i7 + biggest SSD

**Role:** Nextcloud + Memories: files, calendar, contacts and phone photo backup  
**Status:** Incoming  
**Build phase:** Phase 6

## What this machine does

Your own cloud: Nextcloud keeps your files, calendar and contacts in sync, and its Memories app backs up and organises your phone photos. It gets the biggest drive of the Lenovos.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — fastest i5/i7 + biggest SSD |
| CPU | TBD |
| RAM | 16 GB |
| Storage | Biggest SSD (photos) |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 20 Servers |
| IP address | TBD |

> Photos and files live here until nas-01 has an HBA + bigger drives.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Nextcloud + Memories | Files, calendar, contacts, photo backup | Native (Apache + PHP + MariaDB) | Planned | Memories = photo timeline, Recognize = faces. Replaces Immich (Docker-only). |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
