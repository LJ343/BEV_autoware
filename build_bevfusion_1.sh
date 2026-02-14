#!/bin/bash
source install/setup.bash

# ================= 配置区域 =================
# 自动查找 install 目录下的 camera_config.json
CONFIG_SOURCE="$(ros2 pkg prefix sensor_data_preprocessor)/share/sensor_data_preprocessor/config/camera_config.json"
# ===========================================

# ================= 1. 环境准备 =================
echo "��️  [1/3] 准备运行环境..."

# 复制配置文件 (解决 C++ 读取相对路径问题)
if [ -f "$CONFIG_SOURCE" ]; then
    cp "$CONFIG_SOURCE" .
    echo "✅ 已加载配置文件: camera_config.json"
else
    echo "⚠️  警告: 未找到配置文件 $CONFIG_SOURCE，calibration_publisher 可能运行失败"
fi

# ================= 2. 启动 BEVFusion 系统 =================
echo "�� [2/3] 启动 BEVFusion (实车/实时模式)..."
echo "    注意: 请确保在其他终端已启动传感器驱动!"

# 关键：这里显式指定 use_sim_time:=false
ros2 launch autoware_bevfusion bevfusion_node.launch.xml \
    # use_sim_time:=false \
    build_only:=false \
    &
PID_LAUNCH=$!

# ================= 3. 启动 Rviz =================
echo "�� [3/3] 启动 Rviz..."
sleep 2
rviz2 -d $(ros2 pkg prefix autoware_bevfusion)/share/autoware_bevfusion/config/bevfusion.rviz &
PID_RVIZ=$!

# ================= 4. 等待模式 =================
echo "✅ 系统已启动，正在等待 Topic 数据输入..."
echo "    按 Ctrl+C 停止所有进程"

# 捕获退出信号，清理后台进程
trap "kill $PID_LAUNCH $PID_RVIZ" SIGINT SIGTERM EXIT

# 无限等待，直到用户手动 Ctrl+C
wait