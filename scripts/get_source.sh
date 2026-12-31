#!/usr/bin/env bash
# 一键下载并解压「掌上Agent v1.11.0」完整源码包
# 源码包内含：全部 Java / 资源 / jni / jniLibs 本地推理库（llama.cpp b6000）/ 签名密钥 / mock_llm.py
set -e

ZIP="zhangshang-agent-v1.11.0-src.zip"
URL="https://aka.doubaocdn.com/s/ZLKxKD45G7"
SHA256="53bea04e9f80bf4d6f58f63b853177be5a3e822f73d023d43704531dc7c60da8"

if [ ! -f "$ZIP" ]; then
  echo "正在下载源码包…"
  curl -fL "$URL" -o "$ZIP"
fi

echo "$SHA256  $ZIP" | sha256sum -c -
unzip -q -o "$ZIP"
test -f zhangshang-agent/build.sh
echo "完成：已解压到 ./zhangshang-agent/（修改 build.sh 顶部的 JAVA_HOME / SDK 路径后运行 ./build.sh）"
