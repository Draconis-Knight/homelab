# Playbook — web-02 (timecard + recipe sites, home-only)

**Machine:** [web-02](../machines/web-02.md) — a Lenovo, any i5  
**Job:** your own web apps for the household: the Dracon Tracker timecard (clock in/out, hours, overtime, pay) and the recipe site. Home-only for now — no tunnel, nothing reachable from the internet. Opening them to friends later is a short add-on (stage 6).  
**Tracker:** Action Plan Phase 5.

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| CPU | 2 cores | i5 |
| RAM | 4 GB | 8 GB |
| Drive | 64 GB SSD (small tier) | 128 GB SSD |
| Network | Onboard 1 GbE, switch port 15, VLAN 20 | Same |

| App | Address | Folder | Code |
| --- | --- | --- | --- |
| Timecard (Dracon Tracker) | `timecard.lab.dracongaming.ca` | `/srv/www/timecard` | `timecard` folder on the laptop (PHP 8.1+, MySQL) |
| Recipes | `recipes.lab.dracongaming.ca` | `/srv/www/recipes` | `recipe` folder on the laptop (notes so far, no code yet) |

| Stage | What |
| --- | --- |
| 0 | Ubuntu base |
| 1 | Put the code in Git |
| 2 | XAMPP, locked down |
| 3 | Timecard |
| 4 | Recipes |
| 5 | HTTPS names, home-only |
| 6 | Later: friends via Cloudflare Access |
| 7 | Backups + monitoring |

---

## Stage 0 — Ubuntu base

Do [Ubuntu base](ubuntu-base.md) stages 1–5. Address: `10.0.20.16` (Servers VLAN). Only Caddy on fw-01 (`10.0.20.1` on this VLAN) may open the sites:

```bash
sudo ufw allow from 10.0.20.1 to any port 80 proto tcp
```

## Stage 1 — Put the code in Git

The `timecard` folder on the laptop is already a Git repo but has no remote; `recipe` isn't a repo yet. Give each a **private** GitHub repo (or a Gitea repo once cloud-01 exists), so web-02 can pull from it and the code is backed up:

```powershell
cd C:\Users\Easyhome1\Documents\GitHub\timecard
gh repo create Draconis-Knight/timecard --private --source . --push
```

Before the first push, check `.gitignore` has `api/config.local.php` and `data/` in it: that's where the real database password and SQLite data would live.

For web-02 to pull a private repo, add a read-only **deploy key** the same way as [web-01 stage 4](web-01-public-sites.md#stage-4--book--dj-sites), with a `Host github-timecard` entry in `/root/.ssh/config` pointing at its key.

**Done when:** the timecard repo is on GitHub (private) and `git status` on the laptop is clean.

## Stage 2 — XAMPP, locked down

Same as [web-01 stage 1](web-01-public-sites.md#stage-1--xampp-locked-down): install, `lampp security` (passwords as `<WEB02_MARIADB_ROOT_PASSWORD>` etc.), MariaDB on `127.0.0.1`, phpMyAdmin local only, demo pages removed, the `xampp` systemd service. Then turn on virtual hosts as in [web-01 stage 2](web-01-public-sites.md#stage-2--one-virtual-host-per-site) with these two:

```apache
<VirtualHost *:80>
    ServerName timecard.lab.dracongaming.ca
    DocumentRoot "/srv/www/timecard"
    <Directory "/srv/www/timecard">
        Require all granted
    </Directory>
    <LocationMatch "^/(legacy|database|data|\.git)(/|$)">
        Require all denied
    </LocationMatch>
</VirtualHost>

<VirtualHost *:80>
    ServerName recipes.lab.dracongaming.ca
    DocumentRoot "/srv/www/recipes"
    <Directory "/srv/www/recipes">
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
```

**Done when:** `sudo /opt/lampp/bin/apachectl -S` lists both names.

## Stage 3 — Timecard

```bash
sudo mkdir -p /srv/www
sudo git clone git@github-timecard:Draconis-Knight/timecard.git /srv/www/timecard
/opt/lampp/bin/mysql -u root -p -e "CREATE DATABASE dracon_tracker; CREATE USER 'tracker'@'localhost' IDENTIFIED BY '<TIMECARD_DB_PASSWORD>'; GRANT ALL ON dracon_tracker.* TO 'tracker'@'localhost';"
```

Its settings file, `/srv/www/timecard/api/config.local.php` (never in Git):

```php
<?php
return [
    'db_driver' => 'mysql',
    'db_host'   => '127.0.0.1',
    'db_name'   => 'dracon_tracker',
    'db_user'   => 'tracker',
    'db_pass'   => '<TIMECARD_DB_PASSWORD>',
    'timezone'  => '<YOUR_TIMEZONE>',
];
```

```bash
sudo chown -R daemon:daemon /srv/www/timecard
sudo chmod 640 /srv/www/timecard/api/config.local.php
```

On first load the app creates its tables. **Bringing your existing hours over:** on the laptop, export `dracon_tracker` from phpMyAdmin (Export → SQL), copy the file to web-02, and import it with `/opt/lampp/bin/mysql -u root -p dracon_tracker < dracon_tracker.sql` before first use.

**Updating:** `cd /srv/www/timecard && sudo git pull`.

**Done when:** after stage 5, you can clock in and out from your phone and the hours from the laptop are there.

## Stage 4 — Recipes

The recipe site has no code yet. When it does, put it in its own private repo, clone it to `/srv/www/recipes` the same way as the timecard, and give it its own database user if it uses MariaDB. Until then, a placeholder page:

```bash
sudo mkdir -p /srv/www/recipes && echo '<h1>Recipes — coming soon</h1>' | sudo tee /srv/www/recipes/index.html
```

**Done when:** `recipes.lab.dracongaming.ca` shows the page (after stage 5).

## Stage 5 — HTTPS names, home-only

In Caddy on fw-01 ([fw-01 stage 7](fw-01-opnsense.md#stage-7--caddy-https--crowdsec)):

1. Handlers: `timecard.lab.dracongaming.ca` → `10.0.20.16:80`, `recipes.lab.dracongaming.ca` → `10.0.20.16:80`.
2. **Access → Access Lists**: a `home-only` list allowing `10.0.40.0/24` (Home), `10.0.10.0/24` (Management) and `10.0.99.0/24` (WireGuard). Attach it to both domains. Guest, IoT and Lab can't open them.

Phones and PCs on the Home VLAN reach these through fw-01's Caddy, so no extra firewall rule to web-02 is needed.

**Done when:** a phone on Home Wi-Fi opens both; a phone on Guest Wi-Fi gets refused.

## Stage 6 — Later: friends via Cloudflare Access

Only when you decide to open them up:

1. Install `cloudflared` and make a tunnel named `web-02`, as in [web-01 stage 5](web-01-public-sites.md#stage-5--cloudflare-tunnel-go-live), with public hostnames like `timecard.dracongaming.ca` → `http://localhost:80` (add a matching `ServerAlias` to the virtual host).
2. Cloudflare **Zero Trust → Access → Applications → Add**: self-hosted, those hostnames, policy **Allow** → emails: your friends' addresses. They get a one-time code by email to log in; nobody else even sees the login page of the app.

**Done when:** a friend's email gets in, and any other email is refused by Cloudflare.

## Stage 7 — Backups + monitoring

Same as [web-01 stage 7](web-01-public-sites.md#stage-7--backups--monitoring): the `/root/.backup-my.cnf` file and the `before_backup` dump, with `source_directories` `/etc`, `/opt/lampp/etc`, `/srv/www`, `/var/backups/mariadb`.

Uptime Kuma: HTTP monitors on both addresses.

**Done when (the Phase 5 gate, home part):** both apps load from the Home VLAN only, and a test restore of last night's dump has your clock-ins in it.
