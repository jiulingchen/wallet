import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/screens/liability_detail_screen.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/widgets/keep_alive_wrapper.dart';
import 'package:wallet/widgets/memorizer.dart';
import 'package:wallet/utils/utils.dart';
import 'package:wallet/widgets/overview_card.dart';
import 'package:wallet/widgets/empty_state_view.dart';
import 'package:wallet/widgets/collapsible_group_card.dart';
import 'package:wallet/widgets/financial_item_card.dart';
// import 'package:wallet/widgets/widgets.dart';

// 创建一个全局的Key，用于访问LiabilityScreen的状态
final liabilityScreenKey = GlobalKey<LiabilityScreenState>();

class LiabilityScreen extends ConsumerStatefulWidget {
  // 不使用const构造函数，因为我们需要使用非常量的key
  LiabilityScreen({Key? key}) : super(key: key ?? liabilityScreenKey);

  @override
  ConsumerState<LiabilityScreen> createState() => LiabilityScreenState();
}

class LiabilityScreenState extends ConsumerState<LiabilityScreen> {
  // 添加刷新控制器
  final refreshController = GlobalKey<RefreshIndicatorState>();
  
  // 公开刷新方法，供其他组件调用
  void refreshData() {
    print("刷新方法被调用");
    refreshController.currentState?.show();
  }

  @override
  Widget build(BuildContext context) {
    // 使用watch监听liabilityServiceProvider，当数据变化时会自动刷新UI
    final liabilityService = ref.watch(liabilityServiceProvider);
    final liabilities = liabilityService.liabilities;
    final hideAmounts = liabilityService.hideAmounts;
    final l10n = AppLocalizations.of(context);
    
    // 使用Memorizer缓存格式化器，避免重复创建
    return Memorizer<NumberFormat>(
      computation: () => NumberFormat.currency(symbol: '¥'),
      builder: (context, currencyFormatter) {
        // 按分期类型分组负债
        final installmentLiabilities = liabilities.where((l) => l.isInstallment).toList();
        final nonInstallmentLiabilities = liabilities.where((l) => !l.isInstallment).toList();
        
        // 计算各类型总金额
        final installmentTotal = installmentLiabilities
            .where((l) => l.includeInLiabilities)
            .fold<double>(0, (sum, liability) => sum + liability.remainingAmount);
        final nonInstallmentTotal = nonInstallmentLiabilities
            .where((l) => l.includeInLiabilities)
            .fold<double>(0, (sum, liability) => sum + liability.remainingAmount);
            
        return KeepAliveWrapper(
          child: RefreshIndicator(
            key: refreshController,
            onRefresh: () async {
              print("执行刷新操作");
              // 刷新数据
              return liabilityService.refreshData();
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
              // 负债概览卡片
                SliverToBoxAdapter(
                  child: const LiabilityOverviewCard(),
                ),
                
                // 负债列表内容
                liabilities.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      // 使用通用的EmptyStateView组件
                      child: EmptyStateView.liability(l10n: l10n),
                    )
                  : SliverList(
                      delegate: SliverChildListDelegate([
                          // 不分期负债组
                          if (nonInstallmentLiabilities.isNotEmpty)
                          // 使用通用的CollapsibleGroupCard组件
                          CollapsibleGroupCard(
                              title: l10n?.nonInstallmentLiabilities ?? 'Non-installment Liabilities',
                            icon: Icons.account_balance,
                            color: CupertinoColors.systemOrange,
                              totalAmount: nonInstallmentTotal,
                              hideAmounts: hideAmounts,
                            itemCount: nonInstallmentLiabilities.length,
                            l10n: l10n,
                            children: nonInstallmentLiabilities.map((liability) => 
                              _buildLiabilityItem(liability, hideAmounts, l10n)
                            ).toList(),
                            ),
                          // 分期负债组
                          if (installmentLiabilities.isNotEmpty)
                          // 使用通用的CollapsibleGroupCard组件
                          CollapsibleGroupCard(
                              title: l10n?.installmentLiabilities ?? 'Installment Liabilities',
                            icon: Icons.schedule,
                            color: CupertinoColors.systemBlue,
                              totalAmount: installmentTotal,
                              hideAmounts: hideAmounts,
                            itemCount: installmentLiabilities.length,
                            l10n: l10n,
                            children: installmentLiabilities.map((liability) => 
                              _buildLiabilityItem(liability, hideAmounts, l10n)
                            ).toList(),
                          ),
                        // 添加底部填充，确保有足够的滚动空间
                        const SizedBox(height: 100),
                      ]),
                            ),
                        ],
                      ),
          ),
        );
      }
    );
  }
  
  // 构建负债项组件
  Widget _buildLiabilityItem(Liability liability, bool hideAmounts, AppLocalizations? l10n) {
    // 获取负债颜色
    Color color;
    if (liability.color != null) {
      // 如果有自定义颜色，使用自定义颜色
      color = ColorUtils.parseHexColor(liability.color, 
          liability.isInstallment ? Colors.blue : Colors.orange);
      } else {
      color = liability.isInstallment ? Colors.blue : Colors.orange;
    }
    
    // 判断负债类型和获取图标
    final remark = liability.remark?.toLowerCase() ?? '';
    final isCreditCard = remark.contains('credit card') || remark.contains('信用卡');
    final isLoan = remark.contains('loan') || remark.contains('贷款');
    
    final IconData icon = isCreditCard 
        ? Icons.credit_card
        : (isLoan ? Icons.account_balance 
           : (liability.isInstallment ? Icons.schedule : Icons.account_balance));
    
    // 计算下次还款日期的状态
    Widget? statusLabel;
    if (liability.nextPaymentDate != null) {
      final daysUntilPayment = liability.nextPaymentDate!.difference(DateTime.now()).inDays;
      
      Color statusColor;
      String statusText;
      
      if (daysUntilPayment < 0) {
        statusText = l10n?.overdue ?? 'Overdue';
        statusColor = Colors.red;
      } else if (daysUntilPayment <= 7) {
        statusText = l10n?.daysUntilDue != null ? l10n!.daysUntilDue.replaceAll('{0}', '$daysUntilPayment') : 'Due in $daysUntilPayment days';
        statusColor = Colors.orange;
      } else {
        // 对于不紧急的日期，显示下次还款日期
        statusText = '${l10n?.nextPaymentDate ?? '下次还款日'}: ${DateFormat('yyyy-MM-dd').format(liability.nextPaymentDate!)}';
        statusColor = Colors.grey.shade700;
      }
      
      // 为非紧急的日期使用更宽松的布局，确保完整显示
      if (daysUntilPayment < 0 || daysUntilPayment <= 7) {
        statusLabel = Row(
          children: [
            Icon(
              Icons.event,
              size: 12,
              color: statusColor,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: statusColor,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        );
      } else {
        // 对于下次还款日期，使用更宽松的布局
        statusLabel = Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            statusText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
            // 不使用ellipsis，允许文本换行
            maxLines: 2,
          ),
        );
      }
    }

    // 创建底部内容
    Widget? bottomContent;
    
    // 为分期负债显示更简单的进度信息
    if (liability.isInstallment) {
      // 使用简单的文本显示进度，而不是进度条
      bottomContent = Container(
        width: double.infinity,
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${l10n?.paymentProgress ?? '进度'}: ${liability.paymentProgress.toInt()}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    // 使用通用的FinancialItemCard组件，但不使用复杂的进度条
    return FinancialItemCard(
      key: ValueKey(liability.id),
      icon: icon,
      color: color,
      title: liability.name,
      description: liability.remark,
      amount: liability.remainingAmount,
      hideAmounts: hideAmounts,
      isNegative: true,
      statusLabel: statusLabel,
      bottomContent: bottomContent,
      onTap: () => _navigateToDetail(context, liability),
      showIcon: false, // 禁用图标显示
    );
  }
  
  // 导航到详情页
  void _navigateToDetail(BuildContext context, Liability liability) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LiabilityDetailScreen(liabilityId: liability.id),
          ),
        );
  }
}
