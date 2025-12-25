#!/bin/bash

# 设置Java环境变量
export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
export PATH=$JAVA_HOME/bin:$PATH
export GRADLE_OPTS="-Dorg.gradle.warning.mode=none"
export _JAVA_OPTIONS="-Xlint:none"

# 构建优化的Android APK
echo "构建优化的Android APK..."
flutter build apk --release \
  --target-platform android-arm,android-arm64 \
  --split-per-abi \
  --obfuscate \
  --split-debug-info=build/debug-info 2>&1 | grep -v "警告: \[options\]"

echo "APK位置: build/app/outputs/flutter-apk/" 