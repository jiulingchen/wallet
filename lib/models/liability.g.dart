// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'liability.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LiabilityAdapter extends TypeAdapter<Liability> {
  @override
  final int typeId = 2;

  @override
  Liability read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Liability(
      id: fields[0] as String?,
      name: fields[1] as String,
      totalAmount: fields[2] as double,
      remainingAmount: fields[3] as double?,
      isInstallment: fields[4] as bool,
      installmentCount: fields[5] as int?,
      installmentAmount: fields[6] as double?,
      nextPaymentDate: fields[7] as DateTime?,
      paymentDay: fields[8] as int?,
      remark: fields[9] as String?,
      color: fields[12] as String?,
      includeInLiabilities: fields[13] as bool?,
      createdAt: fields[10] as DateTime?,
      lastUpdated: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Liability obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.totalAmount)
      ..writeByte(3)
      ..write(obj.remainingAmount)
      ..writeByte(4)
      ..write(obj.isInstallment)
      ..writeByte(5)
      ..write(obj.installmentCount)
      ..writeByte(6)
      ..write(obj.installmentAmount)
      ..writeByte(7)
      ..write(obj.nextPaymentDate)
      ..writeByte(8)
      ..write(obj.paymentDay)
      ..writeByte(9)
      ..write(obj.remark)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.lastUpdated)
      ..writeByte(12)
      ..write(obj.color)
      ..writeByte(13)
      ..write(obj.includeInLiabilities);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LiabilityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
