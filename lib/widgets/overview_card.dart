import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/services/providers.dart';

/// 通用概览卡片组件
class OverviewCard extends StatelessWidget {
  final String leftTitle;
  final String rightTitle;
  final double leftAmount;
  final double rightAmount;
  final bool hideAmounts;
  final IconData leftIcon;
  final IconData rightIcon;
  final Color? backgroundColor;
  final Color? textColor;
  final NumberFormat? formatter;

  const OverviewCard({
    super.key,
    required this.leftTitle,
    required this.rightTitle,
    required this.leftAmount,
    required this.rightAmount,
    this.hideAmounts = false,
    this.leftIcon = CupertinoIcons.money_dollar_circle,
    this.rightIcon = CupertinoIcons.chart_bar_alt_fill,
    this.backgroundColor,
    this.textColor = Colors.white,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormatter = formatter ?? NumberFormat.currency(symbol: '¥');
    
    // 格式化金额，如果hideAmounts为true则显示星号
    String formatAmount(double amount) {
      if (hideAmounts) {
        return '¥ ******';
      } else {
        return currencyFormatter.format(amount);
      }
    }
    
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      elevation: 4,
      shadowColor: theme.colorScheme.primary.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        height: 140, // 设置固定高度
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              backgroundColor?.withOpacity(0.8) ?? theme.colorScheme.primary.withOpacity(0.8),
              backgroundColor ?? theme.colorScheme.primary,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20), // 减少垂直内边距
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 左侧数据
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min, // 使用最小高度
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            leftIcon,
                            size: 16,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            leftTitle,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: textColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12), // 减少间距
                    Text(
                      formatAmount(leftAmount),
                      style: TextStyle(
                        fontSize: 22, // 稍微减小字体大小
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              
              // 垂直分隔线
              Container(
                height: 70,
                width: 1,
                margin: const EdgeInsets.symmetric(horizontal: 16), // 减少水平边距
                color: Colors.white.withOpacity(0.3),
              ),
              
              // 右侧数据
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min, // 使用最小高度
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            rightIcon,
                            size: 16,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            rightTitle,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: textColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12), // 减少间距
                    Text(
                      formatAmount(rightAmount),
                      style: TextStyle(
                        fontSize: 22, // 稍微减小字体大小
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 资产概览卡片组件
class AssetOverviewCard extends ConsumerWidget {
  const AssetOverviewCard({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final assetService = ref.watch(assetServiceProvider);
    final liabilityService = ref.watch(liabilityServiceProvider);
    final hideAmounts = assetService.hideAmounts;
    
    final totalAssets = assetService.totalAssets;
    final netAssets = assetService.getNetAssets(liabilityService);
    
    return OverviewCard(
      leftTitle: l10n?.totalAssets ?? 'Total Assets',
      rightTitle: l10n?.netAssets ?? 'Net Assets',
      leftAmount: totalAssets,
      rightAmount: netAssets,
      hideAmounts: hideAmounts,
      leftIcon: CupertinoIcons.money_dollar_circle,
      rightIcon: CupertinoIcons.chart_bar_alt_fill,
    );
  }
}

/// 负债概览卡片组件
class LiabilityOverviewCard extends ConsumerWidget {
  const LiabilityOverviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilityService = ref.watch(liabilityServiceProvider);
    final totalLiabilities = liabilityService.totalLiabilities;
    final totalPaid = liabilityService.totalPaid;
    final hideAmounts = liabilityService.hideAmounts;
    final l10n = AppLocalizations.of(context);
    
    return OverviewCard(
      leftTitle: l10n?.totalLiabilities ?? 'Total Liabilities',
      rightTitle: l10n?.totalPaid ?? 'Total Paid',
      leftAmount: totalLiabilities,
      rightAmount: totalPaid,
      hideAmounts: hideAmounts,
      leftIcon: CupertinoIcons.money_dollar_circle,
      rightIcon: CupertinoIcons.arrow_down_circle,
    );
  }
} 