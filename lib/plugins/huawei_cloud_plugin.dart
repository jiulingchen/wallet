import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 华为云空间插件
/// 
/// 提供与华为云空间服务交互的平台通道实现
/// 用于调用HMS Core SDK的相关功能
class HuaweiCloudPlugin {
  // 单例实例
  static final HuaweiCloudPlugin _instance = HuaweiCloudPlugin._internal();
  
  // 平台通道
  static const MethodChannel _channel = MethodChannel('com.jingwallet.app/huawei_cloud');
  
  // 工厂构造函数
  factory HuaweiCloudPlugin() {
    return _instance;
  }
  
  // 私有构造函数
  HuaweiCloudPlugin._internal();
  
  /// 初始化华为云空间SDK
  Future<bool> initHmsCloudStorage() async {
    try {
      final bool result = await _channel.invokeMethod('initHmsCloudStorage');
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('初始化华为云空间SDK失败: $e');
      }
      return false;
    }
  }
  
  /// 检查华为云空间是否可用
  Future<bool> checkCloudAvailability() async {
    try {
      final bool result = await _channel.invokeMethod('checkCloudAvailability');
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('检查华为云空间可用性失败: $e');
      }
      return false;
    }
  }
  
  /// 启动华为账号登录
  /// 
  /// 返回用户信息，包含以下字段:
  /// - displayName: 用户昵称
  /// - email: 用户邮箱
  /// - accessToken: 访问令牌
  /// - idToken: ID令牌
  /// - uid: 用户ID
  /// - avatarUrl: 用户头像URL（如果可用）
  /// 
  /// 如果登录失败则返回null
  Future<Map<String, dynamic>?> signIn() async {
    try {
      final Map<dynamic, dynamic>? result = await _channel.invokeMethod('signIn');
      
      if (result != null) {
        return Map<String, dynamic>.from(result);
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('华为账号登录失败: $e');
      }
      return null;
    }
  }
  
  /// 退出华为账号
  Future<bool> signOut() async {
    try {
      final bool result = await _channel.invokeMethod('signOut');
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('退出华为账号失败: $e');
      }
      return false;
    }
  }
  
  /// 上传数据到华为云空间
  Future<bool> uploadData({
    required String folderName,
    required String fileName,
    required String data,
  }) async {
    try {
      final bool result = await _channel.invokeMethod('uploadData', {
        'folderName': folderName,
        'fileName': fileName,
        'data': data,
      });
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('上传数据到华为云空间失败: $e');
      }
      return false;
    }
  }
  
  /// 从华为云空间下载数据
  Future<String?> downloadData({
    required String folderName,
    required String fileName,
  }) async {
    try {
      final String? result = await _channel.invokeMethod('downloadData', {
        'folderName': folderName,
        'fileName': fileName,
      });
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('从华为云空间下载数据失败: $e');
      }
      return null;
    }
  }
} 