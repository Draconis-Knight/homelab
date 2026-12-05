# media-01 — Intel SR2612URR #2

**Role:** Jellyfin — stays where it is  
**Status:** Running  
**Build phase:** Phase 6

## What this machine does

The media server. It runs Jellyfin to stream movies, TV and music around the house, and has plenty of drive bays for the library.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Intel SR2612URR #2 |
| CPU | 2× Xeon L5520 |
| RAM | 16 GB (confirm) |
| Storage | TBD — 12 bays |
| Network | TBD |
| OS | Ubuntu Server |
| VLAN | 20 Servers |
| IP address | TBD |

> Reach from outside only over WireGuard.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Jellyfin | Movies, TV, music | Bare metal | Running | Move to Servers VLAN. |
| Sonarr / Radarr / Prowlarr / Jellyseerr / qBittorrent / ErsatzTV | Media automation | Native | Decide | Which of these are installed? |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### Before 2026-11-29

- Running Ubuntu Server + Jellyfin.
