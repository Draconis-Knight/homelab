# Network

How the lab is wired. VLAN numbers and what each is for are in the [README](README.md#network-vlans); every switch and router you own is on the tracker's Network Gear tab.

## Switch port map — SW-3 Netgear GS516TP (main switch)

- **Access** port: carries one VLAN. The device plugged in doesn't need to know VLANs exist.
- **Trunk** port: carries one untagged VLAN plus several tagged ones. The device (firewall, Wi-Fi access point) sorts the tags.
- Unmanaged switches (the D-Links and the Linksys) go on access ports: everything plugged into them lands on that one VLAN.

| Port | Device(s) | Mode | Untagged | Tagged | PoE | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | [fw-01](machines/fw-01.md) (LAN card) | Trunk | 10 | 20, 30, 40, 50, 60, 70 | No | Carries every VLAN to the firewall, which routes between them. fw-01's WAN port goes to the ISP modem, not this switch. |
| 2 | [mon-01](machines/mon-01.md) | Access | 10 | — | No | Monitoring: needs to reach every box. |
| 3 | [cortana](machines/cortana.md) | Access | 10 | — | No | Management, so she can reach monitoring and Ansible. |
| 4 | [n8n-01](machines/n8n-01.md) | Access | 10 | — | No | n8n + Ansible, next to Cortana. |
| 5 | [sec-01](machines/sec-01.md) | Access | 20 | — | No | Vaultwarden reachable only over WireGuard. |
| 6 | [cloud-01](machines/cloud-01.md) | Access | 20 | — | No | Personal cloud; files on nas-01. |
| 7 | [bak-01](machines/bak-01.md) | Access | 20 | — | No |  |
| 8 | Wi-Fi access point | Trunk | 10 | 40, 50, 60 | Yes | One Wi-Fi name per VLAN: Home, IoT, Guest. Port 8 has PoE (ports 1–8 do), 802.3af = 15.4 W max: check the AP's power draw. |
| 9 | [nas-01](machines/nas-01.md) | Access | 20 | — | No |  |
| 10 | [media-01](machines/media-01.md) | Access | 20 | — | No |  |
| 11 | SW-4 Linksys → [web-01](machines/web-01.md), [mail-01](machines/mail-01.md), [game-01](machines/game-01.md), [rd-01](machines/rd-01.md) | Access | 30 | — | No | The Public boxes share one port through the unmanaged Linksys (8 ports, 4 free). |
| 12 | [ha-01](machines/ha-01.md) | Access | 50 | — | No | Home Assistant lives with the IoT devices it controls. |
| 13 | SW-1 D-Link → Lab bench | Access | 70 | — | No | kali-01, lab-01, lab-02, spares. Isolated: can't reach Management or Home. |
| 14 | SW-2 D-Link → Home (your PCs) | Access | 40 | — | No | Gaming PC, laptop dock, printer, kiwix-01 (offline library). |
| 15 | [web-02](machines/web-02.md) | Access | 20 | — | No | Timecard + recipes, home-only. spare-01 can go on the Lab bench switch when it gets a job. |
| 16 | Spare / setup port | Access | 10 | — | No | Plug a laptop in here to manage the switch. |

**Not on the map:** fw-02 (cold spare, unplugged until needed). old-gateway (today's monitoring box) retires once mon-01 takes over; until then it can plug into the Lab bench switch (port 13). All 16 ports are 1 GbE; only ports 1–8 have PoE (802.3af, ~76 W shared).

## Setting it up (Phase 1)

Do this with fw-01 already running OPNsense with its VLANs created, so every VLAN has a router.

1. **Before changing anything:** log in to the switch's web page, update its firmware, set an admin password (save it in your password manager), and download its config as a backup.
2. **Create the VLANs:** 10, 20, 30, 40, 50, 60, 70, with the names from the README.
3. **Set each port** from the table: for an access port, make it an *untagged* member of its VLAN and set its PVID to the same number. For a trunk, make it an untagged member of its first VLAN (PVID) and a *tagged* member of the others.
4. **Take ports out of VLAN 1** (the default) once they're set, so nothing ends up on the wrong network by accident.
5. **Move the switch's own management address to VLAN 10 last**, from a laptop on port 16. Doing this first is the classic way to lock yourself out.
6. Tick **Cable In?** and **Set On Switch?** for each port on the Network Gear tab as you go; a row turns green when both are Yes.
7. Download the switch config again and save it to `tank/exports` on nas-01 once that exists.

**Done when:** a laptop on port 14 (Home) gets an address in the Home VLAN and reaches the internet, a laptop on port 13 (Lab) can't open the Semaphore page on n8n-01, and the switch's web page only loads from the Management VLAN.
