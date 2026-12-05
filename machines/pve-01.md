# pve-01 — Lenovo (pick from the 15) — fastest i5/i7

**Role:** Proxmox node: security (AdGuard, Vaultwarden, Authelia, CrowdSec, Nginx PM)  
**Status:** Incoming  
**Build phase:** Phase 2

## What this machine does

Proxmox node 1, the security node. It hosts the services that guard everything else: DNS filtering, the password manager, the login gateway and the web proxy.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — fastest i5/i7 |
| CPU | TBD |
| RAM | 32 GB |
| Storage | SSD |
| Network | Onboard |
| OS | Proxmox VE |
| VLAN | 20 Servers |
| IP address | TBD |

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| CrowdSec | Blocks known-bad IPs at Nginx + firewall | LXC + OPNsense plugin | Planned |  |
| Proxmox VE cluster | Runs every VM + container | Bare metal | Planned | Read-only access for Cortana. |
| AdGuard Home (×2) | Ad + tracker blocking DNS | LXC | Planned | Unbound on OPNsense as upstream. |
| Nginx Proxy Manager | Reverse proxy + HTTPS for every app | LXC | Planned |  |
| Vaultwarden | Password manager | LXC (Docker) | Planned | WireGuard only. Cortana never gets access. |
| Authelia | Single sign-on + 2FA for admin pages | LXC | Planned |  |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
