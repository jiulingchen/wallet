import 'package:flutter/material.dart';

/// 圆形数字指示器组件
/// 
/// 用于显示序号、步骤等带有数字的圆形指示器
class CircleNumber extends StatelessWidget {
  /// 显示的数字
  final int number;
  
  /// 背景颜色
  final Color? backgroundColor;
  
  /// 前景色（文本颜色）
  final Color? foregroundColor;
  
  /// 激活状态背景色
  final Color? activeBackgroundColor;
  
  /// 激活状态前景色
  final Color? activeForegroundColor;
  
  /// 圆形尺寸
  final double size;
  
  /// 边框宽度
  final double borderWidth;
  
  /// 边框颜色
  final Color? borderColor;
  
  /// 是否激活
  final bool isActive;
  
  /// 圆形阴影
  final List<BoxShadow>? boxShadow;
  
  /// 数字字体大小
  final double? fontSize;
  
  /// 自定义子组件（替代数字）
  final Widget? child;

  const CircleNumber({
    super.key,
    required this.number,
    this.backgroundColor,
    this.foregroundColor,
    this.activeBackgroundColor,
    this.activeForegroundColor,
    this.size = 36,
    this.borderWidth = 1.0,
    this.borderColor,
    this.isActive = false,
    this.boxShadow,
    this.fontSize,
    this.child,
  });
  
  /// 创建一个成功状态的圆形指示器
  factory CircleNumber.success({
    required int number,
    double size = 36,
    double borderWidth = 1.0,
    bool showCheckmark = true,
    Widget? child,
  }) {
    return CircleNumber(
      number: number,
      backgroundColor: Colors.green.withOpacity(0.1),
      foregroundColor: Colors.green,
      borderColor: Colors.green,
      size: size,
      borderWidth: borderWidth,
      isActive: true,
      child: showCheckmark ? const Icon(Icons.check, size: 16) : child,
    );
  }
  
  /// 创建一个待处理状态的圆形指示器
  factory CircleNumber.pending({
    required int number,
    double size = 36,
    double borderWidth = 1.0,
  }) {
    return CircleNumber(
      number: number,
      backgroundColor: Colors.grey.shade100,
      foregroundColor: Colors.grey.shade700,
      borderColor: Colors.grey.shade300,
      size: size,
      borderWidth: borderWidth,
    );
  }
  
  /// 创建一个错误状态的圆形指示器
  factory CircleNumber.error({
    required int number,
    double size = 36,
    double borderWidth = 1.0,
    bool showErrorIcon = true,
    Widget? child,
  }) {
    return CircleNumber(
      number: number,
      backgroundColor: Colors.red.withOpacity(0.1),
      foregroundColor: Colors.red,
      borderColor: Colors.red,
      size: size,
      borderWidth: borderWidth,
      isActive: true,
      child: showErrorIcon ? const Icon(Icons.close, size: 16) : child,
    );
  }
  
  /// 创建一个当前状态的圆形指示器
  factory CircleNumber.current({
    required int number,
    double size = 36,
    double borderWidth = 1.5,
    Color? color,
  }) {
    final activeColor = color ?? Colors.blue;
    return CircleNumber(
      number: number,
      backgroundColor: activeColor.withOpacity(0.1),
      foregroundColor: activeColor,
      borderColor: activeColor,
      size: size,
      borderWidth: borderWidth,
      isActive: true,
      boxShadow: [
        BoxShadow(
          color: activeColor.withOpacity(0.2),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // 确定颜色
    final effectiveBackgroundColor = isActive
        ? (activeBackgroundColor ?? theme.colorScheme.primary.withOpacity(0.1))
        : (backgroundColor ?? Colors.grey.shade100);
    
    final effectiveForegroundColor = isActive
        ? (activeForegroundColor ?? theme.colorScheme.primary)
        : (foregroundColor ?? Colors.grey.shade700);
    
    final effectiveBorderColor = borderColor ?? 
        (isActive ? theme.colorScheme.primary : Colors.grey.shade300);
    
    final effectiveFontSize = fontSize ?? (size / 2.5);
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: effectiveBackgroundColor,
        border: Border.all(
          color: effectiveBorderColor,
          width: borderWidth,
        ),
        boxShadow: boxShadow,
      ),
      child: Center(
        child: child ?? Text(
          number.toString(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: effectiveFontSize,
            color: effectiveForegroundColor,
          ),
        ),
      ),
    );
  }
} 