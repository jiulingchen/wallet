import 'package:flutter/material.dart';

/// 状态标签组件
/// 
/// 用于显示各种状态，如"已还款"、"已逾期"等
class StatusTag extends StatelessWidget {
  /// 标签文本
  final String text;
  
  /// 标签颜色
  final Color color;
  
  /// 文本颜色（如果为null，则自动根据背景色计算）
  final Color? textColor;
  
  /// 图标（可选）
  final IconData? icon;
  
  /// 标签大小
  final StatusTagSize size;
  
  /// 标签形状
  final StatusTagShape shape;
  
  /// 标签边框宽度（为0时无边框）
  final double borderWidth;
  
  /// 自定义内边距
  final EdgeInsetsGeometry? padding;
  
  /// 额外的样式参数
  final bool filled;

  const StatusTag({
    super.key,
    required this.text,
    required this.color,
    this.textColor,
    this.icon,
    this.size = StatusTagSize.medium,
    this.shape = StatusTagShape.rounded,
    this.borderWidth = 1.0,
    this.padding,
    this.filled = true,
  });
  
  /// 创建一个成功状态标签
  factory StatusTag.success({
    required String text,
    IconData? icon,
    StatusTagSize size = StatusTagSize.medium,
    StatusTagShape shape = StatusTagShape.rounded,
    bool filled = true,
  }) {
    return StatusTag(
      text: text,
      color: Colors.green,
      icon: icon ?? Icons.check_circle,
      size: size,
      shape: shape,
      filled: filled,
    );
  }
  
  /// 创建一个错误状态标签
  factory StatusTag.error({
    required String text,
    IconData? icon,
    StatusTagSize size = StatusTagSize.medium,
    StatusTagShape shape = StatusTagShape.rounded,
    bool filled = true,
  }) {
    return StatusTag(
      text: text,
      color: Colors.red,
      icon: icon ?? Icons.error,
      size: size,
      shape: shape,
      filled: filled,
    );
  }
  
  /// 创建一个警告状态标签
  factory StatusTag.warning({
    required String text,
    IconData? icon,
    StatusTagSize size = StatusTagSize.medium,
    StatusTagShape shape = StatusTagShape.rounded,
    bool filled = true,
  }) {
    return StatusTag(
      text: text,
      color: Colors.orange,
      icon: icon ?? Icons.warning,
      size: size,
      shape: shape,
      filled: filled,
    );
  }
  
  /// 创建一个信息状态标签
  factory StatusTag.info({
    required String text,
    IconData? icon,
    StatusTagSize size = StatusTagSize.medium,
    StatusTagShape shape = StatusTagShape.rounded,
    bool filled = true,
  }) {
    return StatusTag(
      text: text,
      color: Colors.blue,
      icon: icon ?? Icons.info,
      size: size,
      shape: shape,
      filled: filled,
    );
  }
  
  /// 创建一个中性状态标签
  factory StatusTag.neutral({
    required String text,
    IconData? icon,
    StatusTagSize size = StatusTagSize.medium,
    StatusTagShape shape = StatusTagShape.rounded,
    bool filled = true,
  }) {
    return StatusTag(
      text: text,
      color: Colors.grey,
      icon: icon,
      size: size,
      shape: shape,
      filled: filled,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 根据背景色自动计算文本颜色（如果未提供）
    final effectiveTextColor = textColor ?? 
        (filled ? _getContrastColor(color) : color);
    
    // 根据尺寸设置字体大小和内边距
    final fontSize = _getFontSize();
    final effectivePadding = padding ?? _getPadding();
    
    // 根据形状设置圆角
    final borderRadius = _getBorderRadius();
    
    return Container(
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: filled ? color.withOpacity(0.1) : Colors.transparent,
        borderRadius: borderRadius,
        border: borderWidth > 0 
            ? Border.all(color: color, width: borderWidth)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: fontSize + 2,
              color: effectiveTextColor,
            ),
            SizedBox(width: size == StatusTagSize.small ? 2 : 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              color: effectiveTextColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  // 根据背景色获取对比色
  Color _getContrastColor(Color backgroundColor) {
    final brightness = ThemeData.estimateBrightnessForColor(backgroundColor);
    return brightness == Brightness.dark ? Colors.white : Colors.black;
  }
  
  // 根据尺寸获取字体大小
  double _getFontSize() {
    switch (size) {
      case StatusTagSize.small:
        return 10;
      case StatusTagSize.medium:
        return 12;
      case StatusTagSize.large:
        return 14;
    }
  }
  
  // 根据尺寸获取内边距
  EdgeInsetsGeometry _getPadding() {
    switch (size) {
      case StatusTagSize.small:
        return const EdgeInsets.symmetric(horizontal: 6, vertical: 2);
      case StatusTagSize.medium:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 4);
      case StatusTagSize.large:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
    }
  }
  
  // 根据形状获取圆角
  BorderRadius _getBorderRadius() {
    final radius = shape == StatusTagShape.pill ? 20.0 : 4.0;
    return BorderRadius.circular(radius);
  }
}

/// 状态标签尺寸枚举
enum StatusTagSize {
  /// 小尺寸
  small,
  
  /// 中等尺寸
  medium,
  
  /// 大尺寸
  large,
}

/// 状态标签形状枚举
enum StatusTagShape {
  /// 圆角矩形
  rounded,
  
  /// 胶囊形状
  pill,
} 