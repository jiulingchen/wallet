import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'asset_account.g.dart';

@HiveType(typeId: 0)
class AssetAccount extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(3)
  double balance;

  @HiveField(4)
  String? remark;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime lastUpdated;
  
  @HiveField(7)
  bool isHidden;
  
  @HiveField(8)
  String? group;
  
  @HiveField(9)
  bool includeInAssets;
  
  @HiveField(10)
  String? color;

  AssetAccount({
    String? id,
    required this.name,
    required this.balance,
    this.remark,
    DateTime? createdAt,
    DateTime? lastUpdated,
    bool? isHidden,
    this.group = "默认",
    bool? includeInAssets,
    this.color,
  }) : 
    id = id ?? const Uuid().v4(),
    createdAt = createdAt ?? DateTime.now(),
    lastUpdated = lastUpdated ?? DateTime.now(),
    isHidden = isHidden ?? false,
    includeInAssets = includeInAssets ?? true;

  // 更新余额
  void updateBalance(double newBalance) {
    balance = newBalance;
    lastUpdated = DateTime.now();
  }

  // 更新账户信息
  void updateInfo({
    String? name,
    double? balance,
    String? remark,
    bool? isHidden,
    String? group,
    bool? includeInAssets,
    String? color,
  }) {
    if (name != null) this.name = name;
    if (balance != null) this.balance = balance;
    if (remark != null) this.remark = remark;
    if (isHidden != null) this.isHidden = isHidden;
    if (group != null) this.group = group;
    if (includeInAssets != null) this.includeInAssets = includeInAssets;
    if (color != null) this.color = color;
    lastUpdated = DateTime.now();
  }
  
  // 切换隐藏状态
  void toggleHidden() {
    isHidden = !isHidden;
    lastUpdated = DateTime.now();
  }
  
  // 切换是否计入资产
  void toggleIncludeInAssets() {
    includeInAssets = !includeInAssets;
    lastUpdated = DateTime.now();
  }
} 