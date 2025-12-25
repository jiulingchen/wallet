import 'package:hive/hive.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/models/asset_type.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';

// 资产账户适配器
class AssetAccountAdapter extends TypeAdapter<AssetAccount> {
  @override
  final int typeId = 0;

  @override
  AssetAccount read(BinaryReader reader) {
    final id = reader.readString();
    final name = reader.readString();
    final balance = reader.readDouble();
    final remark = reader.readString();
    final createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final lastUpdated = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final isHidden = reader.readBool();
    final group = reader.readString();
    final includeInAssets = reader.readBool();
    final color = reader.readString();

    return AssetAccount(
      id: id,
      name: name,
      balance: balance,
      remark: remark,
      createdAt: createdAt,
      lastUpdated: lastUpdated,
      isHidden: isHidden,
      group: group,
      includeInAssets: includeInAssets,
      color: color,
    );
  }

  @override
  void write(BinaryWriter writer, AssetAccount obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeDouble(obj.balance);
    writer.writeString(obj.remark ?? '');
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.lastUpdated.millisecondsSinceEpoch);
    writer.writeBool(obj.isHidden);
    writer.writeString(obj.group ?? '默认');
    writer.writeBool(obj.includeInAssets);
    writer.writeString(obj.color ?? '');
  }
}

// 资产类型适配器
class AssetTypeAdapter extends TypeAdapter<AssetType> {
  @override
  final int typeId = 1;

  @override
  AssetType read(BinaryReader reader) {
    final id = reader.readString();
    final name = reader.readString();
    final icon = reader.readString();
    final createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());

    return AssetType(
      id: id,
      name: name,
      icon: icon.isEmpty ? null : icon,
      createdAt: createdAt,
    );
  }

  @override
  void write(BinaryWriter writer, AssetType obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.icon ?? '');
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}

// 负债适配器
class LiabilityAdapter extends TypeAdapter<Liability> {
  @override
  final int typeId = 2;

  @override
  Liability read(BinaryReader reader) {
    final id = reader.readString();
    final name = reader.readString();
    final totalAmount = reader.readDouble();
    final remainingAmount = reader.readDouble();
    final isInstallment = reader.readBool();
    final hasInstallmentCount = reader.readBool();
    final installmentCount = hasInstallmentCount ? reader.readInt() : null;
    final hasInstallmentAmount = reader.readBool();
    final installmentAmount = hasInstallmentAmount ? reader.readDouble() : null;
    final hasNextPaymentDate = reader.readBool();
    final nextPaymentDate = hasNextPaymentDate ? 
        DateTime.fromMillisecondsSinceEpoch(reader.readInt()) : null;
    final hasPaymentDay = reader.readBool();
    final paymentDay = hasPaymentDay ? reader.readInt() : null;
    final remark = reader.readString();
    final createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final lastUpdated = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final color = reader.readString();
    final includeInLiabilities = reader.readBool();

    return Liability(
      id: id,
      name: name,
      totalAmount: totalAmount,
      remainingAmount: remainingAmount,
      isInstallment: isInstallment,
      installmentCount: installmentCount,
      installmentAmount: installmentAmount,
      nextPaymentDate: nextPaymentDate,
      paymentDay: paymentDay,
      remark: remark.isEmpty ? null : remark,
      color: color.isEmpty ? null : color,
      includeInLiabilities: includeInLiabilities,
      createdAt: createdAt,
      lastUpdated: lastUpdated,
    );
  }

  @override
  void write(BinaryWriter writer, Liability obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeDouble(obj.totalAmount);
    writer.writeDouble(obj.remainingAmount);
    writer.writeBool(obj.isInstallment);
    writer.writeBool(obj.installmentCount != null);
    if (obj.installmentCount != null) {
      writer.writeInt(obj.installmentCount!);
    }
    writer.writeBool(obj.installmentAmount != null);
    if (obj.installmentAmount != null) {
      writer.writeDouble(obj.installmentAmount!);
    }
    writer.writeBool(obj.nextPaymentDate != null);
    if (obj.nextPaymentDate != null) {
      writer.writeInt(obj.nextPaymentDate!.millisecondsSinceEpoch);
    }
    writer.writeBool(obj.paymentDay != null);
    if (obj.paymentDay != null) {
      writer.writeInt(obj.paymentDay!);
    }
    writer.writeString(obj.remark ?? '');
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.lastUpdated.millisecondsSinceEpoch);
    writer.writeString(obj.color ?? '');
    writer.writeBool(obj.includeInLiabilities);
  }
}

// 还款计划适配器
class PaymentPlanAdapter extends TypeAdapter<PaymentPlan> {
  @override
  final int typeId = 3;

  @override
  PaymentPlan read(BinaryReader reader) {
    final id = reader.readString();
    final liabilityId = reader.readString();
    final installmentNumber = reader.readInt();
    final amount = reader.readDouble();
    final dueDate = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final isPaid = reader.readBool();
    final hasPaidDate = reader.readBool();
    final paidDate = hasPaidDate ? 
        DateTime.fromMillisecondsSinceEpoch(reader.readInt()) : null;
    final remark = reader.readString();
    final createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final lastUpdated = DateTime.fromMillisecondsSinceEpoch(reader.readInt());

    return PaymentPlan(
      id: id,
      liabilityId: liabilityId,
      installmentNumber: installmentNumber,
      amount: amount,
      dueDate: dueDate,
      isPaid: isPaid,
      paidDate: paidDate,
      remark: remark.isEmpty ? null : remark,
      createdAt: createdAt,
      lastUpdated: lastUpdated,
    );
  }

  @override
  void write(BinaryWriter writer, PaymentPlan obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.liabilityId);
    writer.writeInt(obj.installmentNumber);
    writer.writeDouble(obj.amount);
    writer.writeInt(obj.dueDate.millisecondsSinceEpoch);
    writer.writeBool(obj.isPaid);
    writer.writeBool(obj.paidDate != null);
    if (obj.paidDate != null) {
      writer.writeInt(obj.paidDate!.millisecondsSinceEpoch);
    }
    writer.writeString(obj.remark ?? '');
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.lastUpdated.millisecondsSinceEpoch);
  }
} 