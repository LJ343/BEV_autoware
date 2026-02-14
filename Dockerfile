FROM ghcr.io/autowarefoundation/autoware:universe-devel-cuda

# 把你的代码复制到容器内部
COPY . /workspace

# 设置工作目录
WORKDIR /workspace
