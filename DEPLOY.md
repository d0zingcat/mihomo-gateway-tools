# Deployment Guide

This guide covers deploying `mihomo-gateway-tools` to a single Ubuntu host that
runs `mihomo` as a LAN gateway.

## Scope

This repository assumes:

- the host uses `systemd`
- the main runtime directory is `/opt/clash`
- the service name is `clash.service`
- the host can reach GitHub through the local proxy at `http://127.0.0.1:7890`
- the active config file is `/opt/clash/config.yaml`

If your layout differs, adjust `/etc/default/mihomo-manager` after install.

## Files Installed

The installer places these files on the target host:

- `/usr/local/bin/mihomoctl`
- `/usr/local/bin/mihomo-config-update`
- `/usr/local/bin/mihomo-update`
- `/usr/local/bin/mihomo-status`
- `/etc/default/mihomo-manager`
- `/etc/systemd/system/clash.service`
- `/etc/systemd/system/mihomo-config-update.service`
- `/etc/systemd/system/mihomo-config-update.timer`
- `/etc/systemd/system/mihomo-update.service`
- `/etc/systemd/system/mihomo-update.timer`

## Prerequisites

Install or verify these on the target host:

- `bash`
- `curl`
- `python3`
- `systemd`
- `sha256sum`
- `gunzip`
- `ss`

Verify quickly:

```bash
command -v bash curl python3 systemctl sha256sum gunzip ss
```

## First-Time Deploy

### 1. Copy the repository

```bash
scp -r mihomo-gateway-tools ubuntu@YOUR_HOST:/tmp/
ssh ubuntu@YOUR_HOST
cd /tmp/mihomo-gateway-tools
```

### 2. Review the environment template

Before install, inspect:

```bash
sed -n '1,200p' config/mihomo-manager.env.example
```

Important variables:

- `MIHOMO_CONFIG_URL`
- `MIHOMO_PROXY`
- `MIHOMO_SERVICE`
- `MIHOMO_RELEASE_API`
- `MIHOMO_RELEASE_ASSET_PATTERN`
- `MIHOMO_RELEASES_DIR`
- `MIHOMO_BACKUP_DIR`

### 3. Install

```bash
sudo ./scripts/install.sh
```

### 4. Tune runtime config

If `/etc/default/mihomo-manager` was created for the first time, edit it:

```bash
sudoedit /etc/default/mihomo-manager
```

At minimum, confirm:

- `MIHOMO_CONFIG_URL` points to the correct remote config
- `MIHOMO_PROXY` is correct for this host
- `MIHOMO_RELEASE_ASSET_PATTERN` matches the target CPU architecture

### 5. Verify

```bash
sudo mihomoctl doctor
sudo mihomoctl config backups
sudo mihomoctl core versions
sudo mihomoctl timers
```

## Adopt an Existing Host

Use this path if the machine already has a working `mihomo` deployment under
`/opt/clash`.

### 1. Inspect current state

```bash
sudo systemctl status clash --no-pager -l
sudo ls -lah /opt/clash
```

### 2. Ensure a stable binary path exists

This toolkit expects `/opt/clash/mihomo` to exist. If the host only has a
versioned binary, create a symlink before or after install:

```bash
sudo ln -sfn /opt/clash/mihomo-linux-amd64-compatible-vX.Y.Z /opt/clash/mihomo
```

### 3. Install the toolkit

```bash
sudo ./scripts/install.sh
```

### 4. Run a non-destructive validation pass

```bash
sudo mihomoctl version
sudo mihomoctl test-config
sudo mihomoctl doctor
```

### 5. Run operational updates explicitly once

```bash
sudo mihomoctl config update
sudo mihomoctl core update
```

This confirms download, validation, reload, restart, and rollback logic all
work on the target host.

## Routine Operations

### Check overall health

```bash
sudo mihomoctl doctor
```

### Show active version and rollback candidates

```bash
sudo mihomoctl version
sudo mihomoctl config backups
sudo mihomoctl core versions
```

### Force config refresh

```bash
sudo mihomoctl config update
```

### Force core upgrade

```bash
sudo mihomoctl core update
```

### Roll back config

Use the newest backup:

```bash
sudo mihomoctl config rollback
```

Use a specific backup:

```bash
sudo mihomoctl config rollback /opt/clash/backups/config/config.YYYYMMDD-HHMMSS.yaml
```

### Roll back core

Use the most recent non-active candidate:

```bash
sudo mihomoctl core rollback
```

Use a specific version or path:

```bash
sudo mihomoctl core rollback v1.19.12
sudo mihomoctl core rollback /opt/clash/mihomo-linux-amd64-compatible-v1.19.12
```

### Inspect logs

```bash
sudo mihomoctl logs
sudo mihomoctl logs 200
sudo mihomoctl follow
```

## Timers

Current defaults:

- config update: hourly with randomized delay
- core update: weekly with randomized delay

Inspect:

```bash
sudo mihomoctl timers
```

Disable automation:

```bash
sudo mihomoctl disable-auto
```

Re-enable automation:

```bash
sudo mihomoctl enable-auto
```

## Upgrade This Repository On a Host

When the repo changes:

```bash
scp -r mihomo-gateway-tools ubuntu@YOUR_HOST:/tmp/
ssh ubuntu@YOUR_HOST
cd /tmp/mihomo-gateway-tools
sudo ./scripts/install.sh
sudo mihomoctl doctor
```

The installer is safe to re-run.

## Failure Modes

### `mihomoctl doctor` fails on controller reachability

Check:

- `external-controller` in `/opt/clash/config.yaml`
- `secret` in `/opt/clash/config.yaml`
- whether port `9090` is listening

### `mihomoctl core update` cannot reach GitHub

Check:

- `MIHOMO_PROXY` in `/etc/default/mihomo-manager`
- whether local proxy port `7890` is reachable
- whether the host can reach `api.github.com` through that proxy

### `mihomoctl core rollback` reports no candidate

You only have one known binary. Add another version first by:

- running `sudo mihomoctl core update`
- or keeping an older versioned binary under `/opt/clash`
- or placing historic versions under `/opt/clash/releases`

### `mihomoctl config rollback` reports no backup

Backups are created on config replacement. If none exist yet:

- copy the current config manually into `/opt/clash/backups/config`
- or run one successful `config update` before relying on rollback

## Recommended Post-Deploy Review

After the first successful install on a host, review:

- permissions under `/opt/clash`
- whether `profiles/` and `ruleset/` are writable by the running service
- whether `ASN.mmdb` can be downloaded
- whether `external-controller` should stay on `0.0.0.0:9090`

The toolkit manages operations. It does not harden your exposure model for you.
