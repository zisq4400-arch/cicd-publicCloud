#!/bin/bash
if [ -f ./init.sh ]; then
  echo "[INFO] running init.sh"
  bash ./init.sh
fi
# 目录结构
mkdir -p /data/jenkins/{home,agent}
mkdir -p /data/sonarqube/{conf,data,extensions,logs,temp}
mkdir -p /data/postgresql/sonarqube/data
mkdir -p /data/trivy


# 权限
chown -R 1000:1000 /data/jenkins
chown -R 1000:1000 /data/sonarqube
chown -R 999:999 /data/postgresql

# Docker Socket（安全方式）
groupadd docker || true
chown root:docker /var/run/docker.sock
chmod 660 /var/run/docker.sock
getent group docker

# 配置jenkins的ssh密钥
mkdir -p jenkins_agent_keys
mv ssh-keypair/* ./jenkins_agent_keys
cat jenkins_agent_keys/id_ed25519.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys

# docker-compose
docker compose -f docker-compose-exec.yaml up -d

# 探测该文件是否生成
until docker exec jenkins test -f /var/jenkins_home/secrets/initialAdminPassword; do
  sleep 5
done

# 查看jenkins的密码
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword