# Playbook — mon-01 (monitoring)

**Machine:** [mon-01](../machines/mon-01.md) — a Lenovo, any i5  
**Job:** one place that watches everything. Uptime Kuma checks each service is up and alerts your phone; Prometheus + Grafana keep history and graphs; Beszel shows each box's CPU, RAM and disk at a glance; Homepage is the start page with a link to every service. Takes over from old-gateway.  
**Tracker:** Action Plan Phase 3.

## Specs

| | Minimum | Recommended |
| --- | --- | --- |
| CPU | 4 cores | i5 |
| RAM | 4 GB | 8–16 GB |
| Drive | 120 GB SSD | 250 GB SSD (large tier: Prometheus history grows) |
| Network | Onboard 1 GbE, switch port 2, VLAN 10 | Same |

| Stage | What | Port |
| --- | --- | --- |
| 0 | Ubuntu base | — |
| 1 | Prometheus | 9090 |
| 2 | Grafana | 3000 |
| 3 | Uptime Kuma | 3001 |
| 4 | Homepage | 3010 |
| 5 | Beszel (hub here, agent on every box) | 8090 (hub), 45876 (agents) |
| 6 | HTTPS names on fw-01 | — |
| 7 | Retire old-gateway | — |

---

## Stage 0 — Ubuntu base

Do [Ubuntu base](ubuntu-base.md) stages 1–5. Address: `10.0.10.11` (Management VLAN). Then open the web ports to the Management VLAN only (fw-01's Caddy is on it too, at `10.0.10.1`):

```bash
for p in 3000 3001 3010 8090 9090; do sudo ufw allow from 10.0.10.0/24 to any port $p proto tcp; done
```

## Stage 1 — Prometheus

```bash
sudo apt install -y prometheus prometheus-node-exporter
```

Edit `/etc/prometheus/prometheus.yml`. Under `scrape_configs`, add a `node` job and list every box as it gets node exporter (Ubuntu base stage 6):

```yaml
  - job_name: node
    static_configs:
      - targets:
          - 10.0.10.11:9100   # mon-01
          - 10.0.10.13:9100   # n8n-01
          - 10.0.20.13:9100   # bak-01
          # add each box here
```

Keep 90 days of history: in `/etc/default/prometheus`, set `ARGS="--storage.tsdb.retention.time=90d"`. Then:

```bash
sudo systemctl restart prometheus
```

OPNsense can be scraped too: on fw-01 install the `os-node_exporter` plugin and add `10.0.10.1:9100`.

**Done when:** `http://10.0.10.11:9090/targets` lists every target as **UP**.

## Stage 2 — Grafana

From Grafana's own apt repository:

```bash
sudo apt install -y apt-transport-https wget gpg
sudo mkdir -p /etc/apt/keyrings
wget -q -O - https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/grafana.gpg >/dev/null
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | sudo tee /etc/apt/sources.list.d/grafana.list
sudo apt update && sudo apt install -y grafana
sudo systemctl enable --now grafana-server
```

1. Open `http://10.0.10.11:3000`, log in `admin` / `admin`, set `<GRAFANA_ADMIN_PASSWORD>`.
2. **Connections → Data sources → Prometheus**: URL `http://localhost:9090`, Save & test.
3. **Dashboards → New → Import**: ID `1860` (Node Exporter Full). Re-import the ones you had on old-gateway (for example `18667`).

**Done when:** the Node Exporter Full dashboard shows graphs for mon-01.

## Stage 3 — Uptime Kuma

Uptime Kuma needs a current Node.js (22 LTS):

```bash
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
sudo useradd -r -m -d /opt/uptime-kuma -s /usr/sbin/nologin kuma
sudo -u kuma git clone https://github.com/louislam/uptime-kuma.git /opt/uptime-kuma/app
cd /opt/uptime-kuma/app && sudo -u kuma npm run setup
```

`npm run setup` checks out the latest release and builds it. Run it as a service:

```bash
sudo tee /etc/systemd/system/uptime-kuma.service >/dev/null <<'EOF'
[Unit]
Description=Uptime Kuma
After=network-online.target
[Service]
User=kuma
WorkingDirectory=/opt/uptime-kuma/app
ExecStart=/usr/bin/node server/server.js
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now uptime-kuma
```

**Moving your monitors from old-gateway:** stop Uptime Kuma on both, copy the `data` folder (it holds `kuma.db`) from old-gateway's install into `/opt/uptime-kuma/app/data`, then `sudo chown -R kuma:kuma /opt/uptime-kuma/app/data` and start it. mon-01 must run the same version or newer.

**Alerts to your phone:** Settings → Notifications → add one (the ntfy app, Discord webhook `<DISCORD_ALERT_WEBHOOK_URL>`, or email). Tick **Default enabled** so every monitor uses it.

**Monitors to add:** ping for every box, HTTP for every web page, and a **Push** monitor per Borg client ([bak-01 stage 3](bak-01-borg.md#stage-3--add-a-linux-client-repeat-per-box)).

Updating later: `cd /opt/uptime-kuma/app && sudo -u kuma git fetch --tags && sudo -u kuma git checkout <NEW_VERSION_TAG> && sudo -u kuma npm ci --omit dev && sudo -u kuma npm run download-dist && sudo systemctl restart uptime-kuma`.

**Done when:** you stop a test service, your phone gets an alert within a few minutes, and a "back up" alert when you start it again.

## Stage 4 — Homepage

```bash
sudo npm install -g pnpm
sudo useradd -r -m -d /opt/homepage -s /usr/sbin/nologin homepage
sudo -u homepage git clone https://github.com/gethomepage/homepage.git /opt/homepage/app
cd /opt/homepage/app && sudo -u homepage pnpm install && sudo -u homepage pnpm build

sudo tee /etc/systemd/system/homepage.service >/dev/null <<'EOF'
[Unit]
Description=Homepage
After=network-online.target
[Service]
User=homepage
WorkingDirectory=/opt/homepage/app
Environment=PORT=3010
Environment=HOMEPAGE_ALLOWED_HOSTS=home.lab.dracongaming.ca,10.0.10.11:3010
ExecStart=/usr/bin/pnpm start
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now homepage
```

Edit the YAML files in `/opt/homepage/app/config/` (`services.yaml`, `bookmarks.yaml`, `widgets.yaml`) to add a tile per service. Widgets that need API keys get placeholders in Git and real keys only on mon-01.

**Done when:** `https://home.lab.dracongaming.ca` (after stage 6) shows a tile for every service built so far.

## Stage 5 — Beszel

**Hub (on mon-01):** download the latest `beszel_linux_amd64.tar.gz` from the Beszel GitHub releases page (henrygd/beszel):

```bash
sudo useradd -r -m -d /opt/beszel -s /usr/sbin/nologin beszel
cd /opt/beszel && sudo -u beszel tar xzf ~/beszel_linux_amd64.tar.gz
sudo tee /etc/systemd/system/beszel-hub.service >/dev/null <<'EOF'
[Unit]
Description=Beszel hub
After=network-online.target
[Service]
User=beszel
WorkingDirectory=/opt/beszel
ExecStart=/opt/beszel/beszel serve --http 0.0.0.0:8090
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now beszel-hub
```

Open `http://10.0.10.11:8090`, create the admin account (`<BESZEL_ADMIN_PASSWORD>`). Click **Add system**: it shows the hub's **public key**. A public key is safe to share, but keep it out of the repo anyway so the placeholder stays the habit.

**Agent (on every box, mon-01 included):** download `beszel-agent_linux_amd64.tar.gz` from the same releases page:

```bash
sudo useradd -r -s /usr/sbin/nologin beszel-agent
sudo mkdir -p /opt/beszel-agent && sudo tar xzf beszel-agent_linux_amd64.tar.gz -C /opt/beszel-agent
sudo tee /etc/systemd/system/beszel-agent.service >/dev/null <<'EOF'
[Unit]
Description=Beszel agent
After=network-online.target
[Service]
User=beszel-agent
Environment=LISTEN=45876
Environment="KEY=<BESZEL_HUB_PUBLIC_KEY>"
ExecStart=/opt/beszel-agent/beszel-agent
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now beszel-agent
sudo ufw allow from 10.0.10.11 to any port 45876 proto tcp
```

Back in the hub, finish **Add system** with the box's name, IP and port `45876`.

**Done when:** every box built so far shows green in Beszel with CPU, RAM and disk numbers.

## Stage 6 — HTTPS names on fw-01

In Caddy on fw-01 ([fw-01 stage 7](fw-01-opnsense.md#stage-7--caddy-https--crowdsec)), add handlers:

| Name | Upstream |
| --- | --- |
| `home.lab.dracongaming.ca` | 10.0.10.11:3010 |
| `status.lab.dracongaming.ca` | 10.0.10.11:3001 |
| `grafana.lab.dracongaming.ca` | 10.0.10.11:3000 |
| `beszel.lab.dracongaming.ca` | 10.0.10.11:8090 |
| `prometheus.lab.dracongaming.ca` | 10.0.10.11:9090 (admin only: put behind Authelia in Phase 4) |

**Done when:** all five open with a valid padlock.

## Stage 7 — Retire old-gateway

1. Run mon-01 and old-gateway side by side for a week.
2. When mon-01's alerts have worked all week, turn off monitoring on old-gateway.
3. Move old-gateway to the lab pool (Lab bench switch, port 13) and update its journal.

**Done when (the Phase 3 gate, monitoring part):** Uptime Kuma on mon-01 alerts your phone when a test service stops, and old-gateway no longer runs monitoring.
