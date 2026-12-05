# pve-05 — Lenovo (pick from the 15) — fastest i5/i7

**Role:** Proxmox node: n8n, Ansible+Semaphore, RustDesk, Uptime Kuma, Beszel, Homepage  
**Status:** Incoming  
**Build phase:** Phase 2

## What this machine does

Proxmox node 5, the management node: automation (n8n, Ansible), monitoring (Uptime Kuma, Beszel), the remote desktop relay and the start page.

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

> 5 nodes = odd vote count, so the cluster survives one dead node.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Proxmox VE cluster | Runs every VM + container | Bare metal | Planned | Read-only access for Cortana. |
| Ansible + Semaphore UI | Builds + patches every host | LXC | Planned | Cortana's only way to change things. |
| Uptime Kuma | Up/down alerts | LXC | To migrate | Back up its data folder, restore into the LXC. |
| Beszel | Resource graphs | LXC | Planned |  |
| Homepage | Start page | LXC | Planned |  |
| RustDesk server | Self-hosted remote desktop relay | LXC | To migrate | Keep its key files so clients still trust it. |
| n8n | Workflow automation | LXC (Docker) | To migrate | Run old + new side by side for a week. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### 2026-12-04

- Friend is shipping the 15 Lenovos the week of 2026-12-07. Assign this role to a specific PC once they're labelled.
