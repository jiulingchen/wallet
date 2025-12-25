import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/services/asset_data_notifier.dart';
import 'package:wallet/services/asset_display_notifier.dart';
import 'package:wallet/states/asset_data_state.dart';
import 'package:wallet/states/asset_display_state.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/services/liability_providers.dart';

// 资产数据提供者
final assetDataProvider = NotifierProvider<AssetDataNotifier, AssetDataState>(() {
  return AssetDataNotifier();
});

// 资产显示设置提供者
final assetDisplayProvider = NotifierProvider<AssetDisplayNotifier, AssetDisplayState>(() {
  return AssetDisplayNotifier();
});

// ===== 衍生的便捷Providers =====

// 经过处理的资产账户列表
final processedAccountsProvider = Provider<List<AssetAccount>>((ref) {
  final dataState = ref.watch(assetDataProvider);
  final displayState = ref.watch(assetDisplayProvider);
  
  // 先根据显示设置过滤
  final visibleAccounts = dataState.getVisibleAccounts(displayState.showHidden);
  // 再根据排序设置排序
  return dataState.getSortedAccounts(visibleAccounts, displayState.sortOrder);
});

// 总资产
final totalAssetsProvider = Provider<double>((ref) {
  final dataState = ref.watch(assetDataProvider);
  final showHidden = ref.watch(assetDisplayProvider).showHidden;
  
  return dataState.getTotalAssets(showHidden);
});

// 净资产
final netAssetsProvider = Provider<double>((ref) {
  final totalAssets = ref.watch(totalAssetsProvider);
  
  // 使用新的模块化负债提供者 (如果可用)
  try {
    final totalLiabilities = ref.watch(totalLiabilitiesProvider);
    return totalAssets - totalLiabilities;
  } catch (e) {
    // 兼容旧的负债服务
    final totalLiabilities = ref.watch(liabilityServiceProvider).totalLiabilities;
    return totalAssets - totalLiabilities;
  }
});

// 隐藏的资产数量
final hiddenAccountsCountProvider = Provider<int>((ref) {
  return ref.watch(assetDataProvider).hiddenAccountsCount;
});

// 资产分组列表
final assetGroupsProvider = Provider<List<String>>((ref) {
  return ref.watch(assetDataProvider).groups;
});

// 是否隐藏金额
final hideAmountsProvider = Provider<bool>((ref) {
  return ref.watch(assetDisplayProvider).hideAmounts;
});

// 按分组整理的资产账户
final accountsByGroupProvider = Provider<Map<String, List<AssetAccount>>>((ref) {
  final accounts = ref.watch(processedAccountsProvider);
  
  final Map<String, List<AssetAccount>> result = {};
  
  for (var account in accounts) {
    final group = account.group ?? "默认";
    if (!result.containsKey(group)) {
      result[group] = [];
    }
    result[group]!.add(account);
  }
  
  return result;
});

// 每个分组的总金额
final totalByGroupProvider = Provider<Map<String, double>>((ref) {
  final accountsByGroup = ref.watch(accountsByGroupProvider);
  
  final Map<String, double> result = {};
  
  accountsByGroup.forEach((group, accounts) {
    result[group] = accounts.fold(0.0, (sum, account) => sum + account.balance);
  });
  
  return result;
});

// 按总金额排序的分组
final sortedGroupsProvider = Provider<List<String>>((ref) {
  final accountsByGroup = ref.watch(accountsByGroupProvider);
  final totalByGroup = ref.watch(totalByGroupProvider);
  
  final groups = accountsByGroup.keys.toList();
  groups.sort((a, b) => totalByGroup[b]!.compareTo(totalByGroup[a]!));
  
  return groups;
}); 