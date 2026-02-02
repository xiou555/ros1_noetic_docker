#!/bin/bash
# =============================================================================
# 脚本名称: exec_docker.sh
# 功能描述: 启动并进入已存在的ROS1 Docker容器
# 作者: realman-luca
# 创建日期: 2026-02-02
# =============================================================================

# 加载统一配置文件
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

# 提示：所有配置变量已在config.sh中定义

echo "==================================="
echo "Docker容器管理 - 进入容器"
echo "==================================="

# 查看所有Docker容器（包括未运行的）
echo ""
echo "当前所有容器状态："
docker ps -a

echo ""
echo "-----------------------------------"

# 启动已存在的容器
echo "正在启动容器: $CONTAINER_NAME"
docker start $CONTAINER_NAME

# 检查容器是否启动成功
if [ $? -eq 0 ]; then
    echo "容器启动成功！"
    echo ""
    echo "正在进入容器..."
    echo "-----------------------------------"
    
    # 进入正在运行的容器（普通用户权限，无sudo）
    docker exec -it $CONTAINER_NAME bash
    
    # 如果需要以root用户身份进入容器，可以取消下面的注释：
    # docker exec -it -u 0 $CONTAINER_NAME bash
else
    echo "错误：容器启动失败！"
    echo "请检查容器名称是否正确，或使用 docker ps -a 查看容器状态"
    exit 1
fi

# =============================================================================
# 进入容器后常用命令
# =============================================================================
# 1. 设置ROS环境变量（如果已配置到.bashrc则自动加载）
#    source /opt/ros/noetic/setup.bash
#
# 2. 进入工作空间目录
#    cd /workspace
#
# 3. 编译ROS工作空间（如果有catkin工作空间）
#    cd /workspace/catkin_ws
#    catkin_make
#    source devel/setup.bash
#
# 4. 运行ROS节点
#    roscore                    # 启动ROS核心
#    rosrun package_name node   # 运行节点
#    roslaunch package file.launch  # 启动launch文件
#
# 5. 测试GUI（如rviz或gazebo）
#    rviz
#    gazebo
# =============================================================================
