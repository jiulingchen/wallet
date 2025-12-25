#!/bin/bash

# 鲸钱包Web版部署脚本
echo "开始部署鲸钱包Web版..."

# 构建Web版本
echo "构建Web版本..."
flutter build web --release

# 创建部署目录
DEPLOY_DIR="output/web"
echo "创建部署目录: $DEPLOY_DIR"
mkdir -p $DEPLOY_DIR

# 复制构建文件到部署目录
echo "复制文件到部署目录..."
cp -R build/web/* $DEPLOY_DIR/

echo "部署完成！"
echo "Web版本已部署到: $(pwd)/$DEPLOY_DIR"
echo "可以通过以下命令在本地测试:"
echo "cd $DEPLOY_DIR && python3 -m http.server 8000"
echo "然后在浏览器中访问: http://localhost:8000" 