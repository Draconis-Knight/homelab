# dns-01 — Lenovo (pick from the 15) — any (a Tiny is fine)

**Role:** DNS: AdGuard Home #1 — ad + tracker blocking for every VLAN  
**Status:** Incoming  
**Build phase:** Phase 3

## What this machine does

The lab's DNS server. AdGuard Home answers every 'what's the address of…' question for every device, blocking ads, trackers and malware sites on the way. A second copy runs on mgmt-01, so the internet keeps working if this box is down.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — any (a Tiny is fine) |
| CPU | TBD |
| RAM | 4–8 GB |
| Storage | SSD |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 20 Servers |
| IP address | TBD |

> AdGuard #2 runs on mgmt-01, so DNS survives one box dying.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| AdGuard Home (×2) | Ad + tracker blocking DNS | Native (binary) | Planned | Unbound on OPNsense as upstream. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
