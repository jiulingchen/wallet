# Provider到Riverpod迁移进度

本文档记录了从旧的Provider系统迁移到新的Riverpod架构的进度和计划。

## 已完成的迁移

以下页面已经完成了从Provider到Riverpod的迁移：

- [x] AssetDetailScreen → AssetDetailScreenModular
- [x] LiabilityDetailScreen → LiabilityDetailScreenModular
- [x] AssetScreen → AssetScreenRiverpod
- [x] CompoundInterestCalculatorScreen（直接更新）
- [x] MortgageCalculatorScreen（直接更新）
- [x] CloudSyncScreen（直接更新）
- [x] EditLiabilityScreen（直接更新）

## 待完成的迁移

以下页面仍需迁移到Riverpod架构：

- [ ] LiabilityScreen → LiabilityScreenRiverpod
- [ ] PaymentPlanScreen → PaymentPlanScreenRiverpod
- [ ] OverviewScreen → OverviewScreenRiverpod

## 迁移策略

我们采用了以下策略来实现平滑迁移：

1. **双轨制**：保留旧的Provider服务，同时引入新的Riverpod服务，确保迁移期间应用可以正常运行
2. **页面级迁移**：针对每个页面创建新的基于Riverpod的版本，通过导航工具类控制是否使用新页面
3. **功能等价**：确保迁移后的页面功能与原页面完全一致
4. **渐进淘汰**：完成所有页面迁移后，逐步移除旧的Provider服务

## 常见迁移模式

### 从Provider.of到ref.watch/read

```dart
// 旧代码
final assetService = Provider.of<AssetService>(context);
final hideAmounts = assetService.hideAmounts;

// 新代码
final assetService = ref.watch(assetServiceProvider);
final hideAmounts = ref.watch(hideAmountsProvider);
```

### 从StatefulWidget/StatelessWidget到ConsumerWidget

```dart
// 旧代码
class MyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // ...
  }
}

// 新代码
class MyScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ...
  }
}
```

### 使用select优化重建

```dart
// 普通用法（整个状态变化时重建）
final state = ref.watch(myStateProvider);
final value = state.someValue;

// 优化用法（只在特定值变化时重建）
final value = ref.watch(myStateProvider.select((state) => state.someValue));
```

## 高级Riverpod功能应用

- **AsyncValue**：用于处理异步操作的状态
- **family修饰符**：处理参数化的提供者
- **Provider组合**：通过多个提供者组合创建更复杂的状态
- **自动释放**：Riverpod会自动处理提供者的释放
- **代码生成**：使用@riverpod注解简化提供者的创建

## 后续工作

1. 完成剩余页面的迁移
2. 创建全面的测试，验证迁移后的功能
3. 移除对旧Provider服务的依赖
4. 重构现有代码，利用Riverpod的更多高级功能
5. 更新应用文档，反映新的架构 