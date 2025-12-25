import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/screens/edit_liability_screen.dart';
import 'package:wallet/screens/payment_chart_screen.dart';
import 'package:wallet/services/liability_data_notifier.dart';
import 'package:wallet/services/liability_providers.dart';
import 'package:wallet/widgets/widgets.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/utils/color_utils.dart';

/// 使用模块化服务的负债详情页面
class LiabilityDetailScreenModular extends ConsumerWidget {
  final String liabilityId;

  const LiabilityDetailScreenModular({super.key, required this.liabilityId});

  // 从十六进制颜色代码解析颜色，如果解析失败则返回默认颜色
  Color parseColor(String? hexColor, Color defaultColor) {
    return ColorUtils.parseHexColor(hexColor, defaultColor);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 使用新的模块化提供者
    final liabilityDataNotifier = ref.watch(liabilityDataProvider.notifier);
    final liabilities = ref.watch(liabilityDataProvider).liabilities;
    final paymentPlans = ref.watch(liabilityDataProvider).paymentPlans;
    final hideAmounts = ref.watch(hideLiabilityAmountsProvider);
    final l10n = AppLocalizations.of(context);
    
    // 获取当前负债
    final liability = liabilities.firstWhere(
      (l) => l.id == liabilityId, 
      orElse: () => throw Exception('找不到负债记录 ID: $liabilityId'),
    );
    
    // 获取相关的还款计划
    final liabilityPaymentPlans = paymentPlans
        .where((plan) => plan.liabilityId == liabilityId)
        .toList();
    
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');
    final dateFormatter = DateFormat('yyyy-MM-dd');

    // 负债类型相关图标和颜色
    final defaultColor = liability.isInstallment ? theme.colorScheme.primary : Colors.orange;
    final typeColor = parseColor(liability.color, defaultColor);
 
    return Scaffold(
      appBar: AppBar(
        title: Text(liability.name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.pie_chart),
            tooltip: '查看图表',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentChartScreen(liabilityId: liabilityId),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: '编辑负债',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditLiabilityScreen(liability: liability),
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
            // 负债概览卡片
            DetailHeaderCard(
              title: liability.name,
              amount: liability.remainingAmount,
              amountLabel: '剩余金额',
              amountColor: Colors.red,
              secondaryAmount: liability.totalAmount,
              secondaryAmountLabel: '总金额',
              progressPercentage: liability.isInstallment ? liability.paymentProgress : null,
              tagColor: typeColor,
              tagText: liability.isInstallment ? '分期' : '非分期',
              hideAmounts: hideAmounts,
              formatter: currencyFormatter,
            ),
            
            const SizedBox(height: 20),
            
            // 负债详情卡片
            DetailCard(
              title: '负债信息',
              children: [
                DetailItem(
                  label: '负债名称',
                  value: liability.name,
                ),
                DetailItem(
                  label: '总金额',
                  value: hideAmounts ? '¥ ******' : currencyFormatter.format(liability.totalAmount),
                ),
                DetailItem(
                  label: '剩余金额',
                  value: hideAmounts ? '¥ ******' : currencyFormatter.format(liability.remainingAmount),
                  valueColor: Colors.red,
                ),
                DetailItem(
                  label: '类型',
                  value: liability.isInstallment ? '分期' : '非分期',
                  valueColor: typeColor,
                ),
                DetailItem(
                  label: '计入负债',
                  value: liability.includeInLiabilities ? '是' : '否',
                  valueColor: liability.includeInLiabilities ? Colors.green : Colors.grey,
                ),
                if (liability.isInstallment && liability.installmentCount != null)
                  DetailItem(
                    label: '分期数',
                    value: '${liability.installmentCount}期',
                  ),
                if (liability.isInstallment && liability.installmentAmount != null)
                  DetailItem(
                    label: '每期金额',
                    value: hideAmounts ? '¥ ******' : currencyFormatter.format(liability.installmentAmount!),
                  ),
                if (liability.nextPaymentDate != null)
                  DetailItem(
                    label: '下次还款日',
                    value: dateFormatter.format(liability.nextPaymentDate!),
                    valueColor: ColorUtils.getDateProximityColor(liability.nextPaymentDate!, theme),
                  ),
                if (liability.paymentDay != null)
                  DetailItem(
                    label: '固定还款日',
                    value: '每月${liability.paymentDay}号',
                  ),
                if (liability.remark != null && liability.remark!.isNotEmpty)
                  DetailItem(
                    label: '备注',
                    value: liability.remark!,
                    isMultiLine: true,
                  ),
                DetailItem(
                  label: '创建时间',
                  value: dateFormatter.format(liability.createdAt),
                ),
                DetailItem(
                  label: '最后更新',
                  value: dateFormatter.format(liability.lastUpdated),
                ),
              ],
            ),
            
            // 还款计划（仅分期负债显示）
            if (liability.isInstallment && liabilityPaymentPlans.isNotEmpty) ...[
              const SizedBox(height: 20),
              PaymentPlanCard(
                plans: liabilityPaymentPlans,
                notifier: liabilityDataNotifier,
                currencyFormatter: currencyFormatter,
                onMarkAsPaid: (plan) => _markPlanAsPaid(context, plan, liabilityDataNotifier),
                onMarkAsUnpaid: (plan) => _markPlanAsUnpaid(context, plan, liabilityDataNotifier),
              ),
            ],
            
            // 添加删除按钮
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ActionButtons.fullWidthButton(
                label: l10n?.delete ?? '删除',
                icon: Icons.delete,
                isDanger: true,
                onPressed: () => _confirmDelete(context, liability, liabilityDataNotifier),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _markPlanAsPaid(BuildContext context, PaymentPlan plan, LiabilityDataNotifier notifier) {
    notifier.markPaymentPlanAsPaid(plan.id);
  }

  void _markPlanAsUnpaid(BuildContext context, PaymentPlan plan, LiabilityDataNotifier notifier) {
    notifier.markPaymentPlanAsUnpaid(plan.id);
  }

  void _confirmDelete(
    BuildContext context, 
    Liability liability, 
    LiabilityDataNotifier notifier
  ) {
    final l10n = AppLocalizations.of(context);
    
    ConfirmDialog.showDeleteConfirmation(
      context: context,
      message: l10n?.confirmDeleteLiabilityMessage ?? '确定要删除此负债记录吗？此操作不可撤销。',
      onConfirm: () {
        // 执行删除操作
        notifier.deleteLiability(liability.id).then((_) {
          // 显示删除成功的消息
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n?.accountDeleted ?? '负债已删除')),
          );
          // 返回上一页
          Navigator.of(context).pop();
        }).catchError((e) {
          // 显示错误消息
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n?.deleteAccountFailed ?? '删除失败'}: $e')),
          );
        });
      },
    );
  }
} 