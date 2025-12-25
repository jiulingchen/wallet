# 模块化服务架构指南

本文档提供了关于如何使用和扩展我们的模块化服务架构的指南，旨在帮助开发者理解项目中的状态管理方式和最佳实践。

## 模块化架构概述

我们的应用采用了模块化架构，将大型服务拆分为多个专注于单一职责的小型服务。主要包括：

1. **状态类**：不可变的数据模型，负责存储状态
2. **Notifier类**：状态管理器，负责状态变更
3. **提供者**：连接UI和状态的桥梁，包括主提供者和衍生提供者

这种架构带来的优势：

- **更好的关注点分离**：每个模块只负责自己的职责
- **提高代码可维护性**：小型服务更容易理解和测试
- **精确的重建控制**：只有真正依赖变化部分的UI会重建
- **更好的性能**：通过衍生Provider优化数据访问

## 文件结构

```
lib/
├── states/                # 状态类
│   ├── asset_data_state.dart    # 资产数据状态
│   └── asset_display_state.dart # 资产显示设置状态
├── services/              # 服务类
│   ├── asset_data_notifier.dart     # 资产数据Notifier
│   ├── asset_display_notifier.dart  # 资产显示设置Notifier
│   └── asset_providers.dart         # 资产相关提供者
└── screens/               # 使用模块化服务的页面
    ├── asset_screen_modular.dart
    └── asset_detail_screen_modular.dart
```

## 状态类设计

状态类采用不可变设计，包含所有需要的数据和计算属性：

```dart
// 资产数据状态
class AssetDataState {
  final List<AssetAccount> accounts;
  
  const AssetDataState({
    required this.accounts,
  });
  
  // 创建初始空状态
  AssetDataState.initial() : accounts = const [];
  
  // 创建状态的副本并更新指定字段
  AssetDataState copyWith({
    List<AssetAccount>? accounts,
  }) {
    return AssetDataState(
      accounts: accounts ?? this.accounts,
    );
  }
  
  // 计算属性
  List<String> get groups { ... }
  int get hiddenAccountsCount { ... }
}
```

## Notifier类设计

Notifier类负责处理状态变更和副作用：

```dart
class AssetDataNotifier extends Notifier<AssetDataState> {
  @override
  AssetDataState build() {
    // 在build方法中获取依赖
    _assetAccountBox = ref.watch(assetBoxProvider);
    
    // 返回初始状态
    return AssetDataState(...);
  }
  
  // 提供修改状态的方法
  Future<void> addAssetAccount(AssetAccount account) async {
    // 处理副作用（如保存到数据库）
    await _assetAccountBox.put(account.id, account);
    
    // 更新状态
    state = state.copyWith(accounts: [...state.accounts, account]);
  }
}
```

## 提供者设计

我们有三种类型的提供者：

1. **主Notifier提供者**：提供Notifier实例和状态
   ```dart
   final assetDataProvider = NotifierProvider<AssetDataNotifier, AssetDataState>(() {
     return AssetDataNotifier();
   });
   ```

2. **衍生提供者**：提供计算后的数据，可能组合多个提供者
   ```dart
   final processedAccountsProvider = Provider<List<AssetAccount>>((ref) {
     final dataState = ref.watch(assetDataProvider);
     final displayState = ref.watch(assetDisplayProvider);
     
     // 组合多个状态计算结果
     return ...
   });
   ```

3. **便捷访问提供者**：提供特定的状态片段
   ```dart
   final hideAmountsProvider = Provider<bool>((ref) {
     return ref.watch(assetDisplayProvider).hideAmounts;
   });
   ```

## 在UI中使用

使用ConsumerWidget或ConsumerStatefulWidget连接UI和提供者：

```dart
class AssetScreenModular extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 使用衍生提供者获取数据
    final assetAccounts = ref.watch(processedAccountsProvider);
    final totalAssets = ref.watch(totalAssetsProvider);
    
    // 获取Notifier以调用方法
    final displayNotifier = ref.watch(assetDisplayProvider.notifier);
    
    return Column(
      children: [
        // UI代码...
        ElevatedButton(
          onPressed: () => displayNotifier.toggleShowHidden(),
          child: Text('切换显示隐藏资产'),
        ),
      ],
    );
  }
}
```

## 扩展指南

要添加新的模块化服务，请遵循以下步骤：

1. **创建状态类**：定义不可变状态和计算属性
2. **创建Notifier类**：实现状态管理逻辑
3. **注册提供者**：在providers文件中添加提供者
4. **创建衍生提供者**：为常用操作提供便捷访问
5. **更新UI**：使用新提供者替换旧服务

## 性能考虑

- **选择性Watch**：只观察真正需要的状态片段
- **使用select**：可以进一步限制重建范围
  ```dart
  // 只在hideAmounts改变时重建
  final hideAmounts = ref.watch(
    assetDisplayProvider.select((state) => state.hideAmounts)
  );
  ```
- **避免过度分割**：不要创建太多微小的状态类，以免增加管理复杂度

## 测试策略

模块化架构易于测试：

- **状态类测试**：测试计算属性和copyWith方法
- **Notifier测试**：使用TestProvider测试状态变更逻辑
- **UI测试**：使用ProviderScope.overrideWithValue提供模拟状态

## 最佳实践

1. **保持状态简单**：状态应该只包含必要的数据
2. **避免状态重复**：状态之间不应有重复的数据
3. **清晰的职责划分**：每个Notifier只负责一个方面
4. **使用衍生提供者**：预先计算常用数据
5. **文档化提供者**：清晰说明每个提供者的用途 