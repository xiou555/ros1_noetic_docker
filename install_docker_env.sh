#!/bin/bash
# =============================================================================
# 脚本名称: install_docker_env.sh
# 功能描述: 配置Docker环境并下载ROS Noetic基础镜像
# 作者: realman-luca
# 创建日期: 2026-02-02
# =============================================================================

# 加载统一配置文件
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

# 提示：所有配置变量已在config.sh中定义
# 使用BASE_IMAGE_NAME和BASE_IMAGE_TAG
IMAGE_NAME="$BASE_IMAGE_NAME"
IMAGE_TAG="$BASE_IMAGE_TAG"

# 组装镜像加速器数组
DOCKER_MIRRORS=(
  "$DOCKER_MIRROR_1"
  "$DOCKER_MIRROR_2"
  "$DOCKER_MIRROR_3"
)

echo "==================================="
echo "Docker环境安装与配置工具"
echo "==================================="
echo ""

# 第一步：配置Docker镜像加速器
echo "步骤 1/3: 配置Docker镜像加速器（国内源）"
echo "正在创建/更新 /etc/docker/daemon.json..."

# 创建Docker配置目录
sudo mkdir -p /etc/docker

# 生成镜像加速器配置
MIRRORS_JSON=$(printf ',\n    "%s"' "${DOCKER_MIRRORS[@]}")
MIRRORS_JSON=${MIRRORS_JSON:5}  # 移除开头的逗号和空格

# 写入配置文件
sudo tee /etc/docker/daemon.json > /dev/null <<EOF
{
  "registry-mirrors": [
    $MIRRORS_JSON
  ]
}
EOF

if [ $? -eq 0 ]; then
    echo "✓ 配置文件已创建"
    echo ""
    echo "配置的镜像加速器："
    for mirror in "${DOCKER_MIRRORS[@]}"; do
        echo "  - $mirror"
    done
else
    echo "✗ 错误：配置文件创建失败"
    exit 1
fi
echo ""

# 第二步：重新加载Docker守护进程
echo "步骤 2/3: 重新加载Docker守护进程配置"
sudo systemctl daemon-reload
if [ $? -eq 0 ]; then
    echo "✓ Docker守护进程配置已重新加载"
else
    echo "✗ 错误：重新加载配置失败"
    exit 1
fi
echo ""

# 第三步：重启Docker服务
echo "步骤 3/3: 重启Docker服务以应用新配置"
sudo systemctl restart docker
if [ $? -eq 0 ]; then
    echo "✓ Docker服务已重启"
else
    echo "✗ 错误：Docker服务重启失败"
    exit 1
fi
echo ""

# 验证Docker服务状态
echo "验证Docker服务状态："
if sudo systemctl is-active --quiet docker; then
    echo "✓ Docker服务运行正常"
else
    echo "✗ 警告：Docker服务可能未正常运行"
    sudo systemctl status docker --no-pager
fi
echo ""

# 第四步：下载ROS Noetic基础镜像
echo "==================================="
echo "下载ROS镜像"
echo "==================================="
echo ""
echo "镜像信息："
echo "  镜像名称: $IMAGE_NAME:$IMAGE_TAG"
echo "  提示：下载可能需要较长时间，请耐心等待..."
echo ""

docker pull $IMAGE_NAME:$IMAGE_TAG

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ 镜像下载成功"
else
    echo ""
    echo "✗ 错误：镜像下载失败"
    echo ""
    echo "故障排除："
    echo "  1. 检查网络连接是否正常"
    echo "  2. 验证镜像加速器是否工作"
    echo "  3. 尝试手动拉取：docker pull $IMAGE_NAME:$IMAGE_TAG"
    exit 1
fi
echo ""

echo "==================================="
echo "✓ Docker环境配置完成！"
echo "==================================="
echo ""
echo "已完成的配置："
echo "  ✓ Docker镜像加速器配置"
echo "  ✓ Docker服务重启"
echo "  ✓ ROS Noetic基础镜像下载"
echo ""
echo "验证镜像："
docker images | grep ros
echo ""
echo "下一步："
echo "  1. 使用下载的镜像构建自定义开发镜像"
echo "  2. 或直接使用 start_docker.sh 创建容器"
echo "     （注意修改镜像名称为：$IMAGE_NAME:$IMAGE_TAG）"
echo ""

# =============================================================================
# 使用说明
# =============================================================================
# 本脚本用于初始化Docker环境，适用于首次安装或重新配置
#
# 主要功能：
# 1. 配置Docker镜像加速器（使用国内镜像源，加快镜像下载速度）
# 2. 重启Docker服务使配置生效
# 3. 下载ROS Noetic基础镜像
#
# 适用场景：
# - 新机器首次配置Docker环境
# - Docker镜像下载速度慢，需要配置加速器
# - 重新安装或更新ROS镜像
#
# 镜像加速器说明：
# - DaoCloud：企业级Docker镜像加速服务
# - 网易：稳定的国内镜像源
# - 百度云：高速镜像下载
#
# 注意事项：
# - 需要sudo权限来配置Docker
# - 配置会覆盖现有的daemon.json文件
# - 如有自定义配置，请先备份/etc/docker/daemon.json
# - 镜像下载大小约500MB-1GB，请确保网络稳定
#
# 故障排除：
# - 如果pull失败，可以尝试切换到其他镜像加速器
# - 使用 'docker info' 查看配置的镜像加速器
# - 使用 'sudo systemctl status docker' 检查Docker服务状态
# =============================================================================


