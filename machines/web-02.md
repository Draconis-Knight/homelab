# web-02 — Lenovo (pick from the 15) — any i5

**Role:** Timecard + recipe sites (XAMPP)  
**Status:** Incoming  
**Build phase:** Phase 5

## What this machine does

Runs your timecard and recipe websites on their own XAMPP install, separate from the main website.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — any i5 |
| CPU | TBD |
| RAM | 8–16 GB |
| Storage | SSD |
| Network | Onboard |
| OS | TBD (XAMPP) |
| VLAN | 30 Public |
| IP address | TBD |

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Cloudflare Tunnel (cloudflared) | Publishes the websites without opening ports | Native (.deb / Windows service) | Planned | Your domain's DNS stays at Cloudflare. |
| Timecard + recipe sites | Your timecard app + recipe site | XAMPP | To migrate | Where do they run today? (Open Questions) |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
