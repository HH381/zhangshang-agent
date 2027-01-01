#!/usr/bin/env bash
# 一键下载并解压「掌上Agent v1.16.1」完整源码包（2027-01-01）
# 源码包内含：全部 Java / 资源 / jni / jniLibs 本地推理库（llama.cpp b6000）/ 签名密钥 / mock
set -e

ZIP="zhangshang-agent-v1.16.1-src.zip"
URL="https://aka.doubaocdn.com/s/Zq0A29mtnI"
SHA256="e6efb5d9bc3945b715d8a48313af7ebc9528ca11a7525ad2b70351c05307b8cf"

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
