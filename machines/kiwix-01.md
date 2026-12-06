# kiwix-01 — Lenovo (pick from the 15) — any i5 (needs a drive bay)

**Role:** Offline library: Kiwix (kiwix-serve) — Wikipedia and more, without the internet  
**Status:** Incoming  
**Build phase:** Phase 6

**Playbook:** [kiwix-01-kiwix](../playbooks/kiwix-01-kiwix.md)

## What this machine does

Your offline library. Kiwix serves Wikipedia, dictionaries, free books and how-to sites from downloaded files, so anyone at home can read them in a browser even when the internet is down. Cortana can look things up here too.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — any i5 (needs a drive bay) |
| CPU | TBD |
| RAM | 4–8 GB |
| Storage | Large: 1 TB SSD or HDD (min 500 GB) |
| Network | TBD |
| OS | Ubuntu Server 24.04 |
| VLAN | 40 Home |
| IP address | TBD |

> Freed up by putting security on the firewall.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Kiwix (kiwix-serve) | Offline Wikipedia, books, how-to sites | Native (apt: kiwix-tools) | Planned | Serves .zim files from library.kiwix.org on port 8080; Cortana can search it too. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
