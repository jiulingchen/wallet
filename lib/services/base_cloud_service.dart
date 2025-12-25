import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/cloud_sync_interface.dart';

/// 云同步服务基类
/// 提供通用功能，子类可以继承并复用
abstract class BaseCloudService implements CloudSyncInterface {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  bool _isLoggedInValue = false;
  Map<String, dynamic>? _userInfo;
  DateTime? _lastSyncTime;
  
  // 获取本地化资源
  AppLocalizations? _l10n;
  
  // 设置上下文以获取本地化资源
  void setContext(BuildContext context) {
    _l10n = AppLocalizations.of(context);
  }
  
  // 子类需要实现的方法，提供服务特定的存储键
  String get lastSyncTimeKey;
  String get userInfoKey;
  String get isLoggedInKey;
  String get credentialsKey;
  
  @override
  bool get isLoggedIn => _isLoggedInValue;
  
  @override
  Map<String, dynamic>? get currentUser => _userInfo;
  
  /// 从SharedPreferences加载存储的数据
  Future<void> loadStoredData(SharedPreferences prefs) async {
    // 加载上次同步时间
    final lastSyncTimeStr = prefs.getString(lastSyncTimeKey);
    if (lastSyncTimeStr != null) {
      _lastSyncTime = DateTime.parse(lastSyncTimeStr);
    }
    
    // 加载用户信息
    final userInfoStr = prefs.getString(userInfoKey);
    if (userInfoStr != null) {
      _userInfo = jsonDecode(userInfoStr) as Map<String, dynamic>;
    }
  }
  
  /// 保存认证状态到持久化存储
  Future<void> saveAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(isLoggedInKey, _isLoggedInValue);
    if (_userInfo != null) {
      await prefs.setString(userInfoKey, jsonEncode(_userInfo));
    }
  }
  
  /// 清除存储的身份验证数据
  Future<void> clearAuthState() async {
    _isLoggedInValue = false;
    _userInfo = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(isLoggedInKey);
    await prefs.remove(userInfoKey);
    await _secureStorage.delete(key: credentialsKey);
  }
  
  @override
  Future<DateTime?> getLastSyncTime() async => _lastSyncTime;
  
  /// 更新最后同步时间
  Future<void> updateLastSyncTime() async {
    _lastSyncTime = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(lastSyncTimeKey, _lastSyncTime!.toIso8601String());
  }
  
  /// 设置登录状态和用户信息
  void setLoggedIn(bool value, [Map<String, dynamic>? userInfo]) {
    _isLoggedInValue = value;
    if (userInfo != null) {
      _userInfo = userInfo;
    }
  }
  
  /// 获取凭证
  Future<String?> getCredentials() async {
    return await _secureStorage.read(key: credentialsKey);
  }
  
  /// 保存凭证
  Future<void> saveCredentials(String credentials) async {
    await _secureStorage.write(key: credentialsKey, value: credentials);
  }
  
  /// 准备要同步的数据
  Map<String, String> prepareDataForSync(
    List<AssetAccount> assetAccounts,
    List<Liability> liabilities,
    List<PaymentPlan> paymentPlans,
  ) {
    // 资产账户
    final accountMaps = assetAccounts.map(convertAssetAccountToMap).toList();
    final assetAccountsJson = jsonEncode({
      'version': 1,
      'accounts': accountMaps,
    });
    
    // 负债
    final liabilityMaps = liabilities.map(convertLiabilityToMap).toList();
    final liabilitiesJson = jsonEncode({
      'version': 1,
      'liabilities': liabilityMaps,
    });
    
    // 还款计划
    final planMaps = paymentPlans.map(convertPaymentPlanToMap).toList();
    final paymentPlansJson = jsonEncode({
      'version': 1,
      'plans': planMaps,
    });
    
    return {
      'assetAccounts': assetAccountsJson,
      'liabilities': liabilitiesJson,
      'paymentPlans': paymentPlansJson,
    };
  }
  
  /// 检查是否已登录，如果未登录则抛出异常
  void checkLoggedIn() {
    if (!_isLoggedInValue) {
      throw Exception('${_l10n?.notLoggedIn ?? 'Not logged in'} ${serviceName}');
    }
  }
  
  // 实现CloudSyncInterface的数据转换方法
  @override
  Map<String, dynamic> convertAssetAccountToMap(AssetAccount acc) => {
    'id': acc.id,
    'name': acc.name,
    'balance': acc.balance,
    'remark': acc.remark,
    'createdAt': acc.createdAt.toIso8601String(),
    'lastUpdated': acc.lastUpdated.toIso8601String(),
    'isHidden': acc.isHidden,
    'group': acc.group,
    'includeInAssets': acc.includeInAssets,
    'color': acc.color,
  };
  
  @override
  Map<String, dynamic> convertLiabilityToMap(Liability liab) => {
    'id': liab.id,
    'name': liab.name,
    'totalAmount': liab.totalAmount,
    'remainingAmount': liab.remainingAmount,
    'isInstallment': liab.isInstallment,
    'installmentCount': liab.installmentCount,
    'installmentAmount': liab.installmentAmount,
    'nextPaymentDate': liab.nextPaymentDate?.toIso8601String(),
    'paymentDay': liab.paymentDay,
    'remark': liab.remark,
    'createdAt': liab.createdAt.toIso8601String(),
    'lastUpdated': liab.lastUpdated.toIso8601String(),
    'color': liab.color,
    'includeInLiabilities': liab.includeInLiabilities,
  };
  
  @override
  Map<String, dynamic> convertPaymentPlanToMap(PaymentPlan plan) => {
    'id': plan.id,
    'liabilityId': plan.liabilityId,
    'installmentNumber': plan.installmentNumber,
    'amount': plan.amount,
    'dueDate': plan.dueDate.toIso8601String(),
    'isPaid': plan.isPaid,
    'paidDate': plan.paidDate?.toIso8601String(),
    'remark': plan.remark,
    'createdAt': plan.createdAt.toIso8601String(),
    'lastUpdated': plan.lastUpdated.toIso8601String(),
  };
} 