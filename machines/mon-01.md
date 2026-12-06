# mon-01 — Lenovo (pick from the 15) — any i5

**Role:** Monitoring: Uptime Kuma, Prometheus + Grafana, Beszel, Homepage  
**Status:** Incoming  
**Build phase:** Phase 3

**Playbook:** [mon-01-monitoring](../playbooks/mon-01-monitoring.md)

## What this machine does

The monitoring box: Uptime Kuma alerts you when something goes down, Prometheus and Grafana graph every machine over time, Beszel shows live resource use, and Homepage is the start page with every service on it.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Lenovo (pick from the 15) — any i5 |
| CPU | TBD |
| RAM | 8–16 GB |
| Storage | Large: 250 GB SSD (metrics history) |
| Network | Onboard |
| OS | Ubuntu Server 24.04 |
| VLAN | 10 Management |
| IP address | TBD |

> Takes over from the Gateway DX4831 (old-gateway).

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Uptime Kuma | Up/down alerts | Native (Node.js) | To migrate | Back up its data folder, restore on mon-01. |
| Beszel | Resource graphs | Native (binary) | Planned | Small agent on every box. |
| Homepage | Start page | Native (Node.js) | Planned |  |
| Prometheus + Grafana | Metrics + dashboards | Native (apt) | To migrate | Rebuilt natively on mon-01; re-import your dashboards (e.g. 18667). |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
