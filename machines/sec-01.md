# sec-01 — Lenovo (pick from the 15) — any i5

**Role:** Security overflow: what can't run on the firewall — Vaultwarden, Authelia, RustDesk server  
**Status:** Incoming  
**Build phase:** Phase 3

## What this machine does

The security overflow box: the security tools that can't run on the firewall. Vaultwarden (your password manager, reachable only over the VPN), Authelia (the 2FA login in front of admin pages) and the RustDesk relay.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — any i5 |
| CPU | TBD |
| RAM | 8 GB |
| Storage | 120 GB SSD (min 64 GB) |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 20 Servers |
| IP address | TBD |

> Vaultwarden reachable only over WireGuard. Cortana never gets access.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| RustDesk server | Self-hosted remote desktop relay | Native (.deb) | To migrate | Keep its key files so clients still trust it. |
| Vaultwarden | Password manager | Native (built from source) | Planned | WireGuard only. Cortana never gets access. |
| Authelia | Single sign-on + 2FA for admin pages | Native (.deb) | Planned | Caddy on fw-01 checks every admin login with it. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
