# bak-01 — Lenovo M710e SFF + big 3.5 in. drive

**Role:** Backup server: BorgBackup for every Linux box + Windows image backups  
**Status:** Incoming  
**Build phase:** Phase 2

**Playbook:** [bak-01-borg](../playbooks/bak-01-borg.md)

## What this machine does

The backup server. Every night each Linux box sends its changes here with BorgBackup, and the Windows boxes send image backups, so a mistake or a dead drive can be undone. It then copies everything to nas-01.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo M710e SFF + big 3.5 in. drive |
| CPU | TBD |
| RAM | 8 GB |
| Storage | Large: 1–2 TB 3.5 in. HDD + small OS SSD |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 20 Servers |
| IP address | TBD |

> Copies itself to nas-01 nightly (copy 2) + USB drive off-site (copy 3).

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| BorgBackup + borgmatic | Nightly backups of every Linux box, synced to TrueNAS | Native (apt) | Planned | Keep 7 daily, 4 weekly, 6 monthly. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
