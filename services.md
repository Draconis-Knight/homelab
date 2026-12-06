# Services

Every app in the homelab, in plain English: what it does, why it's here, and which machine runs it.
Status and phase come from the tracker's Services tab; the build order is in its Action Plan tab.

## Network and security

### OPNsense

The lab's front door. It sits between the internet and everything else, splits the network into separate zones (VLANs) so a hacked smart plug can't reach your servers, and runs the VPN you use to get in from outside.

**Runs on:** [fw-01](machines/fw-01.md) · **Status:** Planned · **Phase:** 1

### CrowdSec

Watches logins and web traffic for attacks and shares a blocklist with thousands of other users, so known attackers are blocked at the firewall before they reach your sites.

**Runs on:** [fw-01](machines/fw-01.md) · **Status:** Planned · **Phase:** 1 / 4

### AdGuard Home

The lab's DNS filter, running on the firewall. It blocks ads, trackers and malware sites for every device on the network, including phones and TVs that can't run an ad blocker.

**Runs on:** [fw-01](machines/fw-01.md) · **Status:** Planned · **Phase:** 3

### Caddy

Gives each app a proper web address with a padlock (HTTPS), getting and renewing the certificates by itself. It runs as a plugin on the firewall, so every web app has one front door.

**Runs on:** [fw-01](machines/fw-01.md) · **Status:** Planned · **Phase:** 3

### Vaultwarden

Your own password manager, working with the Bitwarden apps on phone and browser. Every password and key for the lab lives here, never in notes or this repo.

**Runs on:** [sec-01](machines/sec-01.md) · **Status:** Planned · **Phase:** 4

### Authelia

Puts one login page with two-factor authentication in front of every admin page, so a leaked password alone can't get anyone into Semaphore, AdGuard or the firewall.

**Runs on:** [sec-01](machines/sec-01.md) · **Status:** Planned · **Phase:** 4

## Backups and management

### BorgBackup + borgmatic

Backs up every Linux box each night, storing only what changed and encrypting it, so backups are fast and small. It's what lets you undo a bad update or a dead drive.

**Runs on:** [bak-01](machines/bak-01.md) (+ every Linux box) · **Status:** Planned · **Phase:** 2

### Veeam Agent (Windows)

Takes image backups of the Windows boxes (game-01, web-01), so a dead drive means restoring the whole machine, not reinstalling it.

**Runs on:** [game-01](machines/game-01.md) + [web-01](machines/web-01.md) · **Status:** Planned · **Phase:** 2

### TrueNAS SCALE

Stores files across several drives so one dead drive loses nothing, and checks the data for silent corruption. Here it keeps the second copy of every backup, plus shared files.

**Runs on:** [nas-01](machines/nas-01.md) · **Status:** Installed - needs config · **Phase:** 0 / 6

### Ansible + Semaphore UI

Ansible writes down how each server should be set up (a 'playbook') and applies it to every machine at once; Semaphore gives it a web page and a schedule. With one job per box, this is what keeps 20 machines patched and consistent with one click.

**Runs on:** [n8n-01](machines/n8n-01.md) · **Status:** Planned · **Phase:** 3

## Monitoring and remote access

### Uptime Kuma

Checks every service every minute and alerts your phone when something goes down, so you hear about problems before anyone else does.

**Runs on:** [mon-01](machines/mon-01.md) (today: [old-gateway](machines/old-gateway.md)) · **Status:** To migrate · **Phase:** 3

### Prometheus + Grafana

Prometheus collects detailed performance numbers from every machine; Grafana turns them into dashboards and history graphs, so you can see trends like a drive filling up over months.

**Runs on:** [mon-01](machines/mon-01.md) (today: [old-gateway](machines/old-gateway.md)) · **Status:** To migrate · **Phase:** 3

### Beszel

Shows CPU, RAM, disk and network graphs for every machine on one page, so you spot a box running out of space or memory before it falls over.

**Runs on:** [mon-01](machines/mon-01.md) · **Status:** Planned · **Phase:** 3

### Homepage

A start page with a tile and live status for every service, so you don't need 30 bookmarks.

**Runs on:** [mon-01](machines/mon-01.md) · **Status:** Planned · **Phase:** 3

### RustDesk server

Your own relay for RustDesk remote desktop, so you can control your PCs from anywhere without the connection going through someone else's servers.

**Runs on:** [rd-01](machines/rd-01.md) (today: Existing box) · **Status:** To migrate · **Phase:** 3

## Websites

### Website (XAMPP)

Runs your main website: Apache serves the pages, PHP runs the code and MariaDB stores the data. Moving it to its own box frees game-01 to be just a game server.

**Runs on:** [web-01](machines/web-01.md) (today: [game-01](machines/game-01.md)) · **Status:** To migrate · **Phase:** 5

### Book + DJ sites

Your book site and DJ site, each with its own web address and folder on web-01, so they look and work as separate sites while sharing one server. Both are public through Cloudflare.

**Runs on:** [web-01](machines/web-01.md) (today: laptop (repos)) · **Status:** Planned · **Phase:** 5

### Discord bot (discord.py)

Your Python Discord bot. As a scheduled task on web-01 it starts at boot and restarts itself after a crash, without anyone logging in.

**Runs on:** [web-01](machines/web-01.md) (today: [game-01](machines/game-01.md)) · **Status:** To migrate · **Phase:** 5

### Cloudflare Tunnel (cloudflared)

A small program on web-01 that connects out to Cloudflare, so your sites are reachable from the internet without opening any ports on your firewall. Cloudflare also hides your home IP and blocks a lot of attack traffic.

**Runs on:** [web-01](machines/web-01.md) (web-02 later) · **Status:** Planned · **Phase:** 5

### Wiki (existing)

Your existing wiki, moved onto web-01 so it's patched and backed up nightly with everything else.

**Runs on:** [web-01](machines/web-01.md) (today: [game-01](machines/game-01.md)) · **Status:** To migrate · **Phase:** 5

### Forum (existing)

Your existing forum, moved onto web-01 so it's patched and backed up nightly with everything else.

**Runs on:** [web-01](machines/web-01.md) (today: [game-01](machines/game-01.md)) · **Status:** To migrate · **Phase:** 5

### Ghost

A clean blogging platform with a good editor, for writing posts about the build or anything else.

**Runs on:** [web-01](machines/web-01.md) · **Status:** Decide · **Phase:** 5

### Timecard + recipe sites

Your timecard app and recipe website, on their own XAMPP box so they don't share a database or downtime with the public sites. Home-only for now; Cloudflare Access can let invited friends in later.

**Runs on:** [web-02](machines/web-02.md) (today: laptop) · **Status:** To migrate · **Phase:** 5

## Personal cloud

### Nextcloud + Memories

Your own Google Drive / OneDrive: files from any device or browser, share links, calendar and contacts on your phone, and automatic phone photo upload with a timeline from the Memories app. The files themselves live on TrueNAS.

**Runs on:** [cloud-01](machines/cloud-01.md) · **Status:** Planned · **Phase:** 6

### Syncthing

Keeps chosen folders identical between your PCs, straight from one to the other, with cloud-01 as the always-on copy. Fast and simple, but no web page or calendar — that's Nextcloud's job.

**Runs on:** [cloud-01](machines/cloud-01.md) (+ your PCs) · **Status:** Planned · **Phase:** 6

### Gitea

Your own GitHub. It keeps the website, bot, timecard, recipe and Ansible code with full history, so you can see what changed and roll back a bad edit.

**Runs on:** [cloud-01](machines/cloud-01.md) · **Status:** Planned · **Phase:** 5

### Immich

Google Photos on your own hardware: automatic phone backup, a fast timeline, face and object search. It only officially installs with Docker, so it waits in Leftovers; Nextcloud covers photos until then.

**Runs on:** [cloud-01](machines/cloud-01.md) · **Status:** On hold · **Phase:** 10

### Kiwix (kiwix-serve)

An offline copy of Wikipedia and other reference sites (Wiktionary, Project Gutenberg books, iFixit repair guides, Stack Exchange). It reads compressed .zim files and serves them as a normal website on your home network.

**Runs on:** [kiwix-01](machines/kiwix-01.md) · **Status:** Planned · **Phase:** 6

## Media, home and games

### Jellyfin

Your own Netflix. It streams your movies, TV and music to the TV, phone or browser, with no subscription.

**Runs on:** [media-01](machines/media-01.md) · **Status:** Running · **Phase:** 6

### Sonarr / Radarr / Prowlarr / Jellyseerr / qBittorrent / ErsatzTV

Helpers for Jellyfin: they find, download, rename and file new episodes and movies automatically, and Jellyseerr lets family request titles. ErsatzTV turns the library into live-TV-style channels.

**Runs on:** [media-01](machines/media-01.md) · **Status:** Decide · **Phase:** 6

### Game server(s)

Hosts your game worlds for you and your friends. Once the website and bot move off, the whole server is free for games.

**Runs on:** [game-01](machines/game-01.md) · **Status:** Running · **Phase:** 6

### Home Assistant

Controls smart-home devices from every brand in one app, with automations like lights on at sunset. It runs locally, so it keeps working when the internet is down.

**Runs on:** [ha-01](machines/ha-01.md) · **Status:** Planned · **Phase:** 6

## Email

### iRedMail

Your own email for your domain: mailboxes, webmail and spam and virus filtering, installed directly on Ubuntu. The hardest service to get right, so it comes last.

**Runs on:** [mail-01](machines/mail-01.md) · **Status:** Planned · **Phase:** 7

## Lab

### Kali Linux

A toolkit for testing your own network's security the way an attacker would. It runs on kali-01 on the isolated Lab VLAN, so it can't touch anything important by accident.

**Runs on:** [kali-01](machines/kali-01.md) · **Status:** Running · **Phase:** 6

## Automation and AI (Cortana)

### n8n

Connects your apps and runs jobs for you on a schedule or when something happens, such as a daily NAS health report for Cortana or an alert when a backup fails. It saves you doing repetitive tasks by hand, and it's how Cortana will take action. It already runs on n8n-01.

**Runs on:** [n8n-01](machines/n8n-01.md) · **Status:** Running · **Phase:** 5

### Nvidia driver + CUDA

Lets Linux and the AI tools use the graphics cards for maths, which makes AI models run many times faster than on the CPU.

**Runs on:** [cortana](machines/cortana.md) · **Status:** Planned · **Phase:** 8

### Ollama + Open WebUI

Ollama runs AI language models on your own GPU, and Open WebUI gives them a ChatGPT-style chat page. This is Cortana's brain, and nothing you say leaves the house.

**Runs on:** [cortana](machines/cortana.md) · **Status:** Planned · **Phase:** 8

### Whisper + Piper

Whisper turns speech into text and Piper reads text aloud, so you could talk to Cortana and hear her answer.

**Runs on:** [cortana](machines/cortana.md) · **Status:** On hold · **Phase:** 8

### MusicGen + ComfyUI + FFmpeg

AI tools for making music (MusicGen) and images or video (ComfyUI), with FFmpeg to stitch the results together.

**Runs on:** [cortana](machines/cortana.md) · **Status:** On hold · **Phase:** 8
