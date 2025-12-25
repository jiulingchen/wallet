# 负债服务迁移计划

本文档提供了将原有的基于ChangeNotifier的LiabilityService迁移到新的模块化架构的计划。新架构将提供更好的性能、类型安全和状态管理。

## 迁移步骤概述

1. 创建模块化状态类和Notifier
2. 注册必要的Providers
3. 更新UI代码以使用新的Providers
4. 测试确保功能正常
5. 移除旧的LiabilityService

## 已完成工作

- [x] 创建LiabilityDataState和LiabilityDisplayState状态类
- [x] 实现LiabilityDataNotifier和LiabilityDisplayNotifier
- [x] 注册Hive Box提供者
- [x] 创建主要Provider和衍生Provider
- [x] 更新资产服务的净资产Provider以兼容新旧负债服务

## 待完成工作

- [ ] 更新负债详情页面以使用新的Provider
- [ ] 更新还款计划页面以使用新的Provider
- [ ] 更新总览页面中的负债数据展示
- [ ] 进行全面测试
- [ ] 移除旧的LiabilityService依赖

## 状态类设计

我们将负债服务拆分为两个主要部分：

1. **数据状态**：包含负债和还款计划的数据
2. **显示状态**：包含UI相关的设置，如排序方式和金额显示设置

### LiabilityDataState

```dart
class LiabilityDataState {
  final List<Liability> liabilities;
  final List<PaymentPlan> paymentPlans;
  
  // 包含获取总负债、已还款总额等计算属性
  double get totalLiabilities => ...
  double get totalPaid => ...
  
  // 获取特定负债的还款计划等方法
  List<PaymentPlan> getPaymentPlansByLiabilityId(String id) => ...
}
```

### LiabilityDisplayState

```dart
class LiabilityDisplayState {
  final LiabilitySortOrder sortOrder;
  final bool hideAmounts;
  
  // 方便状态更新的方法
  LiabilityDisplayState copyWith(...) => ...
}
```

## Provider设计

我们创建了两类Provider：

1. **主Provider**：直接提供Notifier和状态
   ```dart
   final liabilityDataProvider = NotifierProvider<LiabilityDataNotifier, LiabilityDataState>(...);
   final liabilityDisplayProvider = NotifierProvider<LiabilityDisplayNotifier, LiabilityDisplayState>(...);
   ```

2. **衍生Provider**：提供便捷访问和计算结果
   ```dart
   final sortedLiabilitiesProvider = Provider<List<Liability>>(...);
   final totalLiabilitiesProvider = Provider<double>(...);
   final paymentPlansByMonthProvider = Provider<Map<String, List<PaymentPlan>>>(...);
   ```

## 迁移UI代码示例

### 从旧版本:

```dart
class LiabilityScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final liabilityService = Provider.of<LiabilityService>(context);
    final liabilities = liabilityService.liabilities;
    final totalLiabilities = liabilityService.totalLiabilities;
    
    // 使用数据构建UI...
  }
}
```

### 迁移到新版本:

```dart
class LiabilityScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilities = ref.watch(sortedLiabilitiesProvider);
    final totalLiabilities = ref.watch(totalLiabilitiesProvider);
    final hideAmounts = ref.watch(hideLiabilityAmountsProvider);
    
    // 使用数据构建UI...
    
    // 获取Notifier以调用方法
    final liabilityDataNotifier = ref.watch(liabilityDataProvider.notifier);
    
    // 例如删除负债
    onDelete: () => liabilityDataNotifier.deleteLiability(id);
  }
}
```

## 渐进式迁移策略

为了确保平稳过渡，我们可以采用渐进式迁移策略：

1. 先迁移单个屏幕（如负债详情页）
2. 同时保留旧的LiabilityService和新的Provider
3. 验证新实现正常工作后，继续迁移其他页面
4. 完全迁移后移除旧的LiabilityService

## 测试计划

1. 单元测试：测试状态类和Notifier的独立功能
2. 集成测试：确保Provider正确连接和响应
3. UI测试：验证UI正确显示数据和响应用户操作

## 注意事项

- 确保所有页面都从旧服务迁移到新Provider
- 检查任何可能的引用旧服务的地方，包括对话框和弹出菜单
- 更新任何使用旧服务的其他服务（如导出/导入服务） 