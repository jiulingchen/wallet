import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wallet/models/payment_plan.dart';

/// 通用底部弹出表单
/// 
/// 提供统一的底部弹出表单样式和结构。可以通过配置不同参数来展示不同内容。
class AppBottomSheet {
  /// 显示通用的底部弹出表单
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    Color? backgroundColor,
    bool? isScrollControlled,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: backgroundColor ?? Colors.transparent, // 默认透明背景
      isScrollControlled: isScrollControlled ?? true, // 默认允许内容自适应高度
      builder: (_) => child,
    );
  }

  /// 显示一个标准操作确认表单
  static Future<bool?> showConfirmation({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color? confirmColor,
    Color? cancelColor,
  }) {
    return show<bool>(
      context: context,
      child: _ConfirmationSheet(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmColor: confirmColor,
        cancelColor: cancelColor,
      ),
    );
  }
  
  /// 显示错误信息对话框
  static Future<void> showError({
    required BuildContext context,
    required String title,
    required String message,
    String buttonText = 'OK',
    Object? error,
    VoidCallback? onPressed,
  }) {
    return show<void>(
      context: context,
      child: _ErrorSheet(
        title: title,
        message: message,
        buttonText: buttonText,
        error: error,
        onPressed: onPressed,
      ),
    );
  }
  
  /// 显示还款确认表单
  static Future<bool?> showPaymentConfirmation({
    required BuildContext context,
    required PaymentPlan plan,
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    NumberFormat? formatter,
  }) {
    return show<bool>(
      context: context,
      child: _PaymentConfirmationSheet(
        plan: plan,
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        formatter: formatter,
      ),
    );
  }
}

/// 确认表单组件
class _ConfirmationSheet extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final Color? confirmColor;
  final Color? cancelColor;

  const _ConfirmationSheet({
    required this.title,
    required this.message,
    required this.confirmText,
    required this.cancelText,
    this.confirmColor,
    this.cancelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 标题和关闭按钮
          Row(
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context, false),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          Text(message, style: const TextStyle(fontSize: 16)),
          
          const SizedBox(height: 24),
          
          // 按钮组
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    foregroundColor: cancelColor,
                  ),
                  child: Text(cancelText),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: confirmColor,
                  ),
                  child: Text(confirmText),
                ),
              ),
            ],
          ),
          
          // 底部安全区域
          SizedBox(height: MediaQuery.of(context).viewPadding.bottom),
        ],
      ),
    );
  }
}

/// 错误表单组件
class _ErrorSheet extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final Object? error;
  final VoidCallback? onPressed;

  const _ErrorSheet({
    required this.title,
    required this.message,
    required this.buttonText,
    this.error,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 24,
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(message),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(
              'Error details: $error',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.red,
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onPressed ?? () => Navigator.of(context).pop(),
              child: Text(buttonText),
            ),
          ),
        ],
      ),
    );
  }
}

/// 还款确认表单组件
class _PaymentConfirmationSheet extends StatelessWidget {
  final PaymentPlan plan;
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final NumberFormat? formatter;

  const _PaymentConfirmationSheet({
    required this.plan,
    required this.title,
    required this.message,
    required this.confirmText,
    required this.cancelText,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final actualFormatter = formatter ?? NumberFormat.currency(symbol: '¥');
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 标题和关闭按钮
          Row(
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context, false),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // 还款信息
          Row(
            children: [
              Text('Installment Number: ', style: TextStyle(color: Colors.grey[600])),
              Text('${plan.installmentNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          
          const SizedBox(height: 8),
          
          Row(
            children: [
              Text('Payment Amount: ', style: TextStyle(color: Colors.grey[600])),
              Text(
                actualFormatter.format(plan.amount),
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          Row(
            children: [
              Text('Due Date: ', style: TextStyle(color: Colors.grey[600])),
              Text(
                DateFormat('yyyy-MM-dd').format(plan.dueDate),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          Text(message, style: const TextStyle(fontSize: 16)),
          
          const SizedBox(height: 24),
          
          // 按钮组
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(cancelText),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(confirmText),
                ),
              ),
            ],
          ),
          
          // 底部安全区域
          SizedBox(height: MediaQuery.of(context).viewPadding.bottom),
        ],
      ),
    );
  }
} 