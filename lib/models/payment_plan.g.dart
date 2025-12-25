// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_plan.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PaymentPlanAdapter extends TypeAdapter<PaymentPlan> {
  @override
  final int typeId = 3;

  @override
  PaymentPlan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PaymentPlan(
      id: fields[0] as String?,
      liabilityId: fields[1] as String,
      installmentNumber: fields[2] as int,
      amount: fields[3] as double,
      dueDate: fields[4] as DateTime,
      isPaid: fields[5] as bool,
      paidDate: fields[6] as DateTime?,
      remark: fields[7] as String?,
      createdAt: fields[8] as DateTime?,
      lastUpdated: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, PaymentPlan obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.liabilityId)
      ..writeByte(2)
      ..write(obj.installmentNumber)
      ..writeByte(3)
      ..write(obj.amount)
      ..writeByte(4)
      ..write(obj.dueDate)
      ..writeByte(5)
      ..write(obj.isPaid)
      ..writeByte(6)
      ..write(obj.paidDate)
      ..writeByte(7)
      ..write(obj.remark)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentPlanAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
