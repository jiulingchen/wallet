import 'package:flutter_test/flutter_test.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/liability_service.dart';
import 'mock_notification_service.dart';
import 'mock_hive_box.dart';

// 我们需要创建自定义的LiabilityService，使用模拟Box
class TestLiabilityService {
  final MockHiveBox<Liability> liabilityBox;
  final MockHiveBox<PaymentPlan> paymentPlanBox;
  final MockNotificationService notificationService;
  
  // 排序方式
  LiabilitySortOrder _sortOrder = LiabilitySortOrder.balanceDesc;
  bool _hideAmounts = false;

  TestLiabilityService({
    required this.liabilityBox,
    required this.paymentPlanBox,
    required this.notificationService,
  });
  
  // 获取当前排序方式
  LiabilitySortOrder get sortOrder => _sortOrder;
  
  // 获取是否隐藏金额
  bool get hideAmounts => _hideAmounts;

  // 获取所有负债（根据排序方式）
  List<Liability> get liabilities {
    var result = liabilityBox.values.toList();
    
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
  List<PaymentPlan> get paymentPlans => paymentPlanBox.values.toList();

  // 获取总负债
  double get totalLiabilities => liabilities
      .where((liability) => liability.includeInLiabilities)
      .fold(0, (sum, liability) => sum + liability.remainingAmount);

  // 获取已还款总额
  double get totalPaid => liabilities.fold(0, (sum, liability) => sum + (liability.totalAmount - liability.remainingAmount));
  
  // 添加负债
  Future<void> addLiability(Liability liability) async {
    await liabilityBox.put(liability.id, liability);
    
    // 如果是分期负债，生成还款计划
    if (liability.isInstallment && 
        liability.installmentCount != null && 
        liability.installmentAmount != null &&
        liability.nextPaymentDate != null) {
      await _generatePaymentPlans(liability);
    }
  }

  // 更新负债
  Future<void> updateLiability(Liability liability) async {
    await liabilityBox.put(liability.id, liability);
    
    // 如果是分期负债，可能需要更新还款计划
    if (liability.isInstallment && 
        liability.installmentCount != null && 
        liability.installmentAmount != null) {
      // 删除旧的还款计划
      final oldPlans = paymentPlans.where((plan) => plan.liabilityId == liability.id).toList();
      for (var plan in oldPlans) {
        await paymentPlanBox.delete(plan.id);
      }
      
      // 生成新的还款计划
      if (liability.nextPaymentDate != null) {
        await _generatePaymentPlans(liability);
      }
    }
  }

  // 删除负债
  Future<void> deleteLiability(String id) async {
    await liabilityBox.delete(id);
    
    // 删除关联的还款计划
    final relatedPlans = paymentPlans.where((plan) => plan.liabilityId == id).toList();
    for (var plan in relatedPlans) {
      await paymentPlanBox.delete(plan.id);
    }
  }
  
  // 添加还款计划
  Future<void> addPaymentPlan(PaymentPlan plan) async {
    await paymentPlanBox.put(plan.id, plan);
  }

  // 更新还款计划
  Future<void> updatePaymentPlan(PaymentPlan plan) async {
    await paymentPlanBox.put(plan.id, plan);
  }

  // 删除还款计划
  Future<void> deletePaymentPlan(String id) async {
    await paymentPlanBox.delete(id);
  }
  
  // 标记还款计划为已还款
  Future<void> markPaymentPlanAsPaid(String planId, {DateTime? paidDate, String? remark}) async {
    final plan = paymentPlanBox.get(planId);
    if (plan == null) return;
    
    plan.markAsPaid(paidDate: paidDate, remark: remark);
    await paymentPlanBox.put(planId, plan);
    
    // 更新负债剩余金额
    final liability = liabilityBox.get(plan.liabilityId);
    if (liability != null) {
      final newRemaining = liability.remainingAmount - plan.amount;
      liability.updateRemainingAmount(newRemaining < 0 ? 0 : newRemaining);
      await liabilityBox.put(liability.id, liability);
    }
  }

  // 标记还款计划为未还
  Future<void> markPaymentPlanAsUnpaid(String planId) async {
    final plan = paymentPlanBox.get(planId);
    if (plan != null && plan.isPaid) {
      plan.markAsUnpaid();
      await paymentPlanBox.put(planId, plan);
      
      // 更新负债剩余金额
      final liability = liabilityBox.get(plan.liabilityId);
      if (liability != null) {
        final newRemaining = liability.remainingAmount + plan.amount;
        liability.updateRemainingAmount(newRemaining > liability.totalAmount ? liability.totalAmount : newRemaining);
        await liabilityBox.put(liability.id, liability);
      }
    }
  }
  
  // 根据ID获取负债
  Liability? getLiabilityById(String id) {
    try {
      if (id.isEmpty) return null;
      return liabilityBox.get(id);
    } catch (e) {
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
      
      await paymentPlanBox.put(plan.id, plan);
      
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
  
  // 切换排序方向（升序/降序）
  void toggleSortDirection() {
    if (_sortOrder == LiabilitySortOrder.balanceAsc) {
      _sortOrder = LiabilitySortOrder.balanceDesc;
    } else {
      _sortOrder = LiabilitySortOrder.balanceAsc;
    }
  }
  
  // 切换是否隐藏金额
  void toggleHideAmounts() {
    _hideAmounts = !_hideAmounts;
  }
}

void main() {
  // 创建测试LiabilityService的辅助函数
  TestLiabilityService createTestService() {
    final liabilityBox = MockHiveBox<Liability>('liabilities');
    final paymentPlanBox = MockHiveBox<PaymentPlan>('payment_plans');
    final notificationService = MockNotificationService();

    return TestLiabilityService(
      liabilityBox: liabilityBox,
      paymentPlanBox: paymentPlanBox,
      notificationService: notificationService,
    );
  }

  group('LiabilityService - 基本操作', () {
    test('添加负债应该存储到Hive中', () async {
      // 准备
      final service = createTestService();
      final liability = Liability(
        name: '测试负债',
        totalAmount: 10000,
        isInstallment: false,
      );

      // 执行
      await service.addLiability(liability);

      // 验证
      expect(service.liabilities.length, 1);
      expect(service.liabilities.first.name, '测试负债');
      expect(service.liabilities.first.totalAmount, 10000);
    });

    test('删除负债应该从Hive中移除', () async {
      // 准备
      final service = createTestService();
      final liability = Liability(
        name: '测试负债',
        totalAmount: 10000,
        isInstallment: false,
      );
      await service.addLiability(liability);
      expect(service.liabilities.length, 1);

      // 执行
      await service.deleteLiability(liability.id);

      // 验证
      expect(service.liabilities.isEmpty, true);
    });

    test('更新负债应该修改Hive中的数据', () async {
      // 准备
      final service = createTestService();
      final liability = Liability(
        name: '测试负债',
        totalAmount: 10000,
        isInstallment: false,
      );
      await service.addLiability(liability);

      // 执行
      liability.updateInfo(
        name: '更新后的名称',
        totalAmount: 20000,
      );
      await service.updateLiability(liability);

      // 验证
      expect(service.liabilities.first.name, '更新后的名称');
      expect(service.liabilities.first.totalAmount, 20000);
    });
  });

  group('LiabilityService - 分期负债', () {
    test('添加分期负债应该生成还款计划', () async {
      // 准备
      final service = createTestService();
      final now = DateTime.now();
      final liability = Liability(
        name: '测试分期负债',
        totalAmount: 12000,
        isInstallment: true,
        installmentCount: 12,
        installmentAmount: 1000,
        nextPaymentDate: now,
      );

      // 执行
      await service.addLiability(liability);

      // 验证
      final plans = service.getPaymentPlansByLiabilityId(liability.id);
      expect(plans.length, 12);
      expect(plans.first.amount, 1000);
      expect(plans.first.dueDate, now);
      expect(plans.last.installmentNumber, 12);
    });

    test('标记还款计划为已付款应更新负债剩余金额', () async {
      // 准备
      final service = createTestService();
      final liability = Liability(
        name: '测试分期负债',
        totalAmount: 12000,
        isInstallment: true,
        installmentCount: 12,
        installmentAmount: 1000,
        nextPaymentDate: DateTime.now(),
      );
      await service.addLiability(liability);
      
      final plans = service.getPaymentPlansByLiabilityId(liability.id);
      expect(liability.remainingAmount, 12000);

      // 执行
      await service.markPaymentPlanAsPaid(plans.first.id);

      // 验证
      expect(plans.first.isPaid, true);
      expect(liability.remainingAmount, 11000);
    });

    test('取消已付款标记应恢复负债剩余金额', () async {
      // 准备
      final service = createTestService();
      final liability = Liability(
        name: '测试分期负债',
        totalAmount: 12000,
        isInstallment: true,
        installmentCount: 12,
        installmentAmount: 1000,
        nextPaymentDate: DateTime.now(),
      );
      await service.addLiability(liability);
      
      final plans = service.getPaymentPlansByLiabilityId(liability.id);
      await service.markPaymentPlanAsPaid(plans.first.id);
      expect(liability.remainingAmount, 11000);

      // 执行
      await service.markPaymentPlanAsUnpaid(plans.first.id);

      // 验证
      expect(plans.first.isPaid, false);
      expect(liability.remainingAmount, 12000);
    });
  });

  group('LiabilityService - 统计功能', () {
    test('totalLiabilities应返回所有负债总额', () async {
      // 准备
      final service = createTestService();
      
      final liability1 = Liability(
        name: '负债1',
        totalAmount: 10000,
        remainingAmount: 8000,
        isInstallment: false,
        includeInLiabilities: true,
      );
      
      final liability2 = Liability(
        name: '负债2',
        totalAmount: 20000,
        remainingAmount: 15000,
        isInstallment: true,
        includeInLiabilities: true,
      );
      
      final liability3 = Liability(
        name: '不计入的负债',
        totalAmount: 5000,
        remainingAmount: 5000,
        isInstallment: false,
        includeInLiabilities: false,
      );
      
      await service.addLiability(liability1);
      await service.addLiability(liability2);
      await service.addLiability(liability3);

      // 验证
      expect(service.totalLiabilities, 8000 + 15000); // 不包括不计入的负债
    });

    test('totalPaid应返回所有已还款总额', () async {
      // 准备
      final service = createTestService();
      
      final liability1 = Liability(
        name: '负债1',
        totalAmount: 10000,
        remainingAmount: 8000, // 已还2000
        isInstallment: false,
      );
      
      final liability2 = Liability(
        name: '负债2',
        totalAmount: 20000,
        remainingAmount: 15000, // 已还5000
        isInstallment: true,
      );
      
      await service.addLiability(liability1);
      await service.addLiability(liability2);

      // 验证
      expect(service.totalPaid, 2000 + 5000);
    });
  });

  group('LiabilityService - 查询功能', () {
    test('upcomingPaymentPlans应返回即将到期的计划', () async {
      // 准备
      final service = createTestService();
      final now = DateTime.now();
      
      final liability = Liability(
        name: '测试分期负债',
        totalAmount: 12000,
        isInstallment: true,
        installmentCount: 3,
        installmentAmount: 1000,
        nextPaymentDate: now,
      );
      await service.addLiability(liability);
      
      final plans = service.getPaymentPlansByLiabilityId(liability.id);
      
      // 修改计划日期以测试过期和即将到期状态
      final plan1 = plans[0];
      final plan2 = plans[1];
      final plan3 = plans[2];
      
      plan1.updateInfo(dueDate: now.subtract(const Duration(days: 5))); // 已过期
      plan2.updateInfo(dueDate: now.add(const Duration(days: 3))); // 即将到期（7天内）
      plan3.updateInfo(dueDate: now.add(const Duration(days: 10))); // 未到期
      
      await service.updatePaymentPlan(plan1);
      await service.updatePaymentPlan(plan2);
      await service.updatePaymentPlan(plan3);

      // 验证
      expect(service.upcomingPaymentPlans.length, 1);
      expect(service.upcomingPaymentPlans.first.id, plan2.id);
    });

    test('overduePaymentPlans应返回已逾期的计划', () async {
      // 准备
      final service = createTestService();
      final now = DateTime.now();
      
      final liability = Liability(
        name: '测试分期负债',
        totalAmount: 12000,
        isInstallment: true,
        installmentCount: 3,
        installmentAmount: 1000,
        nextPaymentDate: now,
      );
      await service.addLiability(liability);
      
      final plans = service.getPaymentPlansByLiabilityId(liability.id);
      
      // 修改计划日期以测试过期和即将到期状态
      final plan1 = plans[0];
      final plan2 = plans[1];
      final plan3 = plans[2];
      
      plan1.updateInfo(dueDate: now.subtract(const Duration(days: 5))); // 已过期
      plan2.updateInfo(dueDate: now.add(const Duration(days: 3))); // 即将到期（7天内）
      plan3.updateInfo(dueDate: now.add(const Duration(days: 10))); // 未到期
      
      await service.updatePaymentPlan(plan1);
      await service.updatePaymentPlan(plan2);
      await service.updatePaymentPlan(plan3);

      // 验证
      expect(service.overduePaymentPlans.length, 1);
      expect(service.overduePaymentPlans.first.id, plan1.id);
    });
  });

  group('LiabilityService - 排序功能', () {
    test('toggleSortDirection应切换排序方向', () async {
      // 准备
      final service = createTestService();
      expect(service.sortOrder, LiabilitySortOrder.balanceDesc); // 默认降序
      
      // 执行
      service.toggleSortDirection();
      
      // 验证
      expect(service.sortOrder, LiabilitySortOrder.balanceAsc); // 切换为升序
      
      // 再次执行
      service.toggleSortDirection();
      
      // 验证
      expect(service.sortOrder, LiabilitySortOrder.balanceDesc); // 切换回降序
    });

    test('排序方式应影响负债列表顺序', () async {
      // 准备
      final service = createTestService();
      
      final liability1 = Liability(
        name: '负债1',
        totalAmount: 10000,
        remainingAmount: 8000,
        isInstallment: false,
      );
      
      final liability2 = Liability(
        name: '负债2',
        totalAmount: 20000,
        remainingAmount: 15000,
        isInstallment: true,
      );
      
      final liability3 = Liability(
        name: '负债3',
        totalAmount: 5000,
        remainingAmount: 3000,
        isInstallment: false,
      );
      
      await service.addLiability(liability1);
      await service.addLiability(liability2);
      await service.addLiability(liability3);

      // 验证默认排序（余额降序）
      expect(service.liabilities[0].remainingAmount, 15000);
      expect(service.liabilities[1].remainingAmount, 8000);
      expect(service.liabilities[2].remainingAmount, 3000);
      
      // 切换为升序
      service.toggleSortDirection();
      
      // 验证升序排序
      expect(service.liabilities[0].remainingAmount, 3000);
      expect(service.liabilities[1].remainingAmount, 8000);
      expect(service.liabilities[2].remainingAmount, 15000);
    });
  });

  group('LiabilityService - 隐藏金额功能', () {
    test('toggleHideAmounts应切换金额显示状态', () {
      // 准备
      final service = createTestService();
      expect(service.hideAmounts, false); // 默认显示金额
      
      // 执行
      service.toggleHideAmounts();
      
      // 验证
      expect(service.hideAmounts, true); // 隐藏金额
      
      // 再次执行
      service.toggleHideAmounts();
      
      // 验证
      expect(service.hideAmounts, false); // 显示金额
    });
  });
} 