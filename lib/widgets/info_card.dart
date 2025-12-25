import 'package:flutter/material.dart';

/// 通用信息卡片组件
/// 
/// 用于显示详细信息的卡片组件
class InfoCard extends StatelessWidget {
  /// 卡片标题
  final String title;
  
  /// 卡片内容 Widget
  final Widget content;
  
  /// 卡片操作按钮
  final List<Widget>? actions;
  
  /// 标题颜色
  final Color? titleColor;
  
  /// 背景颜色
  final Color? backgroundColor;
  
  /// 边框圆角
  final BorderRadius? borderRadius;
  
  /// 边距
  final EdgeInsetsGeometry? padding;
  
  /// 阴影
  final double? elevation;
  
  /// 卡片图标
  final IconData? icon;
  
  /// 图标颜色
  final Color? iconColor;
  
  const InfoCard({
    super.key,
    required this.title,
    required this.content,
    this.actions,
    this.titleColor,
    this.backgroundColor,
    this.borderRadius,
    this.padding,
    this.elevation,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: elevation ?? 2,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(12),
      ),
      color: backgroundColor ?? Theme.of(context).cardColor,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题栏
            Row(
              children: [
                if (icon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(icon, color: iconColor ?? titleColor, size: 20),
                  ),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 内容区域
            content,
            
            // 操作区域
            if (actions != null && actions!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions!.map((action) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: action,
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 详细信息项组件，用于在卡片中显示键值对信息
class DetailInfoItem extends StatelessWidget {
  /// 标签
  final String label;
  
  /// 值
  final String value;
  
  /// 值的颜色
  final Color? valueColor;
  
  /// 标签宽度
  final double? labelWidth;
  
  /// 标签和值的垂直间距
  final double bottomPadding;
  
  const DetailInfoItem({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.labelWidth,
    this.bottomPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth ?? 90,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
} 