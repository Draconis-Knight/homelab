# Playbook — mail-01 (iRedMail email server)

**Machine:** [mail-01](../machines/mail-01.md) — a fast Lenovo i5/i7  
**Job:** your own email at `@dracongaming.ca`: the mail server, webmail, and spam and virus filtering, all from iRedMail. Email is the hardest thing to self-host well (big providers distrust home connections), so this phase runs on a side address for a month before your main email moves.  
**Tracker:** Action Plan Phase 7, Open Questions (ISP, port 25, reverse DNS).

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| CPU | 2 cores | i5/i7 |
| RAM | 4 GB (the virus scanner alone wants ~2 GB) | 8–16 GB |
| Drive | 120 GB SSD | 250 GB SSD (large tier: mailboxes grow) |
| Network | Onboard 1 GbE, Linksys on switch port 11, VLAN 30 | Same |

| Port | What | Open to the internet? |
| --- | --- | --- |
| 25 | Mail from other servers to you | Yes |
| 587 | Your phone/PC sending mail | Yes |
| 993 | Your phone/PC reading mail (IMAP) | Yes |
| 443 | Webmail + admin page | No — through Caddy on fw-01, home + WireGuard only |

| Stage | What |
| --- | --- |
| 0 | Check your ISP first |
| 1 | Ubuntu base + mail hostname |
| 2 | Install iRedMail |
| 3 | Real certificate |
| 4 | DNS records |
| 5 | Ports, relay if needed |
| 6 | Test, then a month on a side address |
| 7 | Backups + monitoring |

---

## Stage 0 — Check your ISP first

Residential internet often blocks port 25 and won't set reverse DNS. Find out before building anything. From any PC at home (PowerShell):

```powershell
Test-NetConnection gmail-smtp-in.l.google.com -Port 25
```

- `TcpTestSucceeded : True` → outgoing port 25 is open.
- `False` → blocked: you'll send through a **relay** (stage 5).

Also ask your ISP (or check their help pages): is **incoming** port 25 blocked, and can they set **reverse DNS** (PTR) for your IP to `mail.dracongaming.ca`? Business plans usually allow both.

| Result | What to do |
| --- | --- |
| Out and in open, reverse DNS possible | Run everything on mail-01 directly. |
| Outgoing blocked or no reverse DNS | Send through a relay service (SMTP2GO, Brevo, Amazon SES, …) — free tiers cover a household. |
| Incoming blocked | Mail can't reach you at home. Use a small VPS as the front door, or keep your current provider. Stop here and decide. |

Write the answer in the tracker's Open Questions tab.

**Done when:** you know which row you're in.

## Stage 1 — Ubuntu base + mail hostname

Do [Ubuntu base](ubuntu-base.md) stages 1–5. Address: `10.0.30.12` (Public VLAN).

iRedMail needs the box's full name to be the mail name. Keep the short name `mail-01`, and make the full name `mail.dracongaming.ca`:

```bash
sudo hostnamectl set-hostname mail-01
sudo sed -i 's/^127\.0\.1\.1.*/127.0.1.1 mail.dracongaming.ca mail-01/' /etc/hosts
hostname -f        # must print mail.dracongaming.ca
```

**Done when:** `hostname -f` prints `mail.dracongaming.ca`.

## Stage 2 — Install iRedMail

Download the latest release (`iRedMail-<VERSION>.tar.gz`) from iredmail.org/download — check its release notes list Ubuntu 24.04.

```bash
tar xzf iRedMail-*.tar.gz && cd iRedMail-*/
sudo bash iRedMail.sh
```

Answers:

| Question | Answer |
| --- | --- |
| Mail storage | `/var/vmail` (default) |
| Web server | Nginx |
| Backend | MariaDB |
| First mail domain | `dracongaming.ca` |
| Postmaster password | `<POSTMASTER_PASSWORD>` |
| Optional components | Roundcube (webmail), iRedAdmin, Fail2ban. Skip netdata (mon-01 does monitoring). SOGo only if you want calendar/contacts here too (Nextcloud already does them). |
| Use iRedMail's firewall rules? | **No** — keep `ufw` (stage 5 opens the ports) |

Reboot when it finishes. It leaves `iRedMail.tips` in the install folder: every password and setting it made. Move that file into your password manager and delete it from the box. Never commit it.

**Done when:** after the reboot, `systemctl is-active postfix dovecot nginx mariadb amavis clamav-daemon` says `active` for each.

## Stage 3 — Real certificate

iRedMail starts with a self-signed certificate; phones complain about it. Get a real one through Cloudflare DNS (nothing has to be open for this):

```bash
sudo apt install -y certbot python3-certbot-dns-cloudflare
sudo mkdir -p /root/.secrets
echo 'dns_cloudflare_api_token = <CLOUDFLARE_DNS_API_TOKEN>' | sudo tee /root/.secrets/cloudflare.ini
sudo chmod 600 /root/.secrets/cloudflare.ini
sudo certbot certonly --dns-cloudflare --dns-cloudflare-credentials /root/.secrets/cloudflare.ini -d mail.dracongaming.ca
```

Point iRedMail's certificate files at it, and restart the mail services on every renewal:

```bash
sudo mv /etc/ssl/certs/iRedMail.crt{,.bak} && sudo mv /etc/ssl/private/iRedMail.key{,.bak}
sudo ln -s /etc/letsencrypt/live/mail.dracongaming.ca/fullchain.pem /etc/ssl/certs/iRedMail.crt
sudo ln -s /etc/letsencrypt/live/mail.dracongaming.ca/privkey.pem /etc/ssl/private/iRedMail.key
echo 'systemctl restart postfix dovecot nginx' | sudo tee /etc/letsencrypt/renewal-hooks/deploy/restart-mail.sh
sudo chmod 755 /etc/letsencrypt/renewal-hooks/deploy/restart-mail.sh
sudo systemctl restart postfix dovecot nginx
```

**Done when:** `openssl s_client -connect localhost:993 -quiet </dev/null 2>&1 | head -3` shows a Let's Encrypt certificate for `mail.dracongaming.ca`.

## Stage 4 — DNS records

In Cloudflare DNS for `dracongaming.ca`, every mail record **DNS only** (grey cloud):

| Type | Name | Value |
| --- | --- | --- |
| A | `mail` | `<YOUR_PUBLIC_IP>` |
| MX | `@` | `mail.dracongaming.ca`, priority 10 |
| TXT (SPF) | `@` | `v=spf1 mx -all` (with a relay, add its include, e.g. `v=spf1 mx include:<RELAY_SPF_DOMAIN> -all`) |
| TXT (DKIM) | `dkim._domainkey` | The key from `sudo amavisd showkeys` (iRedMail made it) — join the quoted pieces into one string |
| TXT (DMARC) | `_dmarc` | `v=DMARC1; p=none; rua=mailto:postmaster@dracongaming.ca` — tighten to `p=quarantine` after the test month |
| PTR | (set by your ISP) | `mail.dracongaming.ca` |

Check the DKIM record: `sudo amavisd testkeys` should say `pass`.

**Done when:** `amavisd testkeys` passes and `nslookup -type=mx dracongaming.ca` answers `mail.dracongaming.ca`.

## Stage 5 — Ports, relay if needed

**mail-01's firewall:**

```bash
sudo ufw allow 25/tcp
sudo ufw allow 587/tcp
sudo ufw allow 993/tcp
sudo ufw allow from 10.0.30.1 to any port 443 proto tcp     # webmail via Caddy on fw-01
```

**fw-01 → Firewall → NAT → Port Forward:** WAN TCP 25, 587 and 993 → `10.0.30.12`. In AdGuard → DNS rewrites, `mail.dracongaming.ca` → `10.0.30.12`, and on fw-01 allow Home and Management to reach `10.0.30.12` on 587/993, so phones at home connect directly.

**Webmail:** Caddy handler `webmail.lab.dracongaming.ca` → `https://10.0.30.12:443` (tick **TLS insecure skip verify**: the box's certificate is for `mail.`, not `webmail.lab.`), with the `home-only` access list. Roundcube is at `/mail`, iRedAdmin at `/iredadmin`.

**Relay (only if stage 0 said so):** in `/etc/postfix/main.cf`:

```ini
relayhost = [<RELAY_SMTP_HOST>]:587
smtp_sasl_auth_enable = yes
smtp_sasl_password_maps = hash:/etc/postfix/sasl_passwd
smtp_sasl_security_options = noanonymous
smtp_tls_security_level = encrypt
```

```bash
echo '[<RELAY_SMTP_HOST>]:587 <RELAY_USERNAME>:<RELAY_PASSWORD>' | sudo tee /etc/postfix/sasl_passwd
sudo chmod 600 /etc/postfix/sasl_passwd && sudo postmap /etc/postfix/sasl_passwd
sudo systemctl restart postfix
```

**Done when:** from a phone on mobile data, a mail app logs in to `mail.dracongaming.ca` (IMAP 993, SMTP 587) as `postmaster@dracongaming.ca`.

## Stage 6 — Test, then a month on a side address

1. In iRedAdmin, make a side mailbox, e.g. `test@dracongaming.ca`.
2. Go to mail-tester.com, send a mail to the address it shows, and get the score. Aim for **10/10**; it tells you what's wrong (usually SPF, DKIM, reverse DNS or a blocklist).
3. Send to a Gmail and an Outlook address; reply from both. Check they land in the **inbox**, not spam.
4. Use the side address for a month (newsletters, a few accounts).
5. Only then move your main email: add the real mailboxes, change DMARC to `p=quarantine`, and switch the accounts that matter.

**Done when (the Phase 7 gate):** mail to and from Gmail lands in the inbox, not spam, for 30 days.

## Stage 7 — Backups + monitoring

[Ubuntu base](ubuntu-base.md) stages 6–8. In borgmatic:

```yaml
source_directories:
  - /etc
  - /var/vmail
  - /opt/iredmail
  - /etc/letsencrypt
mariadb_databases:
  - name: all
```

iRedMail also dumps its own databases nightly into `/var/vmail/backup`; that folder is already inside `/var/vmail`.

Uptime Kuma: TCP monitors on `10.0.30.12` ports 25, 587, 993, and an HTTP monitor on webmail. Fail2ban is on: check `sudo fail2ban-client status` now and then.

**Done when:** a test restore of one mailbox folder from Borg opens in Roundcube.
