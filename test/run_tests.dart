import 'package:flutter_test/flutter_test.dart';

// 导入所有测试文件
import 'utils/color_utils_test.dart' as color_utils_test;
import 'models/liability_test.dart' as liability_test;
import 'models/payment_plan_test.dart' as payment_plan_test;
import 'services/liability_service_test.dart' as liability_service_test;

void main() {
  group('运行所有测试', () {
    // 工具类测试
    group('工具类测试', () {
      color_utils_test.main();
    });
    
    // 模型测试
    group('模型测试', () {
      liability_test.main();
      payment_plan_test.main();
    });
    
    // 服务类测试
    group('服务类测试', () {
      liability_service_test.main();
    });
  });
} 