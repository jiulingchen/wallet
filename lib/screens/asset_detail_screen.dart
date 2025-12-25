import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/screens/edit_asset_screen.dart';
import 'package:wallet/services/asset_service.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/widgets/widgets.dart';
import 'package:wallet/l10n/app_localizations.dart';

class AssetDetailScreen extends ConsumerWidget {
  final String assetId;

  const AssetDetailScreen({super.key, required this.assetId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetService = ref.watch(assetServiceProvider);
    final account = assetService.getAssetAccountById(assetId);
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');
    final dateFormatter = DateFormat('yyyy-MM-dd HH:mm');
    final hideAmounts = assetService.hideAmounts;
    final l10n = AppLocalizations.of(context);
    
    if (account == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n?.assetDetails ?? 'Asset Details')),
        body: Center(child: Text(l10n?.assetNotFound ?? 'Asset account not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.assetDetails ?? 'Asset Details'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditAssetScreen(account: account),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 资产详情卡片
            AssetDetailCard(
              account: account,
              hideAmount: hideAmounts,
              formatter: currencyFormatter,
            ),
            
            const SizedBox(height: 20),
            
            // 账户详情卡片
            DetailCard(
              title: l10n?.accountInfo ?? 'Account Information',
              children: [
                DetailItem(
                  label: l10n?.accountName ?? 'Account Name',
                  value: account.name,
                ),
                DetailItem(
                  label: l10n?.group ?? 'Group',
                  value: account.group ?? (l10n?.defaultGroup ?? 'Default'),
                ),
                DetailItem(
                  label: l10n?.includeInAssetsCalc ?? 'Include in Assets',
                  value: account.includeInAssets ? (l10n?.yes ?? 'Yes') : (l10n?.no ?? 'No'),
                  valueColor: account.includeInAssets ? Colors.green : Colors.red,
                ),
                if (account.remark != null && account.remark!.isNotEmpty)
                  DetailItem(
                    label: l10n?.remark ?? 'Remark',
                    value: account.remark!,
                    isMultiLine: true,
                  ),
                DetailItem(
                  label: l10n?.createdTime ?? 'Created Time',
                  value: dateFormatter.format(account.createdAt),
                ),
                DetailItem(
                  label: l10n?.lastUpdated ?? 'Last Updated',
                  value: dateFormatter.format(account.lastUpdated),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // 操作按钮区域
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ActionButtons.buttonGroup(
                  vertical: true,
                  buttons: [
                    ActionButtons.primaryButton(
                      label: l10n?.updateBalance ?? 'Update Balance',
                      icon: Icons.update,
                      onPressed: () {
                        _showUpdateBalanceDialog(context, account, assetService);
                      },
                    ),
                    ActionButtons.dangerButton(
                      label: l10n?.deleteAsset ?? 'Delete Account',
                      icon: Icons.delete,
                      outlined: true,
                      onPressed: () {
                        _showDeleteConfirmDialog(context, account, assetService);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateBalanceDialog(
    BuildContext context, 
    AssetAccount account, 
    AssetService assetService
  ) {
    final controller = TextEditingController(text: account.balance.toString());
    final l10n = AppLocalizations.of(context);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Text(
                  l10n?.updateBalance ?? 'Update Balance',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n?.newBalance ?? 'New Balance',
                prefixText: '¥ ',
                border: const OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 24),
            ActionButtons.buttonGroup(
              buttons: [
                ActionButtons.secondaryButton(
                  label: l10n?.cancel ?? 'Cancel',
                  onPressed: () => Navigator.pop(context),
                ),
                ActionButtons.primaryButton(
                  label: l10n?.save ?? 'Save',
                  onPressed: () {
                    final newBalance = double.tryParse(controller.text);
                    if (newBalance != null) {
                      account.updateBalance(newBalance);
                      assetService.updateAssetAccount(account);
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmDialog(
    BuildContext context, 
    AssetAccount account, 
    AssetService assetService
  ) {
    final l10n = AppLocalizations.of(context);
    
    AppBottomSheet.showConfirmation(
      context: context,
      title: l10n?.confirmDelete ?? 'Confirm Delete',
      message: l10n?.confirmDeleteAssetMessage ?? 'Are you sure you want to delete this asset account? This action cannot be undone.',
      confirmText: l10n?.delete ?? 'Delete',
      cancelText: l10n?.cancel ?? 'Cancel',
      confirmColor: Colors.red,
    ).then((confirmed) {
      if (confirmed == true) {
        assetService.deleteAssetAccount(account.id).then((_) {
          Navigator.pop(context); // 返回上一页
        });
      }
    });
  }
}
