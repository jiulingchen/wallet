import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/base_cloud_service.dart';
import 'package:flutter/widgets.dart';

/// iCloud同步服务 - 仅在iOS设备上可用
class ICloudService extends BaseCloudService {
  // 存储密钥
  static const String _lastSyncTimeKey = 'icloud_last_sync_time';
  static const String _userInfoKey = 'icloud_user_info';
  static const String _isLoggedInKey = 'icloud_is_logged_in';
  static const String _credentialsKey = 'icloud_credentials';
  
  // 获取本地化资源
  AppLocalizations? _l10n;
  
  // 设置上下文以获取本地化资源
  void setContext(BuildContext context) {
    _l10n = AppLocalizations.of(context);
  }
  
  @override
  String get lastSyncTimeKey => _lastSyncTimeKey;
  
  @override
  String get userInfoKey => _userInfoKey;
  
  @override
  String get isLoggedInKey => _isLoggedInKey;
  
  @override
  String get credentialsKey => _credentialsKey;
  
  @override
  String get serviceName => 'iCloud';
  
  @override
  String get serviceIcon => 'apple';
  
  @override
  Future<bool> loadAuthState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setLoggedIn(prefs.getBool(_isLoggedInKey) ?? false);
      
      // 从安全存储读取凭证
      final credentials = await getCredentials();
      if (credentials != null && kDebugMode) {
        print('已加载iCloud凭证');
      }
      
      // 加载数据
      await loadStoredData(prefs);
      
      // 验证iCloud可用性
      return isLoggedIn ? await _checkICloudAvailability() : false;
    } catch (e) {
      if (kDebugMode) {
        print('${_l10n?.loadingCredentialsFailed ?? 'Failed to load iCloud authentication status'}: $e');
      }
      return false;
    }
  }
  
  /// 检查iCloud可用性
  Future<bool> _checkICloudAvailability() async {
    // 实际应该检查iCloud状态
    return true;
  }
  
  @override
  Future<void> startAuthFlow() async {
    // 启动iCloud授权流程，实际应使用原生插件
    setLoggedIn(true, {
      'displayName': _l10n?.iCloudUser ?? 'iCloud User',
      'email': _l10n?.userAppleId ?? 'User\'s Apple ID',
    });
    
    // 保存状态
    await saveAuthState();
  }
  
  @override
  Future<bool> handleAuthCallback(String code) async {
    // iCloud授权不使用回调码
    return true;
  }
  
  @override
  Future<void> signOut() async {
    await clearAuthState();
  }
  
  @override
  Future<void> syncAllDataToCloud({
    required List<AssetAccount> assetAccounts,
    required List<Liability> liabilities,
    required List<PaymentPlan> paymentPlans,
  }) async {
    checkLoggedIn();
    
    try {
      // 转换数据为JSON
      final dataPackage = prepareDataForSync(assetAccounts, liabilities, paymentPlans);
      
      // 保存到iCloud（模拟实现）
      await _saveDataToiCloud(dataPackage);
      
      // 更新同步时间
      await updateLastSyncTime();
    } catch (e) {
      if (kDebugMode) {
        print('${_l10n?.syncToCloudFailed ?? 'Failed to sync to iCloud'}: $e');
      }
      rethrow;
    }
  }
  
  /// 将数据保存到iCloud（模拟实现）
  Future<void> _saveDataToiCloud(Map<String, String> dataPackage) async {
    // 实际实现应该使用原生插件或平台通道
    if (kDebugMode) {
      print('同步到iCloud: 资产账户数据长度 ${dataPackage['assetAccounts']?.length}');
      print('同步到iCloud: 负债数据长度 ${dataPackage['liabilities']?.length}');
      print('同步到iCloud: 还款计划数据长度 ${dataPackage['paymentPlans']?.length}');
    }
  }
  
  @override
  Future<Map<String, dynamic>> getAllDataFromCloud() async {
    checkLoggedIn();
    
    // 实际实现应该使用原生插件或平台通道
    throw Exception(_l10n?.cloudFetchNotImplemented ?? 'Cloud data retrieval not yet implemented');
  }
} 