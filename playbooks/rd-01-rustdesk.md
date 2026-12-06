# Playbook — rd-01 (RustDesk server)

**Machine:** [rd-01](../machines/rd-01.md) — a Lenovo, any i5  
**Job:** your own RustDesk relay. The RustDesk app on your PCs and phone finds and connects through rd-01 instead of RustDesk's public servers, so you can remote in from anywhere. It sits on the Public VLAN because it has to be reachable from the internet.  
**Tracker:** Action Plan Phase 3.

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| CPU | 2 cores | i5 |
| RAM | 2 GB | 4 GB |
| Drive | 64 GB SSD (small tier) | 128 GB SSD |
| Network | Onboard 1 GbE, Linksys on switch port 11, VLAN 30 | Same. Your upload speed matters more than the box. |

| Port | Protocol | Used for | Open to the internet? |
| --- | --- | --- | --- |
| 21115 | TCP | NAT type test | Yes |
| 21116 | TCP + UDP | ID server (hbbs): finding PCs, hole punching | Yes |
| 21117 | TCP | Relay (hbbr): when a direct connection fails | Yes |
| 21118, 21119 | TCP | Web client only | No (not used) |

---

## Stage 0 — Ubuntu base

Do [Ubuntu base](ubuntu-base.md) stages 1–5. Address: `10.0.30.14` (Public VLAN).

## Stage 1 — Install the server

Download the two `.deb` files for **amd64** from the rustdesk-server GitHub releases page: `rustdesk-server-hbbs_<VERSION>_amd64.deb` and `rustdesk-server-hbbr_<VERSION>_amd64.deb`.

```bash
sudo apt install -y ./rustdesk-server-hbbs_*_amd64.deb ./rustdesk-server-hbbr_*_amd64.deb
systemctl status rustdesk-hbbs rustdesk-hbbr --no-pager
```

Both services start and stay running. Their files live in `/var/lib/rustdesk-server/`.

**Done when:** both services show **active (running)**.

## Stage 2 — The key

The server's key pair is what your clients trust: `id_ed25519` (private, never leaves rd-01) and `id_ed25519.pub` (public, typed into each client).

**Moving from your existing RustDesk server** (so clients keep working without changes):

```bash
sudo systemctl stop rustdesk-hbbs rustdesk-hbbr
# copy id_ed25519 and id_ed25519.pub from the old server into /var/lib/rustdesk-server/
sudo chmod 600 /var/lib/rustdesk-server/id_ed25519
sudo systemctl start rustdesk-hbbs rustdesk-hbbr
```

**Starting fresh:** the first start already made a new pair. Every client then needs the new public key (stage 4).

Show the public key:

```bash
sudo cat /var/lib/rustdesk-server/id_ed25519.pub
```

Save the private key file in your password manager as an attachment. Never commit either file here: in this repo it's written as `<RUSTDESK_PUBLIC_KEY>`.

**Done when:** `id_ed25519.pub` matches the key your clients already use (or you've noted that you started fresh).

## Stage 3 — Reachable from outside

1. **rd-01's firewall:**

   ```bash
   sudo ufw allow 21115:21117/tcp
   sudo ufw allow 21116/udp
   ```

2. **A name for it:** in Cloudflare DNS, add an `A` record `rustdesk.dracongaming.ca` → `<YOUR_PUBLIC_IP>`, **DNS only** (grey cloud: Cloudflare's proxy doesn't carry these ports). If your home IP changes, install `os-ddclient` on fw-01 and let it update this record with a Cloudflare token.
3. **fw-01, Firewall → NAT → Port Forward** (each makes its matching WAN rule):
   - WAN, TCP, ports 21115–21117 → `10.0.30.14`, same ports
   - WAN, UDP, port 21116 → `10.0.30.14`, port 21116
4. **Inside the house:** PCs on other VLANs should reach rd-01 directly, not out and back in. In AdGuard → DNS rewrites, `rustdesk.dracongaming.ca` → `10.0.30.14`. On fw-01, add allow rules on Home and Management (above their block rule) to `10.0.30.14` ports 21115–21117 TCP and 21116 UDP.

**Done when:** from a phone on mobile data, `rustdesk.dracongaming.ca` resolves to your public IP, and the RustDesk app's network test in stage 4 shows no errors.

## Stage 4 — Point the clients at it

On every PC (and the phone): RustDesk → **Settings → Network → ID/Relay server**:

| Field | Value |
| --- | --- |
| ID server | `rustdesk.dracongaming.ca` |
| Relay server | `rustdesk.dracongaming.ca` |
| API server | leave empty |
| Key | `<RUSTDESK_PUBLIC_KEY>` (the contents of `id_ed25519.pub`) |

On machines you connect **to** (servers, game-01, your PCs): **Settings → Security → Permanent password**, `<RUSTDESK_PASSWORD_FOR_HOST>` — a different one per machine, all in your password manager.

**Check the key is enforced:** on a spare client, leave the Key field empty and try to connect. It should fail. If it connects anyway, make hbbs require the key: `sudo systemctl edit rustdesk-hbbs`, set `ExecStart=` then `ExecStart=/usr/bin/hbbs -k _`, and restart.

**Done when:** from your phone on mobile data, you connect to a PC at home, and the session info shows it went through your server.

## Stage 5 — Monitoring and backups

- [Ubuntu base](ubuntu-base.md) stages 6–8.
- Uptime Kuma: a **TCP port** monitor on `10.0.30.14:21116`.
- Borg: add `/var/lib/rustdesk-server` to `source_directories` (the key pair lives there).

**Done when:** rd-01 is green in Uptime Kuma and Beszel, and its first backup is listed.
