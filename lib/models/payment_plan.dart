import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'payment_plan.g.dart';

@HiveType(typeId: 3)
class PaymentPlan extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String liabilityId;

  @HiveField(2)
  int installmentNumber;

  @HiveField(3)
  double amount;

  @HiveField(4)
  DateTime dueDate;

  @HiveField(5)
  bool isPaid;

  @HiveField(6)
  DateTime? paidDate;

  @HiveField(7)
  String? remark;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  DateTime lastUpdated;

  PaymentPlan({
    String? id,
    required this.liabilityId,
    required this.installmentNumber,
    required this.amount,
    required this.dueDate,
    this.isPaid = false,
    this.paidDate,
    this.remark,
    DateTime? createdAt,
    DateTime? lastUpdated,
  }) : 
    id = id ?? const Uuid().v4(),
    createdAt = createdAt ?? DateTime.now(),
    lastUpdated = lastUpdated ?? DateTime.now();

  // 标记为已还款
  void markAsPaid({DateTime? paidDate, String? remark}) {
    isPaid = true;
    this.paidDate = paidDate ?? DateTime.now();
    if (remark != null) this.remark = remark;
    lastUpdated = DateTime.now();
  }

  // 标记为未还款
  void markAsUnpaid() {
    isPaid = false;
    paidDate = null;
    lastUpdated = DateTime.now();
  }

  // 更新还款计划信息
  void updateInfo({
    double? amount,
    DateTime? dueDate,
    String? remark,
  }) {
    if (amount != null) this.amount = amount;
    if (dueDate != null) this.dueDate = dueDate;
    if (remark != null) this.remark = remark;
    lastUpdated = DateTime.now();
  }

  // 检查是否即将到期（7天内）
  bool get isUpcoming {
    final now = DateTime.now();
    final difference = dueDate.difference(now).inDays;
    return !isPaid && difference >= 0 && difference <= 7;
  }

  // 检查是否已逾期
  bool get isOverdue {
    final now = DateTime.now();
    return !isPaid && dueDate.isBefore(now);
  }
} 