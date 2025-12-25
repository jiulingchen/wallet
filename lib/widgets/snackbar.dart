import 'package:flutter/material.dart';

/// 通用Snackbar提示组件
/// 
/// 提供统一的提示消息样式和行为
class AppSnackBar {
  /// 显示一般提示信息
  static void show(
    BuildContext context, 
    String message, {
    Duration? duration,
    SnackBarAction? action,
    Color? backgroundColor,
    SnackBarBehavior? behavior,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: behavior ?? SnackBarBehavior.floating,
        duration: duration ?? const Duration(seconds: 2),
        action: action,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(8),
      ),
    );
  }

  /// 显示成功提示信息
  static void showSuccess(
    BuildContext context, 
    String message, {
    Duration? duration,
    SnackBarAction? action,
  }) {
    show(
      context, 
      message, 
      backgroundColor: Colors.green,
      duration: duration,
      action: action,
    );
  }

  /// 显示错误提示信息
  static void showError(
    BuildContext context, 
    String message, {
    Duration? duration,
    SnackBarAction? action,
  }) {
    show(
      context, 
      message, 
      backgroundColor: Colors.red,
      duration: duration,
      action: action,
    );
  }

  /// 显示警告提示信息
  static void showWarning(
    BuildContext context, 
    String message, {
    Duration? duration,
    SnackBarAction? action,
  }) {
    show(
      context, 
      message, 
      backgroundColor: Colors.orange,
      duration: duration,
      action: action,
    );
  }
  
  /// 显示信息提示
  static void showInfo(
    BuildContext context, 
    String message, {
    Duration? duration,
    SnackBarAction? action,
  }) {
    show(
      context, 
      message, 
      backgroundColor: Colors.blue,
      duration: duration,
      action: action,
    );
  }
} 