import 'package:flutter/material.dart';
import 'package:wallet/l10n/app_localizations.dart';

/// 通用的空状态视图组件
/// 
/// 用于显示当列表为空时的状态，可以自定义图标、消息和颜色
class EmptyStateView extends StatelessWidget {
  /// 显示的图标
  final IconData icon;
  
  /// 显示的消息文本
  final String message;
  
  /// 本地化对象，用于国际化
  final AppLocalizations? l10n;
  
  /// 图标和文本的颜色
  final Color? color;
  
  /// 图标大小
  final double iconSize;
  
  /// 文本大小
  final double textSize;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.message,
    this.l10n,
    this.color,
    this.iconSize = 60,
    this.textSize = 18,
  });

  /// 资产页面的空状态视图
  factory EmptyStateView.asset({AppLocalizations? l10n, Key? key}) {
    return EmptyStateView(
      key: key,
      icon: Icons.account_balance_wallet_outlined,
      message: l10n?.emptyAssetMessage ?? 'No asset accounts recorded',
      l10n: l10n,
    );
  }

  /// 负债页面的空状态视图
  factory EmptyStateView.liability({AppLocalizations? l10n, Key? key}) {
    return EmptyStateView(
      key: key,
      icon: Icons.credit_card_outlined,
      message: l10n?.emptyLiabilityMessage ?? 'No liability records',
      l10n: l10n,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = color ?? theme.colorScheme.primary;
    
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: primaryColor.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                fontSize: textSize,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
} 