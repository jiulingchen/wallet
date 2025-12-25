import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/screens/asset_screen.dart';
import 'package:wallet/screens/liability_screen.dart';
import 'package:wallet/screens/payment_plan_screen.dart';
import 'package:wallet/screens/settings_screen.dart';
import 'package:wallet/screens/edit_asset_screen.dart';
import 'package:wallet/screens/edit_liability_screen.dart';
import 'package:wallet/screens/payment_chart_screen.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/services/asset_service.dart';
import 'package:wallet/services/liability_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  
  // 使用页面列表以提高性能
  static final List<Widget> _pages = [
    AssetScreen(),
    LiabilityScreen(),
    PaymentPlanScreen(),
    PaymentChartScreen(),
    SettingsScreen(),
  ];
  
  @override
  void initState() {
    super.initState();
    
    // 记录认证成功，已经到达了主屏幕
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appLifecycleService = ref.read(appLifecycleServiceProvider);
      appLifecycleService.recordAuthTime();
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    
    // 获取本地化标题
    final titles = [
      l10n?.assets ?? '资产',
      l10n?.liabilities ?? '负债',
      l10n?.paymentPlans ?? '还款计划',
      l10n?.charts ?? '图表',
      l10n?.settings ?? '设置',
    ];
    
    // 获取本地化导航目标
    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: const Icon(Icons.account_balance_wallet),
        label: l10n?.assets ?? '资产',
      ),
      NavigationDestination(
        icon: const Icon(Icons.credit_card_outlined),
        selectedIcon: const Icon(Icons.credit_card),
        label: l10n?.liabilities ?? '负债',
      ),
      NavigationDestination(
        icon: const Icon(Icons.calendar_today_outlined),
        selectedIcon: const Icon(Icons.calendar_today),
        label: l10n?.paymentPlans ?? '还款',
      ),
      NavigationDestination(
        icon: const Icon(Icons.bar_chart_outlined),
        selectedIcon: const Icon(Icons.bar_chart),
        label: l10n?.charts ?? '图表',
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings),
        label: l10n?.settings ?? '设置',
      ),
    ];
    
    // 使用IndexedStack保持页面状态，避免重新构建
    return Scaffold(
      appBar: _currentIndex == 2 ? null : AppBar(
        title: Text(titles[_currentIndex]),
        centerTitle: true, // 设置标题居中
        actions: _buildActionButtons(_currentIndex, l10n),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedIndex: _currentIndex,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: destinations,
      ),
      floatingActionButton: _shouldShowFloatingButton(_currentIndex)
          ? FloatingActionButton(
              onPressed: () => _handleFloatingActionPress(_currentIndex),
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              elevation: 3,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
  
  List<Widget>? _buildActionButtons(int index, AppLocalizations? l10n) {
    // 根据当前页面返回不同的操作按钮
    switch (index) {
      case 0: // 资产页面
        final assetService = ref.watch(assetServiceProvider);
        
        return [
          // 排序按钮
          IconButton(
            icon: const Icon(Icons.swap_vert),
            tooltip: l10n?.sortByBalanceAsc ?? '排序',
            onPressed: () {
              // 直接切换排序方向
              assetService.toggleSortDirection();
              
              // 显示提示
              final sortOrder = assetService.sortOrder;
              final message = sortOrder == AssetSortOrder.balanceAsc 
                  ? (l10n?.sortByBalanceAsc ?? '按余额从低到高排序')
                  : (l10n?.sortByBalanceDesc ?? '按余额从高到低排序');
              
              _showToast(message);
            },
          ),
          // 隐藏/显示资产金额按钮
          IconButton(
            icon: Icon(
              assetService.hideAmounts ? Icons.visibility_off : Icons.visibility,
            ),
            tooltip: assetService.hideAmounts 
                ? (l10n?.showAmounts ?? '显示金额') 
                : (l10n?.hideAmounts ?? '隐藏金额'),
            onPressed: () {
              assetService.toggleHideAmounts();
              
              // 显示提示
              final message = assetService.hideAmounts 
                  ? (l10n?.amountsHidden ?? '已隐藏资产金额')
                  : (l10n?.amountsShown ?? '已显示资产金额');
              
              _showToast(message);
            },
          ),
        ];
      
      case 1: // 负债页面
        final liabilityService = ref.watch(liabilityServiceProvider);
        
        return [
          // 排序按钮
          IconButton(
            icon: const Icon(Icons.swap_vert),
            tooltip: l10n?.sortByBalanceAsc ?? '排序',
            onPressed: () {
              // 直接切换排序方向
              liabilityService.toggleSortDirection();
              
              // 显示提示
              final sortOrder = liabilityService.sortOrder;
              final message = sortOrder == LiabilitySortOrder.balanceAsc 
                  ? (l10n?.sortByBalanceAsc ?? '按余额从低到高排序')
                  : (l10n?.sortByBalanceDesc ?? '按余额从高到低排序');
              
              _showToast(message);
            },
          ),
          // 隐藏/显示负债金额按钮
          IconButton(
            icon: Icon(
              liabilityService.hideAmounts ? Icons.visibility_off : Icons.visibility,
            ),
            tooltip: liabilityService.hideAmounts 
                ? (l10n?.showAmounts ?? '显示金额')
                : (l10n?.hideAmounts ?? '隐藏金额'),
            onPressed: () {
              liabilityService.toggleHideAmounts();
              
              // 显示提示
              final message = liabilityService.hideAmounts 
                  ? (l10n?.amountsHidden ?? '已隐藏负债金额')
                  : (l10n?.amountsShown ?? '已显示负债金额');
              
              _showToast(message);
            },
          ),
        ];
      default:
        return null;
    }
  }
  
  // 使用内联函数提高性能
  bool _shouldShowFloatingButton(int index) => index == 0 || index == 1;
  
  void _handleFloatingActionPress(int index) {
    switch (index) {
      case 0: // 资产页面
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const EditAssetScreen()),
        );
        break;
      case 1: // 负债页面
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const EditLiabilityScreen()),
        );
        break;
    }
  }
  
  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 1),
        margin: const EdgeInsets.all(10),
      ),
    );
  }
}

