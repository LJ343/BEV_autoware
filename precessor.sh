#!/bin/bash
source install/setup.bash


BAG_FILE="data/test_time_16/test_time_16_0.mcap" 


ros2 launch autoware_bevfusion bevfusion_node.launch.xml &
PID_LAUNCH=$!


# ================= 4. 播放数据 =================
echo "▶️  [3/3] 3秒后开始播放数据 (带时钟信号)..."
sleep 3

# 关键: 必须加上 --clock，配合 launch 文件里的 use_sim_time=true
ros2 bag play $BAG_FILE --loop --clock

# ================= 5. 退出清理 =================
trap "kill $PID_LAUNCH $PID_RVIZ" SIGINT SIGTERM EXIT
wait
