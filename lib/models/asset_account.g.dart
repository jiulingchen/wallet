// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_account.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AssetAccountAdapter extends TypeAdapter<AssetAccount> {
  @override
  final int typeId = 0;

  @override
  AssetAccount read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AssetAccount(
      id: fields[0] as String?,
      name: fields[1] as String,
      balance: fields[3] as double,
      remark: fields[4] as String?,
      createdAt: fields[5] as DateTime?,
      lastUpdated: fields[6] as DateTime?,
      isHidden: fields[7] as bool?,
      group: fields[8] as String?,
      includeInAssets: fields[9] as bool?,
      color: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AssetAccount obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.balance)
      ..writeByte(4)
      ..write(obj.remark)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.lastUpdated)
      ..writeByte(7)
      ..write(obj.isHidden)
      ..writeByte(8)
      ..write(obj.group)
      ..writeByte(9)
      ..write(obj.includeInAssets)
      ..writeByte(10)
      ..write(obj.color);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssetAccountAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
