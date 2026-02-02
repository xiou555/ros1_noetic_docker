#!/bin/bash
# =============================================================================
# 脚本名称: stop_docker.sh
# 功能描述: 停止运行中的ROS1 Docker容器
# 作者: realman-luca
# 创建日期: 2026-02-02
# =============================================================================

# 加载统一配置文件
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

# 提示：所有配置变量已在config.sh中定义

echo "==================================="
echo "Docker容器管理 - 停止容器"
echo "==================================="
echo ""

# 查看当前运行的容器
echo "当前运行的容器："
docker ps
echo ""

# 停止容器
echo "正在停止容器: $CONTAINER_NAME"
docker stop $CONTAINER_NAME

if [ $? -eq 0 ]; then
    echo "✓ 容器已成功停止"
    echo ""
    echo "查看容器状态："
    docker ps -a | grep $CONTAINER_NAME
    echo ""
    echo "提示："
    echo "  - 使用 exec_docker.sh 可以重新启动并进入容器"
    echo "  - 使用 'docker start $CONTAINER_NAME' 仅启动容器"
    echo "  - 使用 'docker rm $CONTAINER_NAME' 可以删除容器"
else
    echo "✗ 错误：容器停止失败"
    echo ""
    echo "可能的原因："
    echo "  1. 容器名称不正确"
    echo "  2. 容器已经停止"
    echo "  3. 容器不存在"
    echo ""
    echo "所有容器状态："
    docker ps -a
    exit 1
fi

# =============================================================================
# 使用说明
# =============================================================================
# 本脚本用于优雅地停止Docker容器
#
# 容器停止后：
# - 容器内的数据仍然保留
# - 映射的目录（/workspace）数据保存在宿主机
# - 可以随时使用 exec_docker.sh 重新启动
#
# 注意事项：
# - 停止容器不会删除容器，只是让其处于停止状态
# - 容器停止时，其中运行的所有进程都会被终止
# - 如果有未保存的工作，请先在容器内保存
#
# 相关命令：
# - 启动容器：docker start <container_name>
# - 删除容器：docker rm <container_name>
# - 查看所有容器：docker ps -a
# - 查看运行中的容器：docker ps
# =============================================================================
