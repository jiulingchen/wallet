import 'package:flutter/material.dart';
import 'package:wallet/widgets/bottom_sheet.dart';
import 'package:wallet/l10n/app_localizations.dart';

/// 提供确认对话框相关功能的工具类
class ConfirmDialog {
  /// 显示删除确认对话框
  /// 
  /// [context] 上下文
  /// [title] 对话框标题
  /// [message] 确认消息
  /// [onConfirm] 确认后的回调
  /// [onCancel] 取消后的回调（可选）
  static Future<void> showDeleteConfirmation({
    required BuildContext context,
    String? title,
    String? message,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
  }) async {
    final l10n = AppLocalizations.of(context);
    
    final confirmed = await AppBottomSheet.showConfirmation(
      context: context,
      title: title ?? l10n?.confirmDelete ?? '确认删除',
      message: message ?? '您确定要删除吗？此操作无法撤销。',
      confirmText: l10n?.delete ?? '删除',
      cancelText: l10n?.cancel ?? '取消',
      confirmColor: Colors.red,
    );
    
    if (confirmed == true) {
      onConfirm();
    } else if (onCancel != null) {
      onCancel();
    }
  }
  
  /// 显示通用确认对话框
  /// 
  /// [context] 上下文
  /// [title] 对话框标题
  /// [message] 确认消息
  /// [confirmText] 确认按钮文本
  /// [cancelText] 取消按钮文本
  /// [confirmColor] 确认按钮颜色
  /// [onConfirm] 确认后的回调
  /// [onCancel] 取消后的回调（可选）
  static Future<void> showConfirmation({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmText,
    String? cancelText,
    Color? confirmColor,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
  }) async {
    final l10n = AppLocalizations.of(context);
    
    final confirmed = await AppBottomSheet.showConfirmation(
      context: context,
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText ?? l10n?.cancel ?? '取消',
      confirmColor: confirmColor,
    );
    
    if (confirmed == true) {
      onConfirm();
    } else if (onCancel != null) {
      onCancel();
    }
  }
} 