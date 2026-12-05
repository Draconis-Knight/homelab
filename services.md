# Services

Every app in the homelab, in plain English: what it does, why it's here, and which machine runs it.
Status and phase come from the tracker's Services tab; the build order is in its Action Plan tab.

## Network and security

### OPNsense

The lab's front door. It sits between the internet and everything else, splits the network into separate zones (VLANs) so a hacked smart plug can't reach your servers, and runs the VPN you use to get in from outside.

**Runs on:** [fw-01](machines/fw-01.md) · **Status:** Planned · **Phase:** 1

### CrowdSec

Watches logins and web traffic for attacks and shares a blocklist with thousands of other users, so known attackers are blocked at the firewall before they reach your sites.

**Runs on:** [proxy-01](machines/proxy-01.md) + [fw-01](machines/fw-01.md) · **Status:** Planned · **Phase:** 1 / 4

### AdGuard Home (×2)

The lab's DNS server. It blocks ads, trackers and malware sites for every device on the network, including phones and TVs that can't run an ad blocker. Two copies, so the internet keeps working if one is down.

**Runs on:** [dns-01](machines/dns-01.md) + [mgmt-01](machines/mgmt-01.md) · **Status:** Planned · **Phase:** 3

### Caddy

Gives each app a proper web address with a padlock (HTTPS), getting and renewing the certificates by itself. One short config file covers every site, with no Docker needed.

**Runs on:** [proxy-01](machines/proxy-01.md) · **Status:** Planned · **Phase:** 3

### Vaultwarden

Your own password manager, working with the Bitwarden apps on phone and browser. Every password and key for the lab lives here, never in notes or this repo.

**Runs on:** [vault-01](machines/vault-01.md) · **Status:** Planned · **Phase:** 4

### Authelia

Puts one login page with two-factor authentication in front of every admin page, so a leaked password alone can't get anyone into Semaphore, AdGuard or the firewall.

**Runs on:** [proxy-01](machines/proxy-01.md) · **Status:** Planned · **Phase:** 4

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

**Runs on:** [mgmt-01](machines/mgmt-01.md) · **Status:** Planned · **Phase:** 3

## Monitoring and remote access

### Uptime Kuma

Checks every service every minute and alerts your phone when something goes down, so you hear about problems before anyone else does.

**Runs on:** [mgmt-01](machines/mgmt-01.md) (today: [mon-01](machines/mon-01.md)) · **Status:** To migrate · **Phase:** 3

### Beszel

Shows CPU, RAM, disk and network graphs for every machine on one page, so you spot a box running out of space or memory before it falls over.

**Runs on:** [mgmt-01](machines/mgmt-01.md) · **Status:** Planned · **Phase:** 3

### Homepage

A start page with a tile and live status for every service, so you don't need 30 bookmarks.

**Runs on:** [mgmt-01](machines/mgmt-01.md) · **Status:** Planned · **Phase:** 3

### Prometheus + Grafana

Collects detailed performance numbers and draws them as dashboards. Powerful but heavy; the rebuild uses Beszel for most of this, so it may be retired.

**Runs on:** not decided yet (today: [mon-01](machines/mon-01.md)) · **Status:** Decide · **Phase:** 3

### RustDesk server

Your own relay for RustDesk remote desktop, so you can control your PCs from anywhere without the connection going through someone else's servers.

**Runs on:** [mgmt-01](machines/mgmt-01.md) (today: Existing box) · **Status:** To migrate · **Phase:** 3

## Websites and code

### Forgejo

Your own GitHub. It keeps the website, bot and Ansible code with full history, so you can see what changed and roll back a bad edit.

**Runs on:** [mgmt-01](machines/mgmt-01.md) · **Status:** Planned · **Phase:** 5

### Website (XAMPP)

Runs your website: Apache serves the pages, PHP runs the code and MariaDB stores the data. Moving it to its own box frees game-01 to be just a game server.

**Runs on:** [web-01](machines/web-01.md) (today: [game-01](machines/game-01.md)) · **Status:** To migrate · **Phase:** 5

### Discord bot (discord.py)

Your Python Discord bot. As a scheduled task on web-01 it starts at boot and restarts itself after a crash, without anyone logging in.

**Runs on:** [web-01](machines/web-01.md) (today: [game-01](machines/game-01.md)) · **Status:** To migrate · **Phase:** 5

### Ghost

A clean blogging platform with a good editor, for writing posts about the build or anything else.

**Runs on:** [web-02](machines/web-02.md) · **Status:** Planned · **Phase:** 5

### Wiki (existing)

Your existing wiki, moved into its own container so it's patched and backed up nightly with everything else.

**Runs on:** [web-02](machines/web-02.md) (today: TBD) · **Status:** To migrate · **Phase:** 5

### Forum (existing)

Your existing forum, moved into its own container so it's patched and backed up nightly with everything else.

**Runs on:** [web-02](machines/web-02.md) (today: TBD) · **Status:** To migrate · **Phase:** 5

## Photos, files, media and home

### Nextcloud + Memories

Your own Google Drive, Calendar and Photos in one: sync files between devices, keep calendar and contacts on your phone, and have the phone app back up every photo, with a timeline and face search from the Memories and Recognize apps.

**Runs on:** [cloud-01](machines/cloud-01.md) · **Status:** Planned · **Phase:** 6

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
