#!/bin/bash
set -e

if [ -f ./init.sh ]; then
  echo "[INFO] running init.sh"
  bash ./init.sh
fi

# 目录结构
mkdir -p /data/monitor/prometheus/{data,conf/rules}
mkdir -p /data/monitor/alertmanager/{data,conf}
mkdir -p /data/monitor/grafana/data

# 拷贝配置（非破坏性）
[ -f prometheus.yml ] && cp -f prometheus.yml /data/monitor/prometheus/conf/prometheus.yml
[ -f alter_rules.yml ] && cp -f alter_rules.yml /data/monitor/prometheus/conf/rules/alter_rules.yml
[ -f alertmanager.yml ] && cp -f alertmanager.yml /data/monitor/alertmanager/conf/alertmanager.yml

# 权限
chown -R 472:472 /data/monitor/grafana/data
chown -R 65534:65534 /data/monitor/prometheus
chown -R 65534:65534 /data/monitor/alertmanager

# 启动
docker compose -f docker-compose-monitor.yaml up -d