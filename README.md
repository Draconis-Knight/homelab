# Homelab

The build journal for my homelab: every machine, what I put on it, and what I learned along the way.

- **Plan:** 15 Lenovos, each with one job and its software installed directly (no Proxmox, no Docker): an OPNsense firewall that also does the security (AdGuard, Caddy, CrowdSec), a security overflow box, monitoring, two web boxes, a personal cloud on top of TrueNAS, mail and backups — plus an AI box (Cortana) that helps run the lab.
- **Tracker:** [`Homelab_Master_Tracker_v5.xlsx`](Homelab_Master_Tracker_v5.xlsx) — action plan, machines, services, drives, shopping, open questions.
- **Services:** [`services.md`](services.md) — every app in plain English: what it does, why it's here, and where it runs.
- **Network:** [`network.md`](network.md) — the switch port map (Netgear GS516TP) and setup steps.
- **Journals:** one page per machine in [`machines/`](machines/).
- **Playbooks:** step-by-step install guides with minimum and recommended specs, one per machine, in [`playbooks/`](playbooks/README.md) — start with the [build order](playbooks/README.md#build-order).

## Machines

### Rebuild — Lenovos (arriving week of 2026-12-07)

| Host | Machine | Role | Status | VLAN |
| --- | --- | --- | --- | --- |
| [fw-01](machines/fw-01.md) | Lenovo M710e SFF + 2-port Intel NIC | Firewall + security: OPNsense with AdGuard, Caddy (reverse proxy), CrowdSec and WireGuard plugins | Incoming | Edge |
| [fw-02](machines/fw-02.md) | Lenovo M710e SFF (same build) | Cold-spare firewall with fw-01's config + plugins | Incoming | Edge |
| [sec-01](machines/sec-01.md) | Lenovo (pick from the 15) — any i5 | Security overflow: what can't run on the firewall — Vaultwarden, Authelia | Incoming | 20 Servers |
| [mon-01](machines/mon-01.md) | Lenovo (pick from the 15) — any i5 | Monitoring: Uptime Kuma, Prometheus + Grafana, Beszel, Homepage | Incoming | 10 Management |
| [web-01](machines/web-01.md) | Lenovo (pick from the 15) — any i5 | Public sites: Dracon-Gaming website (forum, wiki), book site, DJ site (XAMPP) + Discord bot, via Cloudflare | Incoming | 30 Public |
| [web-02](machines/web-02.md) | Lenovo (pick from the 15) — any i5 | Timecard + recipe sites (XAMPP) — home-only for now | Incoming | 20 Servers |
| [cloud-01](machines/cloud-01.md) | Lenovo (pick from the 15) — fastest i5/i7 | Personal cloud: Nextcloud, Syncthing, Gitea (Immich later) — files stored on TrueNAS | Incoming | 20 Servers |
| [mail-01](machines/mail-01.md) | Lenovo (pick from the 15) — fast i5/i7 | Email: iRedMail (mail server, webmail, spam + virus filter) | Incoming | 30 Public |
| [bak-01](machines/bak-01.md) | Lenovo M710e SFF + big 3.5 in. drive | Backup server: BorgBackup for every Linux box + Windows image backups | Incoming | 20 Servers |
| [ha-01](machines/ha-01.md) | Lenovo M700 Tiny | Home Assistant OS, bare metal | Incoming | 50 IoT |
| [lab-01](machines/lab-01.md) | Lenovo (pick from the 15) | Test bed for playbooks + upgrades | Incoming | 70 Lab |
| [lab-02](machines/lab-02.md) | Lenovo (pick from the 15) | Test bed for playbooks + upgrades | Incoming | 70 Lab |
| [spare-01](machines/spare-01.md) | Lenovo (pick from the 15) — weakest | Spare: replaces a dead box fast, or donates parts | Incoming | — |
| [kiwix-01](machines/kiwix-01.md) | Lenovo (pick from the 15) — any i5 (needs a drive bay) | Offline library: Kiwix (kiwix-serve) — Wikipedia and more, without the internet | Incoming | 40 Home |
| [rd-01](machines/rd-01.md) | Lenovo (pick from the 15) — any i5 | RustDesk server (hbbs + hbbr): your own remote-desktop relay | Incoming | 30 Public |

### Existing servers

| Host | Machine | Role | Status | VLAN |
| --- | --- | --- | --- | --- |
| [game-01](machines/game-01.md) | Intel SR2612URR #1 | Game server — stays where it is | Running | 30 Public |
| [media-01](machines/media-01.md) | Intel SR2612URR #2 | Jellyfin — stays where it is | Running | 20 Servers |
| [nas-01](machines/nas-01.md) | Dell PowerEdge 2900 | TrueNAS — 2nd copy of backups, later shared storage | Installed - needs config | 20 Servers |
| [n8n-01](machines/n8n-01.md) | Lenovo ThinkCentre M720s | Automation: n8n + Ansible/Semaphore (Cortana's hands); n8n's permanent home | Running | 10 Management |
| [kali-01](machines/kali-01.md) | HP Compaq 500 Pro SFF | Kali Linux — stays the Kali box, on the isolated Lab VLAN | Running | 70 Lab |

### AI box

| Host | Machine | Role | Status | VLAN |
| --- | --- | --- | --- | --- |
| [cortana](machines/cortana.md) | AI box — GIGABYTE B550M DS3H AC R2 | Local AI (Cortana) + the agent that helps run the lab | Building | 10 Management |

### Moving out / lab pool

| Host | Machine | Role | Status | VLAN |
| --- | --- | --- | --- | --- |
| [old-gateway](machines/old-gateway.md) | Gateway DX4831 | Monitoring today → lab pool once mon-01 takes over | Running | — |
| [old-athlon](machines/old-athlon.md) | MSI desktop — Athlon X4 | Lab pool | Available | — |
| [old-elitebook](machines/old-elitebook.md) | HP EliteBook 2760p | Lab pool | Available | — |
| [machine-22](machines/machine-22.md) | Machine 22 | To be decided once ready | Building | — |

## Network (VLANs)

Which device plugs into which switch port, and how to set up the switch: [network.md](network.md).

| VLAN | Name | What lives there |
| --- | --- | --- |
| 10 | Management | Admin access, monitoring (mon-01), automation (n8n-01), AI box (cortana) |
| 20 | Servers | Security overflow (sec-01), personal cloud (cloud-01), timecard + recipes (web-02, home-only), backups, TrueNAS, Jellyfin |
| 30 | Public | Public websites (web-01: Dracon-Gaming, book, DJ), mail, game server |
| 40 | Home | Personal PCs and phones |
| 50 | IoT | Smart-home devices, Home Assistant |
| 60 | Guest | Guest Wi-Fi |
| 70 | Lab | Kali and test boxes, isolated |

## Build phases

Each phase ends with a "done when" test; the next phase starts only once it passes. Full checklist in the tracker's Action Plan tab.

0. Inventory and prep
1. Network and firewall
2. Servers and backups
3. Core services
4. Security
5. Code, website, bot, blog, wiki, forum, n8n
6. Photos, files, media, home and games
7. Email
8. AI box (Cortana) — hardware can start now
9. Ongoing upkeep
10. Leftovers: any app with no native install waits here until everything else is done

## Adding a journal entry

Add an entry to the bottom of the machine's page whenever you change something on it:

```markdown
### YYYY-MM-DD — short title

- **What I did:** installed / changed / moved …
- **Why:** …
- **Commands or settings:** (anything you'd need to do it again)
- **Problems + fixes:** …
- **Next:** …
```

Then update the machine's Status in the tracker if it changed.

## Recording a machine's specs

[`scripts/get-specs.sh`](scripts/get-specs.sh) prints a box's hardware in the same order as the tracker's System Specs tab: make, model, serial, BIOS, CPU, VT-x/VT-d, RAM slots, drives, GPU, network ports with Wake-on-LAN, and free PCIe slots. Boot the box into any Linux (installed or a live USB) and run:

```bash
wget https://raw.githubusercontent.com/Draconis-Knight/homelab/main/scripts/get-specs.sh
sudo bash get-specs.sh
```

Copy the results into the System Specs tab. A few things can only be checked in the BIOS (F1 on Lenovos): whether the BIOS is up to date, Wake-on-LAN, and power-on after power loss. The output includes the serial number, so leave it out if you post it anywhere public.

## Keep secrets out

This repo is public. Every password, token, API key and private key in it is a placeholder; the real values live in a password manager (Vaultwarden once Phase 4 is done), never in Git. If you're following along, swap each placeholder for your own value.

### Placeholder format

Placeholders are in capitals inside angle brackets, so they're easy to spot and search for:

```
DISCORD_TOKEN=<YOUR_DISCORD_BOT_TOKEN>
DB_PASSWORD=<YOUR_DB_PASSWORD>
WIREGUARD_PRIVATE_KEY=<GENERATE_WITH: wg genkey>
PUBLIC_IP=<YOUR_PUBLIC_IP>
```

### Config files

| File | In Git? | Holds |
| --- | --- | --- |
| `.env.example`, `config.example.yml` | Yes | Placeholders: shows where each value goes |
| `.env`, `config.yml` | No (`.gitignore`) | The real values, kept only on the machine |

Copy the example file, rename it, and fill in your values. `.gitignore` already blocks `.env`, `*.key`, `*.pem` and `secrets/`.

### Never commit

- Passwords, API keys, bot tokens, recovery codes
- WireGuard or SSH private keys, TLS private keys
- Your public IP address or registrar / ISP account details

Private LAN addresses (`192.168.x.x`, `10.x.x.x`) are fine; they can't be reached from the internet.

### If a secret gets committed by mistake

Deleting it in a later commit doesn't remove it: it stays in the repo's history. Treat it as leaked: change it at the source right away (for example, reset the bot token in the Discord developer portal), then remove it from the file.
