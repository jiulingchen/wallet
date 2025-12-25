import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';

/// 金额文本组件
///
/// 用于统一处理金额的显示、格式化及隐藏功能
class AmountText extends StatelessWidget {
  /// 金额数值
  final double amount;
  
  /// 是否隐藏金额（用于隐私保护）
  final bool hideAmount;
  
  /// 金额颜色
  final Color? color;
  
  /// 正数金额的颜色
  final Color? positiveColor;
  
  /// 负数金额的颜色
  final Color? negativeColor;
  
  /// 零金额的颜色
  final Color? zeroColor;
  
  /// 字体大小
  final double? fontSize;
  
  /// 字体粗细
  final FontWeight? fontWeight;
  
  /// 隐藏时显示的文本
  final String? hiddenText;
  
  /// 货币符号
  final String? currencySymbol;
  
  /// 显示正号（对于正数）
  final bool showPositiveSign;
  
  /// 自定义金额格式化器
  final NumberFormat? formatter;
  
  /// 最大行数
  final int? maxLines;
  
  /// 文本溢出行为
  final TextOverflow? overflow;
  
  /// 文本对齐方式
  final TextAlign? textAlign;
  
  /// 构造函数
  const AmountText({
    super.key,
    required this.amount,
    this.hideAmount = false,
    this.color,
    this.positiveColor,
    this.negativeColor,
    this.zeroColor,
    this.fontSize,
    this.fontWeight,
    this.hiddenText,
    this.currencySymbol,
    this.showPositiveSign = false,
    this.formatter,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });
  
  /// 快速创建红色负数金额文本
  factory AmountText.debt({
    required double amount,
    bool hideAmount = false,
    double? fontSize,
    FontWeight? fontWeight,
    String? hiddenText,
    String? currencySymbol,
    NumberFormat? formatter,
    TextAlign? textAlign,
  }) {
    return AmountText(
      amount: amount,
      hideAmount: hideAmount,
      negativeColor: Colors.red,
      fontSize: fontSize,
      fontWeight: fontWeight,
      hiddenText: hiddenText,
      currencySymbol: currencySymbol,
      formatter: formatter,
      textAlign: textAlign,
    );
  }
  
  /// 快速创建绿色正数金额文本
  factory AmountText.asset({
    required double amount,
    bool hideAmount = false,
    double? fontSize,
    FontWeight? fontWeight,
    String? hiddenText,
    String? currencySymbol,
    NumberFormat? formatter,
    TextAlign? textAlign,
  }) {
    return AmountText(
      amount: amount,
      hideAmount: hideAmount,
      positiveColor: Colors.green,
      fontSize: fontSize,
      fontWeight: fontWeight,
      hiddenText: hiddenText,
      currencySymbol: currencySymbol,
      formatter: formatter,
      textAlign: textAlign,
    );
  }
  
  /// 创建余额文本（正数绿色，负数红色）
  factory AmountText.balance({
    required double amount,
    bool hideAmount = false,
    double? fontSize,
    FontWeight? fontWeight,
    String? hiddenText,
    String? currencySymbol,
    NumberFormat? formatter,
    TextAlign? textAlign,
  }) {
    return AmountText(
      amount: amount,
      hideAmount: hideAmount,
      positiveColor: Colors.green,
      negativeColor: Colors.red,
      zeroColor: Colors.grey,
      fontSize: fontSize,
      fontWeight: fontWeight,
      hiddenText: hiddenText,
      currencySymbol: currencySymbol,
      formatter: formatter,
      textAlign: textAlign,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final defaultSymbol = '¥'; // 默认使用的符号，但会优先使用国际化资源
    
    // 缓存常用的TextStyle，避免每次重建
    final TextStyle baseStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight ?? FontWeight.bold,
    );
    
    if (hideAmount) {
      return Text(
        hiddenText ?? (localizations?.hiddenAmountText ?? '¥ ******'),
        style: baseStyle.copyWith(color: color),
        maxLines: maxLines,
        overflow: overflow,
        textAlign: textAlign,
      );
    }
    
    // 确定文本颜色
    Color? textColor = color;
    if (textColor == null) {
      if (amount > 0 && positiveColor != null) {
        textColor = positiveColor;
      } else if (amount < 0 && negativeColor != null) {
        textColor = negativeColor;
      } else if (amount == 0 && zeroColor != null) {
        textColor = zeroColor;
      }
    }
    
    // 使用国际化的货币符号或默认值
    final String symbol = currencySymbol ?? defaultSymbol;
    
    // 使用缓存的格式化器或自定义格式化器
    final currencyFormatter = formatter ?? 
        NumberFormat.currency(locale: Localizations.localeOf(context).toString(), symbol: symbol);
    
    // 提前计算格式化金额，减少Text构建过程中的计算量
    String formattedAmount = currencyFormatter.format(amount);
    
    // 如果需要显示正号
    if (showPositiveSign && amount > 0) {
      formattedAmount = '+$formattedAmount';
    }
    
    return Text(
      formattedAmount,
      style: baseStyle.copyWith(color: textColor),
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }
} 