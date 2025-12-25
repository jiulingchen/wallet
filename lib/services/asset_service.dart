import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/services/liability_service.dart';
import 'package:wallet/services/log_service.dart';

// 简化排序枚举，只保留余额排序
enum AssetSortOrder {
  balanceAsc, // 按余额升序
  balanceDesc, // 按余额降序
}

class AssetService extends ChangeNotifier {
  final Box<AssetAccount> _assetAccountBox = Hive.box<AssetAccount>('asset_accounts');
  final LogService _logService = LogService();
  
  // 排序方式，默认按余额降序
  AssetSortOrder _sortOrder = AssetSortOrder.balanceDesc;
  
  // 是否显示隐藏资产
  bool _showHidden = false;
  
  // 是否隐藏资产金额
  bool _hideAmounts = false;
  
  // 获取当前排序方式
  AssetSortOrder get sortOrder => _sortOrder;
  
  // 获取是否显示隐藏资产
  bool get showHidden => _showHidden;
  
  // 获取是否隐藏资产金额
  bool get hideAmounts => _hideAmounts;

  // 获取所有资产账户（根据排序和隐藏设置）
  List<AssetAccount> get accounts {
    try {
      var result = _assetAccountBox.values.toList();
      
      // 根据是否显示隐藏资产进行过滤
      if (!_showHidden) {
        result = result.where((account) => !account.isHidden).toList();
      }
      
      // 根据排序方式进行排序
      switch (_sortOrder) {
        case AssetSortOrder.balanceAsc:
          result.sort((a, b) => a.balance.compareTo(b.balance));
          break;
        case AssetSortOrder.balanceDesc:
          result.sort((a, b) => b.balance.compareTo(a.balance));
          break;
      }
      
      return result;
    } catch (e, stack) {
      _logService.log(
        '获取资产账户列表失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.accounts',
      );
      return [];
    }
  }
  
  // 获取所有资产（包括隐藏的）
  List<AssetAccount> get allAccounts {
    try {
      return _assetAccountBox.values.toList();
    } catch (e, stack) {
      _logService.log(
        '获取所有资产账户失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.allAccounts',
      );
      return [];
    }
  }
  
  // 获取隐藏的资产数量
  int get hiddenAccountsCount {
    try {
      return _assetAccountBox.values.where((account) => account.isHidden).length;
    } catch (e, stack) {
      _logService.log(
        '获取隐藏资产数量失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.hiddenAccountsCount',
      );
      return 0;
    }
  }

  // 获取总资产（根据是否显示隐藏资产和是否计入资产）
  double get totalAssets {
    try {
      return _assetAccountBox.values
          .where((account) => ((_showHidden || !account.isHidden) && account.includeInAssets))
          .fold(0, (sum, account) => sum + account.balance);
    } catch (e, stack) {
      _logService.log(
        '计算总资产失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.totalAssets',
      );
      return 0;
    }
  }
  
  // 获取净资产（总资产减去总负债）
  double getNetAssets(LiabilityService liabilityService) {
    try {
      return totalAssets - liabilityService.totalLiabilities;
    } catch (e, stack) {
      _logService.log(
        '计算净资产失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.getNetAssets',
      );
      return 0;
    }
  }
  
  // 设置排序方式
  void setSortOrder(AssetSortOrder sortOrder) {
    _sortOrder = sortOrder;
    notifyListeners();
  }
  
  // 切换排序方向（升序/降序）
  void toggleSortDirection() {
    if (_sortOrder == AssetSortOrder.balanceAsc) {
      _sortOrder = AssetSortOrder.balanceDesc;
    } else {
      _sortOrder = AssetSortOrder.balanceAsc;
    }
    notifyListeners();
  }
  
  // 切换是否显示隐藏资产
  void toggleShowHidden() {
    _showHidden = !_showHidden;
    notifyListeners();
  }
  
  // 切换是否隐藏资产金额
  void toggleHideAmounts() {
    _hideAmounts = !_hideAmounts;
    notifyListeners();
  }
  
  // 切换资产的隐藏状态
  Future<void> toggleAssetHidden(String id) async {
    try {
      final account = _assetAccountBox.get(id);
      if (account != null) {
        account.toggleHidden();
        await _assetAccountBox.put(id, account);
        notifyListeners();
        _logService.log(
          '切换资产隐藏状态: ${account.name} (${account.isHidden ? '已隐藏' : '已显示'})',
          level: LogLevel.info,
          source: 'AssetService.toggleAssetHidden',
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
        source: 'AssetService.toggleAssetHidden',
      );
      rethrow;
    }
  }

  // 添加资产账户
  Future<void> addAssetAccount(AssetAccount account) async {
    try {
      await _assetAccountBox.put(account.id, account);
      notifyListeners();
      _logService.log(
        '添加资产账户: ${account.name} (${account.balance})',
        level: LogLevel.info,
        source: 'AssetService.addAssetAccount',
      );
    } catch (e, stack) {
      final errorMsg = '添加资产账户失败: ${account.name}';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.addAssetAccount',
      );
      throw Exception(errorMsg);
    }
  }

  // 更新资产账户
  Future<void> updateAssetAccount(AssetAccount account) async {
    try {
      await _assetAccountBox.put(account.id, account);
      notifyListeners();
      _logService.log(
        '更新资产账户: ${account.name} (${account.balance})',
        level: LogLevel.info,
        source: 'AssetService.updateAssetAccount',
      );
    } catch (e, stack) {
      final errorMsg = '更新资产账户失败: ${account.name}';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.updateAssetAccount',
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
      notifyListeners();
      _logService.log(
        '删除资产账户: ${account.name}',
        level: LogLevel.info,
        source: 'AssetService.deleteAssetAccount',
      );
    } catch (e, stack) {
      final errorMsg = '删除资产账户失败: ID=$id';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.deleteAssetAccount',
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
        source: 'AssetService.getAssetAccountById',
      );
      return null;
    }
  }
  
  // 获取所有分组
  List<String> get groups {
    try {
      final groupSet = <String>{};
      for (var account in _assetAccountBox.values) {
        if (account.group != null && account.group!.isNotEmpty) {
          groupSet.add(account.group!);
        }
      }
      final result = groupSet.toList();
      result.sort();
      return result;
    } catch (e, stack) {
      _logService.log(
        '获取资产分组失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.groups',
      );
      return [];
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
      
      notifyListeners();
      _logService.log(
        '已同步${newAccounts.length}个资产账户',
        level: LogLevel.info,
        source: 'AssetService.replaceAllAccounts',
      );
    } catch (e, stack) {
      final errorMsg = '替换资产账户失败';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.replaceAllAccounts',
      );
      throw Exception(errorMsg);
    }
  }

  // 刷新数据
  Future<void> refreshData() async {
    // 重新从数据库加载数据
    try {
      // 触发重新加载
      notifyListeners();
      
      // 记录日志
      _logService.log(
        '刷新资产数据',
        level: LogLevel.info,
        source: 'AssetService.refreshData',
      );
      
      return Future.delayed(const Duration(milliseconds: 500)); // 添加短暂延迟，让刷新指示器有时间显示
    } catch (e, stack) {
      _logService.log(
        '刷新资产数据失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'AssetService.refreshData',
      );
      rethrow;
    }
  }
} 