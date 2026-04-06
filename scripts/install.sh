#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

install -d -m 0755 /usr/local/bin
install -d -m 0755 /etc/default
install -d -m 0755 /etc/systemd/system
install -d -m 0755 /opt/clash/releases
install -d -m 0755 /opt/clash/backups/config

install -m 0755 "$ROOT_DIR/bin/mihomoctl" /usr/local/bin/mihomoctl
install -m 0755 "$ROOT_DIR/bin/mihomo-config-update" /usr/local/bin/mihomo-config-update
install -m 0755 "$ROOT_DIR/bin/mihomo-update" /usr/local/bin/mihomo-update
install -m 0755 "$ROOT_DIR/bin/mihomo-status" /usr/local/bin/mihomo-status

if [[ ! -f /etc/default/mihomo-manager ]]; then
  install -m 0644 "$ROOT_DIR/config/mihomo-manager.env.example" /etc/default/mihomo-manager
fi

install -m 0644 "$ROOT_DIR/systemd/clash.service" /etc/systemd/system/clash.service
install -m 0644 "$ROOT_DIR/systemd/mihomo-config-update.service" /etc/systemd/system/mihomo-config-update.service
install -m 0644 "$ROOT_DIR/systemd/mihomo-config-update.timer" /etc/systemd/system/mihomo-config-update.timer
install -m 0644 "$ROOT_DIR/systemd/mihomo-update.service" /etc/systemd/system/mihomo-update.service
install -m 0644 "$ROOT_DIR/systemd/mihomo-update.timer" /etc/systemd/system/mihomo-update.timer

if [[ ! -e /opt/clash/mihomo && -e /opt/clash/mihomo-linux-amd64-compatible-v1.19.12 ]]; then
  ln -s /opt/clash/mihomo-linux-amd64-compatible-v1.19.12 /opt/clash/mihomo
fi

systemd-analyze verify \
  /etc/systemd/system/clash.service \
  /etc/systemd/system/mihomo-config-update.service \
  /etc/systemd/system/mihomo-config-update.timer \
  /etc/systemd/system/mihomo-update.service \
  /etc/systemd/system/mihomo-update.timer

systemctl daemon-reload
systemctl enable --now mihomo-config-update.timer mihomo-update.timer

echo "installed mihomo-gateway-tools"
echo "next: sudo mihomoctl doctor"
