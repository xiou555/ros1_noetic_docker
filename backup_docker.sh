#!/bin/bash
# =============================================================================
# 脚本名称: backup_docker.sh
# 功能描述: 备份当前容器为新镜像并创建新容器（迁移容器）
# 作者: realman-luca
# 创建日期: 2026-02-02
# =============================================================================

# 加载统一配置文件
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

# 提示：所有配置变量已在config.sh中定义
# 本脚本使用的变量：
# - OLD_CONTAINER_NAME: 旧容器名称
# - BACKUP_IMAGE_NAME: 备份镜像名称
# - BACKUP_IMAGE_TAG: 备份镜像标签
# - CONTAINER_NAME: 新容器名称
# - IMAGE_NAME, IMAGE_TAG: 新容器镜像

echo "==================================="
echo "Docker容器备份与迁移工具"
echo "==================================="
echo ""

# 第一步：显示所有容器
echo "步骤 1/5: 查看当前所有容器"
docker ps -a
echo ""

# 第二步：停止旧容器
echo "步骤 2/5: 停止旧容器: $OLD_CONTAINER_NAME"
docker stop $OLD_CONTAINER_NAME
if [ $? -eq 0 ]; then
    echo "✓ 容器已停止"
else
    echo "✗ 警告：容器停止失败（可能已经停止）"
fi
echo ""

# 第三步：将容器保存为新镜像
echo "步骤 3/5: 将容器提交为镜像"
echo "  源容器: $OLD_CONTAINER_NAME"
echo "  目标镜像: $BACKUP_IMAGE_NAME:$BACKUP_IMAGE_TAG"
docker commit $OLD_CONTAINER_NAME $BACKUP_IMAGE_NAME:$BACKUP_IMAGE_TAG
if [ $? -eq 0 ]; then
    echo "✓ 镜像备份成功"
else
    echo "✗ 错误：镜像备份失败"
    exit 1
fi
echo ""

# 第四步：删除旧容器（可选，注释掉以保留）
echo "步骤 4/5: 删除旧容器（可选步骤，当前已注释）"
# docker rm $OLD_CONTAINER_NAME
echo "  提示：如需删除旧容器，请取消脚本中 'docker rm' 的注释"
echo ""

# 第五步：从新镜像创建新容器
echo "步骤 5/5: 创建新容器"
echo "  容器名称: $CONTAINER_NAME"
echo "  使用镜像: $BACKUP_IMAGE_NAME:$BACKUP_IMAGE_TAG"
echo ""

# 允许Docker容器访问X11显示服务器
xhost +local:docker

docker run -it \
  --network host \
  --name $CONTAINER_NAME \
  --device /dev/dri:/dev/dri \
  --group-add $VIDEO_GID \
  --group-add $RENDER_GID \
  -e DISPLAY=$DISPLAY \
  -e QT_X11_NO_MITSHM=1 \
  -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
  -v $HOST_WORKSPACE:$CONTAINER_WORKSPACE \
  -v /etc/passwd:/etc/passwd:ro \
  -v /etc/group:/etc/group:ro \
  -u $(id -u):$(id -g) \
  -e HOME=$CONTAINER_WORKSPACE \
  $BACKUP_IMAGE_NAME:$BACKUP_IMAGE_TAG

echo ""
echo "==================================="
echo "✓ 备份与迁移完成！"
echo "==================================="
echo ""
echo "操作摘要："
echo "  旧容器: $OLD_CONTAINER_NAME (已停止)"
echo "  备份镜像: $BACKUP_IMAGE_NAME:$BACKUP_IMAGE_TAG"
echo "  新容器: $CONTAINER_NAME (已启动)"
echo ""

# =============================================================================
# 使用说明
# =============================================================================
# 本脚本的主要用途：
# 1. 将正在使用的容器保存为镜像（快照备份）
# 2. 基于备份的镜像创建新容器（容器迁移/升级）
# 3. 保留旧容器的所有配置和数据
#
# 典型使用场景：
# - 容器版本升级：保存当前工作状态，创建新版本容器
# - 容器重命名：从旧容器迁移到新名称的容器
# - 环境备份：在重要修改前保存当前容器状态
# - 多环境部署：基于一个容器创建多个相似的开发环境
#
# 注意事项：
# - 备份的镜像会保存容器内的所有修改（软件安装、配置等）
# - 映射的目录（如/workspace）数据不在镜像中，存储在宿主机
# - 建议定期备份重要的镜像到文件（使用docker_save.sh）
# =============================================================================

# =============================================================================
# 功能检查清单
# =============================================================================
# | 功能                    | 状态 | 实现方式                  |
# |-------------------------|------|---------------------------|
# | ROS网络发现             | ✅   | --network host            |
# | rviz/gazebo GUI支持     | ✅   | DISPLAY + X11 socket      |
# | 工程目录映射            | ✅   | -v HOST:CONTAINER         |
# | 避免root写文件权限问题  | ✅   | -u $(id -u):$(id -g)      |
# | ROS HOME正确设置        | ✅   | HOME=$CONTAINER_WORKSPACE |
# | Qt共享内存问题解决      | ✅   | QT_X11_NO_MITSHM=1        |
# | GPU硬件加速             | ✅   | --device /dev/dri         |
# =============================================================================

