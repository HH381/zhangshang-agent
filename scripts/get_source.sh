#!/usr/bin/env bash
# 一键下载并解压「掌上Agent v1.17.0」完整源码包（2027-01-01）
# 源码包内含：全部 Java / 资源 / jni / jniLibs 本地推理库（llama.cpp b6000）/ 签名密钥 / mock
set -e

ZIP="zhangshang-agent-v1.17.0-src.zip"
URL="https://aka.doubaocdn.com/s/3e99YvHyXl"
SHA256="2ed00cda7b1566599da707541aa04eb79ceac14a183608d93b158d7ca172ec1c"

if [ ! -f "$ZIP" ]; then
  echo "正在下载源码包…"
  curl -fL "$URL" -o "$ZIP"
fi

echo "$SHA256  $ZIP" | sha256sum -c -
rm -rf zhangshang-agent
mkdir -p zhangshang-agent
unzip -q -o "$ZIP" -d zhangshang-agent
test -f zhangshang-agent/build.sh
echo "完成：已解压到 ./zhangshang-agent/（修改 build.sh 顶部的 JAVA_HOME / SDK 路径后运行 ./build.sh）"
