import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wallet/services/log_service.dart';
import 'package:wallet/widgets/widgets.dart';

/// 错误处理服务
class ErrorService {
  static final ErrorService _instance = ErrorService._internal();
  
  factory ErrorService() => _instance;
  
  ErrorService._internal();
  
  final LogService _logService = LogService();
  
  /// 初始化错误处理
  void init() {
    // 设置Flutter错误处理
    FlutterError.onError = (FlutterErrorDetails details) {
      if (kDebugMode) {
        // 在调试模式下，将错误打印到控制台
        FlutterError.dumpErrorToConsole(details);
      } else {
        // 在生产环境下，将错误报告给应用区域
        Zone.current.handleUncaughtError(
          details.exception, 
          details.stack ?? StackTrace.empty
        );
      }
    };
    
    // 设置异步错误处理
    PlatformDispatcher.instance.onError = (error, stack) {
      if (kDebugMode) {
        // 在调试模式下，打印错误
        debugPrint('捕获到平台错误: $error');
        debugPrint('堆栈: $stack');
      } else {
        // 在生产环境下，可以将错误发送到服务器
        _reportError(error, stack);
      }
      return true;
    };
  }
  
  /// 报告错误到服务器
  void _reportError(Object error, StackTrace stackTrace) {
    // 实际项目中，可以将错误发送到服务器或第三方服务
    if (kDebugMode) {
      debugPrint('报告错误: $error');
      debugPrint('堆栈: $stackTrace');
    }
  }
  
  /// 提供给应用程序各部分使用的错误报告方法
  Future<void> reportError({
    required String message,
    required Object error,
    StackTrace? stackTrace,
    String? source,
    LogLevel level = LogLevel.error,
  }) async {
    await _logService.log(
      message,
      level: level,
      error: error,
      stackTrace: stackTrace ?? StackTrace.current,
      source: source,
    );
  }
  
  /// 包装一个异步函数，捕获并记录任何错误
  Future<T?> runSafely<T>(
    Future<T> Function() operation, {
    String? errorMessage,
    String? source,
    bool shouldRethrow = false,
  }) async {
    try {
      return await operation();
    } catch (e, stack) {
      final message = errorMessage ?? '执行操作时发生错误';
      await _logService.log(
        message,
        level: LogLevel.error,
        error: e,
        stackTrace: stack,
        source: source,
      );
      
      if (shouldRethrow) {
        throw e;
      }
      return null;
    }
  }
  
  /// 显示错误对话框
  void showErrorDialog(BuildContext context, String message, {Object? error}) {
    AppBottomSheet.showError(
      context: context,
      title: '发生错误',
      message: message,
      error: error,
    );
  }
} 