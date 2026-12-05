# mon-01 — Gateway DX4831

**Role:** Uptime Kuma until it moves to mgmt-01 → lab pool  
**Status:** Running  
**Build phase:** Phase 3

## What this machine does

Today's monitoring box: Uptime Kuma, Prometheus and Grafana watch the lab. Once monitoring moves to mgmt-01, it joins the lab pool.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Gateway DX4831 |
| CPU | TBD |
| RAM | TBD |
| Storage | TBD |
| Network | TBD |
| OS | Windows |
| VLAN | — |
| IP address | TBD |

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Uptime Kuma | Up/down alerts | — | Moving to mgmt-01 | Back up its data folder, restore on mgmt-01. |
| Prometheus + Grafana | Metrics + dashboards | — | Moving to — | Rebuild plan uses Beszel instead — keep or retire? |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-05-06

- Uptime Kuma (Node.js + Task Scheduler), Prometheus and Grafana set up on Windows. Grafana dashboard 18667 imported.
