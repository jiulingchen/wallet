import 'package:hive/hive.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'mock_hive_box.dart';

/// 模拟Hive功能的工具类
class MockHiveAdapter {
  static final Map<String, dynamic> _boxes = {};

  /// 初始化模拟Hive环境
  static void init() {
    // 确保只初始化一次
    if (_boxes.isEmpty) {
      _boxes['liabilities'] = MockHiveBox<Liability>('liabilities');
      _boxes['payment_plans'] = MockHiveBox<PaymentPlan>('payment_plans');
    }
  }

  /// 获取模拟Box
  static Box<T> getBox<T>(String name) {
    if (!_boxes.containsKey(name)) {
      _boxes[name] = MockHiveBox<T>(name);
    }
    return _boxes[name] as Box<T>;
  }

  /// 注册Hive适配器
  static void registerAdapters() {
    // 模拟环境无需实际注册适配器
  }

  /// 重置所有模拟盒子
  static Future<void> resetBoxes() async {
    for (final box in _boxes.values) {
      if (box is MockHiveBox) {
        await box.clear();
      }
    }
  }

  /// 替换Hive.box函数
  static Box<T> box<T>(String name) {
    return getBox<T>(name);
  }
} 