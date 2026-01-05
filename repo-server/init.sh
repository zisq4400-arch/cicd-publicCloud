#!/bin/bash
dnf makecache
# 关闭firewalld
systemctl stop firewalld
systemctl disable firewalld
# 禁用selinux
setenforce 0
sed -i "s/SELINUX=enforcing/SELINUX=disabled/g" /etc/selinux/config
# 设置时区
timedatectl set-timezone Asia/Shanghai
# 配置docker镜像源，安装docker
dnf install -y yum-utils
dnf config-manager \
  --add-repo \
  https://mirrors.aliyun.com/docker-ce/linux/centos/docker-ce.repo
dnf install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
#配置docker的daemon.json文件
mkdir -p /etc/docker
cat > /etc/docker/daemon.json <<EOF
{
  "data-root": "/data/docker",
  "exec-opts": ["native.cgroupdriver=systemd"],
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "100m",
    "max-file": "100"
  },
  "insecure-registries": ["harbor.example.com"],
  "registry-mirrors": ["https://994uouua.mirror.aliyuncs.com"]
}
EOF
# 启动docker
systemctl daemon-reload
systemctl enable docker --now