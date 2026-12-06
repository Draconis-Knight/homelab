# Playbooks

Step-by-step guides to install and set up each machine. Every playbook starts with the box's minimum and recommended specs, then works down numbered stages. Each stage ends with a **Done when** test; don't start the next stage until it passes. Log what you did in the machine's journal under [`machines/`](../machines/).

Secrets are never written here. Where a password, key or token goes, the guide shows a placeholder like `<YOUR_ADMIN_PASSWORD>`; the real value lives in your password manager (see [Keep secrets out](../README.md#keep-secrets-out)).

## Build order

Follow the phases in the README: each machine is built in the phase it's needed.

| Phase | Playbooks |
| --- | --- |
| 1 | [fw-01 + fw-02 (OPNsense)](fw-01-opnsense.md), then the switch ([network.md](../network.md#setting-it-up-phase-1)) |
| 2 | [Ubuntu base](ubuntu-base.md) (every Linux box), [bak-01 (Borg backups)](bak-01-borg.md), [nas-01 (TrueNAS)](nas-01-truenas.md) |
| 3 | [mon-01 (monitoring)](mon-01-monitoring.md), [rd-01 (RustDesk)](rd-01-rustdesk.md) |
| 4 | [sec-01 (Vaultwarden + Authelia)](sec-01-security.md) |
| 5 | [web-01 (public sites + bot)](web-01-public-sites.md), [web-02 (timecard + recipes)](web-02-home-sites.md), [cloud-01 stage 1 (Gitea)](cloud-01-personal-cloud.md#stage-1--gitea-phase-5) |
| 6 | [cloud-01 (Nextcloud, Syncthing)](cloud-01-personal-cloud.md), [ha-01 (Home Assistant)](ha-01-home-assistant.md), [kiwix-01 (offline library)](kiwix-01-kiwix.md) |
| 7 | [mail-01 (iRedMail)](mail-01-iredmail.md) |
| 8 | cortana — coming |

## Specs per machine

**Minimum** = it runs. **Recommended** = it runs well with room to grow. Drive sizes follow the two tiers: *small* for boxes that only keep the OS, updates and their own config; *large* for boxes whose data grows.

| Box | Job | Minimum | Recommended | Drive tier | Playbook |
| --- | --- | --- | --- | --- | --- |
| fw-01 | OPNsense firewall + AdGuard, Caddy, CrowdSec, WireGuard | 2 cores, 4 GB RAM, 64 GB SSD, 2 network ports | 4-core i5, 8 GB RAM, 128 GB SSD, onboard port + 2-port Intel card | Small | [fw-01-opnsense](fw-01-opnsense.md) |
| fw-02 | Cold-spare firewall | Same as fw-01 | Same as fw-01 | Small | [fw-01-opnsense](fw-01-opnsense.md#stage-8--config-backups--fw-02-the-cold-spare) |
| sec-01 | Vaultwarden, Authelia | 2 cores, 2 GB RAM, 64 GB SSD | i5, 4–8 GB RAM, 128 GB SSD | Small | [sec-01-security](sec-01-security.md) |
| rd-01 | RustDesk server | 2 cores, 2 GB RAM, 64 GB SSD | i5, 4 GB RAM, 128 GB SSD | Small | [rd-01-rustdesk](rd-01-rustdesk.md) |
| mon-01 | Uptime Kuma, Prometheus, Grafana, Beszel, Homepage | 4 cores, 4 GB RAM, 120 GB SSD | i5, 8–16 GB RAM, 250 GB SSD | Large | [mon-01-monitoring](mon-01-monitoring.md) |
| web-01 | Public sites (XAMPP) + Discord bot + Cloudflare Tunnel | 4 GB RAM, 120 GB SSD | i5, 8–16 GB RAM, 250 GB SSD | Large | [web-01-public-sites](web-01-public-sites.md) |
| web-02 | Timecard + recipe sites (XAMPP), home-only | 4 GB RAM, 64 GB SSD | i5, 8 GB RAM, 128 GB SSD | Small | [web-02-home-sites](web-02-home-sites.md) |
| cloud-01 | Nextcloud, Syncthing, Gitea | 8 GB RAM, 250 GB SSD | Fastest i5/i7, 16 GB RAM, 500 GB SSD + TrueNAS share | Large | [cloud-01-personal-cloud](cloud-01-personal-cloud.md) |
| mail-01 | iRedMail | 4 GB RAM, 120 GB SSD | i5/i7, 8–16 GB RAM, 250 GB SSD | Large | [mail-01-iredmail](mail-01-iredmail.md) |
| bak-01 | BorgBackup server + Windows image backups | 2 cores, 4 GB RAM, 1 TB HDD | i5, 8 GB RAM, 2 TB CMR HDD + small OS SSD (SFF case) | Large | [bak-01-borg](bak-01-borg.md) |
| ha-01 | Home Assistant OS | 2 GB RAM, 32 GB SSD | 4–8 GB RAM, 64–128 GB SSD | Small | [ha-01-home-assistant](ha-01-home-assistant.md) |
| kiwix-01 | Kiwix offline library | 2 cores, 2 GB RAM, 500 GB drive | i5, 4–8 GB RAM, 1 TB drive | Large | [kiwix-01-kiwix](kiwix-01-kiwix.md) |
| lab-01, lab-02 | Test beds | 4 GB RAM, 64 GB SSD | 8–16 GB RAM, 128 GB SSD | Small | Use [Ubuntu base](ubuntu-base.md) |
| nas-01 | TrueNAS (copy 2 of backups, cloud files) | 8 GB RAM, HBA in IT mode | 16 GB+ RAM, HBA, matched drives | Large | [nas-01-truenas](nas-01-truenas.md) |
| n8n-01 | n8n + Ansible/Semaphore | Running | SSD + 16 GB RAM (see its journal) | Small | [n8n-01 upgrade plan](../machines/n8n-01.md) |
