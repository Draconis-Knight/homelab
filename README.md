# Homelab

The build journal for my homelab: every machine, what I put on it, and what I learned along the way.

- **Plan:** a 15-Lenovo rebuild with an OPNsense firewall, a 5-node Proxmox cluster, Proxmox Backup Server, and an AI box (Cortana) that helps run the lab.
- **Tracker:** [`Homelab_Master_Tracker_v5.xlsx`](Homelab_Master_Tracker_v5.xlsx) — action plan, machines, services, drives, shopping, open questions.
- **Services:** [`services.md`](services.md) — every app in plain English: what it does, why it's here, and where it runs.
- **Network:** [`network.md`](network.md) — the switch port map (Netgear GS516TP) and setup steps.
- **Journals:** one page per machine in [`machines/`](machines/).
- **Playbooks:** step-by-step build guides in [`playbooks/`](playbooks/) — start with [nas-01 TrueNAS](playbooks/nas-01-truenas.md).

## Machines

### Rebuild — Lenovos (arriving week of 2026-12-07)

| Host | Machine | Role | Status | VLAN |
| --- | --- | --- | --- | --- |
| [fw-01](machines/fw-01.md) | Lenovo M710e SFF + 2-port Intel NIC | Firewall — OPNsense alone on bare metal | Incoming | Edge |
| [fw-02](machines/fw-02.md) | Lenovo M710e SFF (same build) | Cold-spare firewall with fw-01's config | Incoming | Edge |
| [pve-01](machines/pve-01.md) | Lenovo (pick from the 15) — fastest i5/i7 | Proxmox node: security (AdGuard, Vaultwarden, Authelia, CrowdSec, Nginx PM) | Incoming | 20 Servers |
| [pve-02](machines/pve-02.md) | Lenovo (pick from the 15) — fastest i5/i7 | Proxmox node: AdGuard #2, Forgejo, Ghost, wiki, forum | Incoming | 20 Servers |
| [pve-03](machines/pve-03.md) | Lenovo (pick from the 15) — fastest i5/i7 | Proxmox node: Immich, Nextcloud | Incoming | 20 Servers |
| [pve-04](machines/pve-04.md) | Lenovo (pick from the 15) — fastest i5/i7 | Proxmox node: mailcow | Incoming | 20 Servers |
| [pve-05](machines/pve-05.md) | Lenovo (pick from the 15) — fastest i5/i7 | Proxmox node: n8n, Ansible+Semaphore, RustDesk, Uptime Kuma, Beszel, Homepage | Incoming | 20 Servers |
| [pbs-01](machines/pbs-01.md) | Lenovo M710e SFF + big 3.5 in. drive | Proxmox Backup Server | Incoming | 20 Servers |
| [web-01](machines/web-01.md) | Lenovo (pick from the 15) — any i5 | Website (XAMPP) + Discord bot (scheduled task) | Incoming | 30 Public |
| [ha-01](machines/ha-01.md) | Lenovo M700 Tiny | Home Assistant OS, bare metal | Incoming | 50 IoT |
| [lab-01](machines/lab-01.md) | Lenovo (pick from the 15) | Kali Linux VM + playbook test bed | Incoming | 70 Lab |
| [lab-02](machines/lab-02.md) | Lenovo (pick from the 15) | Test bed for playbooks + upgrades | Incoming | 70 Lab |
| [spare-01](machines/spare-01.md) | Lenovo (pick from the 15) — weakest | Parts donor / future dedicated box | Incoming | — |
| [spare-02](machines/spare-02.md) | Lenovo (pick from the 15) — weakest | Parts donor / future dedicated box | Incoming | — |
| [spare-03](machines/spare-03.md) | Lenovo (pick from the 15) — weakest | Parts donor / future dedicated box | Incoming | — |

### Existing servers

| Host | Machine | Role | Status | VLAN |
| --- | --- | --- | --- | --- |
| [game-01](machines/game-01.md) | Intel SR2612URR #1 | Game server — stays where it is | Running | 30 Public |
| [media-01](machines/media-01.md) | Intel SR2612URR #2 | Jellyfin — stays where it is | Running | 20 Servers |
| [nas-01](machines/nas-01.md) | Dell PowerEdge 2900 | TrueNAS — 2nd copy of backups, later shared storage | Installed - needs config | 20 Servers |

### AI box

| Host | Machine | Role | Status | VLAN |
| --- | --- | --- | --- | --- |
| [cortana](machines/cortana.md) | AI box — GIGABYTE B550M DS3H AC R2 | Local AI (Cortana) + the agent that helps run the lab | Building | 10 Management |

### Moving out / lab pool

| Host | Machine | Role | Status | VLAN |
| --- | --- | --- | --- | --- |
| [n8n-01](machines/n8n-01.md) | Lenovo ThinkCentre M720s | n8n until its new container is proven → lab pool | Running | — |
| [mon-01](machines/mon-01.md) | Gateway DX4831 | Uptime Kuma until it moves to pve-05 → lab pool | Running | — |
| [kali-01](machines/kali-01.md) | HP Compaq 500 Pro SFF | Kali today → replaced by lab-01 VM | Running | 70 Lab |
| [old-athlon](machines/old-athlon.md) | MSI desktop — Athlon X4 | Lab pool | Available | — |
| [old-elitebook](machines/old-elitebook.md) | HP EliteBook 2760p | Lab pool | Available | — |
| [machine-22](machines/machine-22.md) | Machine 22 | To be decided once ready | Building | — |

## Network (VLANs)

Which device plugs into which switch port, and how to set up the switch: [network.md](network.md).

| VLAN | Name | What lives there |
| --- | --- | --- |
| 10 | Management | Admin access, AI box |
| 20 | Servers | Proxmox cluster, backups, TrueNAS, Jellyfin |
| 30 | Public | Website, blog, forum, mail, game server |
| 40 | Home | Personal PCs and phones |
| 50 | IoT | Smart-home devices, Home Assistant |
| 60 | Guest | Guest Wi-Fi |
| 70 | Lab | Kali and test boxes, isolated |

## Build phases

Each phase ends with a "done when" test; the next phase starts only once it passes. Full checklist in the tracker's Action Plan tab.

0. Inventory and prep
1. Network and firewall
2. Proxmox cluster and backups
3. Core services
4. Security
5. Code, website, bot, blog, wiki, forum, n8n
6. Photos, files, media, home and games
7. Email
8. AI box (Cortana) — hardware can start now
9. Ongoing upkeep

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

[`scripts/get-specs.sh`](scripts/get-specs.sh) prints a box's hardware in the same order as the tracker's System Specs tab: make, model, serial, BIOS, CPU, VT-x/VT-d, RAM slots, drives, GPU, network ports with Wake-on-LAN, and free PCIe slots. Boot the box into any Linux (installed, Proxmox, or a live USB) and run:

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
