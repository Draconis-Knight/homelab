# Playbook — cloud-01 (personal cloud: Nextcloud, Syncthing, Gitea)

**Machine:** [cloud-01](../machines/cloud-01.md) — the fastest Lenovo i5/i7  
**Job:** your own Google Drive / OneDrive. **Nextcloud** holds your files, phone photos (with the Memories app for a timeline), calendar and contacts. **Syncthing** keeps chosen folders identical across your PCs. **Gitea** is your own GitHub, mirroring your repos. The files live on cloud-01's SSD until nas-01 has its HBA and bigger drives, then move to TrueNAS (`tank/cloud`). Immich waits for Phase 10 (no native install).  
**Tracker:** Action Plan Phases 5 (Gitea) and 6.

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| CPU | 4 cores | Fastest i5/i7 of the 15 (photo thumbnails and video previews) |
| RAM | 8 GB | 16 GB |
| Drive | 250 GB SSD (once files are on TrueNAS) | 500 GB SSD for now (large tier) |
| Network | Onboard 1 GbE, switch port 6, VLAN 20 | Same |

| Stage | What | Port |
| --- | --- | --- |
| 0 | Ubuntu base | — |
| 1 | Gitea (Phase 5) | 3000 |
| 2 | Nextcloud | 80 |
| 3 | Nextcloud: phone photos, calendar, contacts | — |
| 4 | Syncthing | 8384 (admin), 22000 (sync) |
| 5 | Move the files to TrueNAS | — |
| 6 | Backups + monitoring | — |

---

## Stage 0 — Ubuntu base

Do [Ubuntu base](ubuntu-base.md) stages 1–5. Address: `10.0.20.12` (Servers VLAN). Web pages only through Caddy on fw-01 (`10.0.20.1`); Syncthing's sync port from the Home VLAN:

```bash
for p in 80 3000 8384; do sudo ufw allow from 10.0.20.1 to any port $p proto tcp; done
sudo ufw allow from 10.0.40.0/24 to any port 22000     # Syncthing, TCP + UDP
```

On fw-01, add a Home rule (above its block rule) allowing `10.0.20.12` port 22000 TCP/UDP.

## Stage 1 — Gitea (Phase 5)

```bash
sudo apt install -y git
wget -O /tmp/gitea https://dl.gitea.com/gitea/<VERSION>/gitea-<VERSION>-linux-amd64
sudo install -m 755 /tmp/gitea /usr/local/bin/gitea
sudo adduser --system --shell /bin/bash --group --disabled-password --home /home/git git
sudo mkdir -p /var/lib/gitea/{custom,data,log} /etc/gitea
sudo chown -R git:git /var/lib/gitea && sudo chmod -R 750 /var/lib/gitea
sudo chown root:git /etc/gitea && sudo chmod 770 /etc/gitea
sudo wget -O /etc/systemd/system/gitea.service https://raw.githubusercontent.com/go-gitea/gitea/main/contrib/systemd/gitea.service
sudo systemctl daemon-reload && sudo systemctl enable --now gitea
```

Pick `<VERSION>` from the latest release on dl.gitea.com. Open `http://10.0.20.12:3000` (from Management, or after the Caddy handler) for the setup page:

| Setting | Value |
| --- | --- |
| Database | SQLite3 (plenty for one person) |
| Server domain | `git.lab.dracongaming.ca` |
| Gitea base URL | `https://git.lab.dracongaming.ca/` |
| SSH server port | 22 (uses the box's own SSH, as the `git` user) |
| Admin account | `<GITEA_ADMIN_USER>` / `<GITEA_ADMIN_PASSWORD>` |

Then lock the config: `sudo chmod 750 /etc/gitea && sudo chmod 640 /etc/gitea/app.ini`.

**Mirror your GitHub repos:** GitHub → Settings → Developer settings → **Fine-grained token**, read-only access to your repos' contents. In Gitea: **+ → New Migration → GitHub**, paste the repo URL and token `<GITHUB_READONLY_TOKEN>`, tick **This repository will be a mirror**. Do Dracon-Gaming, book-site, Dj-Draconis, timecard, recipe, Tiamat, Cortana, homelab. Mirrors refresh every 8 hours by default.

**Caddy on fw-01:** handler `git.lab.dracongaming.ca` → `10.0.20.12:3000`.

**Done when:** every repo shows in Gitea, and a change pushed to GitHub appears in Gitea after **Synchronize now**.

## Stage 2 — Nextcloud

**Packages** (Ubuntu 24.04's PHP 8.3 is supported by current Nextcloud):

```bash
sudo apt install -y apache2 mariadb-server redis-server libapache2-mod-php \
  php-gd php-mysql php-curl php-mbstring php-intl php-gmp php-bcmath php-xml \
  php-imagick php-zip php-apcu php-redis php-bz2 unzip ffmpeg
```

**Database:**

```bash
sudo mysql -e "CREATE DATABASE nextcloud CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER 'nextcloud'@'localhost' IDENTIFIED BY '<NEXTCLOUD_DB_PASSWORD>';
GRANT ALL ON nextcloud.* TO 'nextcloud'@'localhost';"
```

**Download and check:**

```bash
cd /tmp
wget https://download.nextcloud.com/server/releases/latest.tar.bz2
wget https://download.nextcloud.com/server/releases/latest.tar.bz2.sha256
sha256sum -c latest.tar.bz2.sha256
sudo tar xjf latest.tar.bz2 -C /var/www/
sudo mkdir -p /srv/nextcloud-data
sudo chown -R www-data:www-data /var/www/nextcloud /srv/nextcloud-data
```

**PHP settings,** `/etc/php/8.3/apache2/conf.d/99-nextcloud.ini`:

```ini
memory_limit = 1G
upload_max_filesize = 16G
post_max_size = 16G
max_execution_time = 3600
opcache.interned_strings_buffer = 32
```

And `echo 'apc.enable_cli=1' | sudo tee /etc/php/8.3/cli/conf.d/99-apcu-cli.ini`.

**Apache,** `/etc/apache2/sites-available/nextcloud.conf`:

```apache
<VirtualHost *:80>
    ServerName cloud.lab.dracongaming.ca
    DocumentRoot /var/www/nextcloud
    <Directory /var/www/nextcloud>
        Require all granted
        AllowOverride All
        Options FollowSymLinks MultiViews
    </Directory>
</VirtualHost>
```

```bash
sudo a2enmod rewrite headers env dir mime
sudo a2dissite 000-default && sudo a2ensite nextcloud
sudo systemctl restart apache2
```

**Install from the command line:**

```bash
sudo -u www-data php /var/www/nextcloud/occ maintenance:install \
  --database mysql --database-name nextcloud --database-user nextcloud \
  --database-pass '<NEXTCLOUD_DB_PASSWORD>' \
  --admin-user '<NEXTCLOUD_ADMIN_USER>' --admin-pass '<NEXTCLOUD_ADMIN_PASSWORD>' \
  --data-dir /srv/nextcloud-data

occ() { sudo -u www-data php /var/www/nextcloud/occ "$@"; }
occ config:system:set trusted_domains 1 --value=cloud.lab.dracongaming.ca
occ config:system:set overwrite.cli.url --value=https://cloud.lab.dracongaming.ca
occ config:system:set overwriteprotocol --value=https
occ config:system:set trusted_proxies 0 --value=10.0.20.1
occ config:system:set memcache.local --value='\OC\Memcache\APCu'
occ config:system:set memcache.locking --value='\OC\Memcache\Redis'
occ config:system:set redis host --value=localhost
occ config:system:set redis port --value=6379 --type=integer
occ config:system:set default_phone_region --value=CA
occ config:system:set maintenance_window_start --value=1 --type=integer
occ background:cron
echo '*/5 * * * * php -f /var/www/nextcloud/cron.php' | sudo crontab -u www-data -
```

**Caddy on fw-01:** handler `cloud.lab.dracongaming.ca` → `10.0.20.12:80`, with the `home-only` access list from [web-02 stage 5](web-02-home-sites.md#stage-5--https-names-home-only) (Home, Management, WireGuard).

**Done when:** `https://cloud.lab.dracongaming.ca` opens, and **Administration settings → Overview** shows no errors (warnings about email are fine for now).

## Stage 3 — Nextcloud: phone photos, calendar, contacts

1. **Apps:** install **Memories** (photo timeline), **Calendar**, **Contacts**. Then `occ memories:index` once.
2. **Your own account:** make a normal user for daily use; keep the admin account for admin only. Turn on 2FA (TOTP app) for both.
3. **Phone:** the Nextcloud app → server `https://cloud.lab.dracongaming.ca` → **Auto upload** for the camera roll. At home it uploads over Wi-Fi; away, turn WireGuard on.
4. **Calendar + contacts:** Android: the DAVx⁵ app with the same server and an app password (Personal settings → Security → **Create new app password**). iPhone: Settings → Calendar/Contacts → Add account → CalDAV/CardDAV.

**Done when (the Phase 6 gate, cloud part):** a photo taken on your phone shows in Memories within minutes, and an event made on the phone shows in the web calendar.

## Stage 4 — Syncthing

From Syncthing's own apt repository (Ubuntu's copy is old):

```bash
sudo mkdir -p /etc/apt/keyrings
sudo curl -L -o /etc/apt/keyrings/syncthing-archive-keyring.gpg https://syncthing.net/release-key.gpg
echo "deb [signed-by=/etc/apt/keyrings/syncthing-archive-keyring.gpg] https://apt.syncthing.net/ syncthing stable" | sudo tee /etc/apt/sources.list.d/syncthing.list
sudo apt update && sudo apt install -y syncthing
sudo useradd -r -m -d /srv/syncthing -s /usr/sbin/nologin syncthing
sudo systemctl enable --now syncthing@syncthing
```

The admin page listens on `127.0.0.1:8384` at first. Change it to `0.0.0.0:8384` in `/srv/syncthing/.local/state/syncthing/config.xml` (`<gui>` → `<address>`), restart, then open it through Caddy (handler `sync.lab.dracongaming.ca` → `10.0.20.12:8384`, behind Authelia) and set **Settings → GUI** user + password `<SYNCTHING_GUI_PASSWORD>`.

**On each PC:** install Syncthing (SyncTrayzor on Windows), add cloud-01 by its **Device ID** with address `tcp://10.0.20.12:22000` (automatic discovery doesn't cross VLANs). Share folders to cloud-01, for example your FL Studio projects.

**Nextcloud or Syncthing?** Syncthing for folders that should be identical on several PCs, all the time. Nextcloud for the phone, the web, sharing a link, and calendar/contacts.

**Done when:** a file saved in a shared folder on one PC appears on cloud-01 and on the other PC within a minute.

## Stage 5 — Move the files to TrueNAS

Only after nas-01 has its HBA and bigger drives, and `tank/cloud` is shared over NFS to `10.0.20.12` ([nas-01 stage 5](nas-01-truenas.md#stage-5--datasets-and-shares-the-mapping)). On TrueNAS, set the dataset owner to UID/GID `33` (`www-data`) for the Nextcloud folder.

```bash
sudo apt install -y nfs-common
sudo mkdir -p /mnt/cloud
echo '10.0.20.14:/mnt/tank/cloud /mnt/cloud nfs defaults,_netdev,hard 0 0' | sudo tee -a /etc/fstab
sudo mount -a

occ() { sudo -u www-data php /var/www/nextcloud/occ "$@"; }   # the shortcut from stage 2
occ maintenance:mode --on
sudo rsync -aHAX /srv/nextcloud-data/ /mnt/cloud/nextcloud/
occ config:system:set datadirectory --value=/mnt/cloud/nextcloud
occ maintenance:mode --off
```

Move Syncthing folders the same way (stop Syncthing, `rsync`, change each folder's path, start). Gitea can stay on the SSD (it's small and in Git anyway). Keep the old copy for a week, then delete it.

**Done when:** Nextcloud shows every file, new uploads land in `/mnt/cloud/nextcloud`, and TrueNAS snapshots of `tank/cloud` show them.

## Stage 6 — Backups + monitoring

[Ubuntu base](ubuntu-base.md) stages 6–8. In borgmatic:

```yaml
source_directories:
  - /etc
  - /var/www/nextcloud/config
  - /srv/nextcloud-data          # remove once the files are on TrueNAS (its snapshots cover them)
  - /srv/syncthing
  - /var/lib/gitea
  - /etc/gitea
mariadb_databases:
  - name: nextcloud
sqlite_databases:
  - name: gitea
    path: /var/lib/gitea/data/gitea.db
```

Uptime Kuma: HTTP monitors on `cloud.`, `git.` and `sync.lab.dracongaming.ca`.

**Done when:** a test restore of the Nextcloud database and config from Borg works, and all three monitors are green.
