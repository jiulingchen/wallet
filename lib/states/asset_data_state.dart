import 'package:wallet/models/asset_account.dart';

/// 资产数据状态
/// 专注于存储资产账户数据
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
  
  // 获取所有分组
  List<String> get groups {
    final groupSet = <String>{};
    for (var account in accounts) {
      if (account.group != null && account.group!.isNotEmpty) {
        groupSet.add(account.group!);
      }
    }
    final result = groupSet.toList();
    result.sort();
    return result;
  }
  
  // 获取隐藏的资产数量
  int get hiddenAccountsCount => 
      accounts.where((account) => account.isHidden).length;
  
  // 获取可见账户
  List<AssetAccount> getVisibleAccounts(bool showHidden) {
    if (showHidden) {
      return accounts;
    } else {
      return accounts.where((account) => !account.isHidden).toList();
    }
  }
  
  // 获取排序后的账户
  List<AssetAccount> getSortedAccounts(
    List<AssetAccount> accounts, 
    AssetSortOrder sortOrder
  ) {
    final sortedAccounts = List<AssetAccount>.from(accounts);
    
    switch (sortOrder) {
      case AssetSortOrder.balanceAsc:
        sortedAccounts.sort((a, b) => a.balance.compareTo(b.balance));
        break;
      case AssetSortOrder.balanceDesc:
        sortedAccounts.sort((a, b) => b.balance.compareTo(a.balance));
        break;
    }
    
    return sortedAccounts;
  }
  
  // 获取总资产
  double getTotalAssets(bool showHidden) {
    return accounts
      .where((account) => ((showHidden || !account.isHidden) && account.includeInAssets))
      .fold(0, (sum, account) => sum + account.balance);
  }
}

/// 资产排序枚举
enum AssetSortOrder {
  balanceAsc, // 按余额升序
  balanceDesc, // 按余额降序
} 