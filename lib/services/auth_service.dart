import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();
  
  final LocalAuthentication _localAuth = LocalAuthentication();
  
  // 是否启用生物识别
  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('biometric_enabled') ?? false;
  }
  
  // 设置是否启用生物识别
  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', enabled);
  }
  
  // 检查设备是否支持生物识别
  Future<bool> isBiometricAvailable() async {
    try {
      // Web平台不支持生物识别
      if (kIsWeb) {
        return false;
      }
      
      // 检查设备是否支持生物识别
      final canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final canAuthenticate = canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
      
      if (kDebugMode) {
        print('生物识别可用性检查: canAuthenticateWithBiometrics=$canAuthenticateWithBiometrics, canAuthenticate=$canAuthenticate');
      }
      
      return canAuthenticate;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('生物识别检查失败: $e');
      }
      return false;
    }
  }
  
  // 获取可用的生物识别方式
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      // Web平台不支持生物识别
      if (kIsWeb) {
        return [];
      }
      
      final biometrics = await _localAuth.getAvailableBiometrics();
      
      if (kDebugMode) {
        print('可用的生物识别方式: $biometrics');
      }
      
      return biometrics;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('获取可用生物识别方式失败: $e');
      }
      return [];
    }
  }
  
  // 获取设备上最适合的生物识别方式
  Future<BiometricType?> getBestAvailableBiometric() async {
    final biometrics = await getAvailableBiometrics();
    if (biometrics.isEmpty) {
      return null;
    }
    
    // 在iOS上优先使用Face ID
    if (Platform.isIOS) {
      if (biometrics.contains(BiometricType.face)) {
        return BiometricType.face;
      } else if (biometrics.contains(BiometricType.fingerprint)) {
        return BiometricType.fingerprint;
      }
    } else {
      // 在Android上优先使用指纹
      if (biometrics.contains(BiometricType.fingerprint)) {
        return BiometricType.fingerprint;
      } else if (biometrics.contains(BiometricType.face)) {
        return BiometricType.face;
      } else if (biometrics.contains(BiometricType.strong)) {
        return BiometricType.strong;
      } else if (biometrics.contains(BiometricType.weak)) {
        return BiometricType.weak;
      }
    }
    
    // 如果没有特定类型，返回第一个可用的
    return biometrics.first;
  }
  
  // 执行生物识别认证
  Future<AuthResult> authenticate({bool allowDeviceCredential = true}) async {
    if (!await isBiometricEnabled()) {
      return AuthResult(success: true, message: '生物识别未启用'); // 如果未启用生物识别，直接返回认证成功
    }
    
    // Web平台不支持生物识别
    if (kIsWeb) {
      return AuthResult(success: true, message: 'Web平台不支持生物识别');
    }
    
    try {
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable && !allowDeviceCredential) {
        if (kDebugMode) {
          print('设备不支持生物识别');
        }
        return AuthResult(
          success: false, 
          message: '设备不支持生物识别', 
          errorCode: AuthErrorCode.notAvailable
        );
      }
      
      // 检查是否有可用的生物识别方式
      final availableBiometrics = await getAvailableBiometrics();
      if (availableBiometrics.isEmpty && !allowDeviceCredential) {
        if (kDebugMode) {
          print('没有可用的生物识别方式');
        }
        return AuthResult(
          success: false, 
          message: '没有可用的生物识别方式', 
          errorCode: AuthErrorCode.notEnrolled
        );
      }
      
      // 获取最适合的生物识别类型
      final bestBiometric = await getBestAvailableBiometric();
      
      // 根据平台和生物识别类型设置不同的提示信息
      String localizedReason;
      if (Platform.isIOS) {
        localizedReason = bestBiometric == BiometricType.face
            ? '请使用面容ID解锁鲸钱包'
            : '请使用指纹或设备密码解锁鲸钱包';
      } else {
        // Android平台
        localizedReason = '请验证您的身份以解锁鲸钱包';
      }
      
      // 执行认证
      final authenticated = await _localAuth.authenticate(
        localizedReason: localizedReason,
        options: AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: !allowDeviceCredential, // 如果允许设备凭证，则设置为false
          sensitiveTransaction: true,
          useErrorDialogs: Platform.isIOS, // 在iOS上使用系统错误对话框，Android上自定义处理
        ),
      );
      
      if (authenticated) {
        return AuthResult(success: true, message: '认证成功');
      } else {
        return AuthResult(
          success: false, 
          message: '认证失败', 
          errorCode: AuthErrorCode.failed
        );
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('生物识别认证失败: $e');
      }
      
      // 处理特定错误
      AuthErrorCode errorCode = AuthErrorCode.unknown;
      String message = '认证失败';
      
      switch (e.code) {
        case auth_error.notAvailable:
          errorCode = AuthErrorCode.notAvailable;
          message = '设备不支持生物识别';
          break;
        case auth_error.notEnrolled:
          errorCode = AuthErrorCode.notEnrolled;
          message = '设备未设置生物识别';
          break;
        case auth_error.lockedOut:
          errorCode = AuthErrorCode.lockedOut;
          message = '认证失败次数过多，请稍后再试';
          break;
        case auth_error.permanentlyLockedOut:
          errorCode = AuthErrorCode.permanentlyLocked;
          message = '生物识别已被锁定，请使用密码解锁设备';
          break;
        case auth_error.passcodeNotSet:
          errorCode = AuthErrorCode.passcodeNotSet;
          message = '设备未设置密码，无法使用生物识别';
          break;
        case auth_error.otherOperatingSystem:
          errorCode = AuthErrorCode.notAvailable;
          message = '当前操作系统不支持此功能';
          break;
        default:
          errorCode = AuthErrorCode.unknown;
          message = '认证失败: ${e.message}';
      }
      
      return AuthResult(
        success: false,
        message: message,
        errorCode: errorCode,
        error: e,
      );
    } catch (e) {
      if (kDebugMode) {
        print('生物识别认证出现未知错误: $e');
      }
      return AuthResult(
        success: false,
        message: '认证过程中出现错误',
        errorCode: AuthErrorCode.unknown,
        error: e,
      );
    }
  }
  
  // 打开应用设置
  Future<void> openAppSettings() async {
    try {
      if (Platform.isIOS) {
        // iOS平台打开应用设置
        final url = Uri.parse('app-settings:');
        await launchUrl(url);
      } else if (Platform.isAndroid) {
        // Android平台打开应用设置
        final uri = Uri.parse('package:com.jingwallet.app');
        await launchUrl(uri);
      }
    } catch (e) {
      if (kDebugMode) {
        print('无法打开应用设置: $e');
      }
    }
  }
  
  // 打开系统安全设置（适用于Android）
  Future<void> openSecuritySettings() async {
    try {
      if (Platform.isAndroid) {
        // Android平台打开安全设置
        final uri = Uri.parse('android:settings/security');
        await launchUrl(uri);
      }
    } catch (e) {
      if (kDebugMode) {
        print('无法打开安全设置: $e');
      }
      // 尝试打开普通设置
      openAppSettings();
    }
  }

  // 获取生物识别类型的友好名称
  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return '面容识别';
      case BiometricType.fingerprint:
        return '指纹识别';
      case BiometricType.iris:
        return '虹膜识别';
      case BiometricType.strong:
        return '强生物识别';
      case BiometricType.weak:
        return '弱生物识别';
    }
  }
  
  // 获取生物识别类型的图标
  String getBiometricIcon(BiometricType? type) {
    if (type == null) {
      return '🔒';
    }
    
    switch (type) {
      case BiometricType.face:
        return '👤';
      case BiometricType.fingerprint:
        return '👆';
      case BiometricType.iris:
        return '👁️';
      case BiometricType.strong:
        return '🔒';
      case BiometricType.weak:
        return '🔓';
    }
  }
}

// 认证错误代码
enum AuthErrorCode {
  notAvailable,    // 设备不支持生物识别
  notEnrolled,     // 未设置生物识别
  lockedOut,       // 临时锁定
  permanentlyLocked, // 永久锁定
  passcodeNotSet,  // 未设置密码
  failed,          // 认证失败
  unknown          // 未知错误
}

// 认证结果
class AuthResult {
  final bool success;
  final String message;
  final AuthErrorCode? errorCode;
  final dynamic error;
  
  AuthResult({
    required this.success,
    required this.message,
    this.errorCode,
    this.error,
  });
  
  @override
  String toString() {
    return 'AuthResult(success: $success, message: $message, errorCode: $errorCode)';
  }
} 