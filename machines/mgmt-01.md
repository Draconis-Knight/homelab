# mgmt-01 — Lenovo (pick from the 15) — fast i5/i7

**Role:** Management: Ansible + Semaphore, Uptime Kuma, Beszel, Homepage, RustDesk server, Forgejo, AdGuard #2  
**Status:** Incoming  
**Build phase:** Phase 3

## What this machine does

The management box: Ansible and Semaphore to set up and patch every machine, Uptime Kuma and Beszel to watch them, the start page, the RustDesk relay, Forgejo for code, and the second DNS filter. Cortana's 'hands' and 'eyes' live here.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — fast i5/i7 |
| CPU | TBD |
| RAM | 16 GB |
| Storage | SSD |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 10 Management |
| IP address | TBD |

> Cortana's 'hands' (Ansible) and 'eyes' (monitoring) live here.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Ansible + Semaphore UI | Builds + patches every host | Native (apt / .deb) | Planned | Cortana's only way to change things. |
| AdGuard Home (×2) | Ad + tracker blocking DNS | Native (binary) | Planned | Unbound on OPNsense as upstream. |
| Uptime Kuma | Up/down alerts | Native (Node.js) | To migrate | Back up its data folder, restore on mgmt-01. |
| Beszel | Resource graphs | Native (binary) | Planned | Small agent on every box. |
| Homepage | Start page | Native (Node.js) | Planned |  |
| RustDesk server | Self-hosted remote desktop relay | Native (.deb) | To migrate | Keep its key files so clients still trust it. |
| Forgejo | Git for site, bot, playbooks | Native (binary) | Planned | Cortana proposes playbook changes here. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
