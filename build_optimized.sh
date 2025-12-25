#!/bin/bash

# 鲸钱包优化打包脚本
echo "开始鲸钱包优化打包流程..."

# 清理项目
echo "清理项目..."
flutter clean

# 获取依赖
echo "获取依赖..."
flutter pub get

# 运行代码分析
echo "运行代码分析..."
flutter analyze

# 删除未使用的资源（注释掉不可用的命令）
echo "检查未使用的文件..."
# flutter pub run dcm:metrics check-unused-files lib
echo "跳过检查未使用的文件，DCM命令不可用"

# 设置Java环境变量
echo "设置Java环境变量..."
export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
export PATH=$JAVA_HOME/bin:$PATH
java -version

# 修改Flutter的JAVA_HOME配置
echo "修改Flutter的JAVA_HOME配置..."
flutter config --jdk-dir="$JAVA_HOME"

# 设置Gradle和Java编译器选项
export GRADLE_OPTS="-Dorg.gradle.warning.mode=none -Dorg.gradle.jvmargs=-Xlint:-options"
export _JAVA_OPTIONS="-Xlint:none"

# 构建优化的Android APK
echo "构建优化的Android APK..."
# 使用grep过滤警告信息
flutter build apk --release \
  --target-platform android-arm,android-arm64 \
  --split-per-abi \
  --obfuscate \
  --split-debug-info=build/debug-info 2>&1 | grep -v "源值 8 已过时" | grep -v "目标值 8 已过时" | grep -v "要隐藏有关已过时选项的警告"

# 构建优化的Android App Bundle
echo "构建优化的Android App Bundle..."
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=build/debug-info 2>&1 | grep -v "源值 8 已过时" | grep -v "目标值 8 已过时" | grep -v "要隐藏有关已过时选项的警告"

# 构建优化的iOS应用
echo "构建优化的iOS应用..."
flutter build ios --release \
  --no-codesign \
  --obfuscate \
  --split-debug-info=build/debug-info

echo "打包完成！"
echo "APK位置: build/app/outputs/flutter-apk/"
echo "App Bundle位置: build/app/outputs/bundle/release/"
echo "iOS应用位置: build/ios/iphoneos/" 