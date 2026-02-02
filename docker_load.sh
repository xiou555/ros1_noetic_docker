#!/bin/bash
# =============================================================================
# 脚本名称: docker_load.sh
# 功能描述: 从压缩的tar文件加载Docker镜像
# 作者: realman-luca
# 创建日期: 2026-02-02
# =============================================================================

# 加载统一配置文件
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

# 提示：所有配置变量已在config.sh中定义
# 生成文件路径
IMAGE_FILE_NAME="${IMAGE_NAME}_${IMAGE_TAG}.tar.gz"
IMAGE_FILE_PATH="${LOAD_IMAGE_DIR}/${IMAGE_FILE_NAME}"

echo "==================================="
echo "Docker镜像加载工具"
echo "==================================="
echo ""
echo "镜像文件信息："
echo "  文件路径: $IMAGE_FILE_PATH"
echo ""

# 检查文件是否存在
if [ ! -f "$IMAGE_FILE_PATH" ]; then
    echo "✗ 错误：镜像文件不存在"
    echo ""
    echo "请检查："
    echo "  1. 文件路径是否正确: $IMAGE_FILE_PATH"
    echo "  2. 文件是否已上传到指定目录"
    echo "  3. 文件名是否正确"
    echo ""
    echo "当前目录下的文件："
    ls -lh "$IMAGE_FILE_DIR"/*.tar.gz 2>/dev/null || echo "  未找到 .tar.gz 文件"
    exit 1
fi

FILE_SIZE=$(du -h "$IMAGE_FILE_PATH" | cut -f1)
echo "✓ 文件存在"
echo "  文件大小: $FILE_SIZE"
echo ""

# 解压缩tar.gz文件
echo "步骤 1/2: 解压缩文件..."
echo "  提示：解压可能需要几分钟，请耐心等待..."
gunzip -k "$IMAGE_FILE_PATH"  # -k保留原文件

if [ $? -eq 0 ]; then
    TAR_FILE="${IMAGE_FILE_DIR}/${IMAGE_NAME}_${IMAGE_TAG}.tar"
    echo "✓ 解压完成: $TAR_FILE"
else
    echo "✗ 错误：解压失败"
    exit 1
fi
echo ""

# 加载Docker镜像
echo "步骤 2/2: 加载Docker镜像..."
TAR_FILE="${IMAGE_FILE_DIR}/${IMAGE_NAME}_${IMAGE_TAG}.tar"
docker load -i "$TAR_FILE"

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ 镜像加载成功"
    
    # 清理临时tar文件
    echo ""
    echo "清理临时文件..."
    rm -f "$TAR_FILE"
    echo "✓ 临时文件已删除"
else
    echo "✗ 错误：镜像加载失败"
    exit 1
fi

echo ""
echo "==================================="
echo "✓ 镜像加载完成！"
echo "==================================="
echo ""
echo "验证加载的镜像："
docker images | grep "$IMAGE_NAME"
echo ""
echo "下一步："
echo "  使用 start_docker.sh 启动容器"
echo ""

# =============================================================================
# 使用说明
# =============================================================================
# 本脚本用于加载通过docker_save.sh导出的Docker镜像
#
# 使用步骤：
# 1. 将 .tar.gz 文件上传到服务器的指定目录
# 2. 修改脚本中的 IMAGE_FILE_DIR 和 IMAGE_FILE_NAME
# 3. 运行此脚本加载镜像
# 4. 使用 docker images 验证镜像已加载
# 5. 使用 start_docker.sh 创建并启动容器
#
# 文件上传方式：
# - SCP: scp file.tar.gz user@host:/tmp/
# - SFTP: 使用FileZilla等工具
# - USB: 直接复制到U盘后挂载到服务器
#
# 注意事项：
# - 确保有足够的磁盘空间（约为压缩文件的2-3倍）
# - 加载大镜像可能需要几分钟时间
# - 加载完成后会自动删除临时tar文件
# =============================================================================