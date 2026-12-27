#!/usr/bin/env bash
# 一键下载并解压「掌上Agent v1.5.0」完整源码包
# 源码包内含：全部 Java / 资源 / jni / jniLibs 本地推理库 / 签名密钥 / mock_llm.py
set -e

ZIP="zhangshang-agent-v1.5.0-src.zip"
URL="https://aka.doubaocdn.com/s/fF1F3Hg2e5"
SHA256="37e4e1e34ece398f1d7919cb1fe23de719e2248fb859c829f2cbb5d15187052c"

if [ ! -f "$ZIP" ]; then
  echo "正在下载源码包…"
  curl -fL "$URL" -o "$ZIP"
fi

echo "$SHA256  $ZIP" | sha256sum -c -
unzip -q -o "$ZIP"
echo "完成：已解压到 ./zhangshang-agent/（修改 build.sh 顶部的 JAVA_HOME / SDK 路径后运行 ./build.sh）"
