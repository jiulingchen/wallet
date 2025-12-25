import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/services/log_service.dart';
import 'package:wallet/states/asset_state.dart';
import 'package:wallet/services/providers.dart';

/// 最新的Riverpod Notifier模式，比StateNotifier更简洁
class AssetNotifierV2 extends Notifier<AssetState> {
  late final Box<AssetAccount> _assetAccountBox;
  late final LogService _logService;
  
  @override
  AssetState build() {
    // 在build方法中获取依赖
    _assetAccountBox = ref.watch(assetBoxProvider);
    _logService = ref.watch(logServiceProvider);
    
    // 初始化时加载所有账户
    try {
      final accounts = _assetAccountBox.values.toList();
      
      _logService.log(
        '加载了${accounts.length}个资产账户',
        level: LogLevel.info,
        source: 'AssetNotifierV2.build',
      );
      
      return AssetState(accounts: accounts);
    } catch (e, stack) {
      _logService.log(
        '加载资产账户失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetNotifierV2.build',
      );
      return AssetState.initial();
    }
  }
  
  // 加载所有账户到状态
  void _loadAccounts() {
    try {
      final accounts = _assetAccountBox.values.toList();
      state = state.copyWith(accounts: accounts);
      
      _logService.log(
        '重新加载了${accounts.length}个资产账户',
        level: LogLevel.info,
        source: 'AssetNotifierV2._loadAccounts',
      );
    } catch (e, stack) {
      _logService.log(
        '重新加载资产账户失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetNotifierV2._loadAccounts',
      );
    }
  }
  
  // 设置排序方式
  void setSortOrder(AssetSortOrder sortOrder) {
    state = state.copyWith(sortOrder: sortOrder);
  }
  
  // 切换排序方向（升序/降序）
  void toggleSortDirection() {
    final newSortOrder = state.sortOrder == AssetSortOrder.balanceAsc
        ? AssetSortOrder.balanceDesc
        : AssetSortOrder.balanceAsc;
    state = state.copyWith(sortOrder: newSortOrder);
  }
  
  // 切换是否显示隐藏资产
  void toggleShowHidden() {
    state = state.copyWith(showHidden: !state.showHidden);
  }
  
  // 切换是否隐藏资产金额
  void toggleHideAmounts() {
    state = state.copyWith(hideAmounts: !state.hideAmounts);
  }
  
  // 切换资产的隐藏状态
  Future<void> toggleAssetHidden(String id) async {
    try {
      final account = _assetAccountBox.get(id);
      if (account != null) {
        account.toggleHidden();
        await _assetAccountBox.put(id, account);
        
        // 更新状态中的账户列表
        _loadAccounts();
        
        _logService.log(
          '切换资产隐藏状态: ${account.name} (${account.isHidden ? '已隐藏' : '已显示'})',
          level: LogLevel.info,
          source: 'AssetNotifierV2.toggleAssetHidden',
        );
      } else {
        throw Exception('找不到ID为 $id 的资产账户');
      }
    } catch (e, stack) {
      _logService.log(
        '切换资产隐藏状态失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetNotifierV2.toggleAssetHidden',
      );
      rethrow;
    }
  }

  // 添加资产账户
  Future<void> addAssetAccount(AssetAccount account) async {
    try {
      await _assetAccountBox.put(account.id, account);
      
      // 更新状态中的账户列表
      _loadAccounts();
      
      _logService.log(
        '添加资产账户: ${account.name} (${account.balance})',
        level: LogLevel.info,
        source: 'AssetNotifierV2.addAssetAccount',
      );
    } catch (e, stack) {
      final errorMsg = '添加资产账户失败: ${account.name}';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetNotifierV2.addAssetAccount',
      );
      throw Exception(errorMsg);
    }
  }

  // 更新资产账户
  Future<void> updateAssetAccount(AssetAccount account) async {
    try {
      await _assetAccountBox.put(account.id, account);
      
      // 更新状态中的账户列表
      _loadAccounts();
      
      _logService.log(
        '更新资产账户: ${account.name} (${account.balance})',
        level: LogLevel.info,
        source: 'AssetNotifierV2.updateAssetAccount',
      );
    } catch (e, stack) {
      final errorMsg = '更新资产账户失败: ${account.name}';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetNotifierV2.updateAssetAccount',
      );
      throw Exception(errorMsg);
    }
  }

  // 删除资产账户
  Future<void> deleteAssetAccount(String id) async {
    try {
      final account = _assetAccountBox.get(id);
      if (account == null) {
        throw Exception('找不到ID为 $id 的资产账户');
      }
      
      await _assetAccountBox.delete(id);
      
      // 更新状态中的账户列表
      _loadAccounts();
      
      _logService.log(
        '删除资产账户: ${account.name}',
        level: LogLevel.info,
        source: 'AssetNotifierV2.deleteAssetAccount',
      );
    } catch (e, stack) {
      final errorMsg = '删除资产账户失败: ID=$id';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetNotifierV2.deleteAssetAccount',
      );
      throw Exception(errorMsg);
    }
  }

  // 根据ID获取资产账户
  AssetAccount? getAssetAccountById(String id) {
    try {
      return _assetAccountBox.get(id);
    } catch (e, stack) {
      _logService.log(
        '获取资产账户失败: ID=$id',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetNotifierV2.getAssetAccountById',
      );
      return null;
    }
  }

  // 替换所有资产账户（用于云同步）
  Future<void> replaceAllAccounts(List<AssetAccount> newAccounts) async {
    try {
      // 清空当前账户
      await _assetAccountBox.clear();
      
      // 添加新账户
      for (var account in newAccounts) {
        await _assetAccountBox.put(account.id, account);
      }
      
      // 更新状态中的账户列表
      _loadAccounts();
      
      _logService.log(
        '已同步${newAccounts.length}个资产账户',
        level: LogLevel.info,
        source: 'AssetNotifierV2.replaceAllAccounts',
      );
    } catch (e, stack) {
      final errorMsg = '替换资产账户失败';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetNotifierV2.replaceAllAccounts',
      );
      throw Exception(errorMsg);
    }
  }
  
  // 计算净资产（总资产减去总负债）
  double getNetAssets(double totalLiabilities) {
    try {
      return state.totalAssets - totalLiabilities;
    } catch (e, stack) {
      _logService.log(
        '计算净资产失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetNotifierV2.getNetAssets',
      );
      return 0;
    }
  }
} 