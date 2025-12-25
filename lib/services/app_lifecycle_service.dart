import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/services/biometric_service.dart';

/// 应用生命周期服务提供者
final appLifecycleServiceProvider = Provider<AppLifecycleService>((ref) {
  return AppLifecycleService();
});

/// 应用生命周期服务
/// 
/// 负责监听应用生命周期变化，在应用从后台唤醒时触发生物识别认证
class AppLifecycleService with WidgetsBindingObserver {
  // 生物识别服务
  final BiometricService _biometricService = BiometricService();
  
  // 认证回调函数
  Function(bool)? _authCallback;
  
  // 上次认证时间
  DateTime? _lastAuthTime;
  
  // 是否已经初始化
  bool _isInitialized = false;
  
  // 是否处于前台
  bool _wasInForeground = true;
  
  /// 初始化生命周期监听
  void init() {
    if (_isInitialized) return;
    
    WidgetsBinding.instance.addObserver(this);
    _isInitialized = true;
    
    if (kDebugMode) {
      print('应用生命周期服务已初始化');
    }
  }
  
  /// 设置认证回调
  void setAuthCallback(Function(bool) callback) {
    _authCallback = callback;
  }
  
  /// 记录认证时间
  void recordAuthTime() {
    _lastAuthTime = DateTime.now();
  }
  
  /// 清除认证记录
  void clearAuthRecord() {
    _lastAuthTime = null;
  }
  
  /// 处理应用生命周期变化
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (kDebugMode) {
      print('应用生命周期状态变化: $state');
    }
    
    // 应用从后台切换到前台时触发生物识别认证
    if (state == AppLifecycleState.resumed && !_wasInForeground) {
      _wasInForeground = true;
      
      // 检查是否需要重新认证（如果上次认证时间过长或者没有记录）
      final needReauth = _shouldReauthenticate();
      
      if (needReauth) {
        // 执行生物识别认证
        final isAuthenticated = await _authenticate();
        
        // 调用认证回调
        _authCallback?.call(isAuthenticated);
      }
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _wasInForeground = false;
    }
  }
  
  /// 检查是否需要重新认证
  bool _shouldReauthenticate() {
    // 如果没有记录上次认证时间，需要重新认证
    if (_lastAuthTime == null) {
      return true;
    }
    
    // 计算时间差
    final difference = DateTime.now().difference(_lastAuthTime!);
    
    // 如果超过5分钟（可根据需要调整），需要重新认证
    return difference.inSeconds > 1;
  }
  
  /// 执行生物识别认证
  Future<bool> _authenticate() async {
    try {
      // 检查是否启用了生物识别
      final isEnabled = await _biometricService.isBiometricEnabled();
      if (!isEnabled) {
        // 未启用生物识别，直接通过
        return true;
      }
      
      // 执行生物识别认证
      final authenticated = await _biometricService.authenticate('验证您的身份以继续使用鲸钱包');
      
      if (authenticated) {
        // 认证成功，记录认证时间
        recordAuthTime();
      }
      
      return authenticated;
    } catch (e) {
      if (kDebugMode) {
        print('生物识别认证失败: $e');
      }
      return false;
    }
  }
  
  /// 释放资源
  void dispose() {
    if (_isInitialized) {
      WidgetsBinding.instance.removeObserver(this);
      _isInitialized = false;
    }
  }
} 