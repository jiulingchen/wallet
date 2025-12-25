import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/screens/asset_screen.dart';
import 'package:wallet/screens/edit_asset_screen.dart';
import 'package:wallet/services/asset_providers.dart' as asset_providers;
import 'package:wallet/services/asset_data_notifier.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/widgets/widgets.dart';
/// 使用模块化服务的资产详情页面
class AssetDetailScreenModular extends ConsumerWidget {
  final String assetId;

  const AssetDetailScreenModular({super.key, required this.assetId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetService = ref.watch(assetServiceProvider);
    final asset = assetService.getAssetAccountById(assetId);
    final l10n = AppLocalizations.of(context);
    
    if (asset == null) {
      // 资产未找到，可能已被删除
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n?.assetDetails ?? 'Asset Details'),
        ),
        body: Center(
          child: Text(l10n?.assetNotFound ?? 'Asset not found'),
        ),
      );
    }
    
    // 获取Notifier
    final assetDataNotifier = ref.watch(asset_providers.assetDataProvider.notifier);
    final hideAmounts = ref.watch(asset_providers.hideAmountsProvider);
    
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');
    
    // 获取账户颜色
    final accountColor = AccountColors.getColor(asset.color);

    return Scaffold(
      appBar: AppBar(
        title: Text(asset.name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditAssetScreen(account: asset),
                ),
              );
              
              // 如果返回了结果，可能需要刷新
              if (result == true) {
                // 由于使用了Notifier，页面会自动刷新，无需手动操作
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 余额卡片
            Padding(
              padding: const EdgeInsets.all(16),
              child: DetailHeaderCard(
                title: asset.name,
                amount: asset.balance,
                amountLabel: l10n?.accountBalance ?? '账户余额',
                amountColor: accountColor,
                tagColor: accountColor,
                tagText: asset.group ?? '资产',
                hideAmounts: hideAmounts,
                formatter: currencyFormatter,
              ),
            ),
            
            // 账户详情
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 16, bottom: 8),
              child: Text(
                l10n?.assetDetails ?? 'Asset Details',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            InfoItem(
              icon: Icons.account_balance,
              title: l10n?.accountName ?? 'Account Name',
              value: asset.name,
              color: accountColor,
            ),
            
            if (asset.group != null && asset.group!.isNotEmpty)
              InfoItem(
                icon: Icons.folder,
                title: l10n?.group ?? 'Group',
                value: asset.group!,
                color: accountColor,
              ),
            
            InfoItem(
              icon: Icons.check_circle,
              title: l10n?.includeInAssetsCalc ?? 'Include in Total',
              value: asset.includeInAssets ? (l10n?.yes ?? 'Yes') : (l10n?.no ?? 'No'),
              color: accountColor,
            ),
            
            InfoItem(
              icon: asset.isHidden ? Icons.visibility_off : Icons.visibility,
              title: l10n?.displayStatus ?? 'Display Status',
              value: asset.isHidden ? (l10n?.hidden ?? 'Hidden') : (l10n?.visible ?? 'Visible'),
              color: accountColor,
            ),
            
            if (asset.remark != null && asset.remark!.isNotEmpty)
              InfoItem(
                icon: Icons.notes,
                title: l10n?.remark ?? 'Remark',
                value: asset.remark!,
                color: accountColor,
                isMultiLine: true,
              ),
            
            // 底部操作按钮
            Padding(
              padding: const EdgeInsets.all(16),
              child: ActionButtons.fullWidthButton(
                label: l10n?.delete ?? 'Delete',
                icon: Icons.delete,
                isDanger: true,
                onPressed: () => _confirmDelete(context, asset, assetDataNotifier),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _confirmDelete(
    BuildContext context, 
    AssetAccount account, 
    AssetDataNotifier notifier
  ) {
    final l10n = AppLocalizations.of(context);
    
    ConfirmDialog.showDeleteConfirmation(
      context: context,
      message: l10n?.confirmDeleteAssetMessage ?? 'Are you sure you want to delete this asset account? This action cannot be undone.',
      onConfirm: () {
        notifier.deleteAssetAccount(account.id).then((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n?.accountDeleted ?? 'Account deleted')),
          );
          // 返回到资产主页（回到首页）
          Navigator.of(context).popUntil((route) => route.isFirst);
          
          // 触发首页的下拉刷新
          WidgetsBinding.instance.addPostFrameCallback((_) {
            // 使用GlobalKey获取AssetScreen的状态并刷新数据
            if (assetScreenKey.currentState != null) {
              assetScreenKey.currentState!.refreshData();
            }
          });
        }).catchError((e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n?.deleteAccountFailed ?? 'Delete failed'}: $e')),
          );
        });
      },
    );
  }
}
