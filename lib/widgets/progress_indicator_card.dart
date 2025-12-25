import 'package:flutter/material.dart';
import 'package:wallet/utils/color_utils.dart';

/// 进度指示器卡片组件
/// 
/// 一个通用的进度指示器组件，显示进度百分比和颜色条
/// 可用于显示还款进度、任务完成度等场景
class ProgressIndicatorCard extends StatelessWidget {
  /// 进度值（0-100）
  final double progressPercentage;
  
  /// 进度标签文本
  final String? label;
  
  /// 自定义进度颜色计算函数
  final Color Function(double)? progressColorBuilder;
  
  /// 是否显示百分比文本
  final bool showPercentage;
  
  /// 进度条高度
  final double progressHeight;
  
  /// 卡片内边距
  final EdgeInsetsGeometry? padding;
  
  /// 卡片背景色
  final Color? backgroundColor;
  
  /// 自定义构建进度文本的函数
  final Widget Function(BuildContext, double, Color)? percentageBuilder;

  const ProgressIndicatorCard({
    super.key,
    required this.progressPercentage,
    this.label,
    this.progressColorBuilder,
    this.showPercentage = true,
    this.progressHeight = 8.0,
    this.padding,
    this.backgroundColor,
    this.percentageBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clampedProgress = progressPercentage.clamp(0.0, 100.0);
    final progressColor = progressColorBuilder != null 
        ? progressColorBuilder!(clampedProgress)
        : ColorUtils.getProgressColor(clampedProgress);
    
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showPercentage || label != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (label != null)
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                if (showPercentage)
                  percentageBuilder != null
                      ? percentageBuilder!(context, clampedProgress, progressColor)
                      : Text(
                          '${clampedProgress.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: progressColor,
                          ),
                        ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          
          // 进度条
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: clampedProgress / 100,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: progressHeight,
            ),
          ),
        ],
      ),
    );
  }
} 