import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/widgets/color_selector.dart';
import 'package:wallet/widgets/detail_item.dart';

/// 资产卡片组件
/// 
/// 用于显示资产账户的卡片组件，可以根据需要显示不同的信息和样式。
class AssetCard extends StatelessWidget {
  final AssetAccount account;
  final bool hideAmount;
  final VoidCallback? onTap;
  final NumberFormat? formatter;

  const AssetCard({
    super.key,
    required this.account,
    this.hideAmount = false,
    this.onTap,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final actualFormatter = formatter ?? NumberFormat.currency(symbol: '¥');
    final theme = Theme.of(context);
    
    // 获取账户颜色
    final accountColor = AccountColors.getColor(account.color);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // 账户图标
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accountColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.account_balance_wallet,
                      size: 20,
                      color: accountColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // 账户名称和分组
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (account.group != null && account.group!.isNotEmpty)
                          Text(
                            account.group!,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  // 余额
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        hideAmount ? '¥ ******' : actualFormatter.format(account.balance),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: accountColor,
                        ),
                      ),
                      if (!account.includeInAssets)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Not included in total assets',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade700,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 资产详情卡片组件
/// 
/// 用于显示资产详情的卡片组件，包含更多详细信息。
class AssetDetailCard extends StatelessWidget {
  final AssetAccount account;
  final bool hideAmount;
  final NumberFormat? formatter;

  const AssetDetailCard({
    super.key,
    required this.account,
    this.hideAmount = false,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final actualFormatter = formatter ?? NumberFormat.currency(symbol: '¥');
    final theme = Theme.of(context);
    final dateFormatter = DateFormat('yyyy-MM-dd HH:mm');
    
    // 获取账户颜色
    final accountColor = AccountColors.getColor(account.color);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 资产图标
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: accountColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet,
                size: 36,
                color: accountColor,
              ),
            ),
            const SizedBox(height: 16),
            // 资产名称
            Text(
              account.name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            // 分组
            Text(
              account.group ?? 'Default',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            // 余额标签
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Account Balance',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 余额显示
            Text(
              hideAmount ? '¥ ******' : actualFormatter.format(account.balance),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: accountColor,
              ),
            ),
            const SizedBox(height: 16),
            // 额外信息
            DetailItem(
              label: 'Include in Assets', 
              value: account.includeInAssets ? 'Yes' : 'No',
              valueColor: account.includeInAssets ? Colors.green : Colors.red
            ),
            if (account.remark != null && account.remark!.isNotEmpty)
              DetailItem(
                label: 'Remark',
                value: account.remark!,
                isMultiLine: true,
              ),
            DetailItem(
              label: 'Created Date',
              value: dateFormatter.format(account.createdAt),
            ),
            DetailItem(
              label: 'Last Updated',
              value: dateFormatter.format(account.lastUpdated),
            ),
          ],
        ),
      ),
    );
  }
} 