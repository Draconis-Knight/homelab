# nas-01 — Dell PowerEdge 2900

**Role:** TrueNAS — 2nd copy of backups, later shared storage  
**Status:** Installed - needs config  
**Build phase:** Phase 0 + 6

## What this machine does

The storage server. TrueNAS keeps the second copy of every backup and your shared files, spread across several drives so one failure loses nothing.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Dell PowerEdge 2900 |
| CPU | 2× Xeon (TBD) |
| RAM | TBD (FB-DIMM) |
| Storage | 3× 500 GB + 2× 250 GB (see Drives) |
| Network | TBD |
| OS | TrueNAS SCALE |
| VLAN | 20 Servers |
| IP address | TBD |

> PERC 5/i is a RAID card: swap for a plain SAS HBA before trusting data to ZFS.
>
> **Build guide:** [playbooks/nas-01-truenas.md](../playbooks/nas-01-truenas.md) — stages 0–7 with the drive, dataset and share map.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| TrueNAS SCALE | Backup copy #2, later shared storage | Bare metal | Installed - needs config | Scrubs, SMART tests, email alerts. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### Before 2026-11-29

- TrueNAS SCALE installed and drives installed. Pool not built yet.

### 2026-12-04

- Pool plan: 3× 500 GB RAIDZ1 + 2× 250 GB mirror ≈ 1,250 GB usable. PERC 5/i to be swapped for a SAS HBA.

### 2026-12-04 — playbook written

- **What I did:** wrote the [TrueNAS playbook](../playbooks/nas-01-truenas.md) and added a datasets + shares map to the tracker's Drives tab.
- **Plan:** map every bay now (stage 0), save the config, then buy the HBA and reinstall TrueNAS cleanly on mirrored boot drives before building the pools.
- **Next:** stage 0 — run get-specs.sh, map the bays in the PERC menu (Ctrl+R), record serials and SMART.
