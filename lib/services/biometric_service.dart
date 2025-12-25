import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  static const String _biometricEnabledKey = 'biometric_enabled';
  
  /// 检查设备是否支持生物识别
  Future<bool> isBiometricAvailable() async {
    if (kIsWeb) return false; // Web平台不支持生物识别
    
    try {
      // 检查设备是否支持生物识别
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      
      if (kDebugMode) {
        print('设备生物识别支持状态: canCheckBiometrics=$canCheckBiometrics, isDeviceSupported=$isDeviceSupported');
      }
      
      return canCheckBiometrics && isDeviceSupported;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('检查生物识别可用性失败: ${e.message}');
      }
      return false;
    }
  }
  
  /// 检查生物识别是否已启用
  Future<bool> isBiometricEnabled() async {
    if (kIsWeb) return false; // Web平台不支持生物识别
    
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_biometricEnabledKey) ?? false;
    } catch (e) {
      if (kDebugMode) {
        print('获取生物识别设置失败: $e');
      }
      return false;
    }
  }
  
  /// 设置生物识别启用状态
  Future<void> setBiometricEnabled(bool enabled) async {
    if (kIsWeb) return; // Web平台不支持生物识别
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_biometricEnabledKey, enabled);
      
      if (kDebugMode) {
        print('生物识别设置已更新: $enabled');
      }
    } catch (e) {
      if (kDebugMode) {
        print('保存生物识别设置失败: $e');
      }
      throw Exception('无法保存生物识别设置');
    }
  }
  
  /// 进行生物识别认证
  Future<bool> authenticate(String reason) async {
    if (kIsWeb) return false; // Web平台不支持生物识别
    
    try {
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        if (kDebugMode) {
          print('设备不支持生物识别');
        }
        return false;
      }
      
      // 获取可用的生物识别类型
      final availableBiometrics = await _localAuth.getAvailableBiometrics();
      if (kDebugMode) {
        print('可用的生物识别类型: $availableBiometrics');
      }
      
      // 执行认证
      final authenticated = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      
      if (kDebugMode) {
        print('生物识别认证结果: $authenticated');
      }
      
      return authenticated;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('生物识别认证失败: ${e.message}');
      }
      return false;
    }
  }
  
  /// 检查并执行生物识别认证（如果已启用）
  Future<bool> checkAndAuthenticate(String reason) async {
    if (kIsWeb) return true; // Web平台跳过认证
    
    try {
      final isEnabled = await isBiometricEnabled();
      if (!isEnabled) {
        // 未启用生物识别，直接通过
        return true;
      }
      
      return await authenticate(reason);
    } catch (e) {
      if (kDebugMode) {
        print('生物识别检查失败: $e');
      }
      return false;
    }
  }
} 