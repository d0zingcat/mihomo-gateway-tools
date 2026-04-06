# Changelog

## 0.1.1 - 2026-04-06

- Remove the sensitive default `MIHOMO_CONFIG_URL` from example files and script defaults.
- Add `DEPLOY.md` for first-time host setup, adoption of existing hosts, upgrades, and rollback flows.
- Add `HARDENING.md` covering controller exposure, firewalling, SSH posture, writable paths, and update hygiene.
- Recreate repository history and release metadata from sanitized content.

## 0.1.0 - 2026-04-06

- Add `mihomoctl` as the main operational CLI for a `mihomo` LAN gateway.
- Add `doctor` and `health` checks for service, config, ports, controller, and timers.
- Add config update and rollback workflows.
- Add core update and rollback workflows.
- Add read-only listing commands for config backups and core versions.
- Add `systemd` service and timer units for config refresh and core updates.
- Add an install script and environment template for repeatable deployment.
