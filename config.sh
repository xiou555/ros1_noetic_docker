#!/bin/bash
# =============================================================================
# 脚本名称: config.sh
# 功能描述: 集中管理所有脚本的配置变量
# 作者: realman-luca
# 创建日期: 2026-02-02
# 使用方法: 在其他脚本中使用 source config.sh 来加载配置
# =============================================================================

# =============================================================================
# Docker镜像配置
# =============================================================================
# 主要镜像配置（用于start_docker.sh）
export IMAGE_NAME="ros1_noetic_dev"           # Docker镜像名称
export IMAGE_TAG="2026-02-02"                 # Docker镜像标签/版本

# 基础镜像配置（用于install_docker_env.sh）
export BASE_IMAGE_NAME="ros"                  # ROS基础镜像名称
export BASE_IMAGE_TAG="noetic-ros-base"       # ROS基础镜像标签

# =============================================================================
# 容器配置
# =============================================================================
export CONTAINER_NAME="ros1_test2"            # 当前使用的容器名称
export OLD_CONTAINER_NAME="ros1_test"         # 旧容器名称（用于备份迁移）

# =============================================================================
# 目录映射配置
# =============================================================================
export HOST_WORKSPACE="/home/realman/workspace"   # 宿主机工作目录
export CONTAINER_WORKSPACE="/workspace"           # 容器内工作目录

# =============================================================================
# GPU支持配置
# =============================================================================
# 重要：使用以下命令查看系统实际的GID值：
#   getent group video
#   getent group render
# 输出示例：
#   video:x:44:...
#   render:x:110:...
# 将冒号后的数字填入下面的变量

export VIDEO_GID=44                           # video组的GID（用于GPU访问）
export RENDER_GID=110                         # render组的GID（用于渲染加速）

# =============================================================================
# 镜像导出/导入配置
# =============================================================================
# 导出配置（docker_save.sh）
export SAVE_OUTPUT_DIR="."                    # 镜像导出目录
export SAVE_COMPRESS_LEVEL="1"                # gzip压缩级别(1-9, 1最快9最小)

# 导入配置（docker_load.sh）
export LOAD_IMAGE_DIR="/tmp"                  # 镜像文件所在目录

# =============================================================================
# 备份配置
# =============================================================================
export BACKUP_IMAGE_NAME="ros1_noetic_dev"    # 备份镜像名称
export BACKUP_IMAGE_TAG="2026-01-21"          # 备份镜像标签

# =============================================================================
# Docker镜像加速器配置（国内源）
# =============================================================================
export DOCKER_MIRROR_1="https://docker.m.daocloud.io"
export DOCKER_MIRROR_2="https://hub-mirror.c.163.com"
export DOCKER_MIRROR_3="https://mirror.baidubce.com"

# =============================================================================
# 高级配置
# =============================================================================
# X11显示配置
export DISPLAY_ENV="$DISPLAY"                 # X11显示环境变量

# 容器用户配置
export CONTAINER_USER_ID="$(id -u)"           # 容器内用户ID
export CONTAINER_GROUP_ID="$(id -g)"          # 容器内用户组ID

# 网络配置
export NETWORK_MODE="host"                    # Docker网络模式（host/bridge）

# =============================================================================
# 配置验证函数
# =============================================================================
# 检查配置是否正确
check_config() {
    echo "==================================="
    echo "当前配置信息"
    echo "==================================="
    echo ""
    echo "镜像配置："
    echo "  镜像: $IMAGE_NAME:$IMAGE_TAG"
    echo "  容器: $CONTAINER_NAME"
    echo ""
    echo "目录映射："
    echo "  宿主机: $HOST_WORKSPACE"
    echo "  容器内: $CONTAINER_WORKSPACE"
    echo ""
    echo "GPU配置："
    echo "  Video GID: $VIDEO_GID"
    echo "  Render GID: $RENDER_GID"
    echo ""
    echo "用户权限："
    echo "  UID: $CONTAINER_USER_ID"
    echo "  GID: $CONTAINER_GROUP_ID"
    echo ""
}

# =============================================================================
# 配置更新提示
# =============================================================================
# 显示需要用户手动检查的配置项
show_config_tips() {
    echo "==================================="
    echo "配置检查提示"
    echo "==================================="
    echo ""
    echo "请确认以下配置："
    echo ""
    echo "1. GPU组ID（重要）："
    echo "   运行以下命令查看实际值："
    echo "   $ getent group video"
    echo "   $ getent group render"
    echo ""
    echo "   当前配置："
    echo "   VIDEO_GID=$VIDEO_GID"
    echo "   RENDER_GID=$RENDER_GID"
    echo ""
    echo "2. 工作目录："
    echo "   确保宿主机目录存在："
    echo "   $ ls -ld $HOST_WORKSPACE"
    echo ""
    echo "3. 镜像存在性："
    echo "   检查镜像是否已下载："
    echo "   $ docker images | grep $IMAGE_NAME"
    echo ""
}

# =============================================================================
# 使用说明
# =============================================================================
# 本配置文件用于集中管理所有Docker脚本的配置变量
#
# 使用方法：
# 1. 在其他脚本中引入此配置：
#    source /path/to/config.sh
#
# 2. 直接使用变量：
#    docker run ... $IMAGE_NAME:$IMAGE_TAG
#
# 3. 查看当前配置：
#    source config.sh && check_config
#
# 4. 查看配置提示：
#    source config.sh && show_config_tips
#
# 优点：
# - 集中管理：所有配置在一个文件中
# - 避免重复：不需要在每个脚本中重复定义
# - 易于维护：修改配置只需编辑一个文件
# - 版本控制：便于跟踪配置变更
#
# 注意事项：
# - 修改此文件后，所有使用它的脚本都会受影响
# - 建议在修改前备份此文件
# - 使用export使变量对子进程可见
# =============================================================================

# 如果直接运行此脚本，显示配置信息
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    check_config
    echo ""
    show_config_tips
fi
