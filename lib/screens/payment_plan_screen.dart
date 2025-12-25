import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/liability_service.dart';
import 'package:wallet/services/providers.dart';
import 'package:flutter/services.dart';

class PaymentPlanScreen extends ConsumerWidget {
  const PaymentPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilityService = ref.watch(liabilityServiceProvider);
    final allPlans = liabilityService.paymentPlans;
    final l10n = AppLocalizations.of(context);

    if (allPlans.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n?.paymentPlanTitle ?? '还款计划'),
          centerTitle: true,
          actions: [
            // 已还日志按钮
            IconButton(
              icon: const Icon(Icons.checklist_rtl),
              tooltip: l10n?.paymentHistory ?? '已还日志',
              onPressed: () {
                Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (context) => const PaymentLogScreen(),
                  ),
                );
              },
            ),
          ],
        ),
        body: Center(child: Text(l10n?.noUpcomingPayments ?? '没有还款计划')),
      );
    }

    // 过滤出未还款的计划
    final unPaidPlans = allPlans.where((plan) => !plan.isPaid).toList();
    
    if (unPaidPlans.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n?.paymentPlanTitle ?? '还款计划'),
          centerTitle: true,
          actions: [
            // 已还日志按钮
            IconButton(
              icon: const Icon(Icons.checklist_rtl),
              tooltip: l10n?.paymentHistory ?? '已还日志',
              onPressed: () {
                Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (context) => const PaymentLogScreen(),
                  ),
                );
              },
            ),
          ],
        ),
        body: Center(child: Text(l10n?.noUpcomingPayments ?? '没有待还款的计划，点击右上角查看已还日志')),
      );
    }

    // 按年月分组未还款计划
    final plansByMonth = _groupPlansByMonth(unPaidPlans);
    final sortedMonths = plansByMonth.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.paymentPlanTitle ?? '还款计划'),
        centerTitle: true,
        actions: [
          // 已还日志按钮
          IconButton(
            icon: const Icon(Icons.checklist_rtl),
            tooltip: l10n?.paymentHistory ?? '已还日志',
            onPressed: () {
              Navigator.push(
                context,
                CupertinoPageRoute(
                  builder: (context) => const PaymentLogScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 8),
        itemCount: sortedMonths.length,
        itemBuilder: (context, index) {
          final monthKey = sortedMonths[index];
          final plans = plansByMonth[monthKey]!;
          
          return MonthlyPaymentGroup(
            monthKey: monthKey,
            plans: plans,
            liabilityService: liabilityService,
          );
        },
      ),
    );
  }
}

// 按年月分组还款计划的辅助函数
Map<String, List<PaymentPlan>> _groupPlansByMonth(List<PaymentPlan> plans) {
  final plansByMonth = <String, List<PaymentPlan>>{};
  
  for (var plan in plans) {
    final year = plan.dueDate.year;
    final month = plan.dueDate.month;
    final monthKey = '$year-${month.toString().padLeft(2, '0')}';
    
    if (!plansByMonth.containsKey(monthKey)) {
      plansByMonth[monthKey] = [];
    }
    plansByMonth[monthKey]!.add(plan);
  }
  
  // 对每个月内的计划按到期日排序
  plansByMonth.forEach((key, monthPlans) {
    monthPlans.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  });
  
  return plansByMonth;
}

// 已还款日志页面
class PaymentLogScreen extends ConsumerWidget {
  const PaymentLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilityService = ref.watch(liabilityServiceProvider);
    final allPlans = liabilityService.paymentPlans;
    final l10n = AppLocalizations.of(context);
    
    // 只获取已还款的计划
    final paidPlans = allPlans.where((plan) => plan.isPaid && plan.paidDate != null).toList();
    
    if (paidPlans.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n?.paymentHistory ?? '已还日志'),
          centerTitle: true,
        ),
        body: Center(child: Text(l10n?.noCompletedPayments ?? '暂无已还款记录')),
      );
    }
    
    // 按到期日期的年月分组，而不是还款日期
    final plansByMonth = _groupPlansByDueMonth(paidPlans);
    final sortedMonths = plansByMonth.keys.toList()..sort((a, b) => b.compareTo(a)); // 降序排列，最近的在前
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.paymentHistory ?? '已还日志'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 8),
        itemCount: sortedMonths.length,
        itemBuilder: (context, index) {
          final monthKey = sortedMonths[index];
          final plans = plansByMonth[monthKey]!;
          
          return PaymentLogMonthGroup(
            monthKey: monthKey,
            plans: plans,
            liabilityService: liabilityService,
          );
        },
      ),
    );
  }
  
  // 按到期日期的年月分组，而不是还款日期
  Map<String, List<PaymentPlan>> _groupPlansByDueMonth(List<PaymentPlan> plans) {
    final plansByMonth = <String, List<PaymentPlan>>{};
    
    for (var plan in plans) {
      final year = plan.dueDate.year;
      final month = plan.dueDate.month;
      final monthKey = '$year-${month.toString().padLeft(2, '0')}';
      
      if (!plansByMonth.containsKey(monthKey)) {
        plansByMonth[monthKey] = [];
      }
      plansByMonth[monthKey]!.add(plan);
    }
    
    // 对每个月内的计划按还款日期排序（降序）
    plansByMonth.forEach((key, monthPlans) {
      monthPlans.sort((a, b) => (b.paidDate ?? DateTime.now()).compareTo(a.paidDate ?? DateTime.now()));
    });
    
    return plansByMonth;
  }
}

// 已还款日志月度分组
class PaymentLogMonthGroup extends StatefulWidget {
  final String monthKey;
  final List<PaymentPlan> plans;
  final LiabilityService liabilityService;

  const PaymentLogMonthGroup({
    super.key,
    required this.monthKey,
    required this.plans,
    required this.liabilityService,
  });

  @override
  State<PaymentLogMonthGroup> createState() => _PaymentLogMonthGroupState();
}

class _PaymentLogMonthGroupState extends State<PaymentLogMonthGroup> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final parts = widget.monthKey.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    
    final monthFormatter = DateFormat('yyyy-MM');
    final monthDisplay = monthFormatter.format(DateTime(year, month));
    
    // 计算月度总金额
    final totalAmount = widget.plans.fold<double>(
      0, (sum, plan) => sum + plan.amount);
    
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // 月份标题栏
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.checklist_rtl,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    monthDisplay,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '(${widget.plans.length}笔)',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        currencyFormatter.format(totalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        '已还款总额',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          
          // 已还款列表
          if (_isExpanded)
            ...widget.plans.map((plan) => PaymentLogItem(
              plan: plan,
              liabilityService: widget.liabilityService,
            )),
        ],
      ),
    );
  }
}

// 已还款日志项目
class PaymentLogItem extends StatelessWidget {
  final PaymentPlan plan;
  final LiabilityService liabilityService;

  const PaymentLogItem({
    super.key,
    required this.plan,
    required this.liabilityService,
  });

  @override
  Widget build(BuildContext context) {
    final liability = liabilityService.getLiabilityById(plan.liabilityId);
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');
    final fullDateFormatter = DateFormat('yyyy-MM-dd');
    final l10n = AppLocalizations.of(context);
    
    // 计算提前还款天数
    int daysEarly = 0;
    if (plan.paidDate != null) {
      final dueDate = DateTime(plan.dueDate.year, plan.dueDate.month, plan.dueDate.day);
      final paidDate = DateTime(plan.paidDate!.year, plan.paidDate!.month, plan.paidDate!.day);
      daysEarly = dueDate.difference(paidDate).inDays;
    }
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题行：负债名称和还款金额
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.green,
                        radius: 16,
                        child: Text(
                          '${plan.installmentNumber}',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (liability != null)
                        Expanded(
                          child: Text(
                            liability.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  currencyFormatter.format(plan.amount),
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 日期信息行
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n?.paymentDate ?? '到期日'}: ${fullDateFormatter.format(plan.dueDate)}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    if (plan.paidDate != null)
                      Text(
                        '${l10n?.paid ?? '还款日'}: ${fullDateFormatter.format(plan.paidDate!)}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                  ],
                ),
                if (daysEarly > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '提前$daysEarly天',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            // 备注信息（如果有）
            if (plan.remark != null && plan.remark!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${l10n?.remark ?? '备注'}: ${plan.remark}',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class MonthlyPaymentGroup extends StatefulWidget {
  final String monthKey;
  final List<PaymentPlan> plans;
  final LiabilityService liabilityService;

  const MonthlyPaymentGroup({
    super.key,
    required this.monthKey,
    required this.plans,
    required this.liabilityService,
  });

  @override
  State<MonthlyPaymentGroup> createState() => _MonthlyPaymentGroupState();
}

class _MonthlyPaymentGroupState extends State<MonthlyPaymentGroup> {
  bool _isExpanded = false;  // 默认展开显示

  @override
  Widget build(BuildContext context) {
    final parts = widget.monthKey.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    
    final monthFormatter = DateFormat('yyyy-MM');
    final monthDisplay = monthFormatter.format(DateTime(year, month));
    
    // 计算月度总金额
    final totalAmount = widget.plans.fold<double>(
      0, (sum, plan) => sum + plan.amount);
    
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // 月份标题栏
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    monthDisplay,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        currencyFormatter.format(totalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          
          // 还款计划列表
          if (_isExpanded)
            ...widget.plans.map((plan) => PaymentPlanListItem(
              plan: plan,
              liabilityService: widget.liabilityService,
            )),
        ],
      ),
    );
  }
}

class PaymentPlanListItem extends ConsumerWidget {
  final PaymentPlan plan;
  final LiabilityService liabilityService;
  final bool showLiabilityName;

  const PaymentPlanListItem({
    super.key,
    required this.plan,
    required this.liabilityService,
    this.showLiabilityName = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liability = liabilityService.getLiabilityById(plan.liabilityId);
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');
    final fullDateFormatter = DateFormat('yyyy-MM-dd');
    final l10n = AppLocalizations.of(context);
    
    final isOverdue = plan.isOverdue;
    final isUpcoming = plan.isUpcoming;
    
    Color? backgroundColor;
    if (plan.isPaid) {
      backgroundColor = Colors.green.shade50;
    } else if (isOverdue) {
      backgroundColor = Colors.red.shade50;
    } else if (isUpcoming) {
      backgroundColor = Colors.amber.shade50;
    }
    
    // 如果已还款，则不需要滑动功能
    if (plan.isPaid) {
      return Container(
        color: backgroundColor,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.green,
            child: Text(
              '${plan.installmentNumber}',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          title: Row(
            children: [
              if (liability != null)
                Expanded(child: Text(liability.name)),
              Text(
                fullDateFormatter.format(plan.dueDate),
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          subtitle: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: plan.paidDate != null
                  ? Text(
                      '${l10n?.paid ?? '已还款'}: ${fullDateFormatter.format(plan.paidDate!)}',
                      style: const TextStyle(color: Colors.green),
                    )
                  : Text(l10n?.paid ?? '已还款', style: const TextStyle(color: Colors.green)),
              ),
              Text(currencyFormatter.format(plan.amount)),
            ],
          ),
          trailing: const Icon(Icons.check_circle, color: Colors.green),
        ),
      );
    }
    
    // 未还款的计划支持滑动操作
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
            Text(l10n?.markAsPaid ?? '标记为已还', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        HapticFeedback.mediumImpact(); // 添加触觉反馈
        return await _showMarkAsPaidDialog(context, plan);
      },
      onDismissed: (direction) {
        // 显示成功标记的提示
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n?.syncComplete ?? '已成功标记为已还款'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      child: Container(
        color: backgroundColor,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue,
            child: Text(
              '${plan.installmentNumber}',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          title: Row(
            children: [
              if (liability != null)
                Expanded(child: Text(liability.name)),
              Text(
                fullDateFormatter.format(plan.dueDate),
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          subtitle: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isOverdue 
                      ? '${l10n?.overdue ?? '已逾期'} ${DateTime.now().difference(plan.dueDate).inDays} ${l10n?.days ?? '天'}' 
                      : isUpcoming
                          ? '${l10n?.upcomingPayments ?? '即将到期'} ${plan.dueDate.difference(DateTime.now()).inDays} ${l10n?.days ?? '天后'}'
                          : l10n?.unpaid ?? '待还款',
                  style: TextStyle(
                    color: isOverdue ? Colors.red : isUpcoming ? Colors.orange : null,
                  ),
                ),
              ),
              Text(currencyFormatter.format(plan.amount)),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.check),
            onPressed: () => _showMarkAsPaidDialog(context, plan),
          ),
        ),
      ),
    );
  }

  Future<bool?> _showMarkAsPaidDialog(BuildContext context, PaymentPlan plan) {
    final remarkController = TextEditingController();
    final l10n = AppLocalizations.of(context);
    
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 标题和关闭按钮
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n?.markAsPaid ?? '标记为已还款',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              
              // 确认信息
              Text(l10n?.confirmMarkAsPaid ?? '确认将此期还款标记为已还？'),
              const SizedBox(height: 16),
              
              // 备注输入框
              TextField(
                controller: remarkController,
                decoration: InputDecoration(
                  labelText: l10n?.remark ?? '备注信息（可选）',
                  hintText: l10n?.remarkHint ?? '例如：提前还款、银行转账等',
                  border: const OutlineInputBorder(),
                ),
                maxLines: 2,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'[^\u4e00-\u9fa5a-zA-Z0-9\s,.，。]')),
                ],
              ),
              const SizedBox(height: 24),
              
              // 确认按钮
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  // 使用备注信息
                  liabilityService.markPaymentPlanAsPaid(
                    plan.id, 
                    remark: remarkController.text.isNotEmpty ? remarkController.text : null
                  );
                  Navigator.pop(context, true);
                  
                  // 显示成功标记的提示
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n?.syncComplete ?? '已成功标记为已还款'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                  
                  // 稍等片刻后自动打开已还日志页面
                  Future.delayed(const Duration(seconds: 1), () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (context) => const PaymentLogScreen(),
                      ),
                    );
                  });
                },
                child: Text(l10n?.markAsPaid ?? '确认标记为已还款'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
