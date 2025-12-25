import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/notification_service.dart';

// 负债排序方式枚举
enum LiabilitySortOrder {
  balanceAsc,  // 按余额升序
  balanceDesc, // 按余额降序
}

class LiabilityService extends ChangeNotifier {
  final Box<Liability> _liabilityBox = Hive.box<Liability>('liabilities');
  final Box<PaymentPlan> _paymentPlanBox = Hive.box<PaymentPlan>('payment_plans');
  final NotificationService _notificationService = NotificationService();
  
  // 排序方式，默认按余额降序
  LiabilitySortOrder _sortOrder = LiabilitySortOrder.balanceDesc;
  
  // 是否隐藏金额
  bool _hideAmounts = false;
  
  // 获取当前排序方式
  LiabilitySortOrder get sortOrder => _sortOrder;
  
  // 获取是否隐藏金额
  bool get hideAmounts => _hideAmounts;

  // 获取所有负债（根据排序方式）
  List<Liability> get liabilities {
    var result = _liabilityBox.values.toList();
    
    // 根据排序方式排序
    switch (_sortOrder) {
      case LiabilitySortOrder.balanceAsc:
        result.sort((a, b) => a.remainingAmount.compareTo(b.remainingAmount));
        break;
      case LiabilitySortOrder.balanceDesc:
        result.sort((a, b) => b.remainingAmount.compareTo(a.remainingAmount));
        break;
    }
    
    return result;
  }

  // 获取所有还款计划
  List<PaymentPlan> get paymentPlans => _paymentPlanBox.values.toList();

  // 获取总负债
  double get totalLiabilities => liabilities
      .where((liability) => liability.includeInLiabilities)
      .fold(0, (sum, liability) => sum + liability.remainingAmount);

  // 获取已还款总额
  double get totalPaid => liabilities.fold(0, (sum, liability) => sum + (liability.totalAmount - liability.remainingAmount));

  // 添加负债
  Future<void> addLiability(Liability liability) async {
    await _liabilityBox.put(liability.id, liability);
    
    // 如果是分期负债，生成还款计划
    if (liability.isInstallment && 
        liability.installmentCount != null && 
        liability.installmentAmount != null &&
        liability.nextPaymentDate != null) {
      await _generatePaymentPlans(liability);
      
      // 为新生成的还款计划设置提醒
      if (!kIsWeb) {  // Web平台不支持本地通知
        final plans = getPaymentPlansByLiabilityId(liability.id);
        await _notificationService.scheduleAllReminders(plans);
      }
    }
    
    notifyListeners();
  }

  // 更新负债
  Future<void> updateLiability(Liability liability) async {
    await _liabilityBox.put(liability.id, liability);
    
    // 如果是分期负债，可能需要更新还款计划
    if (liability.isInstallment && 
        liability.installmentCount != null && 
        liability.installmentAmount != null) {
      // 删除旧的还款计划
      final oldPlans = paymentPlans.where((plan) => plan.liabilityId == liability.id).toList();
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
          final plans = getPaymentPlansByLiabilityId(liability.id);
          await _notificationService.scheduleAllReminders(plans);
        }
      }
    }
    
    notifyListeners();
  }

  // 删除负债
  Future<void> deleteLiability(String id) async {
    await _liabilityBox.delete(id);
    
    // 删除关联的还款计划
    final relatedPlans = paymentPlans.where((plan) => plan.liabilityId == id).toList();
    for (var plan in relatedPlans) {
      await _paymentPlanBox.delete(plan.id);
      
      // 取消还款提醒
      if (!kIsWeb) {
        await _notificationService.cancelPaymentReminder(plan);
      }
    }
    
    notifyListeners();
  }

  // 添加还款计划
  Future<void> addPaymentPlan(PaymentPlan plan) async {
    await _paymentPlanBox.put(plan.id, plan);
    notifyListeners();
  }

  // 更新还款计划
  Future<void> updatePaymentPlan(PaymentPlan plan) async {
    await _paymentPlanBox.put(plan.id, plan);
    notifyListeners();
  }

  // 删除还款计划
  Future<void> deletePaymentPlan(String id) async {
    await _paymentPlanBox.delete(id);
    notifyListeners();
  }

  // 标记还款计划为已还款 (统一使用此方法，移除markPlanAsPaid重复方法)
  Future<void> markPaymentPlanAsPaid(String planId, {DateTime? paidDate, String? remark}) async {
    final plan = _paymentPlanBox.get(planId);
    if (plan == null) return;
    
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
      
      // 更新下一次还款日期
      if (liability.isInstallment && liability.paymentDay != null) {
        liability.updateInfo(nextPaymentDate: _calculateNextPaymentDate(liability));
      }
      
      await _liabilityBox.put(liability.id, liability);
    }
    
    notifyListeners();
  }

  // 标记还款计划为未还
  Future<void> markPaymentPlanAsUnpaid(String planId) async {
    final plan = _paymentPlanBox.get(planId);
    if (plan != null && plan.isPaid) {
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
      
      notifyListeners();
    }
  }

  // 根据ID获取负债
  Liability? getLiabilityById(String id) {
    try {
      if (id.isEmpty) {
        print('警告: 尝试获取空ID的负债');
        return null;
      }
      
      final liability = _liabilityBox.get(id);
      
      if (liability == null) {
        print('警告: 找不到ID为 $id 的负债');
      }
      
      return liability;
    } catch (e) {
      print('获取负债时发生错误: $e');
      return null;
    }
  }

  // 获取特定负债的所有还款计划
  List<PaymentPlan> getPaymentPlansByLiabilityId(String liabilityId) {
    return paymentPlans.where((plan) => plan.liabilityId == liabilityId).toList()
      ..sort((a, b) => a.installmentNumber.compareTo(b.installmentNumber));
  }

  // 获取即将到期的还款计划（7天内）
  List<PaymentPlan> get upcomingPaymentPlans {
    return paymentPlans.where((plan) => plan.isUpcoming).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  // 获取已逾期的还款计划
  List<PaymentPlan> get overduePaymentPlans {
    return paymentPlans.where((plan) => plan.isOverdue).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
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

  // 替换所有负债（用于云同步）
  Future<void> replaceAllLiabilities(List<Liability> newLiabilities) async {
    // 清空当前负债
    await _liabilityBox.clear();
    
    // 添加新负债
    for (var liability in newLiabilities) {
      await _liabilityBox.put(liability.id, liability);
    }
    
    notifyListeners();
  }
  
  // 替换所有还款计划（用于云同步）
  Future<void> replaceAllPaymentPlans(List<PaymentPlan> newPlans) async {
    // 清空当前还款计划
    await _paymentPlanBox.clear();
    
    // 添加新还款计划
    for (var plan in newPlans) {
      await _paymentPlanBox.put(plan.id, plan);
    }
    
    notifyListeners();
  }

  // 计算下一个还款日期
  DateTime? _calculateNextPaymentDate(Liability liability) {
    if (!liability.isInstallment) return null;
    
    // 如果没有设置还款日，返回null
    if (liability.paymentDay == null) return null;
    
    // 获取当前日期
    final now = DateTime.now();
    
    // 如果当前日期小于本月还款日，则下一个还款日是本月的还款日
    if (now.day < liability.paymentDay!) {
      return DateTime(now.year, now.month, liability.paymentDay!);
    } 
    // 否则下一个还款日是下个月的还款日
    else {
      // 处理月份进位
      int nextMonth = now.month + 1;
      int year = now.year;
      if (nextMonth > 12) {
        nextMonth = 1;
        year++;
      }
      return DateTime(year, nextMonth, liability.paymentDay!);
    }
  }

  // 切换排序方向（升序/降序）
  void toggleSortDirection() {
    if (_sortOrder == LiabilitySortOrder.balanceAsc) {
      _sortOrder = LiabilitySortOrder.balanceDesc;
    } else {
      _sortOrder = LiabilitySortOrder.balanceAsc;
    }
    notifyListeners();
  }
  
  // 切换是否隐藏金额
  void toggleHideAmounts() {
    _hideAmounts = !_hideAmounts;
    notifyListeners();
  }

  // 为所有未还款的计划设置提醒
  Future<void> scheduleAllReminders(List<PaymentPlan> plans) async {
    if (kDebugMode) {
      print('准备设置所有计划通知，共${plans.length}个计划');
    }
    
    int successCount = 0;
    for (var plan in plans) {
      if (!plan.isPaid) {
        // 获取负债名称
        String liabilityName = "负债";
        final liability = getLiabilityById(plan.liabilityId);
        if (liability != null) {
          liabilityName = liability.name;
        }
        
        try {
          await _notificationService.schedulePaymentPlanNotification(plan, liabilityName);
          successCount++;
        } catch (e) {
          if (kDebugMode) {
            print('为计划设置通知失败: ${plan.id}, 错误: $e');
          }
        }
      }
    }
    
    if (kDebugMode) {
      print('通知设置完成，成功: $successCount/${plans.length}');
    }
  }

  // 刷新数据
  Future<void> refreshData() async {
    // 重新从数据库加载数据
    
    // 通知监听器数据已更新
    notifyListeners();
    
    return Future.delayed(const Duration(milliseconds: 500)); // 添加短暂延迟，让刷新指示器有时间显示
  }
} 