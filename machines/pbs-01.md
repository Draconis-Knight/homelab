# pbs-01 — Lenovo M710e SFF + big 3.5 in. drive

**Role:** Proxmox Backup Server  
**Status:** Incoming  
**Build phase:** Phase 2

## What this machine does

The backup server. Every night it copies every VM and container from the cluster, so a mistake or a dead drive can be undone. It's a separate box so a cluster problem can't take the backups with it.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo M710e SFF + big 3.5 in. drive |
| CPU | TBD |
| RAM | 8–16 GB |
| Storage | Largest 3.5 in. drive |
| Network | Onboard |
| OS | Proxmox Backup Server |
| VLAN | 20 Servers |
| IP address | TBD |

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Proxmox Backup Server | Nightly backups, synced to TrueNAS | Bare metal | Planned | Keep 7 daily, 4 weekly, 6 monthly. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
