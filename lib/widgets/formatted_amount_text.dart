import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';

/// 通用的金额格式化文本组件
///
/// 用于统一显示金额，支持隐藏金额、负值显示和自定义格式化
class FormattedAmountText extends StatelessWidget {
  /// 要显示的金额
  final double amount;
  
  /// 是否隐藏金额
  final bool hideAmounts;
  
  /// 是否为负资产（影响颜色显示）
  final bool isNegative;
  
  /// 自定义文本颜色
  final Color? textColor;
  
  /// 字体大小
  final double fontSize;
  
  /// 字体粗细
  final FontWeight fontWeight;
  
  /// 货币符号
  final String? currencySymbol;
  
  /// 隐藏金额时显示的文本
  final String? hiddenText;
  
  /// 自定义格式化器
  final NumberFormat? formatter;

  const FormattedAmountText({
    super.key,
    required this.amount,
    this.hideAmounts = false,
    this.isNegative = false,
    this.textColor,
    this.fontSize = 18,
    this.fontWeight = FontWeight.bold,
    this.currencySymbol,
    this.hiddenText,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final defaultSymbol = '¥'; // 默认符号
    
    // 使用国际化的货币符号
    final String symbol = currencySymbol ?? defaultSymbol;
    
    // 使用提供的格式化器或创建默认的
    final NumberFormat currencyFormatter = formatter ?? 
        NumberFormat.currency(locale: Localizations.localeOf(context).toString(), symbol: symbol);
    
    // 格式化金额
    String formattedAmount;
    if (hideAmounts) {
      formattedAmount = hiddenText ?? (localizations?.hiddenAmountText ?? '$symbol ******');
    } else {
      if (isNegative && amount < 0) {
        // 如果是负值且标记为负资产，则显示绝对值
        formattedAmount = currencyFormatter.format(amount.abs());
      } else {
        formattedAmount = currencyFormatter.format(amount);
      }
    }
    
    // 确定文本颜色
    Color? finalColor = textColor;
    if (finalColor == null && !hideAmounts) {
      if (isNegative && amount < 0) {
        finalColor = CupertinoColors.systemRed;
      } else if (isNegative) {
        finalColor = CupertinoColors.systemGreen;
      }
    }
    
    return Text(
      formattedAmount,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: finalColor,
      ),
      overflow: TextOverflow.ellipsis,
    );
  }
} 