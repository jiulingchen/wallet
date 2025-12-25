import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/liability_data_notifier.dart';
import 'package:wallet/services/liability_display_notifier.dart';
import 'package:wallet/states/liability_data_state.dart';
import 'package:wallet/states/liability_display_state.dart';

// 负债数据提供者
final liabilityDataProvider = NotifierProvider<LiabilityDataNotifier, LiabilityDataState>(() {
  return LiabilityDataNotifier();
});

// 负债显示设置提供者
final liabilityDisplayProvider = NotifierProvider<LiabilityDisplayNotifier, LiabilityDisplayState>(() {
  return LiabilityDisplayNotifier();
});

// ===== 衍生的便捷Providers =====

// 经过排序的负债列表
final sortedLiabilitiesProvider = Provider<List<Liability>>((ref) {
  final liabilityState = ref.watch(liabilityDataProvider);
  final sortOrder = ref.watch(liabilityDisplayProvider).sortOrder;
  
  final liabilities = List<Liability>.from(liabilityState.liabilities);
  
  switch (sortOrder) {
    case LiabilitySortOrder.balanceAsc:
      liabilities.sort((a, b) => a.remainingAmount.compareTo(b.remainingAmount));
      break;
    case LiabilitySortOrder.balanceDesc:
      liabilities.sort((a, b) => b.remainingAmount.compareTo(a.remainingAmount));
      break;
  }
  
  return liabilities;
});

// 总负债
final totalLiabilitiesProvider = Provider<double>((ref) {
  return ref.watch(liabilityDataProvider).totalLiabilities;
});

// 已还款总额
final totalPaidProvider = Provider<double>((ref) {
  return ref.watch(liabilityDataProvider).totalPaid;
});

// 是否隐藏金额
final hideLiabilityAmountsProvider = Provider<bool>((ref) {
  return ref.watch(liabilityDisplayProvider).hideAmounts;
});

// 即将到期的还款计划
final upcomingPaymentPlansProvider = Provider<List<PaymentPlan>>((ref) {
  return ref.watch(liabilityDataProvider).upcomingPaymentPlans;
});

// 已逾期的还款计划
final overduePaymentPlansProvider = Provider<List<PaymentPlan>>((ref) {
  return ref.watch(liabilityDataProvider).overduePaymentPlans;
});

// 还款计划按月份分组
final paymentPlansByMonthProvider = Provider<Map<String, List<PaymentPlan>>>((ref) {
  final plans = ref.watch(liabilityDataProvider).paymentPlans;
  
  final plansByMonth = <String, List<PaymentPlan>>{};
  
  for (var plan in plans) {
    final year = plan.dueDate.year;
    final month = plan.dueDate.month;
    final monthKey = '$year-${month.toString().padLeft(2, '0')}';
    
    if (!plansByMonth.containsKey(monthKey)) {
      plansByMonth[monthKey] = [];
    }
    plansByMonth[monthKey]!.add(plan);
  }
  
  // 对每个月内的计划按还款日期排序
  plansByMonth.forEach((key, monthPlans) {
    monthPlans.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  });
  
  return plansByMonth;
});

// 已还款计划按月份分组
final paidPlansByMonthProvider = Provider<Map<String, List<PaymentPlan>>>((ref) {
  final plans = ref.watch(liabilityDataProvider).paymentPlans
      .where((plan) => plan.isPaid && plan.paidDate != null)
      .toList();
  
  final plansByMonth = <String, List<PaymentPlan>>{};
  
  for (var plan in plans) {
    final paidDate = plan.paidDate!;
    final year = paidDate.year;
    final month = paidDate.month;
    final monthKey = '$year-${month.toString().padLeft(2, '0')}';
    
    if (!plansByMonth.containsKey(monthKey)) {
      plansByMonth[monthKey] = [];
    }
    plansByMonth[monthKey]!.add(plan);
  }
  
  // 对每个月内的计划按还款日期排序（降序）
  plansByMonth.forEach((key, monthPlans) {
    monthPlans.sort((a, b) => (b.paidDate ?? DateTime.now())
        .compareTo(a.paidDate ?? DateTime.now()));
  });
  
  return plansByMonth;
}); 