# Playbook — sec-01 (Vaultwarden + Authelia)

**Machine:** [sec-01](../machines/sec-01.md) — a Lenovo, any i5  
**Job:** the security tools that can't run on the firewall. **Vaultwarden** is your password manager (works with the Bitwarden apps), reachable only over WireGuard. **Authelia** is the login page with 2FA that Caddy on fw-01 puts in front of admin pages that have no login of their own.  
**Tracker:** Action Plan Phase 4.

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| CPU | 2 cores | i5 (building Vaultwarden from source takes ~10 min on an i5) |
| RAM | 2 GB (4 GB while building) | 4–8 GB |
| Drive | 64 GB SSD (small tier) | 128 GB SSD |
| Network | Onboard 1 GbE, switch port 5, VLAN 20 | Same |

| Stage | What | Port |
| --- | --- | --- |
| 0 | Ubuntu base | — |
| 1 | Build and run Vaultwarden | 8000 |
| 2 | Move your passwords in | — |
| 3 | Authelia | 9091 |
| 4 | Put admin pages behind Authelia | — |
| 5 | Backups + emergency kit | — |

Cortana never gets access to this box.

---

## Stage 0 — Ubuntu base

Do [Ubuntu base](ubuntu-base.md) stages 1–5. Address: `10.0.20.11` (Servers VLAN). Only Caddy on fw-01 (which reaches this VLAN from `10.0.20.1`) may open the web ports:

```bash
sudo ufw allow from 10.0.20.1 to any port 8000 proto tcp
sudo ufw allow from 10.0.20.1 to any port 9091 proto tcp
```

## Stage 1 — Build and run Vaultwarden

**Build** (as your normal user):

```bash
sudo apt install -y build-essential pkg-config libssl-dev git curl
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source ~/.cargo/env
git clone https://github.com/dani-garcia/vaultwarden.git && cd vaultwarden
git checkout <LATEST_RELEASE_TAG>          # see the GitHub releases page
cargo build --features sqlite --release
```

**Install:**

```bash
sudo useradd -r -m -d /opt/vaultwarden -s /usr/sbin/nologin vaultwarden
sudo cp target/release/vaultwarden /opt/vaultwarden/
sudo -u vaultwarden mkdir -p /opt/vaultwarden/data
```

The web vault comes separately: download `bw_web_<VERSION>.tar.gz` from the dani-garcia/bw_web_builds releases (the version the Vaultwarden release notes name) and unpack it so you get `/opt/vaultwarden/web-vault/index.html`.

**Admin token:** `/opt/vaultwarden/vaultwarden hash` asks for a password (`<VAULTWARDEN_ADMIN_PASSWORD>`) and prints an `$argon2id$...` string.

**Settings,** `/opt/vaultwarden/.env` (owner `vaultwarden`, `chmod 600`):

```ini
DOMAIN=https://vault.lab.dracongaming.ca
ROCKET_ADDRESS=0.0.0.0
ROCKET_PORT=8000
DATA_FOLDER=/opt/vaultwarden/data
WEB_VAULT_FOLDER=/opt/vaultwarden/web-vault
SIGNUPS_ALLOWED=true
ADMIN_TOKEN='<ARGON2_STRING_FROM_THE_HASH_COMMAND>'
```

Keep the single quotes around the admin token: it's full of `$` signs.

**Service:**

```bash
sudo tee /etc/systemd/system/vaultwarden.service >/dev/null <<'EOF'
[Unit]
Description=Vaultwarden
After=network-online.target
[Service]
User=vaultwarden
WorkingDirectory=/opt/vaultwarden
ExecStart=/opt/vaultwarden/vaultwarden
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now vaultwarden
```

**HTTPS + WireGuard only.** In Caddy on fw-01 ([fw-01 stage 7](fw-01-opnsense.md#stage-7--caddy-https--crowdsec)): handler `vault.lab.dracongaming.ca` → `10.0.20.11:8000`. Under **Access → Access Lists**, make a list allowing only `10.0.99.0/24` (WireGuard) and `10.0.10.0/24` (Management), and attach it to that domain.

**Your account:** open `https://vault.lab.dracongaming.ca`, create your account (master password `<YOUR_MASTER_PASSWORD>` — long, and written only in the emergency kit). Then set `SIGNUPS_ALLOWED=false` and `sudo systemctl restart vaultwarden`. Add family later from the admin page (`/admin`) with invites.

**Done when:** from your phone on mobile data with WireGuard **on**, the vault opens; with WireGuard **off**, it doesn't.

## Stage 2 — Move your passwords in

1. Export from your current password manager (or browser) as CSV/JSON. Import in the web vault: **Tools → Import data**. Then delete the export file — it's every password in plain text.
2. **Account → Security → Two-step login**: turn on an authenticator app. Save the **recovery code** for the emergency kit.
3. Install the Bitwarden app on your phone and the browser extension on your PCs. Before logging in, pick **Self-hosted** and enter `https://vault.lab.dracongaming.ca`.

**Done when:** your phone and PC show the same vault, and logging in asks for the 2FA code.

## Stage 3 — Authelia

Download `authelia_<VERSION>_amd64.deb` from the authelia/authelia GitHub releases page:

```bash
sudo apt install -y ./authelia_*_amd64.deb
sudo mkdir -p /var/lib/authelia
openssl rand -hex 32     # run three times: one value for each <RANDOM_…> below
```

Your login, hashed: `authelia crypto hash generate argon2` (asks for `<YOUR_AUTHELIA_PASSWORD>`). Put it in `/etc/authelia/users_database.yml`:

```yaml
users:
  <YOUR_USERNAME>:
    displayname: "<YOUR_NAME>"
    password: "<ARGON2_STRING>"
    email: <YOUR_EMAIL>
```

`/etc/authelia/configuration.yml`:

```yaml
server:
  address: 'tcp://0.0.0.0:9091/'
log:
  level: info
totp:
  issuer: lab.dracongaming.ca
identity_validation:
  reset_password:
    jwt_secret: '<RANDOM_1>'
authentication_backend:
  file:
    path: /etc/authelia/users_database.yml
access_control:
  default_policy: deny
  rules:
    - domain: '*.lab.dracongaming.ca'
      policy: two_factor
session:
  secret: '<RANDOM_2>'
  cookies:
    - domain: lab.dracongaming.ca
      authelia_url: https://auth.lab.dracongaming.ca
storage:
  encryption_key: '<RANDOM_3>'
  local:
    path: /var/lib/authelia/db.sqlite3
notifier:
  filesystem:
    filename: /var/lib/authelia/notification.txt
```

```bash
sudo chmod 600 /etc/authelia/*.yml
sudo authelia validate-config --config /etc/authelia/configuration.yml
sudo systemctl enable --now authelia
```

In Caddy on fw-01: handler `auth.lab.dracongaming.ca` → `10.0.20.11:9091` (no forward auth on this one).

**First 2FA setup:** open `https://auth.lab.dracongaming.ca`, log in, register an authenticator app. The confirmation "email" goes to `/var/lib/authelia/notification.txt` (no mail server yet): `sudo cat` it for the link. Switch the notifier to SMTP once mail-01 exists.

**Done when:** you can log in at `auth.lab.dracongaming.ca` with password + 2FA code.

## Stage 4 — Put admin pages behind Authelia

In Caddy on fw-01: **General Settings → Forward Auth**: provider **Authelia**, server `10.0.20.11:9091`. Then tick **Forward Auth** on each admin page's handler:

| Behind Authelia | Not behind Authelia (they have their own login, or apps break) |
| --- | --- |
| prometheus, home (Homepage), AdGuard admin, Semaphore, Beszel | vault (Bitwarden apps can't do the Authelia step), grafana, status (Uptime Kuma), nextcloud |

Also check CrowdSec on fw-01 is blocking: `cscli decisions list` in the fw-01 shell.

**Done when (the Phase 4 gate):** `https://prometheus.lab.dracongaming.ca` sends you to the Authelia login and asks for a 2FA code first, and the vault opens on your phone over WireGuard.

## Stage 5 — Backups + emergency kit

**Backups:** [Ubuntu base](ubuntu-base.md) stages 6–8. In borgmatic, add:

```yaml
source_directories:
  - /etc
  - /opt/vaultwarden/data
  - /etc/authelia
  - /var/lib/authelia
sqlite_databases:
  - name: vaultwarden
    path: /opt/vaultwarden/data/db.sqlite3
  - name: authelia
    path: /var/lib/authelia/db.sqlite3
```

Also, monthly: in the web vault, **Tools → Export vault** as an **encrypted** JSON with `<VAULT_EXPORT_PASSWORD>`, and keep it on the off-site USB.

**Emergency kit** — printed, not saved on any computer, kept somewhere safe (a sealed envelope with someone you trust, or a safe):

- Vaultwarden master password and 2FA recovery code
- Authelia password
- Borg passphrases + exported keys for sec-01
- fw-01 root password and config backup password
- How to get in: "connect WireGuard, open vault.lab.dracongaming.ca"

**Done when:** a test restore of `/opt/vaultwarden/data` from Borg opens with your master password, and the emergency kit is printed and stored.
