# 快速参考指南

## 🎯 统一配置管理

**重要：所有配置现在都集中在 config.sh 文件中！**

### 修改配置的唯一方法

```bash
vi config.sh   # 编辑配置文件
```

修改后，所有脚本会自动使用新配置。**无需编辑其他任何脚本！**

---

## 📝 常用配置项

在 `config.sh` 中修改以下内容：

```bash
# 镜像和容器
IMAGE_NAME="ros1_noetic_dev"          # 修改镜像名称
IMAGE_TAG="2026-02-02"                # 修改镜像版本
CONTAINER_NAME="ros1_test2"           # 修改容器名称

# 工作目录
HOST_WORKSPACE="/home/realman/workspace"   # 修改宿主机目录
CONTAINER_WORKSPACE="/workspace"           # 修改容器内目录

# GPU支持（重要！）
VIDEO_GID=44                          # 查看：getent group video
RENDER_GID=110                        # 查看：getent group render
```

---

## 🚀 常用命令

| 操作 | 命令 | 说明 |
|------|------|------|
| 查看配置 | `./config.sh` | 显示当前所有配置 |
| 首次安装 | `./install_docker_env.sh` | 配置Docker环境 |
| 创建容器 | `./start_docker.sh` | 创建并启动新容器 |
| 进入容器 | `./exec_docker.sh` | 启动并进入已有容器 |
| 停止容器 | `./stop_docker.sh` | 停止运行中的容器 |
| 备份容器 | `./backup_docker.sh` | 备份容器为镜像 |
| 导出镜像 | `./docker_save.sh` | 镜像→文件 |
| 导入镜像 | `./docker_load.sh` | 文件→镜像 |

---

## ⚡ 快速开始

```bash
# 1. 首次安装（仅需一次）
./install_docker_env.sh

# 2. 修改配置
vi config.sh
# 重点检查：CONTAINER_NAME, HOST_WORKSPACE, VIDEO_GID, RENDER_GID

# 3. 创建容器
./start_docker.sh

# 4. 以后每次使用
./exec_docker.sh
```

---

## 🔍 配置检查

查看GPU组ID：
```bash
getent group video    # 输出如：video:x:44:...
getent group render   # 输出如：render:x:110:...
```

查看当前配置：
```bash
./config.sh
```

---

## ⚠️ 重要提示

1. **只需修改 config.sh 一个文件**
2. **不要修改其他 .sh 脚本中的配置**
3. **修改config.sh后无需重启，直接运行脚本即可**
4. **所有脚本都会自动加载config.sh的配置**

---

## 📚 详细文档

查看完整文档：`README.md`

---

**最后更新**: 2026-02-02
