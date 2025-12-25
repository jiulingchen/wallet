# Wallet 资产与负债管理App

## 项目简介
本项目是一款使用Flutter开发的资产、负债与分期贷款管理App，支持自动生成还款计划、图表展示、还款提醒、云存储及多种金融计算器。

## 主要功能
- 资产管理：记录各类账户余额，资产与净资产一目了然
- 负债管理：记录所有负债（含分期/非分期），支持分期贷款
- 还款计划：自动生成分期还款计划，支持标记已还
- 还款图表：展示还款进度、月度趋势、总趋势
- 还款提醒：支持定时提醒，防止遗忘
- 云存储：数据云端同步与备份
- 房贷/复利计算器：便捷计算并导入分期/资产
- 多语言支持：支持中文简体、中文繁体、英文、日文、韩文等多种语言

## 项目结构
- `lib/models/` 数据模型
- `lib/services/` 业务逻辑与存储
- `lib/screens/` 各页面
- `lib/widgets/` 可复用组件
- `lib/utils/` 工具类
- `lib/l10n/` 国际化与本地化

## 开发环境设置

### 前置要求
- Flutter SDK 3.10.0 或更高版本
- Dart SDK 3.0.0 或更高版本
- Android Studio / Visual Studio Code
- Android SDK (用于Android开发)
- Xcode 14.0+ (用于iOS开发，仅macOS)
- Git

### 环境设置步骤
1. 安装Flutter SDK
   ```bash
   # 下载并解压Flutter SDK
   git clone https://github.com/flutter/flutter.git -b stable
   
   # 添加Flutter到PATH
   export PATH="$PATH:`pwd`/flutter/bin"
   
   # 验证安装
   flutter doctor
   ```

2. 安装IDE插件
   - Android Studio: 安装Flutter和Dart插件
   - VS Code: 安装Flutter和Dart扩展

3. 克隆项目
   ```bash
   git clone https://github.com/yourusername/wallet.git
   cd wallet
   ```

4. 获取依赖
   ```bash
   flutter pub get
   ```

5. 运行项目
   ```bash
   flutter run
   ```

## 开发指南

### 代码规范
- 使用`flutter_lints`包中定义的代码规范
- 类名使用大驼峰命名法（CamelCase）
- 变量和方法使用小驼峰命名法（camelCase）
- 私有变量和方法以下划线开头（_privateVariable）
- 使用`const`构造函数提高性能
- 避免在生产代码中使用`print`语句

### 新增功能开发流程
1. 创建新分支
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. 实现功能
   - 添加必要的模型类到`lib/models/`
   - 添加业务逻辑到`lib/services/`
   - 创建UI组件到`lib/widgets/`
   - 实现页面到`lib/screens/`

3. 添加国际化支持
   - 在`lib/l10n/app_localizations.dart`中添加新字符串
   - 在各语言文件中添加对应翻译

4. 测试功能
   - 编写单元测试（如适用）
   - 进行手动测试

5. 提交代码
   ```bash
   git add .
   git commit -m "Add feature: your feature description"
   git push origin feature/your-feature-name
   ```

### 添加新语言支持
1. 在`lib/l10n/translations/`目录下创建新的语言文件，例如`app_localizations_fr.dart`
2. 实现`AppLocalizations`接口，提供所有必要的翻译
3. 在`lib/l10n/app_localizations.dart`中注册新语言

## 测试指南

### 单元测试
项目使用Flutter的测试框架进行单元测试。

1. 运行所有测试
   ```bash
   flutter test
   ```

2. 运行特定测试文件
   ```bash
   flutter test test/utils/color_utils_test.dart
   ```

3. 编写新测试
   - 在`test/`目录下创建对应的测试文件
   - 使用`test`和`expect`函数编写测试用例
   - 使用`group`函数组织相关测试

### 集成测试
对于UI和功能集成测试，使用Flutter的集成测试框架。

1. 运行集成测试
   ```bash
   flutter drive --target=test_driver/app.dart
   ```

2. 编写集成测试
   - 在`test_driver/`目录下创建测试文件
   - 使用`FlutterDriver`与应用交互
   - 验证UI和功能表现

### 手动测试清单
在发布前，请确保手动测试以下功能：

1. 资产管理
   - 添加、编辑、删除资产
   - 资产分组和过滤
   - 资产详情查看

2. 负债管理
   - 添加、编辑、删除负债
   - 分期和非分期负债功能
   - 负债详情和还款计划

3. 还款计划
   - 自动生成还款计划
   - 标记还款状态
   - 还款提醒功能

4. 云同步
   - 注册和登录
   - 数据上传和下载
   - 多设备同步

5. 计算器功能
   - 房贷计算器计算准确性
   - 复利计算器计算准确性
   - 导入为资产或负债功能

6. 多语言支持
   - 切换不同语言
   - 验证所有文本正确翻译

7. 安全功能
   - 生物识别认证
   - 隐藏金额功能

## 构建与部署

### 调试构建
```bash
# 运行调试版本
flutter run

# 指定设备运行
flutter run -d <device_id>
```

### 发布构建

#### 使用优化构建脚本
项目提供了优化的构建脚本`build_optimized.sh`，支持多平台打包：

```bash
# 添加执行权限
chmod +x build_optimized.sh

# 运行构建脚本
./build_optimized.sh
```

脚本会执行以下操作：
- 清理项目并获取依赖
- 运行代码分析，检查潜在问题
- 删除未使用的资源文件
- 构建优化的Android APK（支持不同架构）
- 构建优化的Android App Bundle
- 构建优化的iOS应用
- 代码混淆与调试信息分离

#### 手动构建

##### Android构建
```bash
# 构建APK
flutter build apk --release

# 构建特定架构的APK
flutter build apk --release --target-platform android-arm,android-arm64

# 构建App Bundle (Google Play推荐)
flutter build appbundle --release
```

##### iOS构建
```bash
# 构建iOS应用
flutter build ios --release

# 使用Xcode归档和导出IPA
# 1. 打开Xcode项目
open ios/Runner.xcworkspace
# 2. 在Xcode中选择Product > Archive
# 3. 在归档窗口中导出IPA
```

### 发布渠道

#### Google Play Store
1. 创建签名密钥
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. 配置签名
   - 在`android/key.properties`中配置密钥信息
   - 在`android/app/build.gradle`中配置签名

3. 构建App Bundle
   ```bash
   flutter build appbundle --release
   ```

4. 上传到Google Play Console

#### Apple App Store
1. 在Xcode中配置签名和证书
2. 构建归档文件
3. 使用App Store Connect上传应用
4. 提交审核

## 常见问题与解决方案

### 构建错误
- **问题**: 构建时出现"Execution failed for task ':app:processDebugResources'"
  **解决方案**: 升级Android Gradle插件或降级compileSdkVersion

- **问题**: iOS构建出现"Missing iOS Distribution signing identity"
  **解决方案**: 在Xcode中配置正确的签名证书

### 运行时错误
- **问题**: 启动时出现"MissingPluginException"
  **解决方案**: 运行`flutter clean`然后`flutter pub get`

- **问题**: 云同步失败
  **解决方案**: 检查网络连接和API密钥配置

## 开发进度
**所有计划功能已全部完成！**

- [x] 资产管理模块 - 资产数据模型
- [x] 资产管理模块 - 本地存储（Hive）
- [x] 资产管理模块 - 页面开发
- [x] 资产管理模块 - Provider状态管理
- [x] 资产管理模块 - 编辑/删除功能
- [x] 资产类型管理
- [x] 资产详情页
- [x] 负债管理模块 - 数据模型
- [x] 负债管理模块 - 本地存储（Hive）
- [x] 负债管理模块 - Provider状态管理
- [x] 负债管理模块 - 页面开发
- [x] 负债详情页
- [x] 还款计划自动生成
- [x] 还款计划展示
- [x] 还款标记
- [x] 还款图表
- [x] 还款提醒
- [x] 云存储与同步
- [x] 房贷计算器
- [x] 复利计算器
- [x] 安全认证（指纹/面容识别）
- [x] 多语言支持
- [x] 代码优化与错误修复

## 最近优化与修复
- [x] 修复了本地化文件中缺少的方法实现（hiddenAmountText、hiddenItemsDefault等）
- [x] 修复了不当使用notifyListeners()的问题，改为使用公共方法
- [x] 删除了未使用的变量和导入，提高代码质量
- [x] 修复了null-aware操作符使用不当的问题
- [x] 修复了Widget中不当重写hashCode和equals方法的问题
- [x] 清理了项目中的备份文件
- [x] 优化了构建脚本，支持多平台打包

## 问题与待办事项
- [x] 资产、负债、还款计划等核心数据模型设计（资产模型已完成）
- [x] 本地存储方案选型（已采用Hive，资产模块已实现）
- [x] 云存储方案选型（阿里云）
- [x] UI风格与交互细节设计
- [x] 还款提醒本地推送实现
- [x] 图表库选型与集成
- [x] 计算器功能逻辑实现

## 资产数据模型说明
资产账户（AssetAccount）包含以下字段：
- id：唯一标识
- name：账户名称（如支付宝/微信/储蓄卡）
- type：账户类型（如电子钱包/银行卡/现金等）
- balance：账户余额
- remark：备注（可选）
- createdAt：创建时间
- lastUpdated：最后更新时间

## 资产本地存储说明
- 本项目资产数据采用 Hive 进行本地存储，支持高效的对象存储与跨平台。
- 资产服务（AssetService）实现了资产账户的增删改查（CRUD）操作，便于后续页面调用。

## 资产管理页面说明
- 资产管理页面支持资产账户的列表展示、总资产统计、添加、编辑、删除资产。
- 已集成Provider，实现资产数据的全局响应式管理。
- 后续可扩展资产详情、资产类型管理等功能。

## 资产类型管理说明
- 资产类型管理支持自定义资产类型的增删改，类型数据本地持久化。
- 添加/编辑资产时可选择类型，便于分类管理。

## 负债管理说明
- 支持负债的添加、编辑、删除，分期与非分期负债均可录入。
- 分期负债可填写分期数、每期金额、还款日等信息。
- 支持负债总览与列表展示。
- 负债详情页支持查看、编辑、删除单条负债的详细信息。

## 还款计划说明
- 分期负债添加/编辑时，系统会自动生成每期还款计划。
- 支持还款计划的批量生成、更新与删除。
- 还款计划页面支持按负债查看所有分期计划，并可标记已还。
- 还款图表支持还款进度、月度趋势、总趋势等多种可视化。
- 支持为每期还款设置本地提醒，防止遗忘。

## 云同步说明
- 已集成阿里云服务，支持用户注册、登录、密码重置等功能
- 支持资产、负债、还款计划等数据的云端同步
- 支持数据的上传与下载，实现多设备数据同步
- 支持查看最近同步时间，方便用户了解数据同步状态
- 支持自动备份与恢复，保障数据安全

## 云同步使用方法
1. 在设置页面中点击"云同步"选项
2. 首次使用需要注册账号或登录已有账号
3. 登录后可以选择"上传到云端"或"从云端下载"
4. 上传到云端会将本地所有数据备份到云端
5. 从云端下载会将云端数据恢复到本地（会覆盖本地数据）
6. 同步完成后可以查看最近同步时间

## 房贷计算器说明
- 支持等额本息、等额本金两种方式的房贷月供、总利息、总还款计算。
- 提供详细的还款计划表，展示每期还款明细。

## 复利计算器说明
- 支持输入本金、年利率、年限、复利次数，计算未来价值和总利息。
- 支持定期存入功能，适用于定投场景。
- 提供年度明细表，展示每年累计收益情况。

## 安全认证说明
- 启动App时自动弹出生物识别（指纹/面容ID）认证，认证通过后方可进入主界面。
- 支持在设置页面开启/关闭生物识别功能。
- 支持大部分主流设备的生物识别能力。

## 多语言支持说明
- 支持中文简体、中文繁体、英文、日文、韩文等多种语言
- 根据系统语言自动切换，也可在设置中手动选择
- 所有文本内容均支持国际化，确保全球用户体验一致

## 构建与部署
项目提供了优化的构建脚本`build_optimized.sh`，支持：
- 自动清理项目并获取依赖
- 运行代码分析，检查潜在问题
- 删除未使用的资源文件
- 构建优化的Android APK（支持不同架构）
- 构建优化的Android App Bundle
- 构建优化的iOS应用
- 代码混淆与调试信息分离

## 贡献与开发
欢迎参与开发！如有建议或问题请在此文档下方补充。

## 公共组件说明

我们从各个页面中抽象出了以下公共组件，以提高代码复用性和可维护性：

### 1. DetailHeaderCard 组件

位置：`lib/widgets/detail_header_card.dart`

这个组件用于在详情页面顶部显示余额/金额信息的卡片，支持显示：
- 主要金额和标签
- 次要金额和标签（可选）
- 进度条和百分比（可选）
- 标签标识
- 支持金额隐藏功能

### 2. ConfirmDialog 工具类

位置：`lib/widgets/confirm_dialog.dart`

提供统一的确认对话框功能：
- 删除确认对话框
- 通用确认对话框
- 支持成功/取消回调

### 3. ColorUtils 工具类

位置：`lib/utils/color_utils.dart`

提供颜色处理相关功能：
- 从十六进制代码解析颜色
- 获取与进度相关的颜色
- 根据日期接近程度获取颜色
- 获取颜色的对比色
- 生成浅色/深色背景

### 4. PaymentPlanCard 组件

位置：`lib/widgets/payment_plan_card.dart`

用于显示还款计划列表的卡片组件，支持：
- 显示还款进度统计
- 列出所有还款计划项
- 支持标记已还款/未还款
- 根据还款状态和日期显示不同颜色
- 显示逾期、待还款、已还款状态

### 5. ProgressIndicatorCard 组件

位置：`lib/widgets/progress_indicator_card.dart`

进度指示器卡片组件，用于显示：
- 带颜色的进度条
- 进度百分比文本
- 进度标签
- 自定义颜色和样式
- 适用于各种进度展示场景

### 6. StatusTag 组件

位置：`lib/widgets/status_tag.dart`

状态标签组件，用于显示各种状态信息：
- 多种预设状态：成功、错误、警告、信息、中性
- 支持带图标的标签
- 多种尺寸选项（小、中、大）
- 多种形状选项（圆角矩形、胶囊形）
- 自定义颜色和样式

### 7. CircleNumber 组件

位置：`lib/widgets/circle_number.dart`

圆形数字指示器组件，用于显示序号、步骤等：
- 多种预设状态：成功、错误、当前、待处理
- 支持替换数字为图标（如对勾、叉号等）
- 自定义尺寸、颜色和边框
- 支持激活状态样式

### 8. AmountText 组件

位置：`lib/widgets/amount_text.dart`

金额文本组件，用于统一处理金额的显示、格式化及隐藏功能：
- 支持金额隐藏功能（隐私保护）
- 自动设置正负数颜色
- 支持各种货币格式
- 提供资产、负债、余额等预设样式
- 自定义字体大小和样式

### 9. ComparisonText 组件

位置：`lib/widgets/comparison_text.dart`

数据比较文本组件，用于显示两个数值的对比：
- 支持百分比和绝对值显示
- 自动设置增长/减少颜色
- 支持收益和费用两种模式
- 自定义比较标签（如"较上月"）
- 灵活的格式化选项

### 10. StyledCard 组件

位置：`lib/widgets/styled_card.dart`

样式化卡片组件，提供一致的卡片样式和行为：
- 支持标题、图标和操作按钮
- 多种预设样式：普通、带标题、可点击、强调色
- 自定义边框、圆角和阴影
- 支持点击和长按事件
- 灵活的内容布局选项

### 11. 使用现有的 DetailItem 和 DetailCard 组件

我们更新了详情页面，统一使用已有的 DetailItem 和 DetailCard 组件，替代之前自定义的 _buildDetailItem 函数。

## 如何使用这些组件

详情请参考：
- `lib/screens/asset_detail_screen_modular.dart`
- `lib/screens/liability_detail_screen_modular.dart`
- `lib/widgets/payment_plan_card.dart`（使用新组件的示例）

这些文件展示了如何在实际页面中使用这些公共组件。
