import 'package:flutter/material.dart';
import 'package:wallet/widgets/formatted_amount_text.dart';

/// 通用的金融项目卡片组件
///
/// 用于显示资产或负债项，提供统一的卡片布局和样式
class FinancialItemCard extends StatelessWidget {
  /// 项目图标
  final IconData icon;
  
  /// 项目颜色
  final Color color;
  
  /// 项目标题
  final String title;
  
  /// 项目描述/备注
  final String? description;
  
  /// 金额
  final double amount;
  
  /// 是否隐藏金额
  final bool hideAmounts;
  
  /// 是否为负值（影响颜色显示）
  final bool isNegative;
  
  /// 点击卡片时的回调
  final VoidCallback? onTap;
  
  /// 额外的状态标签
  final Widget? statusLabel;
  
  /// 额外的底部内容
  final Widget? bottomContent;
  
  /// 是否显示右侧箭头
  final bool showArrow;
  
  /// 是否显示图标
  final bool showIcon;

  const FinancialItemCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    this.description,
    required this.amount,
    this.hideAmounts = false,
    this.isNegative = false,
    this.onTap,
    this.statusLabel,
    this.bottomContent,
    this.showArrow = true,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 图标容器（根据showIcon决定是否显示）
                  if (showIcon) ...[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withOpacity(0.1),
                      ),
                      child: Icon(
                        icon,
                        color: color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  
                  // 标题和描述
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (description != null && description!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            description!,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        
                        // 状态标签（如果有）
                        if (statusLabel != null) ...[
                          const SizedBox(height: 6),
                          statusLabel!,
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  // 金额
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FormattedAmountText(
                        amount: amount,
                        hideAmounts: hideAmounts,
                        isNegative: isNegative,
                        fontSize: 18,
                        textColor: hideAmounts ? null : color,
                      ),
                      if (showArrow) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 12,
                              color: Colors.grey.shade400,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              
              // 底部内容（如果有）
              if (bottomContent != null) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 16),
                    child: bottomContent,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
} 