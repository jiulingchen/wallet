import 'package:flutter_test/flutter_test.dart';
import 'package:wallet/models/payment_plan.dart';

void main() {
  group('PaymentPlan', () {
    test('创建时应设置正确的默认值', () {
      final now = DateTime.now();
      const liabilityId = 'test-liability-id';
      const installmentNumber = 1;
      const amount = 5000.0;
      final dueDate = DateTime(2023, 12, 15);
      
      final plan = PaymentPlan(
        liabilityId: liabilityId,
        installmentNumber: installmentNumber,
        amount: amount,
        dueDate: dueDate,
      );
      
      expect(plan.id.isNotEmpty, true);
      expect(plan.liabilityId, equals(liabilityId));
      expect(plan.installmentNumber, equals(installmentNumber));
      expect(plan.amount, equals(amount));
      expect(plan.dueDate, equals(dueDate));
      expect(plan.isPaid, false);
      expect(plan.paidDate, isNull);
      expect(plan.remark, isNull);
      expect(plan.createdAt.difference(now).inSeconds.abs() < 10, true);
      expect(plan.lastUpdated.difference(now).inSeconds.abs() < 10, true);
    });
    
    test('markAsPaid方法应正确更新付款状态和时间', () {
      final plan = PaymentPlan(
        liabilityId: 'test-liability-id',
        installmentNumber: 1,
        amount: 5000.0,
        dueDate: DateTime(2023, 12, 15),
      );
      
      final beforeUpdate = DateTime.now();
      final customPaidDate = DateTime(2023, 12, 10); // 提前还款
      const customRemark = '提前还款';
      
      plan.markAsPaid(paidDate: customPaidDate, remark: customRemark);
      
      expect(plan.isPaid, true);
      expect(plan.paidDate, equals(customPaidDate));
      expect(plan.remark, equals(customRemark));
      expect(plan.lastUpdated.isAfter(beforeUpdate), true);
    });
    
    test('markAsPaid方法应在未提供paidDate时使用当前时间', () {
      final plan = PaymentPlan(
        liabilityId: 'test-liability-id',
        installmentNumber: 1,
        amount: 5000.0,
        dueDate: DateTime(2023, 12, 15),
      );
      
      final beforePaid = DateTime.now();
      plan.markAsPaid();
      
      expect(plan.isPaid, true);
      expect(plan.paidDate, isNotNull);
      expect(plan.paidDate!.difference(beforePaid).inSeconds.abs() < 10, true);
    });
    
    test('markAsUnpaid方法应正确重置付款状态', () {
      final plan = PaymentPlan(
        liabilityId: 'test-liability-id',
        installmentNumber: 1,
        amount: 5000.0,
        dueDate: DateTime(2023, 12, 15),
        isPaid: true,
        paidDate: DateTime(2023, 12, 10),
        remark: '已还款',
      );
      
      final beforeUpdate = DateTime.now();
      plan.markAsUnpaid();
      
      expect(plan.isPaid, false);
      expect(plan.paidDate, isNull);
      expect(plan.remark, equals('已还款')); // 备注应保留
      expect(plan.lastUpdated.isAfter(beforeUpdate), true);
    });
    
    test('updateInfo方法应正确更新提供的属性', () {
      final plan = PaymentPlan(
        liabilityId: 'test-liability-id',
        installmentNumber: 1,
        amount: 5000.0,
        dueDate: DateTime(2023, 12, 15),
      );
      
      final beforeUpdate = DateTime.now();
      const newAmount = 5500.0;
      final newDueDate = DateTime(2024, 1, 15);
      const newRemark = '金额调整';
      
      plan.updateInfo(
        amount: newAmount,
        dueDate: newDueDate,
        remark: newRemark,
      );
      
      expect(plan.amount, equals(newAmount));
      expect(plan.dueDate, equals(newDueDate));
      expect(plan.remark, equals(newRemark));
      expect(plan.lastUpdated.isAfter(beforeUpdate), true);
    });
    
    group('isUpcoming', () {
      test('当到期日在未来7天内且未付款时应返回true', () {
        final now = DateTime.now();
        final upcomingDate = now.add(const Duration(days: 5));
        
        final plan = PaymentPlan(
          liabilityId: 'test-liability-id',
          installmentNumber: 1,
          amount: 5000.0,
          dueDate: upcomingDate,
        );
        
        expect(plan.isUpcoming, true);
      });
      
      test('当到期日已过期时应返回false', () {
        final now = DateTime.now();
        final pastDate = now.subtract(const Duration(days: 1));
        
        final plan = PaymentPlan(
          liabilityId: 'test-liability-id',
          installmentNumber: 1,
          amount: 5000.0,
          dueDate: pastDate,
        );
        
        expect(plan.isUpcoming, false);
      });
      
      test('当到期日超过7天时应返回false', () {
        final now = DateTime.now();
        final futureDate = now.add(const Duration(days: 10));
        
        final plan = PaymentPlan(
          liabilityId: 'test-liability-id',
          installmentNumber: 1,
          amount: 5000.0,
          dueDate: futureDate,
        );
        
        expect(plan.isUpcoming, false);
      });
      
      test('当已标记为已付款时应返回false', () {
        final now = DateTime.now();
        final upcomingDate = now.add(const Duration(days: 5));
        
        final plan = PaymentPlan(
          liabilityId: 'test-liability-id',
          installmentNumber: 1,
          amount: 5000.0,
          dueDate: upcomingDate,
          isPaid: true,
        );
        
        expect(plan.isUpcoming, false);
      });
    });
    
    group('isOverdue', () {
      test('当到期日已过且未付款时应返回true', () {
        final now = DateTime.now();
        final pastDate = now.subtract(const Duration(days: 1));
        
        final plan = PaymentPlan(
          liabilityId: 'test-liability-id',
          installmentNumber: 1,
          amount: 5000.0,
          dueDate: pastDate,
        );
        
        expect(plan.isOverdue, true);
      });
      
      test('当到期日未到时应返回false', () {
        final now = DateTime.now();
        final futureDate = now.add(const Duration(days: 1));
        
        final plan = PaymentPlan(
          liabilityId: 'test-liability-id',
          installmentNumber: 1,
          amount: 5000.0,
          dueDate: futureDate,
        );
        
        expect(plan.isOverdue, false);
      });
      
      test('当已标记为已付款时应返回false', () {
        final now = DateTime.now();
        final pastDate = now.subtract(const Duration(days: 5));
        
        final plan = PaymentPlan(
          liabilityId: 'test-liability-id',
          installmentNumber: 1,
          amount: 5000.0,
          dueDate: pastDate,
          isPaid: true,
        );
        
        expect(plan.isOverdue, false);
      });
    });
  });
} 