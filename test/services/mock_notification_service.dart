import 'package:wallet/models/payment_plan.dart';

class MockNotificationService {
  List<String> scheduledNotifications = [];
  List<String> cancelledNotifications = [];

  Future<void> schedulePaymentReminder(PaymentPlan plan) async {
    scheduledNotifications.add(plan.id);
  }

  Future<void> cancelPaymentReminder(PaymentPlan plan) async {
    cancelledNotifications.add(plan.id);
  }
  
  Future<void> schedulePaymentPlanNotification(PaymentPlan plan, String liabilityName) async {
    scheduledNotifications.add('${plan.id}_$liabilityName');
  }

  Future<void> scheduleAllReminders(List<PaymentPlan> plans) async {
    for (final plan in plans) {
      await schedulePaymentReminder(plan);
    }
  }

  void reset() {
    scheduledNotifications.clear();
    cancelledNotifications.clear();
  }
} 