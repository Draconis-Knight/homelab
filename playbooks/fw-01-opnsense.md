# Playbook — fw-01 + fw-02 (OPNsense firewall)

**Machines:** [fw-01](../machines/fw-01.md) (the firewall) and [fw-02](../machines/fw-02.md) (its cold spare, same build)  
**Job:** the router between the internet and every VLAN, plus the security tools that run on it as OPNsense plugins: AdGuard Home (ad blocking), Caddy (HTTPS for every lab page), CrowdSec (blocks known attackers) and WireGuard (VPN to get home from anywhere).  
**Tracker:** Action Plan Phases 1 and 3, Network Gear tab.

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| Case | SFF (a Tiny has no PCIe slot) | Lenovo M710e / M700 SFF |
| CPU | 2 cores, 64-bit | 4-core i5 (AES-NI, for fast VPN) |
| RAM | 4 GB | 8 GB (CrowdSec + AdGuard + Caddy) |
| Drive | 64 GB SSD (small tier) | 128 GB SSD |
| Network | 2 ports | Onboard port (WAN) + 2-port **Intel** PCIe card (LAN). Intel cards have the best FreeBSD drivers; avoid Realtek. |

| Stage | What | Phase |
| --- | --- | --- |
| 0 | Hardware + plan | 1 |
| 1 | Install OPNsense | 1 |
| 2 | WAN, LAN and the first login | 1 |
| 3 | VLANs and DHCP | 1 |
| 4 | Firewall rules | 1 |
| 5 | WireGuard (VPN) | 1 |
| 6 | DNS ad blocking (AdGuard Home) | 3 |
| 7 | Caddy (HTTPS) + CrowdSec | 3 |
| 8 | Config backups + fw-02, the cold spare | 1, then after every big change |

---

## Stage 0 — Hardware + plan

1. Fit the 2-port Intel card in the PCIe x1 slot.
2. BIOS (F1): After Power Loss → **Power On**; boot from USB allowed.
3. ISP modem: if it's a modem/router combo, put it in **bridge mode** (or give fw-01 its DMZ address) so you don't route twice.

### Address plan

Each VLAN gets `10.0.<VLAN>.0/24`, with the firewall at `.1`. Servers get fixed addresses from `.10` up (DHCP reservations, set in stage 3); phones and PCs get `.100`–`.199`.

| VLAN | Network | Gateway | Fixed addresses |
| --- | --- | --- | --- |
| 10 Management | 10.0.10.0/24 | 10.0.10.1 | switch .2, Wi-Fi AP .3, mon-01 .11, cortana .12, n8n-01 .13 |
| 20 Servers | 10.0.20.0/24 | 10.0.20.1 | sec-01 .11, cloud-01 .12, bak-01 .13, nas-01 .14, media-01 .15, web-02 .16 |
| 30 Public | 10.0.30.0/24 | 10.0.30.1 | web-01 .11, mail-01 .12, game-01 .13, rd-01 .14 |
| 40 Home | 10.0.40.0/24 | 10.0.40.1 | kiwix-01 .11, printer .20 |
| 50 IoT | 10.0.50.0/24 | 10.0.50.1 | ha-01 .11 |
| 60 Guest | 10.0.60.0/24 | 10.0.60.1 | — |
| 70 Lab | 10.0.70.0/24 | 10.0.70.1 | kali-01 .11, lab-01 .12, lab-02 .13 |
| WireGuard | 10.0.99.0/24 | 10.0.99.1 | your phone .2, laptop .3 |

Private addresses are fine in this public repo. Your **public** IP is not: never write it here.

**Done when:** the card shows in the BIOS or on boot, and the modem is in bridge mode (or you've noted why not).

## Stage 1 — Install OPNsense

1. Download the latest OPNsense from opnsense.org: architecture **amd64**, image type **vga** (USB). Check its SHA-256 against the one on the download page.
2. Write it to a USB stick with Rufus or balenaEtcher. Boot fw-01 from it (F12).
3. At the login prompt use `installer` / `opnsense`.
4. Pick **ZFS**, stripe, on the SSD. Set the root password: `<FW_ROOT_PASSWORD>` (password manager).
5. Reboot, pull the USB stick.

**Done when:** the console menu shows (options 0–13) after the reboot.

## Stage 2 — WAN, LAN and the first login

1. Console option **1) Assign interfaces**. No VLANs here (stage 3 does them). WAN = the onboard port; LAN = the first port on the Intel card (usually `igb0` or `em0`). Unplug and replug cables to see which name lights up as `up`.
2. Console option **2) Set interface IP address**, LAN: `10.0.10.1`, subnet `24`, DHCP server on, range `10.0.10.100`–`10.0.10.199`.
3. Plug a laptop into the LAN port. Open `https://10.0.10.1` and log in as root.
4. The wizard: hostname `fw-01`, domain `home.arpa` (the name reserved for home networks), time zone, WAN = DHCP, keep LAN as set.
5. **System → Firmware → Status → Check for updates**, install, reboot. Repeat until there are none.

**Done when:** the laptop on LAN reaches the internet, and the dashboard shows the latest version.

## Stage 3 — VLANs and DHCP

1. **Interfaces → Devices → VLAN**: add one per VLAN — parent = the LAN port, tag `20`, `30`, `40`, `50`, `60`, `70`, description = the VLAN name. VLAN 10 is the LAN port itself (untagged), so it isn't added here.
2. **Interfaces → Assignments**: add each new VLAN device. Open each: tick **Enable**, IPv4 = Static, address `10.0.<VLAN>.1/24`. Name them `SERVERS`, `PUBLIC`, `HOME`, `IOT`, `GUEST`, `LAB`.
3. **Services → DHCP** (Dnsmasq or ISC, whichever this version uses): on each VLAN, range `.100`–`.199`, DNS = the VLAN's gateway.
4. Add a reservation for each server as you build it (MAC → address from the table). The [Ubuntu base](ubuntu-base.md#stage-3--fixed-address-on-fw-01) playbook says when.
5. Now set up the switch: [network.md → Setting it up](../network.md#setting-it-up-phase-1).

**Done when:** a laptop on switch port 14 gets a `10.0.40.x` address and reaches the internet; on port 13 it gets `10.0.70.x`.

## Stage 4 — Firewall rules

First, **Firewall → Aliases**: `PrivateNets` = `10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16`.

Rules are per interface, top to bottom; the first match wins. The pattern for every VLAN except Management:

1. Allow → `This Firewall` port 53 (DNS) and 443 (Caddy).
2. The VLAN's own exceptions (table below).
3. Block → `PrivateNets` (no reaching other VLANs).
4. Allow → any (the internet).

| VLAN | Exceptions (allow, above the block rule) |
| --- | --- |
| Management | No block rule: allow everything. Admins, monitoring and Ansible live here. |
| Servers | bak-01 port 22 from every server (backups). cloud-01 → nas-01 NFS. |
| Public | bak-01 port 22 only (backups). Nothing else private. |
| Home | web-02 ports 80/443 (timecard + recipes). bak-01 SMB (Windows image backups). |
| IoT | Nothing. ha-01 talks to devices inside its own VLAN. |
| Guest | Nothing. Internet only. |
| Lab | Nothing. Internet only (Kali stays isolated). |

On **WAN**: no allow rules yet. Stages 5 and the rd-01 / web playbooks add the few that are needed.

**Done when:** from a Lab laptop, `ping 10.0.10.1` (Management) fails but web pages load; from a Management laptop, everything answers.

## Stage 5 — WireGuard (VPN)

1. **VPN → WireGuard → Instances**: add `wg0`, tick **Generate keypair**, listen port `51820`, tunnel address `10.0.99.1/24`.
2. **VPN → WireGuard → Peer generator**: pick `wg0`, endpoint `<YOUR_PUBLIC_HOSTNAME_OR_IP>:51820`, peer address `10.0.99.2/32`, name `phone`. Scan the QR code with the WireGuard phone app. **Store config** before closing.
3. Tick **Enable WireGuard** under General, Apply.
4. **Interfaces → Assignments**: assign `wg0` as `WIREGUARD`, enable it (no IP needed).
5. **Firewall → Rules → WAN**: allow UDP to `WAN address` port 51820.
6. **Firewall → Rules → WIREGUARD**: allow the peers to Management + Servers (that's how you reach Vaultwarden and admin pages from away).

Private keys never leave OPNsense and the phone. Don't screenshot the QR code.

**Done when:** with the phone on mobile data, WireGuard on, `https://10.0.10.1:8443` (or `:443` before stage 7) opens.

## Stage 6 — DNS ad blocking (AdGuard Home)

AdGuard Home isn't in the official plugin list; it comes from the community repository (mimugmail). If you'd rather stay official-only, use **Services → Unbound DNS → Blocklist** instead and skip to step 5.

1. Add the community repository. At the console, pick option 8 (shell) and run:

   ```sh
   fetch -o /usr/local/etc/pkg/repos/mimugmail.conf https://www.routerperformance.net/mimugmail.conf
   pkg update
   ```

2. **System → Firmware → Plugins**: install `os-adguardhome-maxit`.
3. **Services → Unbound DNS → General**: listen port `5353` (AdGuard takes 53).
4. **Services → AdGuardHome**: enable, open its setup page on port 3000, listen on all interfaces port 53, upstream DNS `127.0.0.1:5353`. Admin login: `<ADGUARD_ADMIN_PASSWORD>`. Turn on the default blocklists.
5. **Force all DNS through it** — **Firewall → NAT → Port Forward**, one rule per VLAN: protocol TCP/UDP, destination **not** `This Firewall`, port 53 → redirect to `127.0.0.1` port 53. Devices with hard-coded DNS (8.8.8.8) get answered by AdGuard anyway.

**Done when:** on a Home laptop, `nslookup doubleclick.net` answers `0.0.0.0`, and `nslookup doubleclick.net 8.8.8.8` also answers `0.0.0.0` (the redirect works).

## Stage 7 — Caddy (HTTPS) + CrowdSec

### Caddy

Every lab page gets a name like `grafana.lab.dracongaming.ca` and a real certificate. Caddy proves you own the domain through Cloudflare DNS, so nothing has to be open to the internet.

1. **System → Settings → Administration**: web GUI TCP port `8443`, tick **Disable web GUI redirect rule**. Save, then reconnect on `https://10.0.10.1:8443`.
2. Cloudflare dashboard → API Tokens → **Create token** → "Edit zone DNS", zone `dracongaming.ca` only. Save it as `<CLOUDFLARE_DNS_API_TOKEN>` (password manager).
3. **System → Firmware → Plugins**: install `os-caddy`.
4. **Services → Caddy Web Server → General**: enable, ACME email `<YOUR_EMAIL>`, DNS provider **Cloudflare**, API token `<CLOUDFLARE_DNS_API_TOKEN>`.
5. **Reverse Proxy → Domains**: add `*.lab.dracongaming.ca` with **DNS-01 challenge** ticked (one wildcard certificate for everything).
6. **Reverse Proxy → Handlers**, one per service, for example: subdomain `grafana` → upstream `10.0.10.11` port `3000`. Each machine's playbook lists its handler.
7. **DNS**: in AdGuard → Filters → DNS rewrites (or Unbound → Overrides), `*.lab.dracongaming.ca` → `10.0.10.1`.
8. **Firewall**: stage 4 already allows 443 to the firewall from every VLAN; add **Block** rules for admin-only names later via Authelia (sec-01 playbook).

### CrowdSec

1. **System → Firmware → Plugins**: install `os-crowdsec`.
2. **Services → CrowdSec → Overview → Settings**: tick **Enable Log Processor**, **Enable LAPI**, **Enable Remediation Component**, **Create blocklist rules**. Apply.
3. Optional: enroll at app.crowdsec.net with `cscli console enroll <YOUR_ENROLL_KEY>` (console shell) to see attacks on a dashboard.

**Done when:** `https://grafana.lab.dracongaming.ca` (once mon-01 exists) opens with a valid padlock, and `cscli decisions list` in the shell lists blocked addresses (the community blocklist fills it within an hour).

## Stage 8 — Config backups + fw-02, the cold spare

### Backups

**System → Configuration → Backups → Download configuration**, tick **Encrypt** with `<FW_CONFIG_BACKUP_PASSWORD>`. Do this after every big change. Keep the file in your password manager, and later in `tank/exports` on nas-01. Never commit it here.

### fw-02

1. Build fw-02 with stages 0–1 only (same model + same Intel card, so the port names match).
2. **System → Configuration → Backups → Restore**: load fw-01's latest backup.
3. **System → Firmware → Plugins**: install any plugin the page lists as missing (AdGuard needs stage 6 step 1 again first).
4. **Swap test:** power fw-01 off, move its two cables to fw-02, power on.
5. Swap back. Put fw-02 on the shelf, unplugged. Re-restore it every month or two.

**Done when:** with fw-02 in place, every VLAN reaches the internet and ads are blocked; after swapping back, fw-01 runs as before.
