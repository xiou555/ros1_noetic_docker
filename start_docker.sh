docker run -it \
  --network host \
  --name ros1_test \
  -v /home/realman/workspace:/workspace \
  -v /etc/passwd:/etc/passwd:ro \
  -v /etc/group:/etc/group:ro \
  -u $(id -u):$(id -g) \
  -e HOME=/workspace \
  ros:noetic-ros-base

# 下方需要手动执行
# # 容器内设置ROS环境变量，建议添加到~/.bashrc以便每次进入自动配置
# mkdir -p /workspace
# touch /workspace/.bashrc
# echo "source /opt/ros/noetic/setup.bash" >> /workspace/.bashrc

# | 参数                      | 作用          |
# | ----------------------- | ----------- |
# | -v 宿主:容器                | 目录双向映射      |
# | /home/realman/workspace | 你真实工程目录     |
# | /root/workspace         | 容器内访问路径     |
# | --network host          | ROS 通信必须    |
# | --name ros1_test        | 容器名字（以后可复用） |
