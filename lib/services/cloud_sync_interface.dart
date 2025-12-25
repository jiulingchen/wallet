import 'package:wallet/models/asset_account.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';

/// 云同步服务接口
/// 定义所有云同步服务必须实现的方法
abstract class CloudSyncInterface {
  /// 获取服务名称
  String get serviceName;
  
  /// 获取服务图标
  String get serviceIcon;
  
  /// 检查是否已登录
  bool get isLoggedIn;
  
  /// 获取当前用户信息
  Map<String, dynamic>? get currentUser;
  
  /// 加载认证状态
  Future<bool> loadAuthState();
  
  /// 开始认证流程
  Future<void> startAuthFlow();
  
  /// 处理认证回调
  Future<bool> handleAuthCallback(String code);
  
  /// 退出登录
  Future<void> signOut();
  
  /// 获取上次同步时间
  Future<DateTime?> getLastSyncTime();
  
  /// 同步所有数据到云
  Future<void> syncAllDataToCloud({
    required List<AssetAccount> assetAccounts,
    required List<Liability> liabilities,
    required List<PaymentPlan> paymentPlans,
  });
  
  /// 从云获取所有数据
  Future<Map<String, dynamic>> getAllDataFromCloud();
  
  /// 实用方法：将资产账户转换为Map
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
  
  /// 实用方法：将负债转换为Map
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
  
  /// 实用方法：将还款计划转换为Map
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