import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/app_lifecycle_service.dart';
import 'package:wallet/services/asset_service.dart';
import 'package:wallet/services/liability_service.dart';
import 'package:wallet/services/log_service.dart';
import 'package:wallet/services/error_service.dart';
import 'package:wallet/services/asset_notifier.dart';
import 'package:wallet/services/asset_notifier_v2.dart';
import 'package:wallet/services/cloud_sync_interface.dart';
import 'package:wallet/services/cloud_sync_factory.dart';
import 'package:wallet/states/asset_state.dart';

// 日志服务提供者
final logServiceProvider = Provider<LogService>((ref) {
  return LogService();
});

// 错误处理服务提供者
final errorServiceProvider = Provider<ErrorService>((ref) {
  return ErrorService();
});

// 云同步服务提供者
final cloudSyncServiceProvider = FutureProvider<CloudSyncInterface>((ref) async {
  return CloudSyncFactory.getInstance();
});

// 应用生命周期服务提供者
final appLifecycleServiceProvider = Provider<AppLifecycleService>((ref) {
  return AppLifecycleService();
});

// ==== 旧的基于ChangeNotifier的提供者（保留以便逐步迁移）====

// 全局提供者实例
final assetServiceProvider = ChangeNotifierProvider<AssetService>((ref) {
  return AssetService();
});

final liabilityServiceProvider = ChangeNotifierProvider<LiabilityService>((ref) {
  return LiabilityService();
});

// ==== Hive盒子提供者 ====

// 资产盒子提供者
final assetBoxProvider = Provider<Box<AssetAccount>>((ref) {
  return Hive.box<AssetAccount>('asset_accounts');
});

// 负债盒子提供者
final liabilityBoxProvider = Provider<Box<Liability>>((ref) {
  return Hive.box<Liability>('liabilities');
});

// 还款计划盒子提供者
final paymentPlanBoxProvider = Provider<Box<PaymentPlan>>((ref) {
  return Hive.box<PaymentPlan>('payment_plans');
});

// ==== 资产服务提供者 ====

// 资产状态提供者 - StateNotifier版本
final assetNotifierProvider = StateNotifierProvider<AssetNotifier, AssetState>((ref) {
  final logService = ref.watch(logServiceProvider);
  final assetBox = ref.watch(assetBoxProvider);
  
  return AssetNotifier(
    assetAccountBox: assetBox,
    logService: logService,
  );
});

// 资产状态提供者 - Notifier版本(推荐)
final assetNotifierV2Provider = NotifierProvider<AssetNotifierV2, AssetState>(() {
  return AssetNotifierV2();
});

// 资产数据的便捷访问提供者
final processedAccountsProvider = Provider<List<AssetAccount>>((ref) {
  final assetState = ref.watch(assetNotifierProvider);
  return assetState.processedAccounts;
});

final totalAssetsProvider = Provider<double>((ref) {
  final assetState = ref.watch(assetNotifierProvider);
  return assetState.totalAssets;
});

final hiddenAccountsCountProvider = Provider<int>((ref) {
  final assetState = ref.watch(assetNotifierProvider);
  return assetState.hiddenAccountsCount;
});

final assetGroupsProvider = Provider<List<String>>((ref) {
  final assetState = ref.watch(assetNotifierProvider);
  return assetState.groups;
});

final hideAmountsProvider = Provider<bool>((ref) {
  final assetState = ref.watch(assetNotifierProvider);
  return assetState.hideAmounts;
}); 