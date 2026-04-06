# mihomo-gateway-tools

`mihomo` LAN gateway management tools for a single-host Ubuntu deployment.

This project packages the working scripts and `systemd` units used to manage a
`mihomo` gateway running as `clash.service`.

## Included

- `bin/mihomoctl`
- `bin/mihomo-config-update`
- `bin/mihomo-update`
- `bin/mihomo-status`
- `systemd/clash.service`
- `systemd/mihomo-config-update.service`
- `systemd/mihomo-config-update.timer`
- `systemd/mihomo-update.service`
- `systemd/mihomo-update.timer`
- `config/mihomo-manager.env.example`
- `scripts/install.sh`

## Layout

```text
bin/       CLI and helper scripts
config/    Environment file template
systemd/   Service and timer units
scripts/   Installation helper
```

## Install

Copy this project to the target host, then run:

```bash
sudo ./scripts/install.sh
```

For a fuller deployment and upgrade guide, see [`DEPLOY.md`](DEPLOY.md).
For exposure reduction and operational security guidance, see
[`HARDENING.md`](HARDENING.md).

This installs:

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

The installer keeps the current `/opt/clash/mihomo` symlink if it exists. If it
does not exist but `/opt/clash/mihomo-linux-amd64-compatible-v1.19.12` exists,
it creates the compatibility symlink.

## Commands

```bash
sudo mihomoctl status
sudo mihomoctl doctor
sudo mihomoctl version
sudo mihomoctl test-config
sudo mihomoctl config backups
sudo mihomoctl config update
sudo mihomoctl config rollback
sudo mihomoctl core versions
sudo mihomoctl core update
sudo mihomoctl core rollback
sudo mihomoctl timers
sudo mihomoctl logs
```

## Notes

- `mihomoctl doctor` checks service state, config validation, ports, controller
  reachability, and timer enablement.
- `mihomoctl config rollback` restores the latest config backup by default.
- `mihomoctl core rollback` switches to the most recent non-active core by
  default.
- The default release download path uses GitHub through the local proxy at
  `http://127.0.0.1:7890`.

## Customize

Edit `/etc/default/mihomo-manager` after install to override:

- `MIHOMO_CONFIG_URL`
- `MIHOMO_PROXY`
- `MIHOMO_SERVICE`
- `MIHOMO_RELEASE_API`
- `MIHOMO_RELEASE_ASSET_PATTERN`
- `MIHOMO_RELEASES_DIR`

## Verify

```bash
sudo mihomoctl doctor
sudo mihomoctl config backups
sudo mihomoctl core versions
```
