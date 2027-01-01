#!/usr/bin/env bash
# 一键下载并解压「掌上Agent v1.12.0」完整源码包
# 源码包内含：全部 Java / 资源 / jni / jniLibs 本地推理库（llama.cpp b6000）/ 签名密钥 / mock
set -e

ZIP="zhangshang-agent-v1.12.0-src.zip"
URL="https://aka.doubaocdn.com/s/muJwwRvul7"
SHA256="a87658c43f2b8ce4c97839bf97b6f0dc4f8476ea979364378d4febd936255868"

if [ ! -f "$ZIP" ]; then
  echo "正在下载源码包…"
  curl -fL "$URL" -o "$ZIP"
fi

echo "$SHA256  $ZIP" | sha256sum -c -
unzip -q -o "$ZIP"
test -f zhangshang-agent/build.sh
echo "完成：已解压到 ./zhangshang-agent/（修改 build.sh 顶部的 JAVA_HOME / SDK 路径后运行 ./build.sh）"
