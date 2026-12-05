# vault-01 — Lenovo (pick from the 15)

**Role:** Vaultwarden password manager — nothing else on it  
**Status:** Incoming  
**Build phase:** Phase 4

## What this machine does

Runs Vaultwarden, your password manager, and nothing else. Keeping it alone on its own box, reachable only over the VPN, means a problem anywhere else can't expose your passwords.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) |
| CPU | TBD |
| RAM | 4–8 GB |
| Storage | SSD |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 20 Servers |
| IP address | TBD |

> Reachable only over WireGuard. Cortana never gets access.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Vaultwarden | Password manager | Native (built from source) | Planned | WireGuard only. Cortana never gets access. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
