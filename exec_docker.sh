# !/bin/bash
# 查看所有Docker容器（包括未运行的）
docker ps -a
# 启动已存在的ROS1容器
docker start ros1_test
# 进入正在运行的ROS1容器
docker exec -it ros1_test bash  # 无安装sudo权限
# # 如果需要以root用户身份进入容器，可以使用以下命令
# docker exec -it -u 0 ros1_test bash
# # 进入容器后，设置ROS环境变量
# source /opt/ros/noetic/setup.bash
# # 进入工作空间目录
# cd workspace/