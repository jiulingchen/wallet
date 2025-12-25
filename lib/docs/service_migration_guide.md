# 服务迁移指南：从ChangeNotifier到StateNotifier/Notifier

本文档提供了将钱包应用的服务从`ChangeNotifier`迁移到Riverpod的`StateNotifier`或`Notifier`的详细步骤。这种迁移将带来更好的性能、更强的类型安全性和更易于测试的代码结构。

## 迁移优势

1. **不可变状态**：使用不可变状态模型，通过`copyWith`方法创建新状态，避免意外修改
2. **更精确的状态更新**：只有真正关心特定状态部分的小部件才会重建
3. **更好的类型安全**：状态的结构是明确定义的类型
4. **更易于测试**：状态变更是可预测的，便于编写单元测试
5. **更清晰的依赖关系**：服务之间的依赖关系更明确

## 迁移步骤

### 1. 为服务创建状态类

首先，需要定义一个不可变的状态类来表示服务的全部状态：

```dart
// 示例：lib/states/asset_state.dart
class AssetState {
  final List<AssetAccount> accounts;
  final AssetSortOrder sortOrder;
  final bool showHidden;
  final bool hideAmounts;
  
  const AssetState({
    required this.accounts,
    this.sortOrder = AssetSortOrder.balanceDesc,
    this.showHidden = false,
    this.hideAmounts = false,
  });
  
  // 创建初始空状态
  AssetState.initial() : 
    accounts = const [],
    sortOrder = AssetSortOrder.balanceDesc,
    showHidden = false,
    hideAmounts = false;
  
  // 创建状态的副本并更新指定字段
  AssetState copyWith({
    List<AssetAccount>? accounts,
    AssetSortOrder? sortOrder,
    bool? showHidden,
    bool? hideAmounts,
  }) {
    return AssetState(
      accounts: accounts ?? this.accounts,
      sortOrder: sortOrder ?? this.sortOrder,
      showHidden: showHidden ?? this.showHidden,
      hideAmounts: hideAmounts ?? this.hideAmounts,
    );
  }
  
  // 在状态类中实现计算属性
  List<AssetAccount> get processedAccounts {
    // 处理逻辑...
  }
}
```

### 2. 选择实现方式

Riverpod提供了两种主要的实现方式：

#### 方式一：StateNotifier（较早的API）

```dart
class AssetNotifier extends StateNotifier<AssetState> {
  final Box<AssetAccount> _assetAccountBox;
  final LogService _logService;
  
  AssetNotifier({
    required Box<AssetAccount> assetAccountBox,
    required LogService logService,
  }) : 
    _assetAccountBox = assetAccountBox,
    _logService = logService,
    super(AssetState.initial()) {
    // 初始化
    _loadAccounts();
  }
  
  // 方法实现...
  void toggleShowHidden() {
    state = state.copyWith(showHidden: !state.showHidden);
  }
}
```

#### 方式二：Notifier（Riverpod 2.0+推荐）

```dart
class AssetNotifierV2 extends Notifier<AssetState> {
  late final Box<AssetAccount> _assetAccountBox;
  
  @override
  AssetState build() {
    // 在build方法中获取依赖
    _assetAccountBox = ref.watch(assetBoxProvider);
    
    // 初始化状态
    try {
      final accounts = _assetAccountBox.values.toList();
      return AssetState(accounts: accounts);
    } catch (e) {
      return AssetState.initial();
    }
  }
  
  // 方法实现...
  void toggleShowHidden() {
    state = state.copyWith(showHidden: !state.showHidden);
  }
}
```

### 3. 注册Provider

在`providers.dart`文件中注册新的Provider：

```dart
// Hive盒子提供者
final assetBoxProvider = Provider<Box<AssetAccount>>((ref) {
  return Hive.box<AssetAccount>('asset_accounts');
});

// StateNotifier方式
final assetNotifierProvider = StateNotifierProvider<AssetNotifier, AssetState>((ref) {
  final logService = ref.watch(logServiceProvider);
  final assetBox = ref.watch(assetBoxProvider);
  
  return AssetNotifier(
    assetAccountBox: assetBox,
    logService: logService,
  );
});

// Notifier方式
final assetNotifierV2Provider = NotifierProvider<AssetNotifierV2, AssetState>(() {
  return AssetNotifierV2();
});

// 便捷访问Provider
final processedAccountsProvider = Provider<List<AssetAccount>>((ref) {
  final assetState = ref.watch(assetNotifierProvider);
  return assetState.processedAccounts;
});
```

### 4. 更新UI代码

```dart
class AssetScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 获取Notifier和State
    final assetNotifier = ref.watch(assetNotifierProvider.notifier);
    final assetState = ref.watch(assetNotifierProvider);
    
    // 或者直接获取特定数据
    final accounts = ref.watch(processedAccountsProvider);
    
    return Column(
      children: [
        // UI代码...
        ElevatedButton(
          onPressed: () => assetNotifier.toggleShowHidden(),
          child: Text('切换显示隐藏资产'),
        ),
      ],
    );
  }
}
```

### 5. 渐进式迁移策略

为了平稳过渡，建议采用以下迁移策略：

1. 保留旧的`ChangeNotifier`服务和Provider
2. 创建新的状态类和`StateNotifier`/`Notifier`实现
3. 注册新的Provider
4. 逐个页面地更新UI代码，从使用旧服务切换到新Provider
5. 当所有页面都完成迁移后，删除旧的实现

## 迁移检查清单

对于每个服务的迁移，请检查以下几点：

- [ ] 创建了状态类，包含所有需要的数据
- [ ] 实现了`copyWith`方法
- [ ] 将所有计算属性从服务移到状态类中
- [ ] 创建了`StateNotifier`或`Notifier`实现
- [ ] 注册了相应的Provider
- [ ] 更新了使用该服务的所有UI代码
- [ ] 添加了适当的错误处理和日志记录

## 注意事项

1. **状态不可变性**：确保不直接修改状态对象，而是通过`copyWith`创建新状态
2. **避免状态泄漏**：不要将服务实例暴露给外部，只通过Provider访问
3. **细粒度监听**：尽可能使用更细粒度的Provider（如`processedAccountsProvider`）而不是直接监听整个状态
4. **异步操作**：对于异步操作，确保正确处理加载状态和错误

## 迁移顺序建议

建议按以下顺序逐步迁移服务：

1. `AssetService` → `AssetNotifier`/`AssetNotifierV2`
2. `LiabilityService` → `LiabilityNotifier`
3. 其他辅助服务

每完成一个服务的迁移，都应该测试相关功能，确保没有引入新的问题。 