import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'liability.g.dart';

@HiveType(typeId: 2)
class Liability extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double totalAmount;

  @HiveField(3)
  double remainingAmount;

  @HiveField(4)
  bool isInstallment;

  @HiveField(5)
  int? installmentCount;

  @HiveField(6)
  double? installmentAmount;

  @HiveField(7)
  DateTime? nextPaymentDate;

  @HiveField(8)
  int? paymentDay;

  @HiveField(9)
  String? remark;

  @HiveField(10)
  DateTime createdAt;

  @HiveField(11)
  DateTime lastUpdated;
  
  @HiveField(12)
  String? color;
  
  @HiveField(13)
  bool includeInLiabilities;

  Liability({
    String? id,
    required this.name,
    required this.totalAmount,
    double? remainingAmount,
    required this.isInstallment,
    this.installmentCount,
    this.installmentAmount,
    this.nextPaymentDate,
    this.paymentDay,
    this.remark,
    this.color,
    bool? includeInLiabilities,
    DateTime? createdAt,
    DateTime? lastUpdated,
  }) : 
    id = id ?? const Uuid().v4(),
    remainingAmount = remainingAmount ?? totalAmount,
    createdAt = createdAt ?? DateTime.now(),
    lastUpdated = lastUpdated ?? DateTime.now(),
    includeInLiabilities = includeInLiabilities ?? true;

  // 更新剩余金额
  void updateRemainingAmount(double newAmount) {
    remainingAmount = newAmount;
    lastUpdated = DateTime.now();
  }

  // 更新负债信息
  void updateInfo({
    String? name,
    double? totalAmount,
    double? remainingAmount,
    bool? isInstallment,
    int? installmentCount,
    double? installmentAmount,
    DateTime? nextPaymentDate,
    int? paymentDay,
    String? remark,
    String? color,
    bool? includeInLiabilities,
  }) {
    if (name != null) this.name = name;
    if (totalAmount != null) this.totalAmount = totalAmount;
    if (remainingAmount != null) this.remainingAmount = remainingAmount;
    if (isInstallment != null) this.isInstallment = isInstallment;
    if (installmentCount != null) this.installmentCount = installmentCount;
    if (installmentAmount != null) this.installmentAmount = installmentAmount;
    if (nextPaymentDate != null) this.nextPaymentDate = nextPaymentDate;
    if (paymentDay != null) this.paymentDay = paymentDay;
    if (remark != null) this.remark = remark;
    if (color != null) this.color = color;
    if (includeInLiabilities != null) this.includeInLiabilities = includeInLiabilities;
    lastUpdated = DateTime.now();
  }

  // 计算还款进度百分比
  double get paymentProgress {
    if (totalAmount <= 0) return 0;
    
    // 处理异常情况：剩余金额大于总金额
    if (remainingAmount > totalAmount) return 0;
    
    // 处理异常情况：剩余金额为负数
    if (remainingAmount < 0) return 100;
    
    return ((totalAmount - remainingAmount) / totalAmount * 100).clamp(0, 100);
  }

  // 是否已还清
  bool get isPaid => remainingAmount <= 0;
} 