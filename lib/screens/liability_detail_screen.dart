import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/screens/edit_liability_screen.dart';
import 'package:wallet/screens/payment_chart_screen.dart';
import 'package:wallet/screens/liability_screen.dart';
import 'package:wallet/services/liability_service.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/widgets/widgets.dart';
import 'package:wallet/l10n/app_localizations.dart';

class LiabilityDetailScreen extends ConsumerWidget {
  final String liabilityId;

  const LiabilityDetailScreen({super.key, required this.liabilityId});

  // 从十六进制颜色代码解析颜色，如果解析失败则返回默认颜色
  Color parseColor(String? hexColor, Color defaultColor) {
    return ColorUtils.parseHexColor(hexColor, defaultColor);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilityService = ref.watch(liabilityServiceProvider);
    final liability = liabilityService.getLiabilityById(liabilityId);
    final theme = Theme.of(context);
    final hideAmounts = liabilityService.hideAmounts;
    final l10n = AppLocalizations.of(context);
    
    // 如果找不到负债记录，显示错误页面
    if (liability == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n?.liabilityDetail ?? '负债详情')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text(l10n?.liabilityNotFound ?? '找不到该负债记录', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              Text('ID: $liabilityId', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n?.cancel ?? '返回'),
              ),
            ],
          ),
        ),
      );
    }

    // 获取还款计划
    final paymentPlans = liabilityService.getPaymentPlansByLiabilityId(liabilityId);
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
            tooltip: l10n?.charts ?? '查看图表',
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
            tooltip: l10n?.edit ?? '编辑负债',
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
            _buildHeaderCard(context, liability, currencyFormatter, typeColor, hideAmounts),
            
            const SizedBox(height: 20),
            
            // 负债详情卡片
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.liabilityInfo ?? '负债信息',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildDetailItem(context, l10n?.liabilityName ?? '负债名称', liability.name),
                    _buildDetailItem(
                      context, 
                      l10n?.totalAmount ?? '总金额', 
                      hideAmounts ? '¥ ******' : currencyFormatter.format(liability.totalAmount)
                    ),
                    _buildDetailItem(
                      context, 
                      l10n?.remainingAmount ?? '剩余金额', 
                      hideAmounts ? '¥ ******' : currencyFormatter.format(liability.remainingAmount),
                      valueColor: Colors.red
                    ),
                    _buildDetailItem(
                      context, 
                      l10n?.type ?? '类型', 
                      liability.isInstallment ? (l10n?.installmentType ?? '分期') : (l10n?.nonInstallmentType ?? '非分期'),
                      valueColor: typeColor
                    ),
                    
                    _buildDetailItem(
                      context, 
                      l10n?.includeInLiabilitiesCalc ?? '计入负债', 
                      liability.includeInLiabilities ? (l10n?.yes ?? '是') : (l10n?.no ?? '否'),
                      valueColor: liability.includeInLiabilities ? Colors.green : Colors.grey
                    ),
                    
                    if (liability.isInstallment && liability.installmentCount != null)
                      _buildDetailItem(context, l10n?.installmentCount ?? '分期数', '${liability.installmentCount}${l10n?.month ?? '期'}'),
                      
                    if (liability.isInstallment && liability.installmentAmount != null)
                      _buildDetailItem(
                        context, 
                        l10n?.installmentAmount ?? '每期金额', 
                        hideAmounts ? '¥ ******' : currencyFormatter.format(liability.installmentAmount!)
                      ),
                      
                    if (liability.nextPaymentDate != null)
                      _buildDetailItem(
                        context, 
                        l10n?.nextPaymentDate ?? '下次还款日', 
                        DateFormat.yMd(Localizations.localeOf(context).toString()).format(liability.nextPaymentDate!),
                        valueColor: _getDateColor(liability.nextPaymentDate!, theme)
                      ),
                      
                    if (liability.paymentDay != null)
                      _buildDetailItem(context, l10n?.fixedPaymentDay ?? '固定还款日', '${l10n?.month ?? '每月'}${liability.paymentDay}${l10n?.day ?? '号'}'),
                      
                    if (liability.remark != null && liability.remark!.isNotEmpty)
                      _buildDetailItem(context, l10n?.remark ?? '备注', liability.remark!),
                      
                    _buildDetailItem(context, l10n?.createdTime ?? '创建时间', dateFormatter.format(liability.createdAt)),
                    _buildDetailItem(context, l10n?.lastUpdated ?? '最后更新', dateFormatter.format(liability.lastUpdated)),
                  ],
                ),
              ),
            ),
            
            // 还款计划（仅分期负债显示）
            if (liability.isInstallment && paymentPlans.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildPaymentPlanCard(context, paymentPlans, currencyFormatter, liabilityService),
            ],
            
            // 添加删除按钮
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ActionButtons.fullWidthButton(
                label: l10n?.delete ?? '删除',
                icon: Icons.delete,
                isDanger: true,
                onPressed: () => _confirmDelete(context, liability, liabilityService),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 根据日期计算颜色（接近还款日期显示警告色）
  Color? _getDateColor(DateTime date, ThemeData theme) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    
    if (difference < 0) {
      return Colors.red; // 已逾期
    } else if (difference <= 7) {
      return Colors.orange; // 即将到期
    } else {
      return theme.colorScheme.primary; // 正常
    }
  }

  Widget _buildHeaderCard(
    BuildContext context, 
    Liability liability, 
    NumberFormat formatter,
    Color typeColor,
    bool hideAmounts
  ) {
    final theme = Theme.of(context);
    final paymentProgress = liability.paymentProgress;
    final l10n = AppLocalizations.of(context);
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                // 金额和类型标签
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        liability.name,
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
                            '${l10n?.remainingAmount ?? '剩余金额'}:',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              hideAmounts ? '¥ ******' : formatter.format(liability.remainingAmount),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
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
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    liability.isInstallment ? (l10n?.installmentType ?? '分期') : (l10n?.nonInstallmentType ?? '非分期'),
                    style: TextStyle(
                      color: typeColor,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            
            // 进度条（仅分期负债显示）
            if (liability.isInstallment) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n?.paymentProgress ?? '还款进度',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    '${paymentProgress.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _getProgressColor(paymentProgress),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // 进度条
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: paymentProgress / 100,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(_getProgressColor(paymentProgress)),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 16),
              // 还款金额统计
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.paidAmount ?? '已还款',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hideAmounts ? '¥ ******' : formatter.format(liability.totalAmount - liability.remainingAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n?.totalAmount ?? '总金额',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hideAmounts ? '¥ ******' : formatter.format(liability.totalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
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

  Widget _buildDetailItem(BuildContext context, String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentPlanCard(
    BuildContext context, 
    List<PaymentPlan> plans, 
    NumberFormat formatter,
    LiabilityService service
  ) {
    final theme = Theme.of(context);
    final totalPlans = plans.length;
    final paidPlans = plans.where((plan) => plan.isPaid).length;
    final unpaidPlans = plans.where((plan) => !plan.isPaid).length;
    final l10n = AppLocalizations.of(context);
    
    // 使用字符串替换参数
    String paidCountText = (l10n?.paidCount ?? '已还 {0}/{1} 期')
        .replaceAll('{0}', '$paidPlans')
        .replaceAll('{1}', '$totalPlans');
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n?.paymentSchedule ?? '还款计划',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  paidCountText,
                  style: TextStyle(
                    color: paidPlans == totalPlans ? Colors.green : Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            // 添加操作提示，只有当有未还款的项目时才显示
            if (unpaidPlans > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n?.swipeToMarkAsPaid ?? '点击或向左滑动可以标记为已还款',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.primary,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            
            // 还款计划列表
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: plans.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final plan = plans[index];
                return _buildPaymentPlanItem(context, plan, index, formatter, service);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentPlanItem(
    BuildContext context, 
    PaymentPlan plan, 
    int index,
    NumberFormat formatter,
    LiabilityService service
  ) {
    final isOverdue = plan.isOverdue;
    final isUpcoming = plan.isUpcoming;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    // 状态颜色
    Color statusColor;
    String statusText;
    IconData statusIcon;
    
    if (plan.isPaid) {
      statusColor = Colors.green;
      statusText = plan.paidDate != null 
          ? '${l10n?.statusPaid ?? '已还款'}: ${DateFormat.yMd(Localizations.localeOf(context).toString()).format(plan.paidDate!)}'
          : (l10n?.statusPaid ?? '已还款');
      statusIcon = Icons.check_circle;
    } else if (isOverdue) {
      statusColor = Colors.red;
      final daysOverdue = DateTime.now().difference(plan.dueDate).inDays;
      statusText = (l10n?.daysOverdue ?? '已逾期 {0} 天').replaceAll('{0}', '$daysOverdue');
      statusIcon = Icons.warning;
    } else if (isUpcoming) {
      statusColor = Colors.orange;
      final daysUntilDue = plan.dueDate.difference(DateTime.now()).inDays;
      statusText = (l10n?.daysUntilDue ?? '即将到期 {0} 天后').replaceAll('{0}', '$daysUntilDue');
      statusIcon = Icons.access_time;
    } else {
      statusColor = Colors.grey;
      statusText = l10n?.statusPending ?? '待还款';
      statusIcon = Icons.schedule;
    }
    
    // 已还款状态下，不显示滑动删除按钮
    if (plan.isPaid) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '${plan.installmentNumber}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                DateFormat.yMd(Localizations.localeOf(context).toString()).format(plan.dueDate),
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              NumberFormat.currency(locale: Localizations.localeOf(context).toString(), symbol: '¥').format(plan.amount),
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.green,
              ),
            ),
          ],
        ),
        subtitle: Row(
          children: [
            Icon(statusIcon, size: 14, color: statusColor),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.check_circle, color: Colors.green),
      );
    }
    
    // 未还款状态，显示滑动删除按钮
    return Dismissible(
      key: Key('payment-plan-${plan.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.green,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check, color: Colors.white),
            const SizedBox(height: 4),
            Text(l10n?.markAsComplete ?? '标记为已还', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
      // 添加滑动动画和触觉反馈
      dismissThresholds: const {DismissDirection.endToStart: 0.3},
      confirmDismiss: (direction) async {
        HapticFeedback.mediumImpact(); // 添加触觉反馈
        return await AppBottomSheet.show<bool>(
          context: context,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 标题和关闭按钮
                Row(
                  children: [
                    Text(
                      l10n?.confirmPayment ?? '确认还款',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context, false),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // 还款信息
                Row(
                  children: [
                    Text('${l10n?.paymentNumber ?? '还款期数'}: ', style: TextStyle(color: Colors.grey[600])),
                    Expanded(
                      child: Text('${plan.installmentNumber}', style: const TextStyle(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                Row(
                  children: [
                    Text('${l10n?.paymentAmountDetail ?? '还款金额'}: ', style: TextStyle(color: Colors.grey[600])),
                    Expanded(
                      child: Text(
                        NumberFormat.currency(locale: Localizations.localeOf(context).toString(), symbol: '¥').format(plan.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                Row(
                  children: [
                    Text('${l10n?.paymentDateDetail ?? '还款日期'}: ', style: TextStyle(color: Colors.grey[600])),
                    Expanded(
                      child: Text(
                        DateFormat.yMd(Localizations.localeOf(context).toString()).format(plan.dueDate),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                Text(l10n?.confirmMarkAsComplete ?? '确认已完成这期的还款？', 
                  style: const TextStyle(fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 24),
                
                // 按钮组
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(l10n?.cancel ?? '取消'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(l10n?.confirm ?? '确认'),
                      ),
                    ),
                  ],
                ),
                
                // 底部安全区域
                SizedBox(height: MediaQuery.of(context).viewPadding.bottom),
              ],
            ),
          ),
        );
      },
      onDismissed: (direction) {
        service.markPaymentPlanAsPaid(plan.id);
        AppSnackBar.showSuccess(context, l10n?.statusPaid ?? '已成功标记为已还款');
      },
      child: InkWell(
        onTap: () => _showMarkAsPaidDialog(context, plan, service),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${plan.installmentNumber}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat.yMd(Localizations.localeOf(context).toString()).format(plan.dueDate),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                NumberFormat.currency(locale: Localizations.localeOf(context).toString(), symbol: '¥').format(plan.amount),
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          subtitle: Row(
            children: [
              Icon(statusIcon, size: 14, color: statusColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          trailing: Icon(
            Icons.chevron_left,
            color: Colors.grey.shade400,
            size: 20,
          ),
        ),
      ),
    );
  }

  void _showMarkAsPaidDialog(BuildContext context, PaymentPlan plan, LiabilityService service) {
    HapticFeedback.lightImpact(); // 添加轻微触觉反馈
    final l10n = AppLocalizations.of(context);
    
    AppBottomSheet.show<bool>(
      context: context,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 标题和关闭按钮
            Row(
              children: [
                Text(
                  l10n?.markAsComplete ?? '标记为已还款',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context, false),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 还款信息
            Row(
              children: [
                Text('${l10n?.paymentNumber ?? '还款期数'}: ', style: TextStyle(color: Colors.grey[600])),
                Expanded(
                  child: Text('${plan.installmentNumber}', style: const TextStyle(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Row(
              children: [
                Text('${l10n?.paymentAmountDetail ?? '还款金额'}: ', style: TextStyle(color: Colors.grey[600])),
                Expanded(
                  child: Text(
                    NumberFormat.currency(locale: Localizations.localeOf(context).toString(), symbol: '¥').format(plan.amount),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Row(
              children: [
                Text('${l10n?.paymentDateDetail ?? '还款日期'}: ', style: TextStyle(color: Colors.grey[600])),
                Expanded(
                  child: Text(
                    DateFormat.yMd(Localizations.localeOf(context).toString()).format(plan.dueDate),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            Text(l10n?.confirmMarkAsComplete ?? '确认将此期还款标记为已还？', 
              style: const TextStyle(fontSize: 16),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 24),
            
            // 按钮组
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(l10n?.cancel ?? '取消'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(l10n?.confirm ?? '确认'),
                  ),
                ),
              ],
            ),
            
            // 底部安全区域
            SizedBox(height: MediaQuery.of(context).viewPadding.bottom),
          ],
        ),
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        service.markPaymentPlanAsPaid(plan.id);
        AppSnackBar.showSuccess(context, l10n?.statusPaid ?? '已成功标记为已还款');
      }
    });
  }

  // 确认删除负债
  void _confirmDelete(
    BuildContext context, 
    Liability liability, 
    LiabilityService service
  ) {
    final l10n = AppLocalizations.of(context);
    AppBottomSheet.showConfirmation(
      context: context,
      title: l10n?.confirmDelete ?? '确认删除',
      message: l10n?.confirmDeleteLiabilityMessage ?? '确定要删除这个负债吗？此操作不可恢复。',
      confirmText: l10n?.delete ?? '删除',
      cancelText: l10n?.cancel ?? '取消',
      confirmColor: Colors.red,
    ).then((confirmed) {
      if (confirmed == true) {
        // 先导航回首页，然后再删除负债
        Navigator.of(context).popUntil((route) => route.isFirst);
        
        // 删除负债
        service.deleteLiability(liability.id).then((_) {
          // 确保数据已经更新
          service.refreshData();
          
          // 显示删除成功提示
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n?.accountDeleted ?? '负债已删除')),
          );
          
          // 触发首页的下拉刷新
          WidgetsBinding.instance.addPostFrameCallback((_) {
            // 使用GlobalKey获取LiabilityScreen的状态并刷新数据
            if (liabilityScreenKey.currentState != null) {
              liabilityScreenKey.currentState!.refreshData();
            } else {
              // 如果无法通过key获取状态，则直接刷新数据
              service.refreshData();
            }
          });
        }).catchError((e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n?.deleteAccountFailed ?? '删除失败'}: $e')),
          );
        });
      }
    });
  }
} 