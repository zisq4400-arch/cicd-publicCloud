#!/bin/bash
if [ -f ./init.sh ]; then
  echo "[INFO] running init.sh"
  bash ./init.sh
fi
# harbor的启动命令
wget https://github.com/goharbor/harbor/releases/download/v2.9.0/harbor-offline-installer-v2.9.0.tgz
tar xf harbor-offline-installer-v2.9.0.tgz
cd harbor
sed -i 's/^hostname:.*/hostname: harbor.example.com/' harbor.yml
sed -i 's/^harbor_admin_password:.*/harbor_admin_password: Harbor12345/' harbor.yml
sed -i 's/^  port:.*/  port: 80/' harbor.yml
./install.sh
# 目录结构
mkdir -p /data/gitlab/{config,logs,data}
mkdir -p /data/nexus/data
chown -R 200 /data/nexus
# docker-compose
docker compose -f docker-compose-repo.yaml up -d

# 探测该文件是否生成
until test -f /data/nexus/data/admin.password; do
  sleep 5
done
# 查看相关命令
cat /data/nexus/data/admin.password