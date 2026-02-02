#!/bin/bash
# =============================================================================
# 脚本名称: start_docker.sh
# 功能描述: 启动新的ROS1 Docker容器
# 作者: realman-luca
# 创建日期: 2026-02-02
# =============================================================================

# 加载统一配置文件
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

# 提示：所有配置变量已在config.sh中定义
# 如需修改配置，请编辑config.sh文件

# 允许Docker容器访问X11显示服务器
echo "允许Docker访问X11显示服务器..."
xhost +local:docker

# 提示：如何查看video和render组的GID
# 运行以下命令查看系统中的实际GID：
#   getent group video
#   getent group render
# 输出示例：
#   video:x:44:...
#   render:x:107:...
# 将上面的VIDEO_GID和RENDER_GID改为实际数值

echo "正在启动Docker容器: $CONTAINER_NAME"
echo "使用镜像: $IMAGE_NAME:$IMAGE_TAG"
echo "工作目录映射: $HOST_WORKSPACE -> $CONTAINER_WORKSPACE"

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
  $IMAGE_NAME:$IMAGE_TAG

# =============================================================================
# 首次进入容器后需要手动执行的配置（仅需执行一次）
# =============================================================================
# 容器内设置ROS环境变量，建议添加到~/.bashrc以便每次进入自动配置
# mkdir -p $CONTAINER_WORKSPACE
# touch $CONTAINER_WORKSPACE/.bashrc
# echo "source /opt/ros/noetic/setup.bash" >> $CONTAINER_WORKSPACE/.bashrc
# 
# 然后每次进入容器时运行：
# source $CONTAINER_WORKSPACE/.bashrc

# =============================================================================
# Docker参数说明
# =============================================================================
# | 参数                         | 作用说明                              |
# |------------------------------|--------------------------------------|
# | -it                          | 交互式终端模式                         |
# | --network host               | 使用宿主机网络（ROS通信必需）            |
# | --name                       | 容器名称（便于后续管理和复用）           |
# | --device /dev/dri:/dev/dri   | GPU设备映射（用于硬件加速）             |
# | --group-add                  | 添加用户组（video/render用于GPU访问）   |
# | -e DISPLAY                   | X11显示环境变量（GUI支持）             |
# | -e QT_X11_NO_MITSHM=1        | 解决Qt共享内存问题                     |
# | -v /tmp/.X11-unix            | X11套接字映射（GUI显示必需）            |
# | -v HOST:CONTAINER            | 目录双向映射（持久化数据）              |
# | -v /etc/passwd:ro            | 映射用户信息（只读）                   |
# | -v /etc/group:ro             | 映射组信息（只读）                     |
# | -u $(id -u):$(id -g)         | 使用当前用户UID/GID（避免权限问题）     |
# | -e HOME                      | 设置容器内HOME目录                     |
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

