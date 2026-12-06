# mail-01 — Lenovo (pick from the 15) — fast i5/i7

**Role:** Email: iRedMail (mail server, webmail, spam + virus filter)  
**Status:** Incoming  
**Build phase:** Phase 7

**Playbook:** [mail-01-iredmail](../playbooks/mail-01-iredmail.md)

## What this machine does

Runs your email (iRedMail): mailboxes, webmail and the spam filter, with the whole box to itself because mail needs the RAM and has to stay up.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — fast i5/i7 |
| CPU | TBD |
| RAM | 8–16 GB |
| Storage | Large: 250 GB SSD (mailboxes) |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 30 Public |
| IP address | TBD |

> Give it the whole box; the virus scanner alone wants ~2 GB RAM.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| iRedMail | Email, webmail, spam filter | Native (installer) | Planned | Replaces mailcow (Docker-only). Give it the whole box. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
