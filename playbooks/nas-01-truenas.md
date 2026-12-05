# Playbook — nas-01 (TrueNAS on the PowerEdge 2900)

**Machine:** [nas-01](../machines/nas-01.md) — Dell PowerEdge 2900, 8 hot-swap bays, PERC 5/i RAID card  
**Job:** the storage behind your personal cloud (Nextcloud, Syncthing and Gitea on cloud-01 keep their files here) and copy 2 of every backup (bak-01 syncs its Borg backups here). The apps run on cloud-01, not on TrueNAS itself: TrueNAS "Apps" are Docker underneath, and this plan stays native. Until the 2900 has an HBA and bigger drives, the cloud files stay on cloud-01's SSD.  
**Tracker:** Drives tab (bays + pool planner + datasets), Action Plan Phases 0, 2 and 6.

Work down the stages in order. Each one ends with a **Done when** test; don't start the next stage until it passes. Log what you did in the [nas-01 journal](../machines/nas-01.md).

| Stage | What | Needs money? | Can start |
| --- | --- | --- | --- |
| 0 | Map the box: every bay, every drive, the boot drives | No | Now |
| 1 | Save the current config | No | Now |
| 2 | Swap the PERC 5/i for an HBA | ~$60 | When the budget allows |
| 3 | Fresh TrueNAS install + base settings | No | After stage 2 |
| 4 | Build the pools | No | After stage 3 |
| 5 | Datasets and shares | No | After stage 4 |
| 6 | Snapshots, scrubs, SMART, alerts | No | After stage 5 |
| 7 | Connect it to the rest of the lab | No | Phases 2, 6 and 8 |

> **Why the HBA comes first:** ZFS needs to see each drive directly. The PERC 5/i hides drives behind its own RAID layer. ZFS can't read their health (SMART), it caps each drive at 2 TB, and if the card dies the data can be hard to recover. Nothing needs nas-01 until bak-01 is running backups (Phase 2), so there's time to buy the HBA first and build once, properly.

---

## Stage 0 — Map the box

Goal: know exactly what's in every bay before changing anything.

1. **Record the hardware.** In the TrueNAS shell (System → Shell), run:

   ```bash
   curl -fsSLO https://raw.githubusercontent.com/Draconis-Knight/homelab/main/scripts/get-specs.sh
   sudo bash get-specs.sh
   ```

   Paste the output into the PE2900 row of the System Specs tab. RAM and CPU are the main unknowns.

2. **Map the bays from the PERC.** Reboot, press **Ctrl+R** when the PERC 5/i screen shows, and open the physical disk list (Ctrl+N switches pages). For each disk, write down its slot number, size and model in the Drives tab. Also note which virtual disk TrueNAS is installed on.

3. **Get serial numbers.** Back in the TrueNAS shell:

   ```bash
   sudo smartctl --scan                                 # lists /dev/bus/N -d megaraid,X lines
   for n in 0 1 2 3 4 5 6 7; do
     echo "== megaraid,$n"
     sudo smartctl -i -H -d megaraid,$n /dev/sda | grep -E 'Model|Serial|Capacity|overall'
   done
   ```

   Put the last 4 of each serial and the SMART result (PASSED / FAILED) in the Drives tab. A drive that fails SMART goes in the Spare/Empty pile, not in a pool.

4. **Find the boot drive.** `sudo zpool status boot-pool` shows which disk TrueNAS boots from.

5. **Label the caddies** with the bay number and the last 4 of the serial (tape + marker), so a failed drive is easy to find later.

**Done when:** every bay row in the Drives tab has a size, model, serial and SMART result, and you know which drives are boot and which are data.

---

## Stage 1 — Save the current config

TrueNAS gets reinstalled in stage 3, so save anything worth keeping first.

1. System → General Settings → **Manage Configuration → Download File**. Tick **Export Password Secret Seed**.
2. Store the file in your password manager as an attachment (it holds secrets). **Never commit it to this repo.**

**Done when:** the config file is saved somewhere other than nas-01.

---

## Stage 2 — Swap the PERC 5/i for an HBA

**Buy** (both on the Shopping tab):

- A Dell H310 or LSI 9211-8i **already flashed to IT mode** (~$45). Search eBay for "H310 IT mode" or "9211-8i IT mode".
- Cables: most HBAs have SFF-8087 ports; the PERC 5/i's cables are SFF-8484. Look at the connector on the drive backplane first. If it's SFF-8484, buy 2× **SFF-8087 → SFF-8484** cables (~$15).

**Fit it:**

1. Power off and unplug. Note which cable goes to which backplane port (photo).
2. Remove the PERC 5/i. Put the HBA in a normal **PCIe x8** slot, not the PERC's dedicated storage slot.
3. Connect the backplane with the new cables. Boot: the HBA's screen should list every drive by itself (no virtual disks).

**Done when:** the HBA's boot screen lists all the drives, each at its real size.

---

## Stage 3 — Fresh TrueNAS install + base settings

The old install sat on a PERC virtual disk, so the HBA may not boot it. Start clean; no pool exists yet, so nothing is lost.

1. Download the current stable **TrueNAS Community Edition** ISO (formerly SCALE) from truenas.com. Write it to a USB stick.
2. Boot the installer. Select **both boot drives** → it builds a mirrored boot pool, so one boot drive can die without taking the NAS down.
3. Set the admin password (save it in your password manager).

**Base settings in the web UI:**

| Setting | Where | Value |
| --- | --- | --- |
| Hostname | Network → Global Configuration | `nas-01` |
| IP address | Network → Interfaces | Static, on today's LAN. It moves to VLAN 20 Servers in Phase 6. Write it in the Machines tab. |
| DNS | Network → Global Configuration | Your router for now; AdGuard on fw-01 after Phase 3 |
| Time zone | System → General Settings | Your local zone |
| Updates | System → Update | Latest stable release |
| SSH | System → Services | Off unless you need it; key login only if on |

**Done when:** after a reboot, the web UI loads at the static IP and `sudo zpool status boot-pool` shows both boot drives ONLINE.

---

## Stage 4 — Build the pools

Wipe old PERC data first: Storage → Disks → select each data drive → **Wipe** (Quick).

**How to group drives:** same size together; 3 or more of a size → RAIDZ1; pairs → mirror; a lone odd drive → spare. Type the groups into the Drives tab's Pool Group column and the pool planner shows usable space.

**Starting plan** (change it if stage 0 finds different drives, for example 1 TB pairs):

| Pool | Layout | Drives | Usable (approx.) | For |
| --- | --- | --- | --- | --- |
| `tank` | RAIDZ1 | 3× 500 GB | ~1,000 GB | Backups and files — anything worth keeping |
| `scratch` | Mirror | 2× 250 GB | ~250 GB | ISOs, temporary files — nothing irreplaceable |
| boot-pool | Mirror | 2× boot drives | — | TrueNAS itself |
| spare | — | Anything left over | — | Cold spare for a failed drive |

Storage → **Create Pool**. Leave compression at the default (LZ4) and don't add cache or log drives.

**Done when:** Storage shows `tank` and `scratch` both ONLINE with no errors.

---

## Stage 5 — Datasets and shares (the mapping)

One dataset per job, so each gets its own share, permissions and snapshot schedule. Create them under Datasets, then add the share under Shares.

| Dataset | Share | Who connects | Snapshots | Holds |
| --- | --- | --- | --- | --- |
| `tank/backups/borg` | NFS | bak-01 only | Daily, keep 14 | Copy 2 of the Borg backups (Phase 2) |
| `tank/backups/pcs` | SMB | Your PCs | Daily, keep 14 | PC backups (Windows File History or Veeam Agent) |
| `tank/cloud` | NFS | cloud-01 only | Hourly keep 24, daily keep 30 | Your personal cloud: Nextcloud, Syncthing and Gitea data |
| `tank/files` | SMB | You | Hourly keep 24, daily keep 30 | Documents and personal files |
| `tank/exports` | NFS + SMB | n8n, Cortana, you | Daily, keep 30 | Config exports: OPNsense, n8n workflows, switch, HA |
| `tank/cortana` | NFS | cortana only | Daily, keep 14 | Cortana's notes and memory backups (models stay on her SSD) |
| `scratch/isos` | SMB | You | None | Installer ISOs (Ubuntu, OPNsense, Kali) for setting up the Lenovos |
| `scratch/temp` | SMB | You | None | Downloads, short-term junk |

**Not on nas-01 (yet):** the personal-cloud files (`tank/cloud`) stay on cloud-01's SSD until the HBA and bigger drives are in; then move Nextcloud's data folder over and point Syncthing and Gitea at the share. Jellyfin media stays on media-01.

**Access rules:**

- **SMB:** make one user for yourself (Credentials → Users) with SMB access. Password in your password manager.
- **NFS:** under each NFS share's **Networks / Hosts**, list only the machines in the "Who connects" column. Fill their IPs in once they exist.
- Write each share's address in the Drives tab's Datasets table, for example `\\nas-01\files` or `nas-01:/mnt/tank/backups/borg`.

**Done when:** you can open `\\nas-01\files` from your PC and copy a file in.

---

## Stage 6 — Snapshots, scrubs, SMART, alerts

| Task | Where | Schedule |
| --- | --- | --- |
| Snapshots | Data Protection → Periodic Snapshot Tasks | As in the stage 5 table |
| Scrub `tank` | Data Protection → Scrub Tasks | 1st Sunday of the month, 2 AM |
| Scrub `scratch` | Data Protection → Scrub Tasks | 3rd Sunday of the month, 2 AM |
| SMART short test | Data Protection → S.M.A.R.T. Tests | Every Sunday, 1 AM, all drives |
| SMART long test | Data Protection → S.M.A.R.T. Tests | 15th of the month, 1 AM, all drives |
| Email alerts | Alerts (bell) → Alert Settings → Email | SMTP to your inbox. Password as `<YOUR_SMTP_PASSWORD>` in notes; real one in the password manager |
| Config backup | System → General Settings → Manage Configuration | After every big change; store as in stage 1 |
| UPS | System → Services → UPS | Once the UPS is bought (Shopping tab) |

**Done when (the stage gate):**

1. A **test alert email** arrives in your inbox.
2. A **manual scrub** of `tank` finishes with 0 errors.
3. You delete a test file from `tank/files` and **restore it from a snapshot**.

---

## Stage 7 — Connect it to the rest of the lab

| When | Step |
| --- | --- |
| Phase 2 | On bak-01, mount `nas-01:/mnt/tank/backups/borg` and add a nightly job that copies the Borg repositories to it (`rsync -a --delete`, after the night's backups finish). That's copy 2; the USB drive off-site is copy 3. |
| Phase 3 | Add nas-01 to Uptime Kuma (ping + web UI), Beszel and Grafana on mon-01. |
| Phase 6 | Move nas-01 to VLAN 20 Servers. Update its IP here, in the Machines tab and in every NFS host list. |
| Phase 8 | Cortana + n8n: create a **read-only** admin user and an API key for it. Store the key in n8n's credentials as `<TRUENAS_API_KEY>`. Build the daily "NAS health" workflow: pool status, SMART results, free space → Cortana. |

**Done when:** bak-01's nightly copy to nas-01 has run 7 nights in a row without errors, and `borg list` against the copy on nas-01 shows last night's backups.

---

## Power note

The 2900 draws roughly 250 W or more around the clock (~180 kWh a month). Since it only holds copy 2, one option later is to power it on just for the nightly sync (Wake-on-LAN from n8n, shut down after) and leave it off the rest of the day.
