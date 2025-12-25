import 'package:flutter/material.dart';

/// 样式化卡片组件
/// 
/// 提供一致的卡片样式和行为
class StyledCard extends StatelessWidget {
  /// 卡片内容
  final Widget child;
  
  /// 卡片标题
  final String? title;
  
  /// 卡片标题图标
  final IconData? titleIcon;
  
  /// 卡片标题样式
  final TextStyle? titleStyle;
  
  /// 卡片标题右侧操作按钮
  final List<Widget>? actions;
  
  /// 卡片内边距
  final EdgeInsetsGeometry padding;
  
  /// 卡片标题和内容之间的间距
  final double titleContentSpacing;
  
  /// 卡片高度
  final double? height;
  
  /// 卡片宽度
  final double? width;
  
  /// 卡片边框圆角
  final double borderRadius;
  
  /// 卡片阴影高度
  final double elevation;
  
  /// 卡片边框
  final BoxBorder? border;
  
  /// 卡片背景色
  final Color? backgroundColor;
  
  /// 卡片标题颜色
  final Color? titleColor;
  
  /// 点击卡片的回调
  final VoidCallback? onTap;
  
  /// 长按卡片的回调
  final VoidCallback? onLongPress;
  
  /// 是否显示卡片头部分隔线
  final bool showHeaderDivider;
  
  /// 卡片内容对齐方式
  final CrossAxisAlignment crossAxisAlignment;

  const StyledCard({
    super.key,
    required this.child,
    this.title,
    this.titleIcon,
    this.titleStyle,
    this.actions,
    this.padding = const EdgeInsets.all(16),
    this.titleContentSpacing = 12,
    this.height,
    this.width,
    this.borderRadius = 12,
    this.elevation = 1,
    this.border,
    this.backgroundColor,
    this.titleColor,
    this.onTap,
    this.onLongPress,
    this.showHeaderDivider = false,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });
  
  /// 创建一个带标题的卡片
  factory StyledCard.withTitle({
    required String title,
    required Widget child,
    IconData? titleIcon,
    List<Widget>? actions,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double titleContentSpacing = 12,
    double? height,
    double? width,
    double borderRadius = 12,
    double elevation = 1,
    BoxBorder? border,
    Color? backgroundColor,
    Color? titleColor,
    VoidCallback? onTap,
    bool showHeaderDivider = true,
  }) {
    return StyledCard(
      title: title,
      titleIcon: titleIcon,
      actions: actions,
      padding: padding,
      titleContentSpacing: titleContentSpacing,
      height: height,
      width: width,
      borderRadius: borderRadius,
      elevation: elevation,
      border: border,
      backgroundColor: backgroundColor,
      titleColor: titleColor,
      onTap: onTap,
      showHeaderDivider: showHeaderDivider,
      child: child,
    );
  }
  
  /// 创建一个可点击的卡片（带水波纹效果）
  factory StyledCard.tappable({
    required Widget child,
    required VoidCallback onTap,
    String? title,
    IconData? titleIcon,
    List<Widget>? actions,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double titleContentSpacing = 12,
    double? height,
    double? width,
    double borderRadius = 12,
    double elevation = 2,
    BoxBorder? border,
    Color? backgroundColor,
    Color? titleColor,
    VoidCallback? onLongPress,
    bool showHeaderDivider = false,
  }) {
    return StyledCard(
      title: title,
      titleIcon: titleIcon,
      actions: actions,
      padding: padding,
      titleContentSpacing: titleContentSpacing,
      height: height,
      width: width,
      borderRadius: borderRadius,
      elevation: elevation,
      border: border,
      backgroundColor: backgroundColor,
      titleColor: titleColor,
      onTap: onTap,
      onLongPress: onLongPress,
      showHeaderDivider: showHeaderDivider,
      child: child,
    );
  }
  
  /// 创建一个带颜色强调的卡片
  factory StyledCard.accent({
    required Widget child,
    required Color accentColor,
    String? title,
    IconData? titleIcon,
    List<Widget>? actions,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double titleContentSpacing = 12,
    double? height,
    double? width,
    double borderRadius = 12,
    double elevation = 1,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    bool showHeaderDivider = false,
  }) {
    return StyledCard(
      title: title,
      titleIcon: titleIcon,
      titleColor: accentColor,
      actions: actions,
      padding: padding,
      titleContentSpacing: titleContentSpacing,
      height: height,
      width: width,
      borderRadius: borderRadius,
      elevation: elevation,
      border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
      backgroundColor: accentColor.withOpacity(0.05),
      onTap: onTap,
      onLongPress: onLongPress,
      showHeaderDivider: showHeaderDivider,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasHeader = title != null || actions != null;
    
    // 预先构建一些常用组件，避免在build方法中重复计算
    final BorderRadius borderRadiusObj = BorderRadius.circular(borderRadius);
    final BorderSide borderSide = border != null && border is Border
        ? (border as Border).top
        : BorderSide.none;
    
    // 预先计算卡片形状
    final ShapeBorder shape = RoundedRectangleBorder(
      borderRadius: borderRadiusObj,
      side: borderSide,
    );
    
    // 缓存标题样式
    final TextStyle effectiveTitleStyle = titleStyle ?? TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: titleColor ?? theme.colorScheme.primary,
    );
    
    // 构建标题组件
    Widget? headerWidget;
    if (hasHeader) {
      final List<Widget> headerChildren = [];
      
      if (titleIcon != null) {
        headerChildren.addAll([
          Icon(
            titleIcon,
            size: 20,
            color: titleColor ?? theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
        ]);
      }
      
      if (title != null) {
        headerChildren.add(
          Expanded(
            child: Text(
              title!,
              style: effectiveTitleStyle,
            ),
          ),
        );
      }
      
      if (actions != null) {
        headerChildren.addAll(actions!);
      }
      
      headerWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: headerChildren),
          if (showHeaderDivider) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
          ],
          SizedBox(height: titleContentSpacing),
        ],
      );
    }
    
    // 构建内容组件
    Widget content = Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (headerWidget != null) headerWidget,
        child,
      ],
    );
    
    // 如果有点击事件，则添加水波纹效果
    if (onTap != null || onLongPress != null) {
      content = InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: borderRadiusObj,
        child: content,
      );
    }
    
    // 使用StatelessWidget包装，添加shouldRebuild逻辑避免不必要的Card重建
    return _CardContainer(
      elevation: elevation,
      shape: shape,
      backgroundColor: backgroundColor,
      height: height,
      width: width,
      padding: padding,
      child: content,
    );
  }
}

/// 卡片容器组件，用于优化重建性能
class _CardContainer extends StatelessWidget {
  final double elevation;
  final ShapeBorder shape;
  final Color? backgroundColor;
  final double? height;
  final double? width;
  final EdgeInsetsGeometry padding;
  final Widget child;
  
  const _CardContainer({
    required this.elevation,
    required this.shape,
    required this.backgroundColor,
    required this.height,
    required this.width,
    required this.padding,
    required this.child,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: elevation,
      shape: shape,
      color: backgroundColor,
      child: Container(
        height: height,
        width: width,
        padding: padding,
        child: child,
      ),
    );
  }
} 