# proxy-01 — Lenovo (pick from the 15) — any i5

**Role:** Front door for web apps: Caddy (HTTPS) + Authelia (2FA login) + CrowdSec  
**Status:** Incoming  
**Build phase:** Phase 3

## What this machine does

The front door for every web app. Caddy gives each site its HTTPS address, Authelia asks for a 2FA login before any admin page, and CrowdSec blocks known attackers. It's the only box the internet can reach directly.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — any i5 |
| CPU | TBD |
| RAM | 8 GB |
| Storage | SSD |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 30 Public |
| IP address | TBD |

> The only box the internet reaches on ports 80/443; the firewall lets it talk to the apps behind it.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| CrowdSec | Blocks known-bad IPs at Caddy + firewall | Native (apt) + OPNsense plugin | Planned |  |
| Caddy | Reverse proxy + automatic HTTPS for every app | Native (apt) | Planned | Replaces Nginx Proxy Manager (Docker-only). |
| Authelia | Single sign-on + 2FA for admin pages | Native (.deb) | Planned |  |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
