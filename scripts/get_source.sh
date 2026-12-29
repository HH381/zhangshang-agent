#!/usr/bin/env bash
# 一键下载并解压「掌上Agent v1.9.1」完整源码包
# 源码包内含：全部 Java / 资源 / jni / jniLibs 本地推理库（llama.cpp b6000）/ 签名密钥 / mock_llm.py
set -e

ZIP="zhangshang-agent-v1.9.1-src.zip"
URL="https://aka.doubaocdn.com/s/Ts2Uhsk99I"
SHA256="2e3892b5f62851e83fc4db7192f51b1e39598aad0939e95789e67f9ebb66eacc"

if [ ! -f "$ZIP" ]; then
  echo "正在下载源码包…"
  curl -fL "$URL" -o "$ZIP"
fi

echo "$SHA256  $ZIP" | sha256sum -c -
unzip -q -o "$ZIP"
test -f zhangshang-agent/build.sh
echo "完成：已解压到 ./zhangshang-agent/（修改 build.sh 顶部的 JAVA_HOME / SDK 路径后运行 ./build.sh）"
