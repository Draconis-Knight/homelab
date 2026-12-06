# Playbook — web-01 (public websites + Discord bot)

**Machine:** [web-01](../machines/web-01.md) — a Lenovo, any i5  
**Job:** everything the public sees: the Dracon-Gaming website (with its forum and wiki), the book site and the DJ site, each on its own address, plus the Tiamat Discord bot. Cloudflare Tunnel publishes the sites, so no web ports are opened on your firewall. Takes the website and bot over from game-01.  
**Tracker:** Action Plan Phase 5.

**OS:** this guide uses Ubuntu Server 24.04 with XAMPP for Linux, like the other Linux boxes. (The tracker still says "TBD": if you'd rather run web-01 on Windows like game-01, say so and this guide gets a Windows version.)

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| CPU | 2 cores | i5 |
| RAM | 4 GB | 8–16 GB |
| Drive | 120 GB SSD | 250 GB SSD (large tier: forum database and uploads grow) |
| Network | Onboard 1 GbE, Linksys on switch port 11, VLAN 30 | Same |

| Site | Address | Folder on web-01 | Repo |
| --- | --- | --- | --- |
| Dracon-Gaming (site, forum, wiki) | `dracongaming.ca`, `www.dracongaming.ca` | `/srv/www/dracon-gaming` | Dracon-Gaming |
| Book site | `books.dracongaming.ca` (own domain later) | `/srv/www/book-site` | book-site |
| DJ site | `dj.dracongaming.ca` (own domain later) | `/srv/www/dj-draconis` | Dj-Draconis |

| Stage | What |
| --- | --- |
| 0 | Ubuntu base |
| 1 | XAMPP, locked down |
| 2 | One virtual host per site |
| 3 | Move the Dracon-Gaming site + database from game-01 |
| 4 | Book + DJ sites |
| 5 | Cloudflare Tunnel (go live) |
| 6 | Tiamat Discord bot |
| 7 | Backups + monitoring |

---

## Stage 0 — Ubuntu base

Do [Ubuntu base](ubuntu-base.md) stages 1–5. Address: `10.0.30.11` (Public VLAN). No web ports need opening in `ufw`: the tunnel connects out, and Apache only has to answer on the box itself.

## Stage 1 — XAMPP, locked down

1. Download the **XAMPP for Linux** installer (`xampp-linux-x64-<VERSION>-installer.run`) from apachefriends.org. Pick the same PHP major version game-01 runs, so the site behaves the same.
2. Install:

   ```bash
   chmod +x xampp-linux-x64-*-installer.run
   sudo ./xampp-linux-x64-*-installer.run      # defaults; installs to /opt/lampp
   ```

3. **Lock it down.** XAMPP ships wide open for local testing:

   ```bash
   sudo /opt/lampp/lampp security
   ```

   Answer **yes** to every question: XAMPP pages password, MariaDB/MySQL root password `<MARIADB_ROOT_PASSWORD>`, phpMyAdmin password, FTP password. All go in your password manager.
4. **MariaDB only on the box itself.** In `/opt/lampp/etc/my.cnf`, under `[mysqld]`, set `bind-address = 127.0.0.1`.
5. **phpMyAdmin only on the box itself.** In `/opt/lampp/etc/extra/httpd-xampp.conf`, check the `phpmyadmin` block says `Require local`. Reach it later with an SSH tunnel: `ssh -L 8080:localhost:80 <USER>@10.0.30.11`, then `http://localhost:8080/phpmyadmin`.
6. **Remove the demo pages:** `sudo mv /opt/lampp/htdocs /opt/lampp/htdocs.dist && sudo mkdir /opt/lampp/htdocs`.
7. **Run Apache + MariaDB only (no FTP), at boot:**

   ```bash
   sudo tee /etc/systemd/system/xampp.service >/dev/null <<'EOF'
   [Unit]
   Description=XAMPP (Apache + MariaDB)
   After=network-online.target
   [Service]
   Type=forking
   ExecStart=/bin/sh -c '/opt/lampp/lampp startapache && /opt/lampp/lampp startmysql'
   ExecStop=/opt/lampp/lampp stop
   RemainAfterExit=yes
   [Install]
   WantedBy=multi-user.target
   EOF
   sudo systemctl daemon-reload && sudo systemctl enable --now xampp
   ```

**Done when:** after a reboot, `sudo /opt/lampp/lampp status` shows Apache and MySQL running and ProFTPD not running, and `ss -tlnp | grep 3306` shows MariaDB on `127.0.0.1` only.

## Stage 2 — One virtual host per site

1. In `/opt/lampp/etc/httpd.conf`, remove the `#` in front of `Include etc/extra/httpd-vhosts.conf`.
2. Replace `/opt/lampp/etc/extra/httpd-vhosts.conf` with:

   ```apache
   # Visitors' real IPs (Cloudflare passes them in a header)
   <IfModule remoteip_module>
       RemoteIPHeader CF-Connecting-IP
       RemoteIPTrustedProxy 127.0.0.1
   </IfModule>

   <VirtualHost *:80>
       ServerName dracongaming.ca
       ServerAlias www.dracongaming.ca
       DocumentRoot "/srv/www/dracon-gaming"
       <Directory "/srv/www/dracon-gaming">
           AllowOverride All
           Require all granted
       </Directory>
   </VirtualHost>

   <VirtualHost *:80>
       ServerName books.dracongaming.ca
       DocumentRoot "/srv/www/book-site"
       <Directory "/srv/www/book-site">
           Require all granted
       </Directory>
       # Source files that aren't part of the public site
       <LocationMatch "^/(tools|manuscripts|content|\.git)(/|$)">
           Require all denied
       </LocationMatch>
       <FilesMatch "\.(md|py)$">
           Require all denied
       </FilesMatch>
   </VirtualHost>

   <VirtualHost *:80>
       ServerName dj.dracongaming.ca
       DocumentRoot "/srv/www/dj-draconis"
       <Directory "/srv/www/dj-draconis">
           Require all granted
       </Directory>
       <LocationMatch "^/(tools|content|\.git)(/|$)">
           Require all denied
       </LocationMatch>
       <FilesMatch "\.(md|py)$">
           Require all denied
       </FilesMatch>
   </VirtualHost>
   ```

   If `mod_remoteip` is commented out in `httpd.conf` (`LoadModule remoteip_module …`), remove its `#`.
3. `sudo mkdir -p /srv/www && sudo /opt/lampp/lampp reloadapache`

**Moving the book or DJ site to its own domain later** is two lines: change its `ServerName` here, and its hostname in the tunnel (stage 5).

**Done when:** `sudo /opt/lampp/bin/apachectl -S` lists all three names with no errors.

## Stage 3 — Move the Dracon-Gaming site + database from game-01

**On game-01** (Windows, XAMPP):

1. Note the site's database name(s) from its config (phpBB: `forum/config.php` → `$dbname`; the wiki's config likewise).
2. Export each database (PowerShell):

   ```powershell
   C:\xampp\mysql\bin\mysqldump.exe -u root -p --databases <DB_NAME> --single-transaction --routines > C:\temp\<DB_NAME>.sql
   ```

3. Copy the site folder (`C:\xampp\htdocs\<SITE_FOLDER>`) and the `.sql` files to web-01 (WinSCP, or `scp` from PowerShell) into your home folder.

**On web-01:**

```bash
sudo rsync -a ~/<SITE_FOLDER>/ /srv/www/dracon-gaming/
sudo chown -R daemon:daemon /srv/www/dracon-gaming        # XAMPP's Apache runs as "daemon"
/opt/lampp/bin/mysql -u root -p < ~/<DB_NAME>.sql
/opt/lampp/bin/mysql -u root -p -e "CREATE USER '<SITE_DB_USER>'@'localhost' IDENTIFIED BY '<SITE_DB_PASSWORD>'; GRANT ALL ON <DB_NAME>.* TO '<SITE_DB_USER>'@'localhost';"
```

Then:

- Point each app's config at the new user: phpBB `config.php` (`$dbhost = 'localhost'`, `$dbuser`, `$dbpasswd`), the wiki's config likewise. These config files hold passwords: they stay on web-01 and out of Git (the Dracon-Gaming repo keeps `config.example.php` with placeholders).
- phpBB: empty its cache, `sudo rm -rf /srv/www/dracon-gaming/forum/cache/production/*`.
- **Linux cares about capital letters** in file names (`Logo.png` ≠ `logo.png`); Windows didn't. Broken images after the move are usually this.

**Test before going live:** on your PC, add `10.0.30.11 dracongaming.ca www.dracongaming.ca` to `C:\Windows\System32\drivers\etc\hosts` (Notepad as administrator). Allow your PC's VLAN to reach `10.0.30.11` port 80 on fw-01 for the test. Click through the site, log in to the forum, open the wiki. Remove the hosts line and the temporary rule after.

**Done when:** with the hosts line in place, the site, forum and wiki all work from web-01.

## Stage 4 — Book + DJ sites

Both are plain HTML built by `python tools/build.py`, which writes `index.html` and `spotlight.html` at the top of the repo. Build on web-01 from Git.

Both repos are **private**, so web-01 needs a read-only **deploy key** for each (a key that can only read that one repo):

```bash
sudo ssh-keygen -t ed25519 -f /root/.ssh/deploy_book -N "" -C "web-01 book-site"
sudo ssh-keygen -t ed25519 -f /root/.ssh/deploy_dj -N "" -C "web-01 Dj-Draconis"
sudo cat /root/.ssh/deploy_book.pub /root/.ssh/deploy_dj.pub
```

On GitHub, each repo → **Settings → Deploy keys → Add deploy key**: paste its `.pub` line, leave **Allow write access** off. Then tell SSH which key goes with which repo, in `/root/.ssh/config`:

```
Host github-book
    HostName github.com
    IdentityFile /root/.ssh/deploy_book
Host github-dj
    HostName github.com
    IdentityFile /root/.ssh/deploy_dj
```

```bash
sudo apt install -y git python3
sudo git clone git@github-book:Draconis-Knight/book-site.git /srv/www/book-site
sudo git clone git@github-dj:Draconis-Knight/Dj-Draconis.git /srv/www/dj-draconis
cd /srv/www/book-site && sudo python3 tools/build.py
cd /srv/www/dj-draconis && sudo python3 tools/build.py
```

**Updating a site** after you push changes from the laptop:

```bash
cd /srv/www/book-site && sudo git pull && sudo python3 tools/build.py
```

(Later, n8n or a Gitea webhook can run this for you.)

**Done when:** with hosts-file lines for `books.dracongaming.ca` and `dj.dracongaming.ca` pointing at `10.0.30.11`, both sites load, and `http://books.dracongaming.ca/tools/build.py` gives **403 Forbidden**.

## Stage 5 — Cloudflare Tunnel (go live)

1. Install `cloudflared` from Cloudflare's apt repository:

   ```bash
   sudo mkdir -p --mode=0755 /usr/share/keyrings
   curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
   echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' | sudo tee /etc/apt/sources.list.d/cloudflared.list
   sudo apt update && sudo apt install -y cloudflared
   ```

2. Cloudflare dashboard → **Zero Trust → Networks → Tunnels → Create a tunnel** → Cloudflared → name `web-01`. It shows an install command with a token: run `sudo cloudflared service install <TUNNEL_TOKEN>`. The token is a secret (password manager).
3. In the tunnel's **Public hostnames**, add one per address, all pointing at `http://localhost:80`:
   - `dracongaming.ca`, `www.dracongaming.ca`, `books.dracongaming.ca`, `dj.dracongaming.ca`
4. Cloudflare creates the DNS records. **Delete the old ones** that pointed at your home IP for the website, and remove the old port forwards (80/443 → game-01) on the router/firewall.
5. SSL/TLS in Cloudflare: **Always Use HTTPS** on.

**Done when:** from a phone on mobile data, all four addresses load over HTTPS, and nothing on your firewall forwards ports 80 or 443.

## Stage 6 — Tiamat Discord bot

**One code change first.** Tiamat's `Main.py` reads the token from a Windows path (`C:\Users\…\database\token.json`). Change `read_token()` to read an environment variable, so the token never sits in the repo:

```python
import os
token = os.environ["DISCORD_TOKEN"]
```

Commit that to the Tiamat repo, and stop tracking the token file (`git rm --cached database/token.json`, add it to `.gitignore`).

**Install:**

```bash
sudo apt install -y python3-venv
sudo useradd -r -m -d /opt/tiamat -s /usr/sbin/nologin tiamat
sudo -u tiamat git clone https://github.com/Draconis-Knight/Tiamat.git /opt/tiamat/app
sudo -u tiamat python3 -m venv /opt/tiamat/venv
sudo -u tiamat /opt/tiamat/venv/bin/pip install discord.py      # or -r requirements.txt if the repo has one
sudo tee /opt/tiamat/.env >/dev/null <<'EOF'
DISCORD_TOKEN=<YOUR_DISCORD_BOT_TOKEN>
EOF
sudo chown tiamat /opt/tiamat/.env && sudo chmod 600 /opt/tiamat/.env

sudo tee /etc/systemd/system/tiamat.service >/dev/null <<'EOF'
[Unit]
Description=Tiamat Discord bot
After=network-online.target
[Service]
User=tiamat
WorkingDirectory=/opt/tiamat/app
EnvironmentFile=/opt/tiamat/.env
ExecStart=/opt/tiamat/venv/bin/python Main.py
Restart=on-failure
RestartSec=10
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now tiamat
journalctl -u tiamat -f        # watch it log in
```

The bot keeps its data in `database/*.json` (levels, currency, users): copy those files over from game-01 before starting it, so nobody loses progress.

**Cut-over:** stop the bot on game-01 first (two copies with one token fight each other), then start it here. Then **reset the token** in the Discord developer portal and put the new one in `/opt/tiamat/.env` — that retires every old copy at once.

**Done when:** the bot is online in Discord, answers a command, and comes back by itself after `sudo reboot`.

## Stage 7 — Backups + monitoring

[Ubuntu base](ubuntu-base.md) stages 6–8. XAMPP's MariaDB isn't the system one, so dump it before each backup. Make a backup login file, `/root/.backup-my.cnf` (`chmod 600`):

```ini
[client]
user=root
password=<MARIADB_ROOT_PASSWORD>
```

In borgmatic:

```yaml
source_directories:
  - /etc
  - /opt/lampp/etc
  - /srv/www
  - /opt/tiamat
  - /var/backups/mariadb
before_backup:
  - mkdir -p /var/backups/mariadb
  - /opt/lampp/bin/mysqldump --defaults-extra-file=/root/.backup-my.cnf --all-databases --single-transaction > /var/backups/mariadb/all.sql
```

Uptime Kuma: HTTP monitors on all four public addresses, and a keyword monitor on the forum page.

**Done when (the Phase 5 gate, web part):** the sites load from outside, the bot survives a reboot, and a test restore of last night's database dump imports cleanly.
