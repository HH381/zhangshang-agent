#!/usr/bin/env bash
# 一键下载并解压「掌上Agent v1.6.0」完整源码包
# 源码包内含：全部 Java / 资源 / jni / jniLibs 本地推理库 / 签名密钥 / mock_llm.py
set -e

ZIP="zhangshang-agent-v1.6.0-src.zip"
URL="https://aka.doubaocdn.com/s/SJ6tHxjwyD"
SHA256="4d9a644774f20d4c75cc56210a03d27f01fe3f85df1ce1d7f649c440e3dc3289"

if [ ! -f "$ZIP" ]; then
  echo "正在下载源码包…"
  curl -fL "$URL" -o "$ZIP"
fi

echo "$SHA256  $ZIP" | sha256sum -c -
unzip -q -o "$ZIP"
test -f zhangshang-agent/build.sh
echo "完成：已解压到 ./zhangshang-agent/（修改 build.sh 顶部的 JAVA_HOME / SDK 路径后运行 ./build.sh）"
