import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/screens/asset_detail_screen_modular.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/widgets/overview_card.dart';
import 'package:wallet/widgets/empty_state_view.dart';
import 'package:wallet/widgets/collapsible_group_card.dart';
import 'package:wallet/widgets/visibility_toggle.dart';
import 'package:wallet/widgets/financial_item_card.dart';

// 缓存颜色映射以提高性能
const Map<String, Color> _colorMap = {
  'red': Colors.red,
  'green': Colors.green,
  'orange': Colors.orange,
  'purple': Colors.purple,
  'pink': Colors.pink,
  'teal': Colors.teal,
  'brown': Colors.brown,
};

// 创建一个全局的Key，用于访问AssetScreen的状态
final assetScreenKey = GlobalKey<_AssetScreenState>();

class AssetScreen extends ConsumerStatefulWidget {
  // 不使用const构造函数，因为我们需要使用非常量的key
  AssetScreen({Key? key}) : super(key: key ?? assetScreenKey);

  @override
  ConsumerState<AssetScreen> createState() => _AssetScreenState();
}

class _AssetScreenState extends ConsumerState<AssetScreen> {
  // 缓存分组数据以提高性能
  Map<String, List<AssetAccount>> _accountsByGroup = {};
  Map<String, double> _totalByGroup = {};
  List<String> _sortedGroups = [];
  
  // 添加刷新控制器
  final refreshController = GlobalKey<RefreshIndicatorState>();
  
  // 公开刷新方法，供其他组件调用
  void refreshData() {
    print("资产页面刷新方法被调用");
    refreshController.currentState?.show();
  }
  
  @override
  Widget build(BuildContext context) {
    final assetService = ref.watch(assetServiceProvider);
    final assetAccounts = assetService.accounts;
    final showHidden = assetService.showHidden;
    final hiddenCount = assetService.hiddenAccountsCount;
    final hideAmounts = assetService.hideAmounts;
    final l10n = AppLocalizations.of(context);
    
    // 当账户数据变化时重新计算分组数据
    _updateGroupData(assetAccounts, l10n);
    
    return RefreshIndicator(
      key: refreshController,
      onRefresh: () async {
        print("资产页面执行刷新操作");
        // 刷新数据
        return assetService.refreshData();
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
        // 资产概览卡片
          SliverToBoxAdapter(
            child: const AssetOverviewCard(),
          ),
        
        // 资产账户列表标题
        if (hiddenCount > 0)
            SliverToBoxAdapter(
              child: VisibilityToggle.asset(
                showHidden: showHidden,
                hiddenCount: hiddenCount,
                onToggle: () => assetService.toggleShowHidden(),
                l10n: l10n,
              ),
            ),
        
        // 按分组显示的资产账户列表
          assetAccounts.isEmpty
            ? SliverFillRemaining(
                hasScrollBody: false,
                // 使用通用的EmptyStateView组件
                child: EmptyStateView.asset(l10n: l10n),
              )
            : SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final group = _sortedGroups[index];
                    final accounts = _accountsByGroup[group]!;
                    final groupTotal = _totalByGroup[group]!;
                    
                    // 使用通用的CollapsibleGroupCard组件
                    return CollapsibleGroupCard(
                      key: ValueKey('group_$group'),
                      title: group,
                      icon: _getGroupIcon(group),
                      color: _getGroupColor(group),
                      totalAmount: groupTotal,
                  hideAmounts: hideAmounts,
                      itemCount: accounts.length,
                      l10n: l10n,
                      children: accounts.map((account) => _buildAssetItem(account, hideAmounts)).toList(),
                    );
                  },
                  childCount: _sortedGroups.length,
                ),
              ),
          
          // 添加底部填充，确保有足够的滚动空间
          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),
    );
  }
  
  // 构建资产项组件
  Widget _buildAssetItem(AssetAccount account, bool hideAmounts) {
    final Color accountColor = _getAccountColor(account.color);
    
    // 创建不计入总资产的状态标签
    Widget? statusLabel;
    if (!account.includeInAssets) {
      statusLabel = Row(
        children: [
          Icon(
            Icons.visibility_off,
            size: 12,
            color: Colors.grey.shade500,
          ),
          const SizedBox(width: 4),
          Text(
            '不计入总资产',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
                ),
        ),
      ],
      );
    }
    
    // 使用通用的FinancialItemCard组件
    return FinancialItemCard(
      key: ValueKey(account.id),
      icon: _getAccountIcon(account),
      color: accountColor,
      title: account.name,
      description: account.remark,
      amount: account.balance,
      hideAmounts: hideAmounts,
      statusLabel: statusLabel,
      onTap: () => _navigateToDetail(context, account),
      showIcon: false, // 禁用图标显示
    );
  }
  
  // 导航到详情页
  void _navigateToDetail(BuildContext context, AssetAccount account) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AssetDetailScreenModular(assetId: account.id),
      ),
    );
  }
  
  // 更新分组数据
  void _updateGroupData(List<AssetAccount> accounts, AppLocalizations? l10n) {
    // 检查数据是否变化，避免不必要的重建
    if (_accountsByGroup.isNotEmpty && 
        _accountsByGroup.values.fold<int>(0, (sum, list) => sum + list.length) == accounts.length) {
      // 如果账户总数相同，假设数据未变化，跳过更新
      return;
    }
    
    // 按分组分类资产账户
    final Map<String, List<AssetAccount>> accountsByGroup = {};
    for (var account in accounts) {
      final group = account.group ?? (l10n?.defaultGroup ?? "Default");
      if (!accountsByGroup.containsKey(group)) {
        accountsByGroup[group] = [];
      }
      accountsByGroup[group]!.add(account);
    }

    // 计算每个分组的总金额
    final Map<String, double> totalByGroup = {};
    accountsByGroup.forEach((group, accounts) {
      double total = 0;
      for (final account in accounts) {
        total += account.balance;
      }
      totalByGroup[group] = total;
    });

    // 按总金额排序分组（从高到低）
    final sortedGroups = accountsByGroup.keys.toList()
      ..sort((a, b) => totalByGroup[b]!.compareTo(totalByGroup[a]!));
    
    // 更新缓存数据
    _accountsByGroup = accountsByGroup;
    _totalByGroup = totalByGroup;
    _sortedGroups = sortedGroups;
  }
  
  // 根据分组名称获取颜色
  Color _getGroupColor(String groupName) {
    // 根据分组名称的哈希值选择颜色
    final colorIndex = groupName.hashCode % _colorMap.length;
    return _colorMap.values.elementAt(colorIndex);
}

  // 根据分组名称获取图标
  IconData _getGroupIcon(String groupName) {
    final name = groupName.toLowerCase();
    if (name.contains('bank') || name.contains('银行')) {
      return Icons.account_balance;
    } else if (name.contains('cash') || name.contains('现金')) {
      return Icons.money;
    } else if (name.contains('invest') || name.contains('投资')) {
      return Icons.trending_up;
    } else {
      return Icons.account_balance_wallet;
  }
  }
  
  // 获取账户颜色 - 使用缓存映射提高性能
  Color _getAccountColor(String? colorName) {
    if (colorName == null) return Colors.blue;
    return _colorMap[colorName] ?? Colors.blue;
  }
  
  // 根据账户名称和备注获取合适的图标
  IconData _getAccountIcon(AssetAccount account) {
    final name = account.name.toLowerCase();
    final remark = account.remark?.toLowerCase() ?? '';
    
    if (name.contains('银行') || name.contains('储蓄') || remark.contains('银行') || remark.contains('储蓄')) {
      return Icons.account_balance;
    } else if (name.contains('支付宝') || remark.contains('支付宝')) {
      return Icons.payment;
    } else if (name.contains('微信') || remark.contains('微信')) {
      return Icons.chat_bubble_outline;
    } else if (name.contains('现金') || remark.contains('现金')) {
      return Icons.money;
    } else if (name.contains('基金') || remark.contains('基金') || name.contains('投资') || remark.contains('投资')) {
      return Icons.trending_up;
    } else if (name.contains('股票') || remark.contains('股票')) {
      return Icons.show_chart;
    } else {
      return Icons.account_balance_wallet;
    }
  }
}


