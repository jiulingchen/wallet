import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';

/// 详情页面顶部的信息卡片组件
/// 
/// 用于在资产或负债详情页面顶部显示余额/金额信息的卡片组件。
class DetailHeaderCard extends StatelessWidget {
  /// 卡片标题
  final String title;
  
  /// 主要金额文本
  final double amount;
  
  /// 主要金额标签
  final String amountLabel;
  
  /// 主要金额颜色
  final Color? amountColor;
  
  /// 次要金额文本（可选）
  final double? secondaryAmount;
  
  /// 次要金额标签（可选）
  final String? secondaryAmountLabel;
  
  /// 次要金额颜色（可选）
  final Color? secondaryAmountColor;
  
  /// 进度百分比（0-100，可选）
  final double? progressPercentage;
  
  /// 标签背景颜色
  final Color tagColor;
  
  /// 标签文本
  final String tagText;
  
  /// 是否隐藏金额（用于隐私保护）
  final bool hideAmounts;
  
  /// 货币格式器
  final NumberFormat? formatter;

  const DetailHeaderCard({
    super.key,
    required this.title,
    required this.amount,
    required this.amountLabel,
    this.amountColor,
    this.secondaryAmount,
    this.secondaryAmountLabel,
    this.secondaryAmountColor,
    this.progressPercentage,
    required this.tagColor,
    required this.tagText,
    this.hideAmounts = false,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context);
    final defaultHiddenText = localizations?.hiddenAmountText ?? '¥ ******';
    
    final currencyFormatter = formatter ?? 
        NumberFormat.currency(locale: Localizations.localeOf(context).toString(), symbol: '¥');
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                // 金额和标题
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            amountLabel,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              hideAmounts ? defaultHiddenText : currencyFormatter.format(amount),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: amountColor ?? theme.colorScheme.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // 类型标签
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: tagColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    tagText,
                    style: TextStyle(
                      color: tagColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            // 进度条（如果提供了进度百分比）
            if (progressPercentage != null) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    localizations?.paymentProgress ?? '进度',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    '${progressPercentage!.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _getProgressColor(progressPercentage!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // 进度条
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progressPercentage! / 100,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(_getProgressColor(progressPercentage!)),
                  minHeight: 8,
                ),
              ),
            ],
            
            // 额外的金额信息（如果提供了次要金额）
            if (secondaryAmount != null && secondaryAmountLabel != null) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        amountLabel,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hideAmounts ? defaultHiddenText : currencyFormatter.format(amount),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: amountColor ?? theme.colorScheme.primary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        secondaryAmountLabel!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hideAmounts ? defaultHiddenText : currencyFormatter.format(secondaryAmount!),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: secondaryAmountColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  // 根据进度获取颜色
  Color _getProgressColor(double progress) {
    if (progress >= 100) {
      return Colors.green;
    } else if (progress >= 75) {
      return Colors.green.shade600;
    } else if (progress >= 50) {
      return Colors.orange;
    } else if (progress >= 25) {
      return Colors.orange.shade700;
    } else {
      return Colors.red;
    }
  }
} 