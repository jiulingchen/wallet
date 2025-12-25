#!/bin/bash

# 鲸钱包应用打包脚本
# 用法: ./build.sh [选项]
# 选项: 
#   --all: 构建所有平台版本
#   --android: 只构建Android版本
#   --ios: 只构建iOS版本
#   --web: 只构建Web版本
#   --clean: 在构建前清理项目
#   --help: 显示帮助信息

set -e  # 如果任何命令失败，立即退出

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # 无颜色

# 显示帮助信息
show_help() {
  echo -e "${BLUE}==============================================${NC}"
  echo -e "${BLUE}          鲸钱包应用打包脚本                ${NC}"
  echo -e "${BLUE}==============================================${NC}"
  echo -e "${YELLOW}用法:${NC} ./build.sh [选项]"
  echo -e "${YELLOW}选项:${NC}"
  echo -e "  ${GREEN}--all${NC}: 构建所有平台版本"
  echo -e "  ${GREEN}--android${NC}: 只构建Android版本"
  echo -e "  ${GREEN}--ios${NC}: 只构建iOS版本"
  echo -e "  ${GREEN}--web${NC}: 只构建Web版本"
  echo -e "  ${GREEN}--clean${NC}: 在构建前清理项目"
  echo -e "  ${GREEN}--help${NC}: 显示此帮助信息"
  echo -e "${BLUE}==============================================${NC}"
  exit 0
}

# 默认设置
BUILD_ANDROID=false
BUILD_IOS=false
BUILD_WEB=false
CLEAN=false

# 解析参数
for arg in "$@"
do
  case $arg in
    --all)
      BUILD_ANDROID=true
      BUILD_IOS=true
      BUILD_WEB=true
      ;;
    --android)
      BUILD_ANDROID=true
      ;;
    --ios)
      BUILD_IOS=true
      ;;
    --web)
      BUILD_WEB=true
      ;;
    --clean)
      CLEAN=true
      ;;
    --help)
      show_help
      ;;
    *)
      echo -e "${RED}未知参数: $arg${NC}"
      echo -e "${YELLOW}使用 --help 查看可用选项${NC}"
      exit 1
      ;;
  esac
done

# 如果没有指定任何平台，默认构建所有平台
if ! $BUILD_ANDROID && ! $BUILD_IOS && ! $BUILD_WEB; then
  BUILD_ANDROID=true
  BUILD_IOS=true
  BUILD_WEB=true
fi

# 显示构建信息
echo -e "${BLUE}==============================================${NC}"
echo -e "${BLUE}          鲸钱包应用打包脚本                ${NC}"
echo -e "${BLUE}==============================================${NC}"
echo -e "${YELLOW}构建平台:${NC}"
if $BUILD_ANDROID; then echo -e "  - ${GREEN}Android${NC}"; fi
if $BUILD_IOS; then echo -e "  - ${GREEN}iOS${NC}"; fi
if $BUILD_WEB; then echo -e "  - ${GREEN}Web${NC}"; fi
if $CLEAN; then echo -e "${YELLOW}将在构建前清理项目${NC}"; fi
echo -e "${BLUE}==============================================${NC}"

# 创建符号输出目录
mkdir -p build/app/outputs/symbols

# 清理项目（如果需要）
if $CLEAN; then
  echo -e "${YELLOW}清理项目...${NC}"
  flutter clean
  echo -e "${GREEN}项目已清理${NC}"
fi

# 获取依赖
echo -e "${YELLOW}获取依赖...${NC}"
flutter pub get
echo -e "${GREEN}依赖已更新${NC}"

# 运行分析
echo -e "${YELLOW}运行代码分析...${NC}"
flutter analyze || true  # 即使有警告也继续
echo -e "${GREEN}代码分析完成${NC}"

# 运行测试
echo -e "${YELLOW}运行测试...${NC}"
flutter test || true  # 即使测试失败也继续
echo -e "${GREEN}测试完成${NC}"

# 构建Android版本
if $BUILD_ANDROID; then
  echo -e "${YELLOW}构建Android APK...${NC}"
  flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols --target-platform android-arm,android-arm64,android-x64 --split-per-abi
  echo -e "${GREEN}Android APK构建完成${NC}"
  
  echo -e "${YELLOW}构建Android App Bundle...${NC}"
  flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols
  echo -e "${GREEN}Android App Bundle构建完成${NC}"
  
  # 显示APK位置
  echo -e "${YELLOW}APK文件位置:${NC}"
  echo -e "  - ${GREEN}$(pwd)/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk${NC}"
  echo -e "  - ${GREEN}$(pwd)/build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk${NC}"
  echo -e "  - ${GREEN}$(pwd)/build/app/outputs/flutter-apk/app-x86_64-release.apk${NC}"
  
  # 显示AAB位置
  echo -e "${YELLOW}AAB文件位置:${NC}"
  echo -e "  - ${GREEN}$(pwd)/build/app/outputs/bundle/release/app-release.aab${NC}"
fi

# 构建iOS版本
if $BUILD_IOS; then
  echo -e "${YELLOW}构建iOS版本...${NC}"
  flutter build ios --release --obfuscate --split-debug-info=build/app/outputs/symbols || echo -e "${RED}iOS构建需要有效的签名证书${NC}"
  echo -e "${GREEN}iOS构建尝试完成${NC}"
  echo -e "${YELLOW}要完成iOS构建，请使用Xcode打开项目并配置签名:${NC}"
  echo -e "  ${GREEN}open ios/Runner.xcworkspace${NC}"
fi

# 构建Web版本
if $BUILD_WEB; then
  echo -e "${YELLOW}构建Web版本...${NC}"
  flutter build web --release --web-renderer canvaskit
  echo -e "${GREEN}Web版本构建完成${NC}"
  
  # 显示Web文件位置
  echo -e "${YELLOW}Web文件位置:${NC}"
  echo -e "  - ${GREEN}$(pwd)/build/web/${NC}"
fi

echo -e "${BLUE}==============================================${NC}"
echo -e "${GREEN}构建过程完成!${NC}"
echo -e "${BLUE}==============================================${NC}" 