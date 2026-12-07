# game-01 — Intel SR2612URR #1

**Role:** Game server — stays where it is  
**Status:** Running  
**Build phase:** Phase 6

## What this machine does

The game server. Today it also runs the website and Discord bot; once those move to web-01 it only hosts games for you and your friends.

## Hardware

| Item | Value |
| --- | --- |
| Model / serial | Intel SR2612URR #1 |
| CPU | 2× Xeon E5504 (4 cores / 4 threads each, 2.0 GHz) |
| RAM | 96 GB (12× 8 GB DDR3 at 800 MHz), 80 GB usable |
| Storage | 240 GB Kingston SSD (C:, 25 GB free) + 1 TB HDD (D:, 735 GB free) |
| Network | 4× 1 GbE (2× Intel 82575EB onboard + Intel PRO/1000 PT dual-port), all unplugged; TP-Link USB Wi-Fi in use |
| OS | Windows Server 2019 DC |
| VLAN | 30 Public |
| IP address | TBD |

> Website + bot move off to web-01 in Phase 5.

## What runs here

| Service | Job | Runs as | Status | Notes |
| --- | --- | --- | --- | --- |
| Veeam Agent (Windows) | Image backups of the Windows boxes | Native (Windows) | Planned | Free edition; saves to a share on bak-01. |
| Game server(s) | Your game server | Bare metal | Running | Public VLAN, only game ports forwarded. |
| Website (XAMPP) | Dracon-Gaming site: Apache + MariaDB + PHP | — | Moving to web-01 | Repo: Dracon-Gaming. Lock down XAMPP defaults first. |
| Discord bot (discord.py) | Your bot | — | Moving to web-01 | Start at boot, run without login, restart on failure. |
| Wiki (existing) | Wiki | — | Moving to web-01 | Part of the Dracon-Gaming site. Which wiki software? (Open Questions) |
| Forum (existing) | Forum | — | Moving to web-01 | In Dracon-Gaming/forum — its layout looks like phpBB. |

## Build log

Newest entries at the bottom. Copy the entry template from the README.

### Before 2026-11-29

- Running Windows Server 2019 Datacenter: game servers, website and the discord.py bot.

### 2026-12-06 — Specs from Windows

- Windows Settings → About: 2× Intel Xeon E5504 @ 2.00 GHz, 96 GB RAM installed but only 80 GB usable, 64-bit.
- Windows name `WIN-O3MJK60GC19`, being renamed to `Game-Server` (takes effect after a restart).
- Windows shows "Activate Windows": not activated yet.
- To do: find out why 16 GB isn't usable (a DIMM not detected, or memory mirroring/sparing on in the BIOS), and record its drives and network ports.
- RAM check: Windows sees all 12 sticks (DIMM_A1–F2), 8 GB each, at 800 MHz (the most the E5504 supports). No stick is missing, so the 16 GB is being held back by a setting.

### 2026-12-06 — Drives and network (from Claude Code on game-01)

- Drives: C: 240 GB Kingston SSD, only 24.7 GB (11%) free. D: 1 TB HDD, 735 GB free. (E: is a USB stick for moving files, not part of the server.)
- Network: four Intel 1 GbE ports (two onboard 82575EB, two on a PRO/1000 PT dual-port card), all unplugged. It's online through a TP-Link USB Wi-Fi adapter at 325 Mbps.
- C: holds only Windows and programs; all data is on D:. To do: find what fills C: (page file, Windows update leftovers, programs), and in Phase 6 plug an onboard Intel port into the Linksys (Public VLAN) and turn Wi-Fi off.

### 2026-12-06 — SSH from the laptop, PATH fixed

- Installed Windows' OpenSSH Server: starts at boot, opens in PowerShell, key login set up (the laptop's public key in `C:\ProgramData\ssh\administrators_authorized_keys`). The firewall rule only lets the laptop in. Password logins are still allowed by sshd (Windows default).
- Fixed the system PATH: it had lost the Windows folders (System32 etc.) and had a stray `%PATH%` entry plus duplicates. Now: Windows folders, Python 3.12, Node.js, `D:\ffmpeg\bin`. The old value is saved in `D:\path-backup-2026-12-06.txt`.
- If the laptop's address changes, SSH stops working: give the laptop a DHCP reservation on the router.
