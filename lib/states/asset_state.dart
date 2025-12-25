import 'package:wallet/models/asset_account.dart';

// 资产排序枚举
enum AssetSortOrder {
  balanceAsc, // 按余额升序
  balanceDesc, // 按余额降序
}

// 不可变的资产状态类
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
  
  // 获取处理过的账户列表（根据排序和隐藏设置）
  List<AssetAccount> get processedAccounts {
    var result = accounts;
    
    // 根据是否显示隐藏资产进行过滤
    if (!showHidden) {
      result = result.where((account) => !account.isHidden).toList();
    }
    
    // 根据排序方式进行排序
    final sortedResult = List<AssetAccount>.from(result);
    switch (sortOrder) {
      case AssetSortOrder.balanceAsc:
        sortedResult.sort((a, b) => a.balance.compareTo(b.balance));
        break;
      case AssetSortOrder.balanceDesc:
        sortedResult.sort((a, b) => b.balance.compareTo(a.balance));
        break;
    }
    
    return sortedResult;
  }
  
  // 获取隐藏的资产数量
  int get hiddenAccountsCount => 
      accounts.where((account) => account.isHidden).length;

  // 获取总资产（根据是否显示隐藏资产和是否计入资产）
  double get totalAssets => accounts
      .where((account) => ((showHidden || !account.isHidden) && account.includeInAssets))
      .fold(0, (sum, account) => sum + account.balance);
  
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
} 