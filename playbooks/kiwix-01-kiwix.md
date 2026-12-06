# Playbook — kiwix-01 (offline library)

**Machine:** [kiwix-01](../machines/kiwix-01.md) — a Lenovo, any i5, with room for a big drive  
**Job:** Kiwix serves downloaded copies of Wikipedia and other reference sites as a normal website at home. Anyone on the Home network can read and search them in a browser, even when the internet is down. Cortana can search it too.  
**Tracker:** Action Plan Phase 6.

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| CPU | 2 cores | i5 (faster search) |
| RAM | 2 GB | 4–8 GB |
| Drive | 500 GB (large tier) | 1 TB. It's read-mostly, so a hard drive is fine. A Tiny takes a 2.5 in. drive; an SFF can take a 3.5 in. |
| Network | Onboard 1 GbE, Home D-Link on switch port 14, VLAN 40 | Same |

| Stage | What |
| --- | --- |
| 0 | Ubuntu base + the big drive |
| 1 | Install kiwix-tools |
| 2 | Download the libraries (.zim files) |
| 3 | Run kiwix-serve |
| 4 | A name, and a monthly refresh |

---

## Stage 0 — Ubuntu base + the big drive

Do [Ubuntu base](ubuntu-base.md) stages 1–5. Address: `10.0.40.11` (Home VLAN).

If the library is on its own drive, format it like [bak-01 stage 1](bak-01-borg.md#stage-1--the-backup-drive), but with label `kiwix` and mount point `/srv/kiwix`:

```bash
echo 'LABEL=kiwix /srv/kiwix ext4 defaults,noatime 0 2' | sudo tee -a /etc/fstab
```

If it's one big drive, just `sudo mkdir -p /srv/kiwix`.

**Done when:** `df -h /srv/kiwix` shows the space you expect.

## Stage 1 — Install kiwix-tools

```bash
sudo apt install -y kiwix-tools
kiwix-serve --version
```

For the newest version instead, download `kiwix-tools_linux-x86_64-<VERSION>.tar.gz` from download.kiwix.org/release/kiwix-tools/ and copy its programs to `/usr/local/bin/`.

```bash
sudo useradd -r -d /srv/kiwix -s /usr/sbin/nologin kiwix
sudo mkdir -p /srv/kiwix/zim && sudo chown -R kiwix:kiwix /srv/kiwix
```

**Done when:** `kiwix-serve --version` prints a version.

## Stage 2 — Download the libraries (.zim files)

Browse **download.kiwix.org/zim/** (or library.kiwix.org to see what each one looks like). File names say what's inside: `wikipedia_en_all_maxi_<YYYY-MM>.zim` is all of English Wikipedia with pictures; `nopic` is without pictures; `mini` is just the intro of each article.

A good start (check each file's size on the download page before downloading):

| Library | Pick | Rough size |
| --- | --- | --- |
| Wikipedia (English) | `wikipedia_en_all_maxi` | ~110 GB |
| Wiktionary (English) | `wiktionary_en_all_maxi` | Several GB |
| Project Gutenberg books | `gutenberg_en_all` | Large: check first |
| iFixit repair guides | `ifixit_en_all` | A few GB |
| Stack Exchange sites you use (e.g. superuser, askubuntu) | `superuser.com_en_all`, `askubuntu.com_en_all` | A few GB each |

Download with resume (`-c`) and check each file:

```bash
cd /srv/kiwix/zim
sudo -u kiwix wget -c https://download.kiwix.org/zim/wikipedia/<FILE>.zim
sudo -u kiwix wget https://download.kiwix.org/zim/wikipedia/<FILE>.zim.sha256
sha256sum -c <FILE>.zim.sha256
```

Big files take hours: run them inside `tmux` so a closed SSH window doesn't stop them.

Add them to the library list:

```bash
sudo -u kiwix kiwix-manage /srv/kiwix/library.xml add /srv/kiwix/zim/*.zim
```

**Done when:** `kiwix-manage /srv/kiwix/library.xml show` lists every file, and each `sha256sum -c` said OK.

## Stage 3 — Run kiwix-serve

```bash
sudo tee /etc/systemd/system/kiwix.service >/dev/null <<'EOF'
[Unit]
Description=Kiwix offline library
After=network-online.target
[Service]
User=kiwix
ExecStart=/usr/bin/kiwix-serve --library --monitorLibrary --port 8080 /srv/kiwix/library.xml
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now kiwix
sudo ufw allow from 10.0.40.0/24 to any port 8080 proto tcp    # Home (includes fw-01's Caddy at 10.0.40.1)
sudo ufw allow from 10.0.10.0/24 to any port 8080 proto tcp    # Management (mon-01, Cortana)
```

(If you installed from the tarball, the path is `/usr/local/bin/kiwix-serve`.) `--monitorLibrary` picks up new files added to `library.xml` without a restart.

**Done when:** `http://10.0.40.11:8080` shows the library, and a search finds an article.

## Stage 4 — A name, and a monthly refresh

**Name:** in Caddy on fw-01 ([fw-01 stage 7](fw-01-opnsense.md#stage-7--caddy-https--crowdsec)), handler `wiki.lab.dracongaming.ca` → `10.0.40.11:8080`. No Authelia: it's for the whole household.

**For Cortana:** kiwix-serve has a search address she can call, e.g. `http://10.0.40.11:8080/search?pattern=<WORDS>`.

**Refresh (monthly, or when a new Wikipedia is out):**

1. Download the new file as in stage 2.
2. Add it: `sudo -u kiwix kiwix-manage /srv/kiwix/library.xml add /srv/kiwix/zim/<NEW_FILE>.zim`
3. Find the old one's ID with `kiwix-manage /srv/kiwix/library.xml show`, then `sudo -u kiwix kiwix-manage /srv/kiwix/library.xml remove <OLD_ID>` and delete the old file.

**Monitoring and backups:** [Ubuntu base](ubuntu-base.md) stages 6–8. Uptime Kuma: HTTP monitor on `https://wiki.lab.dracongaming.ca`. Borg: back up `/etc` and `/srv/kiwix/library.xml` only; exclude `/srv/kiwix/zim` (it can be downloaded again).

**Done when:** with fw-01's internet cable unplugged, a phone on the Home Wi-Fi opens `https://wiki.lab.dracongaming.ca` and finds an article.
