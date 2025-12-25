import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';

/// 数据比较文本组件
///
/// 用于显示两个数值的对比，如增长率、差额等
class ComparisonText extends StatelessWidget {
  // 添加静态常量格式化器，避免重复创建
  static final _defaultNumFormatter = NumberFormat('#,##0.00');
  static final _defaultPctFormatter = NumberFormat('+0.0;-0.0', 'en_US');
  
  /// 当前值
  final double currentValue;
  
  /// 比较值（通常是历史值或基准值）
  final double comparisonValue;
  
  /// 比较标签（如"较上月"）
  final String? comparisonLabel;
  
  /// 是否以百分比形式显示变化
  final bool showAsPercentage;
  
  /// 是否显示变化的绝对值
  final bool showAbsoluteChange;
  
  /// 是否反转颜色（使增长为红色，减少为绿色）
  final bool invertColors;
  
  /// 增长颜色
  final Color? increaseColor;
  
  /// 减少颜色
  final Color? decreaseColor;
  
  /// 无变化颜色
  final Color? noChangeColor;
  
  /// 字体大小
  final double? fontSize;
  
  /// 字体粗细
  final FontWeight? fontWeight;
  
  /// 数字格式化器
  final NumberFormat? formatter;
  
  /// 百分比格式化器
  final NumberFormat? percentFormatter;
  
  /// 是否总是显示正负号
  final bool alwaysShowSign;

  /// 百分比符号
  final String? percentSymbol;

  const ComparisonText({
    super.key,
    required this.currentValue,
    required this.comparisonValue,
    this.comparisonLabel,
    this.showAsPercentage = true,
    this.showAbsoluteChange = false,
    this.invertColors = false,
    this.increaseColor,
    this.decreaseColor,
    this.noChangeColor,
    this.fontSize,
    this.fontWeight,
    this.formatter,
    this.percentFormatter,
    this.alwaysShowSign = true,
    this.percentSymbol,
  });
  
  /// 创建显示收益比较的文本（增长为绿色，减少为红色）
  factory ComparisonText.profit({
    required double currentValue,
    required double comparisonValue,
    String? comparisonLabel,
    bool showAsPercentage = true,
    bool showAbsoluteChange = false,
    double? fontSize,
    FontWeight? fontWeight,
    NumberFormat? formatter,
    NumberFormat? percentFormatter,
    String? percentSymbol,
  }) {
    return ComparisonText(
      currentValue: currentValue,
      comparisonValue: comparisonValue,
      comparisonLabel: comparisonLabel,
      showAsPercentage: showAsPercentage,
      showAbsoluteChange: showAbsoluteChange,
      increaseColor: Colors.green,
      decreaseColor: Colors.red,
      noChangeColor: Colors.grey,
      fontSize: fontSize,
      fontWeight: fontWeight,
      formatter: formatter,
      percentFormatter: percentFormatter,
      percentSymbol: percentSymbol,
    );
  }
  
  /// 创建显示费用比较的文本（增长为红色，减少为绿色）
  factory ComparisonText.expense({
    required double currentValue,
    required double comparisonValue,
    String? comparisonLabel,
    bool showAsPercentage = true,
    bool showAbsoluteChange = false,
    double? fontSize,
    FontWeight? fontWeight,
    NumberFormat? formatter,
    NumberFormat? percentFormatter,
    String? percentSymbol,
  }) {
    return ComparisonText(
      currentValue: currentValue,
      comparisonValue: comparisonValue,
      comparisonLabel: comparisonLabel,
      showAsPercentage: showAsPercentage,
      showAbsoluteChange: showAbsoluteChange,
      increaseColor: Colors.red,
      decreaseColor: Colors.green,
      noChangeColor: Colors.grey,
      fontSize: fontSize,
      fontWeight: fontWeight,
      formatter: formatter,
      percentFormatter: percentFormatter,
      invertColors: true,
      percentSymbol: percentSymbol,
    );
  }

  // 计算并缓存结果，避免在build中重复计算
  Color _getTextColor(double absoluteChange) {
    if (absoluteChange > 0) {
      return invertColors 
          ? (decreaseColor ?? Colors.green) 
          : (increaseColor ?? Colors.green);
    } else if (absoluteChange < 0) {
      return invertColors 
          ? (increaseColor ?? Colors.red) 
          : (decreaseColor ?? Colors.red);
    } else {
      return noChangeColor ?? Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final pctSymbol = percentSymbol ?? localizations?.percentageSymbol ?? '%';
    
    // 预先计算所有比较值
    final absoluteChange = currentValue - comparisonValue;
    final percentChange = comparisonValue != 0 
        ? (absoluteChange / comparisonValue.abs()) * 100 
        : (absoluteChange != 0 ? 100 : 0);
    
    // 确定文本颜色
    final Color textColor = _getTextColor(absoluteChange);
    
    // 使用缓存的格式化器或自定义格式化器
    final numFormatter = formatter ?? _defaultNumFormatter;
    final pctFormatter = percentFormatter ?? _defaultPctFormatter;
    
    // 构建显示文本
    final String prefix = comparisonLabel != null ? '$comparisonLabel ' : '';
    final String displayText;
    
    if (showAsPercentage && showAbsoluteChange) {
      // 同时显示百分比和绝对变化
      final absText = absoluteChange >= 0 
          ? '+${numFormatter.format(absoluteChange)}' 
          : numFormatter.format(absoluteChange);
      final pctText = '${pctFormatter.format(percentChange)}$pctSymbol';
      displayText = '$prefix$absText ($pctText)';
    } else if (showAsPercentage) {
      // 仅显示百分比变化
      final sign = alwaysShowSign || percentChange != 0 ? '' : '+';
      displayText = '$prefix$sign${pctFormatter.format(percentChange)}$pctSymbol';
    } else {
      // 仅显示绝对变化
      final sign = alwaysShowSign && absoluteChange > 0 ? '+' : '';
      displayText = '$prefix$sign${numFormatter.format(absoluteChange)}';
    }
    
    // 创建固定样式的Text组件
    return Text(
      displayText,
      style: TextStyle(
        color: textColor,
        fontSize: fontSize,
        fontWeight: fontWeight ?? FontWeight.normal,
      ),
    );
  }
} 