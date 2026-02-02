#!/bin/bash
# =============================================================================
# 脚本名称: docker_save.sh
# 功能描述: 将Docker镜像导出为压缩的tar文件（用于备份或迁移）
# 作者: realman-luca
# 创建日期: 2026-02-02
# =============================================================================

# 加载统一配置文件
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

# 提示：所有配置变量已在config.sh中定义
# 生成输出文件名
OUTPUT_FILE="${IMAGE_NAME}_${IMAGE_TAG}"

echo "==================================="
echo "Docker镜像导出工具"
echo "==================================="
echo ""
echo "镜像信息："
echo "  镜像名称: $IMAGE_NAME:$IMAGE_TAG"
echo "  输出目录: $SAVE_OUTPUT_DIR"
echo "  文件名: ${OUTPUT_FILE}.tar.gz"
echo ""

# 检查镜像是否存在
echo "正在检查镜像是否存在..."
if ! docker image inspect $IMAGE_NAME:$IMAGE_TAG &> /dev/null; then
    echo "✗ 错误：镜像 $IMAGE_NAME:$IMAGE_TAG 不存在"
    echo ""
    echo "可用的镜像列表："
    docker images
    exit 1
fi
echo "✓ 镜像存在"
echo ""

# 导出镜像为tar文件
echo "步骤 1/2: 导出镜像为tar文件..."
TAR_FILE="${SAVE_OUTPUT_DIR}/${OUTPUT_FILE}.tar"
docker save -o "$TAR_FILE" $IMAGE_NAME:$IMAGE_TAG

if [ $? -eq 0 ]; then
    echo "✓ 镜像导出成功: $TAR_FILE"
    TAR_SIZE=$(du -h "$TAR_FILE" | cut -f1)
    echo "  文件大小: $TAR_SIZE"
else
    echo "✗ 错误：镜像导出失败"
    exit 1
fi
echo ""

# 压缩tar文件
echo "步骤 2/2: 压缩tar文件（压缩级别: $SAVE_COMPRESS_LEVEL）..."
echo "  提示：压缩可能需要几分钟，请耐心等待..."
gzip -$SAVE_COMPRESS_LEVEL "$TAR_FILE"

if [ $? -eq 0 ]; then
    GZIP_FILE="${TAR_FILE}.gz"
    GZIP_SIZE=$(du -h "$GZIP_FILE" | cut -f1)
    echo "✓ 压缩完成: $GZIP_FILE"
    echo "  压缩后大小: $GZIP_SIZE"
else
    echo "✗ 错误：压缩失败"
    exit 1
fi

echo ""
echo "==================================="
echo "✓ 镜像导出完成！"
echo "==================================="
echo "输出文件: $GZIP_FILE"
echo ""
echo "提示："
echo "  - 使用 docker_load.sh 可以加载此镜像"
echo "  - 可以将此文件复制到其他机器进行部署"
echo "  - 建议将文件备份到安全位置"
echo ""

# =============================================================================
# 使用说明
# =============================================================================
# 本脚本用于将Docker镜像导出为压缩的tar.gz文件
#
# 主要用途：
# 1. 备份Docker镜像到文件系统
# 2. 在没有网络的环境中部署镜像
# 3. 在不同机器之间传输镜像
# 4. 创建镜像的离线安装包
#
# 压缩级别说明：
# - 1: 最快压缩，文件较大
# - 9: 最小文件，速度较慢
# - 推荐使用1或2，速度与体积的平衡点
#
# 文件传输方式：
# - U盘/移动硬盘：适合大文件
# - SCP/SFTP：远程服务器传输
# - 云存储：长期备份
# =============================================================================