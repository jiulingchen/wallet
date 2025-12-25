import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';

/// 负债数据状态
/// 专注于存储负债和还款计划数据
class LiabilityDataState {
  final List<Liability> liabilities;
  final List<PaymentPlan> paymentPlans;
  
  const LiabilityDataState({
    required this.liabilities,
    required this.paymentPlans,
  });
  
  // 创建初始空状态
  LiabilityDataState.initial() : 
    liabilities = const [],
    paymentPlans = const [];
  
  // 创建状态的副本并更新指定字段
  LiabilityDataState copyWith({
    List<Liability>? liabilities,
    List<PaymentPlan>? paymentPlans,
  }) {
    return LiabilityDataState(
      liabilities: liabilities ?? this.liabilities,
      paymentPlans: paymentPlans ?? this.paymentPlans,
    );
  }
  
  // 获取总负债
  double get totalLiabilities => liabilities
      .where((liability) => liability.includeInLiabilities)
      .fold(0, (sum, liability) => sum + liability.remainingAmount);

  // 获取已还款总额
  double get totalPaid => liabilities.fold(0, 
      (sum, liability) => sum + (liability.totalAmount - liability.remainingAmount));
  
  // 获取特定负债的所有还款计划
  List<PaymentPlan> getPaymentPlansByLiabilityId(String liabilityId) {
    return paymentPlans
        .where((plan) => plan.liabilityId == liabilityId)
        .toList()
      ..sort((a, b) => a.installmentNumber.compareTo(b.installmentNumber));
  }
  
  // 获取即将到期的还款计划（7天内）
  List<PaymentPlan> get upcomingPaymentPlans {
    return paymentPlans
        .where((plan) => plan.isUpcoming)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  // 获取已逾期的还款计划
  List<PaymentPlan> get overduePaymentPlans {
    return paymentPlans
        .where((plan) => plan.isOverdue)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }
} 