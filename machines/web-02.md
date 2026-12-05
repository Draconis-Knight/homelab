# web-02 — Lenovo (pick from the 15) — any i5

**Role:** Ghost blog + wiki + forum  
**Status:** Incoming  
**Build phase:** Phase 5

## What this machine does

Runs the blog (Ghost), the wiki and the forum, on the Public VLAN behind proxy-01, so a problem with one of these sites can't reach the rest of the lab.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — any i5 |
| CPU | TBD |
| RAM | 8–16 GB |
| Storage | SSD |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 30 Public |
| IP address | TBD |

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Ghost | Blog | Native (ghost-cli) | Planned |  |
| Wiki (existing) | Wiki | Native | To migrate | Which software? (Open Questions) |
| Forum (existing) | Forum | Native | To migrate | Which software? (Open Questions) |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
