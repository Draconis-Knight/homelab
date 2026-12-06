# Playbook — bak-01 (BorgBackup server)

**Machine:** [bak-01](../machines/bak-01.md) — Lenovo M710e SFF with a big 3.5 in. drive  
**Job:** keeps backups of every Linux box (BorgBackup: compressed, deduplicated, encrypted) and image backups of Windows boxes (Veeam Agent). Each night it copies everything to nas-01 (copy 2); once a month, a USB drive goes off-site (copy 3).  
**Tracker:** Action Plan Phase 2, Drives tab (`tank/backups/borg`).

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| Case | SFF (a Tiny can't fit a 3.5 in. drive) | Lenovo M710e / M700 SFF |
| CPU | 2 cores | i5 (Borg compression is quicker) |
| RAM | 4 GB | 8 GB |
| OS drive | The data drive, to start | Small SSD (64–128 GB) |
| Backup drive | 1 TB 3.5 in. HDD (large tier) | 2 TB **CMR** HDD (ST2000DM001, WD20EZRZ, WD Red Plus). Avoid SMR. |
| Network | Onboard 1 GbE | Same |

**How big?** At least twice the data you back up. Borg dedupes, so 14 daily backups of a box take little more than one.

| Stage | What |
| --- | --- |
| 0 | Ubuntu base |
| 1 | The backup drive |
| 2 | Borg user |
| 3 | Add a Linux client (repeat per box) |
| 4 | Windows image backups (Veeam) |
| 5 | Copy 2: nightly to nas-01 |
| 6 | Copy 3: USB drive off-site |
| 7 | Restore test |

Backup times: clients at 02:00, the copy to nas-01 at 05:00.

---

## Stage 0 — Ubuntu base

Do [Ubuntu base](ubuntu-base.md) stages 1–5 on the OS drive. Address: `10.0.20.13` (Servers VLAN).

## Stage 1 — The backup drive

Find it (the one with no partitions, about 1–2 TB):

```bash
lsblk -o NAME,SIZE,MODEL,SERIAL
sudo apt install -y smartmontools
sudo smartctl -H /dev/sdX          # must say PASSED
```

Format it (this wipes `/dev/sdX`: check the letter twice):

```bash
sudo parted /dev/sdX --script mklabel gpt mkpart borg ext4 0% 100%
sudo mkfs.ext4 -L borg /dev/sdX1
sudo mkdir -p /srv/borg
echo 'LABEL=borg /srv/borg ext4 defaults,noatime 0 2' | sudo tee -a /etc/fstab
sudo mount -a && df -h /srv/borg
```

**Done when:** `df -h /srv/borg` shows the drive's full size, and it's still mounted after a reboot.

## Stage 2 — Borg user

```bash
sudo apt install -y borgbackup
sudo adduser --system --group --home /srv/borg --shell /bin/bash borg
sudo mkdir -p /srv/borg/repos /srv/borg/.ssh
sudo touch /srv/borg/.ssh/authorized_keys
sudo chown -R borg:borg /srv/borg
sudo chmod 700 /srv/borg/.ssh && sudo chmod 600 /srv/borg/.ssh/authorized_keys
```

Clients log in as `borg` with a key that can **only** run `borg serve` in their own folder (stage 3). Nobody gets a shell this way.

**Done when:** `ls -la /srv/borg` shows `repos` and `.ssh` owned by `borg`.

## Stage 3 — Add a Linux client (repeat per box)

Replace `<HOST>` with the client's hostname, for example `mon-01`.

**On the client:**

```bash
sudo apt install -y borgbackup borgmatic
sudo ssh-keygen -t ed25519 -f /root/.ssh/id_ed25519_borg -N "" -C "borg@<HOST>"
sudo cat /root/.ssh/id_ed25519_borg.pub        # copy this line
```

**On bak-01:** make the client's folder and add its key, locked to that folder:

```bash
sudo -u borg mkdir -p /srv/borg/repos/<HOST>
echo 'command="borg serve --restrict-to-path /srv/borg/repos/<HOST>",restrict <PASTE_THE_PUBLIC_KEY_LINE>' | sudo tee -a /srv/borg/.ssh/authorized_keys
```

**Back on the client:** write `/etc/borgmatic/config.yaml`:

```yaml
source_directories:
  - /etc
  - /home
  - /var/lib/<APP_DATA_FOLDER>      # the app's data; each playbook names it
repositories:
  - path: ssh://borg@10.0.20.13/./repos/<HOST>
    label: bak-01
exclude_patterns:
  - '*.tmp'
  - /home/*/.cache
encryption_passphrase: "<BORG_PASSPHRASE_FOR_HOST>"
ssh_command: ssh -i /root/.ssh/id_ed25519_borg
keep_daily: 14
keep_weekly: 8
keep_monthly: 6
checks:
  - name: repository
    frequency: 2 weeks
  - name: archives
    frequency: 1 month
# Boxes with a database also add, e.g.:
# mariadb_databases:
#   - name: all
after_backup:
  - curl -fsS -m 10 "<UPTIME_KUMA_PUSH_URL_FOR_HOST>"
```

Then:

```bash
sudo chmod 600 /etc/borgmatic/config.yaml
sudo borgmatic init --encryption repokey-blake2
sudo borgmatic create --verbosity 1 --list --stats     # first backup
```

**Save the key.** Without it and the passphrase, the backup can't be opened. Export it, put the text in your password manager next to the passphrase, then delete the file:

```bash
sudo BORG_RSH="ssh -i /root/.ssh/id_ed25519_borg" borg key export ssh://borg@10.0.20.13/./repos/<HOST> /root/<HOST>-borg-key.txt
sudo cat /root/<HOST>-borg-key.txt && sudo rm /root/<HOST>-borg-key.txt
```

**Schedule it.** Ubuntu's borgmatic package ships a timer:

```bash
sudo systemctl enable --now borgmatic.timer
systemctl list-timers | grep borgmatic
```

If no timer shows up, use cron instead: `echo '0 2 * * * root borgmatic --verbosity -1 --syslog-verbosity 1' | sudo tee /etc/cron.d/borgmatic`.

**Alert if it stops.** In Uptime Kuma (mon-01), add a **Push** monitor per host with a 25-hour interval. Its URL goes in `after_backup` above. A missed night turns it red.

**Done when:** `sudo borgmatic list` on the client shows an archive, and its Uptime Kuma push monitor is green.

## Stage 4 — Windows image backups (Veeam)

**On bak-01**, a share for Veeam:

```bash
sudo apt install -y samba
sudo mkdir -p /srv/borg/veeam
sudo adduser --system --no-create-home veeam
sudo chown veeam /srv/borg/veeam
sudo smbpasswd -a veeam          # password: <VEEAM_SMB_PASSWORD>
sudo tee -a /etc/samba/smb.conf >/dev/null <<'EOF'
[veeam]
   path = /srv/borg/veeam
   valid users = veeam
   writable = yes
EOF
sudo systemctl restart smbd
sudo ufw allow from 10.0.40.0/24 to any port 445 proto tcp   # Home PCs
sudo ufw allow from 10.0.30.13 to any port 445 proto tcp     # game-01
```

**On each Windows box:** install the free **Veeam Agent for Microsoft Windows**. New backup job → **Entire computer** → **Shared folder** `\\10.0.20.13\veeam`, user `veeam` → daily at 02:30 → keep 14 restore points → **Enable backup file encryption** with `<VEEAM_BACKUP_PASSWORD>`. Make the **Recovery Media** USB stick when Veeam offers it.

**Done when:** the first Veeam job finishes "Success" and its files show in `/srv/borg/veeam`.

## Stage 5 — Copy 2: nightly to nas-01

Needs nas-01 with `tank/backups/borg` shared over NFS to `10.0.20.13` ([nas-01 stage 5](nas-01-truenas.md#stage-5--datasets-and-shares-the-mapping)). Until then, skip this stage.

```bash
sudo apt install -y nfs-common rsync
sudo mkdir -p /mnt/nas-borg
echo '10.0.20.14:/mnt/tank/backups/borg /mnt/nas-borg nfs defaults,_netdev,noauto,x-systemd.automount 0 0' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload

sudo tee /usr/local/bin/copy-to-nas.sh >/dev/null <<'EOF'
#!/bin/bash
set -euo pipefail
rsync -a --delete /srv/borg/repos/ /mnt/nas-borg/repos/
rsync -a --delete /srv/borg/veeam/ /mnt/nas-borg/veeam/
curl -fsS -m 10 "<UPTIME_KUMA_PUSH_URL_NAS_COPY>" >/dev/null
EOF
sudo chmod 755 /usr/local/bin/copy-to-nas.sh

sudo tee /etc/systemd/system/copy-to-nas.service >/dev/null <<'EOF'
[Unit]
Description=Copy backups to nas-01
[Service]
Type=oneshot
ExecStart=/usr/local/bin/copy-to-nas.sh
EOF
sudo tee /etc/systemd/system/copy-to-nas.timer >/dev/null <<'EOF'
[Unit]
Description=Nightly copy to nas-01
[Timer]
OnCalendar=*-*-* 05:00
Persistent=true
[Install]
WantedBy=timers.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now copy-to-nas.timer
sudo systemctl start copy-to-nas.service    # first run now
```

`--delete` is safe here: TrueNAS snapshots of `tank/backups/borg` keep the older copies.

**Done when:** the copy has run 7 nights in a row (Uptime Kuma push monitor green all week), and on nas-01 `borg list` against a copied repo shows last night's archive.

## Stage 6 — Copy 3: USB drive off-site

Once a month:

1. Plug in the USB drive. First time only: format it `ext4` with label `offsite` (same as stage 1).
2. Copy:

   ```bash
   sudo mkdir -p /media/offsite && sudo mount LABEL=offsite /media/offsite
   sudo rsync -a --delete /srv/borg/ /media/offsite/ --exclude lost+found
   sudo umount /media/offsite
   ```

3. Take it somewhere else (work, a relative's). The Borg and Veeam data on it is already encrypted.

**Done when:** the USB drive is away from the house and the date is in bak-01's journal.

## Stage 7 — Restore test

Pick a client, delete a test folder, bring it back:

```bash
sudo mkdir /root/restore-test && echo hi | sudo tee /root/restore-test/file.txt
sudo borgmatic create
sudo rm -r /root/restore-test
sudo borgmatic extract --archive latest --path root/restore-test --destination /
cat /root/restore-test/file.txt
```

**Done when (the Phase 2 gate):** the deleted folder is back in under 10 minutes. Repeat every few months, and once from the copy on nas-01.
