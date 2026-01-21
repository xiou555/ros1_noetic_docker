#!/bin/bash
# 下载并安装指定版本的Docker镜像
# 这里以ROS Noetic为例
# 配置Docker使用国内镜像加速器
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json > /dev/null <<'JSON'
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://hub-mirror.c.163.com",
    "https://mirror.baidubce.com"
  ]
}
JSON
# 重新加载Docker守护进程配置
sudo systemctl daemon-reload
# 重启Docker服务以应用新的配置
sudo systemctl restart docker
# 下载ROS Noetic基础镜像
docker pull ros:noetic-ros-base

