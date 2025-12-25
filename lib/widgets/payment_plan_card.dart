import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/liability_data_notifier.dart';
import '../l10n/app_localizations.dart';
import 'package:wallet/widgets/status_tag.dart';
import 'package:wallet/widgets/progress_indicator_card.dart';
import 'package:wallet/widgets/circle_number.dart';

/// 还款计划卡片组件
///
/// 显示一组还款计划，包括还款进度和各期状态
class PaymentPlanCard extends StatelessWidget {
  /// 标题
  final String? title;
  
  /// 还款计划列表
  final List<PaymentPlan> plans;
  
  /// 状态管理器
  final LiabilityDataNotifier notifier;
  
  /// 货币格式化器
  final NumberFormat currencyFormatter;
  
  /// 是否显示进度条
  final bool showProgressIndicator;
  
  /// 自定义标记为已付回调
  final Function(PaymentPlan)? onMarkAsPaid;
  
  /// 自定义标记为未付回调
  final Function(PaymentPlan)? onMarkAsUnpaid;

  const PaymentPlanCard({
    super.key,
    this.title,
    required this.plans,
    required this.notifier,
    required this.currencyFormatter,
    this.showProgressIndicator = true,
    this.onMarkAsPaid,
    this.onMarkAsUnpaid,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    // 计算已付清的计划数量
    final totalPlans = plans.length;
    final paidPlans = plans.where((plan) => plan.isPaid).length;
    
    // 计算进度百分比
    final progressPercentage = totalPlans > 0 
        ? (paidPlans / totalPlans * 100).toDouble() 
        : 0.0;
    
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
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
                  title ?? (l10n?.paymentSchedule ?? '还款计划'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  l10n?.paidCount.replaceAll('{0}', '$paidPlans').replaceAll('{1}', '$totalPlans') ?? '已还 $paidPlans/$totalPlans 期',
                  style: TextStyle(
                    color: paidPlans == totalPlans ? Colors.green : Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            // 进度条（如果设置了显示）
            if (showProgressIndicator && totalPlans > 0) ...[
              const SizedBox(height: 16),
              ProgressIndicatorCard(
                progressPercentage: progressPercentage,
                label: l10n?.paymentProgress ?? '还款进度',
                padding: EdgeInsets.zero,
                backgroundColor: Colors.transparent,
              ),
            ],
            
            const SizedBox(height: 20),
            
            // 还款计划列表
            if (plans.isNotEmpty) ...[
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: plans.length,
                itemBuilder: (context, index) {
                  final plan = plans[index];
                  final dueDate = plan.dueDate;
                  final now = DateTime.now();
                  final isPastDue = !plan.isPaid && now.isAfter(dueDate);
                  
                  // 根据还款状态和日期设置颜色
                  Color statusColor;
                  if (plan.isPaid) {
                    statusColor = Colors.green;
                  } else if (isPastDue) {
                    statusColor = Colors.red;
                  } else {
                    final daysUntilDue = dueDate.difference(now).inDays;
                    statusColor = daysUntilDue <= 7 ? Colors.orange : theme.colorScheme.primary;
                  }
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        // 期数指示器
                        plan.isPaid 
                            ? CircleNumber.success(number: index + 1)
                            : (isPastDue 
                                ? CircleNumber.error(number: index + 1, showErrorIcon: false)
                                : CircleNumber.pending(number: index + 1)
                              ),
                        const SizedBox(width: 12),
                        // 计划详情
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat.yMd(Localizations.localeOf(context).toString()).format(plan.dueDate),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: statusColor,
                                    ),
                                  ),
                                  Text(
                                    currencyFormatter.format(plan.amount),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // 状态标签
                                  _buildStatusTag(plan, isPastDue, l10n),
                                  if (plan.paidDate != null)
                                    Text(
                                      '${l10n?.paymentDate ?? '支付日期'}: ${DateFormat.yMd(Localizations.localeOf(context).toString()).format(plan.paidDate!)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // 支付状态切换
                        if (!plan.isPaid)
                          IconButton(
                            icon: const Icon(Icons.check_circle_outline),
                            color: Colors.grey,
                            onPressed: () {
                              if (onMarkAsPaid != null) {
                                onMarkAsPaid!(plan);
                              } else {
                                _markPlanAsPaid(plan);
                              }
                            },
                          )
                        else
                          IconButton(
                            icon: const Icon(Icons.check_circle),
                            color: Colors.green,
                            onPressed: () {
                              if (onMarkAsUnpaid != null) {
                                onMarkAsUnpaid!(plan);
                              } else {
                                _markPlanAsUnpaid(plan);
                              }
                            },
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  /// 构建状态标签
  Widget _buildStatusTag(PaymentPlan plan, bool isPastDue, AppLocalizations? l10n) {
    if (plan.isPaid) {
      return StatusTag.success(
        text: l10n?.statusPaid ?? '已还款',
        icon: Icons.check_circle,
        size: StatusTagSize.small,
      );
    } else if (isPastDue) {
      return StatusTag.error(
        text: l10n?.statusOverdue ?? '已逾期',
        icon: Icons.warning,
        size: StatusTagSize.small,
      );
    } else {
      final now = DateTime.now();
      final daysUntilDue = plan.dueDate.difference(now).inDays;
      
      if (daysUntilDue <= 7) {
        return StatusTag.warning(
          text: l10n?.statusUpcoming ?? '即将到期',
          icon: Icons.access_time,
          size: StatusTagSize.small,
        );
      } else {
        return StatusTag.neutral(
          text: l10n?.statusPending ?? '待还款',
          icon: Icons.schedule,
          size: StatusTagSize.small,
        );
      }
    }
  }
  
  /// 标记计划为已还款
  void _markPlanAsPaid(PaymentPlan plan) {
    notifier.markPaymentPlanAsPaid(plan.id);
  }
  
  /// 标记计划为未还款
  void _markPlanAsUnpaid(PaymentPlan plan) {
    notifier.markPaymentPlanAsUnpaid(plan.id);
  }
} 