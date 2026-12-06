# cloud-01 — Lenovo (pick from the 15) — fastest i5/i7 + biggest SSD

**Role:** Personal cloud: Nextcloud, Syncthing, Gitea (Immich later) — files stored on TrueNAS  
**Status:** Incoming  
**Build phase:** Phase 6

**Playbook:** [cloud-01-personal-cloud](../playbooks/cloud-01-personal-cloud.md)

## What this machine does

Your personal cloud, like Google Drive or OneDrive: Nextcloud for files, calendar, contacts and photo upload, Syncthing for folder sync between PCs, and Gitea for code. The apps run here; the files live on TrueNAS.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — fastest i5/i7 + biggest SSD |
| CPU | TBD |
| RAM | 16 GB |
| Storage | Large: 500 GB SSD for now (250 GB once files move to TrueNAS) |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 20 Servers |
| IP address | TBD |

> Photos and files live here until nas-01 has an HBA + bigger drives.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Gitea | Your own GitHub for code + playbooks | Native (binary) | Planned | Cortana proposes playbook changes here. |
| Nextcloud + Memories | Files, calendar, contacts, photo backup | Native (Apache + PHP + MariaDB) | Planned | Your Google Drive / OneDrive. Data on TrueNAS once nas-01 is ready. |
| Syncthing | Keeps folders in sync between your PCs | Native (apt) | Planned | cloud-01 is the always-on copy. |
| Immich | Google Photos-style photo backup | No official native install | On hold | Leftovers: try the community native installer last. Its AI can use cortana. Nextcloud Memories covers photos until then. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
