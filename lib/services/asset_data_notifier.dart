import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/services/log_service.dart';
import 'package:wallet/states/asset_data_state.dart';
import 'package:wallet/services/providers.dart';

/// 资产数据的专用Notifier
/// 专注于管理资产账户的数据操作
class AssetDataNotifier extends Notifier<AssetDataState> {
  late final Box<AssetAccount> _assetAccountBox;
  late final LogService _logService;
  
  @override
  AssetDataState build() {
    // 在build方法中获取依赖
    _assetAccountBox = ref.watch(assetBoxProvider);
    _logService = ref.watch(logServiceProvider);
    
    // 初始化时加载所有账户
    try {
      final accounts = _assetAccountBox.values.toList();
      
      _logService.log(
        '加载了${accounts.length}个资产账户',
        level: LogLevel.info,
        source: 'AssetDataNotifier.build',
      );
      
      return AssetDataState(accounts: accounts);
    } catch (e, stack) {
      _logService.log(
        '加载资产账户失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetDataNotifier.build',
      );
      return AssetDataState.initial();
    }
  }
  
  // 重新加载所有账户
  void _loadAccounts() {
    try {
      final accounts = _assetAccountBox.values.toList();
      state = state.copyWith(accounts: accounts);
      
      _logService.log(
        '重新加载了${accounts.length}个资产账户',
        level: LogLevel.info,
        source: 'AssetDataNotifier._loadAccounts',
      );
    } catch (e, stack) {
      _logService.log(
        '重新加载资产账户失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetDataNotifier._loadAccounts',
      );
    }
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
          source: 'AssetDataNotifier.toggleAssetHidden',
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
        source: 'AssetDataNotifier.toggleAssetHidden',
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
        source: 'AssetDataNotifier.addAssetAccount',
      );
    } catch (e, stack) {
      final errorMsg = '添加资产账户失败: ${account.name}';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetDataNotifier.addAssetAccount',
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
        source: 'AssetDataNotifier.updateAssetAccount',
      );
    } catch (e, stack) {
      final errorMsg = '更新资产账户失败: ${account.name}';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetDataNotifier.updateAssetAccount',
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
        source: 'AssetDataNotifier.deleteAssetAccount',
      );
    } catch (e, stack) {
      final errorMsg = '删除资产账户失败: ID=$id';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetDataNotifier.deleteAssetAccount',
      );
      throw Exception(errorMsg);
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
        source: 'AssetDataNotifier.replaceAllAccounts',
      );
    } catch (e, stack) {
      final errorMsg = '替换资产账户失败';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetDataNotifier.replaceAllAccounts',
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
        source: 'AssetDataNotifier.getAssetAccountById',
      );
      return null;
    }
  }
} 