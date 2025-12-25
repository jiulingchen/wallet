import 'package:flutter_test/flutter_test.dart';
import 'package:wallet/models/liability.dart';

void main() {
  group('Liability', () {
    test('创建时应设置正确的默认值', () {
      final now = DateTime.now();
      const name = '房贷';
      const totalAmount = 1000000.0;
      
      final liability = Liability(
        name: name,
        totalAmount: totalAmount,
        isInstallment: true,
      );
      
      expect(liability.id.isNotEmpty, true);
      expect(liability.name, equals(name));
      expect(liability.totalAmount, equals(totalAmount));
      expect(liability.remainingAmount, equals(totalAmount));
      expect(liability.isInstallment, true);
      expect(liability.installmentCount, isNull);
      expect(liability.installmentAmount, isNull);
      expect(liability.nextPaymentDate, isNull);
      expect(liability.paymentDay, isNull);
      expect(liability.remark, isNull);
      expect(liability.includeInLiabilities, true);
      expect(liability.createdAt.difference(now).inSeconds.abs() < 10, true);
      expect(liability.lastUpdated.difference(now).inSeconds.abs() < 10, true);
    });
    
    test('创建时应接受自定义的剩余金额', () {
      const totalAmount = 100000.0;
      const remainingAmount = 60000.0;
      
      final liability = Liability(
        name: '车贷',
        totalAmount: totalAmount,
        remainingAmount: remainingAmount,
        isInstallment: true,
      );
      
      expect(liability.totalAmount, equals(totalAmount));
      expect(liability.remainingAmount, equals(remainingAmount));
    });
    
    test('updateRemainingAmount方法应更新剩余金额和最后更新时间', () {
      const totalAmount = 100000.0;
      final beforeUpdate = DateTime.now();
      
      final liability = Liability(
        name: '车贷',
        totalAmount: totalAmount,
        isInstallment: true,
      );
      
      const newRemainingAmount = 80000.0;
      liability.updateRemainingAmount(newRemainingAmount);
      
      expect(liability.remainingAmount, equals(newRemainingAmount));
      expect(liability.lastUpdated.isAfter(beforeUpdate), true);
    });
    
    test('updateInfo方法应正确更新所有提供的属性', () {
      final liability = Liability(
        name: '原名称',
        totalAmount: 100000.0,
        isInstallment: false,
        includeInLiabilities: true,
      );
      
      final beforeUpdate = DateTime.now();
      
      const newName = '新名称';
      const newTotalAmount = 120000.0;
      const newRemainingAmount = 90000.0;
      const newInstallmentCount = 24;
      const newInstallmentAmount = 5000.0;
      final newNextPaymentDate = DateTime.now().add(const Duration(days: 30));
      const newPaymentDay = 15;
      const newRemark = '新备注';
      const newColor = '#FF5252';
      const newIncludeInLiabilities = false;
      
      liability.updateInfo(
        name: newName,
        totalAmount: newTotalAmount,
        remainingAmount: newRemainingAmount,
        isInstallment: true,
        installmentCount: newInstallmentCount,
        installmentAmount: newInstallmentAmount,
        nextPaymentDate: newNextPaymentDate,
        paymentDay: newPaymentDay,
        remark: newRemark,
        color: newColor,
        includeInLiabilities: newIncludeInLiabilities,
      );
      
      expect(liability.name, equals(newName));
      expect(liability.totalAmount, equals(newTotalAmount));
      expect(liability.remainingAmount, equals(newRemainingAmount));
      expect(liability.isInstallment, true);
      expect(liability.installmentCount, equals(newInstallmentCount));
      expect(liability.installmentAmount, equals(newInstallmentAmount));
      expect(liability.nextPaymentDate, equals(newNextPaymentDate));
      expect(liability.paymentDay, equals(newPaymentDay));
      expect(liability.remark, equals(newRemark));
      expect(liability.color, equals(newColor));
      expect(liability.includeInLiabilities, equals(newIncludeInLiabilities));
      expect(liability.lastUpdated.isAfter(beforeUpdate), true);
    });
    
    test('paymentProgress应正确计算还款进度', () {
      // 情况1：尚未还款
      final liability1 = Liability(
        name: '贷款',
        totalAmount: 100000.0,
        isInstallment: true,
      );
      expect(liability1.paymentProgress, equals(0.0));
      
      // 情况2：部分还款
      final liability2 = Liability(
        name: '贷款',
        totalAmount: 100000.0,
        remainingAmount: 60000.0,
        isInstallment: true,
      );
      expect(liability2.paymentProgress, equals(40.0));
      
      // 情况3：全部还清
      final liability3 = Liability(
        name: '贷款',
        totalAmount: 100000.0,
        remainingAmount: 0.0,
        isInstallment: true,
      );
      expect(liability3.paymentProgress, equals(100.0));
      
      // 情况4：异常情况（剩余金额超过总金额）
      final liability4 = Liability(
        name: '贷款',
        totalAmount: 100000.0,
        remainingAmount: 150000.0,
        isInstallment: true,
      );
      expect(liability4.paymentProgress, equals(0.0));
    });
    
    test('isPaid应正确判断是否已还清', () {
      // 情况1：尚未还款
      final liability1 = Liability(
        name: '贷款',
        totalAmount: 100000.0,
        isInstallment: true,
      );
      expect(liability1.isPaid, false);
      
      // 情况2：部分还款
      final liability2 = Liability(
        name: '贷款',
        totalAmount: 100000.0,
        remainingAmount: 60000.0,
        isInstallment: true,
      );
      expect(liability2.isPaid, false);
      
      // 情况3：全部还清
      final liability3 = Liability(
        name: '贷款',
        totalAmount: 100000.0,
        remainingAmount: 0.0,
        isInstallment: true,
      );
      expect(liability3.isPaid, true);
      
      // 情况4：超额还款
      final liability4 = Liability(
        name: '贷款',
        totalAmount: 100000.0,
        remainingAmount: -100.0, // 可能存在一些溢价还款情况
        isInstallment: true,
      );
      expect(liability4.isPaid, true);
    });
  });
} 