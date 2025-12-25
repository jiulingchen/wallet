import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/log_service.dart';
import 'package:wallet/services/notification_service.dart';
import 'package:wallet/states/liability_data_state.dart';
import 'package:wallet/services/providers.dart';

/// 负债数据的专用Notifier
/// 专注于管理负债和还款计划的数据操作
class LiabilityDataNotifier extends Notifier<LiabilityDataState> {
  late final Box<Liability> _liabilityBox;
  late final Box<PaymentPlan> _paymentPlanBox;
  late final LogService _logService;
  late final NotificationService _notificationService;
  
  @override
  LiabilityDataState build() {
    // 在build方法中获取依赖
    _liabilityBox = ref.watch(liabilityBoxProvider);
    _paymentPlanBox = ref.watch(paymentPlanBoxProvider);
    _logService = ref.watch(logServiceProvider);
    _notificationService = NotificationService();
    
    // 初始化时加载所有数据
    try {
      final liabilities = _liabilityBox.values.toList();
      final paymentPlans = _paymentPlanBox.values.toList();
      
      _logService.log(
        '加载了${liabilities.length}个负债和${paymentPlans.length}个还款计划',
        level: LogLevel.info,
        source: 'LiabilityDataNotifier.build',
      );
      
      return LiabilityDataState(
        liabilities: liabilities,
        paymentPlans: paymentPlans,
      );
    } catch (e, stack) {
      _logService.log(
        '加载负债数据失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'LiabilityDataNotifier.build',
      );
      return LiabilityDataState.initial();
    }
  }
  
  // 重新加载所有数据
  void _loadData() {
    try {
      final liabilities = _liabilityBox.values.toList();
      final paymentPlans = _paymentPlanBox.values.toList();
      state = state.copyWith(
        liabilities: liabilities,
        paymentPlans: paymentPlans,
      );
      
      _logService.log(
        '重新加载了${liabilities.length}个负债和${paymentPlans.length}个还款计划',
        level: LogLevel.info,
        source: 'LiabilityDataNotifier._loadData',
      );
    } catch (e, stack) {
      _logService.log(
        '重新加载负债数据失败',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'LiabilityDataNotifier._loadData',
      );
    }
  }
  
  // 添加负债
  Future<void> addLiability(Liability liability) async {
    try {
      await _liabilityBox.put(liability.id, liability);
      
      // 如果是分期负债，生成还款计划
      if (liability.isInstallment && 
          liability.installmentCount != null && 
          liability.installmentAmount != null &&
          liability.nextPaymentDate != null) {
        await _generatePaymentPlans(liability);
        
        // 为新生成的还款计划设置提醒
        if (!kIsWeb) {  // Web平台不支持本地通知
          final plans = state.getPaymentPlansByLiabilityId(liability.id);
          await _notificationService.scheduleAllReminders(plans);
        }
      }
      
      // 更新状态
      _loadData();
      
      _logService.log(
        '添加负债: ${liability.name} (${liability.remainingAmount})',
        level: LogLevel.info,
        source: 'LiabilityDataNotifier.addLiability',
      );
    } catch (e, stack) {
      final errorMsg = '添加负债失败: ${liability.name}';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'LiabilityDataNotifier.addLiability',
      );
      throw Exception(errorMsg);
    }
  }

  // 更新负债
  Future<void> updateLiability(Liability liability) async {
    try {
      await _liabilityBox.put(liability.id, liability);
      
      // 如果是分期负债，可能需要更新还款计划
      if (liability.isInstallment && 
          liability.installmentCount != null && 
          liability.installmentAmount != null) {
        // 删除旧的还款计划
        final oldPlans = state.paymentPlans.where((plan) => plan.liabilityId == liability.id).toList();
        for (var plan in oldPlans) {
          await _paymentPlanBox.delete(plan.id);
          
          // 取消旧的还款提醒
          if (!kIsWeb) {
            await _notificationService.cancelPaymentReminder(plan);
          }
        }
        
        // 生成新的还款计划
        if (liability.nextPaymentDate != null) {
          await _generatePaymentPlans(liability);
          
          // 为新生成的还款计划设置提醒
          if (!kIsWeb) {
            final plans = state.getPaymentPlansByLiabilityId(liability.id);
            await _notificationService.scheduleAllReminders(plans);
          }
        }
      }
      
      // 更新状态
      _loadData();
      
      _logService.log(
        '更新负债: ${liability.name} (${liability.remainingAmount})',
        level: LogLevel.info,
        source: 'LiabilityDataNotifier.updateLiability',
      );
    } catch (e, stack) {
      final errorMsg = '更新负债失败: ${liability.name}';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'LiabilityDataNotifier.updateLiability',
      );
      throw Exception(errorMsg);
    }
  }

  // 删除负债
  Future<void> deleteLiability(String id) async {
    try {
      final liability = _liabilityBox.get(id);
      if (liability == null) {
        throw Exception('找不到ID为 $id 的负债');
      }
      
      await _liabilityBox.delete(id);
      
      // 删除关联的还款计划
      final relatedPlans = state.paymentPlans.where((plan) => plan.liabilityId == id).toList();
      for (var plan in relatedPlans) {
        await _paymentPlanBox.delete(plan.id);
        
        // 取消相关的还款提醒
        if (!kIsWeb) {
          await _notificationService.cancelPaymentReminder(plan);
        }
      }
      
      // 更新状态
      _loadData();
      
      _logService.log(
        '删除负债: ${liability.name}',
        level: LogLevel.info,
        source: 'LiabilityDataNotifier.deleteLiability',
      );
    } catch (e, stack) {
      final errorMsg = '删除负债失败: ID=$id';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'LiabilityDataNotifier.deleteLiability',
      );
      throw Exception(errorMsg);
    }
  }
  
  // 标记还款计划为已还款
  Future<void> markPaymentPlanAsPaid(String planId, {DateTime? paidDate, String? remark}) async {
    try {
      final plan = _paymentPlanBox.get(planId);
      if (plan == null) {
        throw Exception('找不到ID为 $planId 的还款计划');
      }
      
      // 标记为已还款
      plan.markAsPaid(paidDate: paidDate, remark: remark);
      await _paymentPlanBox.put(planId, plan);
      
      // 取消已还款计划的提醒
      if (!kIsWeb) {
        await _notificationService.cancelPaymentReminder(plan);
      }
      
      // 更新负债剩余金额
      final liability = _liabilityBox.get(plan.liabilityId);
      if (liability != null) {
        final newRemaining = liability.remainingAmount - plan.amount;
        liability.updateRemainingAmount(newRemaining < 0 ? 0 : newRemaining);
        await _liabilityBox.put(liability.id, liability);
      }
      
      // 更新状态
      _loadData();
      
      _logService.log(
        '标记还款计划为已还款: 负债ID=${plan.liabilityId}, 期数=${plan.installmentNumber}',
        level: LogLevel.info,
        source: 'LiabilityDataNotifier.markPaymentPlanAsPaid',
      );
    } catch (e, stack) {
      final errorMsg = '标记还款计划为已还款失败: ID=$planId';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'LiabilityDataNotifier.markPaymentPlanAsPaid',
      );
      throw Exception(errorMsg);
    }
  }

  // 标记还款计划为未还
  Future<void> markPaymentPlanAsUnpaid(String planId) async {
    try {
      final plan = _paymentPlanBox.get(planId);
      if (plan == null || !plan.isPaid) {
        throw Exception('找不到ID为 $planId 的已还款计划');
      }
      
      plan.markAsUnpaid();
      await _paymentPlanBox.put(planId, plan);
      
      // 为未还款计划设置提醒
      if (!kIsWeb) {
        await _notificationService.schedulePaymentReminder(plan);
      }
      
      // 更新负债剩余金额
      final liability = _liabilityBox.get(plan.liabilityId);
      if (liability != null) {
        final newRemaining = liability.remainingAmount + plan.amount;
        liability.updateRemainingAmount(newRemaining > liability.totalAmount ? liability.totalAmount : newRemaining);
        await _liabilityBox.put(liability.id, liability);
      }
      
      // 更新状态
      _loadData();
      
      _logService.log(
        '标记还款计划为未还: 负债ID=${plan.liabilityId}, 期数=${plan.installmentNumber}',
        level: LogLevel.info,
        source: 'LiabilityDataNotifier.markPaymentPlanAsUnpaid',
      );
    } catch (e, stack) {
      final errorMsg = '标记还款计划为未还失败: ID=$planId';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'LiabilityDataNotifier.markPaymentPlanAsUnpaid',
      );
      throw Exception(errorMsg);
    }
  }
  
  // 根据ID获取负债
  Liability? getLiabilityById(String id) {
    try {
      if (id.isEmpty) {
        _logService.log(
          '警告: 尝试获取空ID的负债',
          level: LogLevel.warning,
          source: 'LiabilityDataNotifier.getLiabilityById',
        );
        return null;
      }
      
      final liability = _liabilityBox.get(id);
      
      if (liability == null) {
        _logService.log(
          '警告: 找不到ID为 $id 的负债',
          level: LogLevel.warning,
          source: 'LiabilityDataNotifier.getLiabilityById',
        );
      }
      
      return liability;
    } catch (e, stack) {
      _logService.log(
        '获取负债时发生错误: ID=$id',
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'LiabilityDataNotifier.getLiabilityById',
      );
      return null;
    }
  }
  
  // 替换所有负债（用于云同步）
  Future<void> replaceAllLiabilities(List<Liability> newLiabilities) async {
    try {
      // 清空当前负债
      await _liabilityBox.clear();
      
      // 添加新负债
      for (var liability in newLiabilities) {
        await _liabilityBox.put(liability.id, liability);
      }
      
      // 更新状态
      _loadData();
      
      _logService.log(
        '已同步${newLiabilities.length}个负债',
        level: LogLevel.info,
        source: 'LiabilityDataNotifier.replaceAllLiabilities',
      );
    } catch (e, stack) {
      final errorMsg = '替换负债失败';
      _logService.log(
        errorMsg,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: 'LiabilityDataNotifier.replaceAllLiabilities',
      );
      throw Exception(errorMsg);
    }
  }
  
  // 生成还款计划
  Future<void> _generatePaymentPlans(Liability liability) async {
    if (!liability.isInstallment || 
        liability.installmentCount == null || 
        liability.installmentAmount == null ||
        liability.nextPaymentDate == null) {
      return;
    }

    final count = liability.installmentCount!;
    final amount = liability.installmentAmount!;
    DateTime dueDate = liability.nextPaymentDate!;
    
    for (int i = 1; i <= count; i++) {
      final plan = PaymentPlan(
        liabilityId: liability.id,
        installmentNumber: i,
        amount: amount,
        dueDate: dueDate,
      );
      
      await _paymentPlanBox.put(plan.id, plan);
      
      // 计算下一期还款日期
      if (liability.paymentDay != null) {
        // 使用固定还款日
        var nextMonth = dueDate.month + 1;
        var nextYear = dueDate.year;
        if (nextMonth > 12) {
          nextMonth = 1;
          nextYear++;
        }
        
        // 处理月末问题（例如2月没有30/31日）
        var day = liability.paymentDay!;
        final lastDayOfMonth = DateTime(nextYear, nextMonth + 1, 0).day;
        if (day > lastDayOfMonth) {
          day = lastDayOfMonth;
        }
        
        dueDate = DateTime(nextYear, nextMonth, day);
      } else {
        // 使用固定间隔（默认一个月）
        dueDate = DateTime(dueDate.year, dueDate.month + 1, dueDate.day);
      }
    }
  }
} 