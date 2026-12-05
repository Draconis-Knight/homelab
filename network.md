# Network

How the lab is wired. VLAN numbers and what each is for are in the [README](README.md#network-vlans); every switch and router you own is on the tracker's Network Gear tab.

## Switch port map — SW-3 Netgear 16-port PoE (main switch)

- **Access** port: carries one VLAN. The device plugged in doesn't need to know VLANs exist.
- **Trunk** port: carries one untagged VLAN plus several tagged ones. The device (firewall, Proxmox, Wi-Fi access point) sorts the tags.
- Unmanaged switches (the D-Links and the Linksys) go on access ports: everything plugged into them lands on that one VLAN.

| Port | Device(s) | Mode | Untagged | Tagged | PoE | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | [fw-01](machines/fw-01.md) (LAN card) | Trunk | 10 | 20, 30, 40, 50, 60, 70 | No | Carries every VLAN to the firewall, which routes between them. fw-01's WAN port goes to the ISP modem, not this switch. |
| 2 | [pve-01](machines/pve-01.md) | Trunk | 10 | 20, 30 | No | Host admin page on Management; VMs and containers tagged onto Servers or Public. |
| 3 | [pve-02](machines/pve-02.md) | Trunk | 10 | 20, 30 | No | Ghost, wiki and forum go on Public (30). |
| 4 | [pve-03](machines/pve-03.md) | Trunk | 10 | 20, 30 | No |  |
| 5 | [pve-04](machines/pve-04.md) | Trunk | 10 | 20, 30 | No | mailcow goes on Public (30). |
| 6 | [pve-05](machines/pve-05.md) | Trunk | 10 | 20, 30 | No |  |
| 7 | [pbs-01](machines/pbs-01.md) | Access | 20 | — | No |  |
| 8 | [nas-01](machines/nas-01.md) | Access | 20 | — | No | Use a 2.5 GbE port if the 2900 ever gets a 2.5 GbE card. |
| 9 | [media-01](machines/media-01.md) | Access | 20 | — | No |  |
| 10 | [cortana](machines/cortana.md) | Access | 10 | — | No | Management, so she can reach every host's API. 2.5 GbE later if the board gets a card. |
| 11 | SW-4 Linksys → [game-01](machines/game-01.md) + [web-01](machines/web-01.md) | Access | 30 | — | No | Both Public boxes share one port through the unmanaged Linksys. |
| 12 | [ha-01](machines/ha-01.md) | Access | 50 | — | No | Home Assistant lives with the IoT devices it controls. |
| 13 | Wi-Fi access point | Trunk | 10 | 40, 50, 60 | Yes | One Wi-Fi name per VLAN: Home, IoT, Guest. Must be a PoE port (check which ports have PoE). |
| 14 | SW-1 D-Link → Lab bench | Access | 70 | — | No | lab-01, lab-02, kali-01 and spares. Isolated: can't reach Management or Home. |
| 15 | SW-2 D-Link → Home (your PCs) | Access | 40 | — | No | Gaming PC, laptop dock, printer. |
| 16 | [n8n-01](machines/n8n-01.md) for now → later spare / setup port | Access | 20 | — | No | n8n-01 on Servers until n8n moves to pve-05; then set the port to 10 and use it to plug in a laptop to manage the switch. |

**Not on the map:** fw-02 (cold spare, unplugged until needed). mon-01 and kali-01 retire once Uptime Kuma moves to pve-05 and lab-01 is ready; until then, mon-01 can plug into the Lab bench switch (port 14). The 2.5 GbE ports matter for nas-01 and cortana later; the Lenovos are 1 GbE.

## Setting it up (Phase 1)

Do this with fw-01 already running OPNsense with its VLANs created, so every VLAN has a router.

1. **Before changing anything:** log in to the switch's web page, update its firmware, set an admin password (save it in your password manager), and download its config as a backup.
2. **Create the VLANs:** 10, 20, 30, 40, 50, 60, 70, with the names from the README.
3. **Set each port** from the table: for an access port, make it an *untagged* member of its VLAN and set its PVID to the same number. For a trunk, make it an untagged member of its first VLAN (PVID) and a *tagged* member of the others.
4. **Take ports out of VLAN 1** (the default) once they're set, so nothing ends up on the wrong network by accident.
5. **Move the switch's own management address to VLAN 10 last**, from a laptop on port 16 (set to VLAN 10 while you work, before n8n-01 is plugged in). Doing this first is the classic way to lock yourself out.
6. Tick **Cable In?** and **Set On Switch?** for each port on the Network Gear tab as you go; a row turns green when both are Yes.
7. Download the switch config again and save it to `tank/exports` on nas-01 once that exists.

**Done when:** a laptop on port 15 (Home) gets an address in the Home VLAN and reaches the internet, a laptop on port 14 (Lab) can't open the Proxmox page, and the switch's web page only loads from the Management VLAN.
