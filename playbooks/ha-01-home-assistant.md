# Playbook — ha-01 (Home Assistant OS)

**Machine:** [ha-01](../machines/ha-01.md) — Lenovo M700 Tiny  
**Job:** runs your smart home: one app for devices from every brand, with automations (lights on at sunset, alerts when a door opens). It runs locally, so it keeps working when the internet is down. It lives on the IoT VLAN with the devices it controls.  
**Tracker:** Action Plan Phase 6.

Home Assistant OS is a complete appliance: it replaces Ubuntu on this box and updates itself. You don't run any containers yourself.

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| CPU | 2 cores, 64-bit | Any i5 Tiny |
| RAM | 2 GB | 4–8 GB |
| Drive | 32 GB SSD (small tier) | 64–128 GB SSD |
| Network | Onboard 1 GbE, switch port 12, VLAN 50 | Same |
| Extras | — | Zigbee or Z-Wave USB stick on a short USB extension cable (keeps it away from the PC's interference) |

| Stage | What |
| --- | --- |
| 0 | BIOS + address |
| 1 | Write Home Assistant OS to the SSD |
| 2 | First start (or restore your old backup) |
| 3 | Zigbee / Z-Wave |
| 4 | Reaching it from the Home VLAN |
| 5 | Backups + monitoring |

---

## Stage 0 — BIOS + address

1. BIOS (F1): **Secure Boot off** (Home Assistant OS won't boot with it on), UEFI boot on, After Power Loss → **Power On**.
2. On fw-01, a DHCP reservation on the IoT VLAN: `10.0.50.11` (get the MAC from the Lenovo's BIOS or sticker).

**Done when:** Secure Boot shows Disabled and the reservation is saved.

## Stage 1 — Write Home Assistant OS to the SSD

1. Download the **Generic x86-64** image (`haos_generic-x86-64-<VERSION>.img.xz`) from home-assistant.io (Installation → Generic x86-64).
2. Boot the Lenovo from an **Ubuntu desktop live USB** ("Try Ubuntu").
3. In the live session, open **Disks**, find the internal SSD, then from a terminal (check `/dev/sdX` twice — it gets wiped):

   ```bash
   xzcat ~/Downloads/haos_generic-x86-64-*.img.xz | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync
   ```

   (Or use balenaEtcher in the live session: **Flash from file** → the SSD.)
4. Shut down, pull the USB, plug in the network cable, power on.

**Done when:** the screen ends at the `ha >` prompt and shows the address `10.0.50.11`.

## Stage 2 — First start (or restore your old backup)

From a PC that can reach the IoT VLAN (Management, for now), open `http://10.0.50.11:8123`. The first start takes up to 20 minutes.

- **Have an old Home Assistant backup?** Pick **Restore from backup**, upload the `.tar` file, enter its encryption key if it has one (`<HA_BACKUP_ENCRYPTION_KEY>`).
- **New:** create the owner account (`<HA_OWNER_PASSWORD>`), set home location, time zone, units.

Then **Settings → System → Updates**: install anything waiting.

**Done when:** the dashboard loads and Settings → About shows the latest versions.

## Stage 3 — Zigbee / Z-Wave

Plug the stick in (on its extension cable). Home Assistant usually finds it: **Settings → Devices & services → Discovered**.

- **Zigbee:** use the built-in **ZHA** integration (no add-on needed). Pair devices from **ZHA → Add device**.
- **Z-Wave:** the **Z-Wave** integration installs the Z-Wave JS add-on for you. Keep the security keys it generates (`<ZWAVE_S2_KEYS>`) in your password manager: without them, a rebuild means re-pairing every device.

Wi-Fi smart devices join the **IoT** Wi-Fi network (VLAN 50) so they sit next to ha-01 and can't see your PCs.

**Done when:** a Zigbee/Z-Wave device (or a Wi-Fi plug on the IoT network) turns on and off from the dashboard.

## Stage 4 — Reaching it from the Home VLAN

Your phone is on the Home VLAN; ha-01 is on IoT, which blocks everything private. Go through Caddy on fw-01:

1. Install the **File editor** add-on (Settings → Add-ons → Add-on store). Add to `configuration.yaml`:

   ```yaml
   http:
     use_x_forwarded_for: true
     trusted_proxies:
       - 10.0.50.1
   ```

   Restart Home Assistant.
2. Caddy on fw-01: handler `ha.lab.dracongaming.ca` → `10.0.50.11:8123`, with the `home-only` access list. No Authelia: the Home Assistant app can't do it, and HA has its own login (turn on 2FA: your profile → **Multi-factor authentication modules**).
3. Phone: the **Home Assistant** app → `https://ha.lab.dracongaming.ca`. Away from home, turn WireGuard on.
4. **Device discovery across VLANs** (Chromecast, HomeKit, some TVs): install `os-mdns-repeater` on fw-01, repeat between `HOME` and `IOT`.

**Done when:** your phone on Home Wi-Fi controls a device through the app, and the same works on mobile data with WireGuard on.

## Stage 5 — Backups + monitoring

**Backups** — Home Assistant makes its own; send them to bak-01:

1. On bak-01, add a Samba share like the Veeam one in [bak-01 stage 4](bak-01-borg.md#stage-4--windows-image-backups-veeam): `[ha]`, path `/srv/borg/ha`, user `ha` (`<HA_SMB_PASSWORD>`), and `sudo ufw allow from 10.0.50.11 to any port 445 proto tcp`. On fw-01, an IoT rule (above its block rule) allowing `10.0.50.11` → `10.0.20.13` port 445.
2. In Home Assistant: **Settings → System → Storage → Add network storage**: name `bak-01`, usage **Backup**, server `10.0.20.13`, share `ha`, user `ha`.
3. **Settings → System → Backups → Backup settings**: automatic daily, keep 14, location `bak-01`. Save the **encryption key** it shows to your password manager — backups can't be restored without it.

bak-01's nightly copy to nas-01 picks up `/srv/borg/ha` if you add it to `copy-to-nas.sh` (`rsync -a --delete /srv/borg/ha/ /mnt/nas-borg/ha/`).

**Monitoring:** no Beszel agent or node exporter on Home Assistant OS. In Uptime Kuma, an HTTP monitor on `http://10.0.50.11:8123`.

**Done when (the Phase 6 gate, home part):** a backup shows up in `/srv/borg/ha` on bak-01, and pulling the power on ha-01 brings it back by itself with every device working.
