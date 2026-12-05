# old-gateway — Gateway DX4831

**Role:** Monitoring today → lab pool once mon-01 takes over  
**Status:** Running  
**Build phase:** Phase 3

## What this machine does

Today's monitoring box (Uptime Kuma, Prometheus and Grafana on Windows). Once mon-01 takes over, it joins the lab pool.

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
| Uptime Kuma | Up/down alerts | — | Moving to mon-01 | Back up its data folder, restore on mon-01. |
| Prometheus + Grafana | Metrics + dashboards | — | Moving to mon-01 | Rebuilt natively on mon-01; re-import your dashboards (e.g. 18667). |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-05-06

- Uptime Kuma (Node.js + Task Scheduler), Prometheus and Grafana set up on Windows. Grafana dashboard 18667 imported.
