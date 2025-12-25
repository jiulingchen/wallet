import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'asset_type.g.dart';

@HiveType(typeId: 1)
class AssetType extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? icon;

  @HiveField(3)
  DateTime createdAt;

  AssetType({
    String? id,
    required this.name,
    this.icon,
    DateTime? createdAt,
  }) : 
    id = id ?? const Uuid().v4(),
    createdAt = createdAt ?? DateTime.now();
} 