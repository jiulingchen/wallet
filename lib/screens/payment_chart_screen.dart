import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/l10n/app_localizations.dart';

class PaymentChartScreen extends ConsumerWidget {
  final String? liabilityId; // 可选参数，如果提供则只显示特定负债的图表

  const PaymentChartScreen({super.key, this.liabilityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilityService = ref.watch(liabilityServiceProvider);
    final l10n = AppLocalizations.of(context);
    
    // 如果指定了liabilityId，则只显示该负债的图表
    Liability? liability;
    if (liabilityId != null) {
      liability = liabilityService.getLiabilityById(liabilityId!);
      if (liability == null) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n?.paymentChart ?? '还款图表')),
          body: Center(child: Text(l10n?.chartNotFound ?? '找不到该负债记录')),
        );
      }
    }

    // 如果是从负债详情页进入，显示特定负债的图表
    if (liabilityId != null) {
      String title = l10n?.paymentChart ?? '还款图表';
      if (liability != null) {
        title = (l10n?.paymentChartFor ?? '{0}的还款图表').replaceAll('{0}', liability.name);
      }
      
      return Scaffold(
        appBar: AppBar(
          title: Text(title),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              PaymentProgressTab(liabilityId: liabilityId),
              const SizedBox(height: 24),
              MonthlyTrendTab(liabilityId: liabilityId),
              const SizedBox(height: 24),
              TotalTrendTab(liabilityId: liabilityId),
            ],
          ),
        ),
      );
    }
    
    // 主页面的图表页面，显示资产和负债的综合图表，以瀑布流方式展示
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n?.assetLiabilityOverview ?? '资产和负债概览',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const AssetDistributionTab(),
          const SizedBox(height: 24),
          const LiabilityDistributionTab(),
          const SizedBox(height: 24),
          const NetWorthTrendTab(),
          const SizedBox(height: 24),
          const PaymentProgressTab(),
          const SizedBox(height: 24),
          const MonthlyTrendTab(),
          // 添加底部间距，确保滚动到底部有足够空间
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class AssetDistributionTab extends ConsumerWidget {
  const AssetDistributionTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetService = ref.watch(assetServiceProvider);
    final assets = assetService.accounts;
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    if (assets.isEmpty) {
      return Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          child: Center(child: Text(l10n?.noAssetRecords ?? '没有资产记录')),
        ),
      );
    }

    // 按分组统计资产
    final assetsByType = <String, double>{};
    for (var asset in assets) {
      final group = asset.group ?? (l10n?.defaultGroup ?? "默认");
      assetsByType[group] = (assetsByType[group] ?? 0) + asset.balance;
    }
    
    // 生成饼图数据
    final sections = <PieChartSectionData>[];
    final colors = [
      const Color(0xFF3366FF), // 主色
      const Color(0xFF00C853), // 绿色
      const Color(0xFFFF9500), // 橙色
      const Color(0xFF5E35B1), // 紫色
      const Color(0xFF039BE5), // 蓝色
      const Color(0xFFD81B60), // 粉色
      const Color(0xFFFFD600), // 黄色
      const Color(0xFF00BFA5), // 青色
    ];
    
    int colorIndex = 0;
    assetsByType.forEach((type, amount) {
      sections.add(
        PieChartSectionData(
          value: amount,
          title: type,
          color: colors[colorIndex % colors.length],
          radius: 100,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
      colorIndex++;
    });

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.assetDistribution ?? '资产分布',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${l10n?.totalAssets ?? '总资产'}: ${currencyFormatter.format(assetService.totalAssets)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 300, maxHeight: 300),
              child: PieChart(
                PieChartData(
                  sections: sections,
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  startDegreeOffset: 180,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n?.assetDetails ?? '资产明细',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...assetsByType.entries.map((entry) {
              final type = entry.key;
              final amount = entry.value;
              final color = colors[assetsByType.keys.toList().indexOf(type) % colors.length];
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(type),
                    ),
                    Text(
                      currencyFormatter.format(amount),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${(amount / assetService.totalAssets * 100).toStringAsFixed(1)}%)',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

class LiabilityDistributionTab extends ConsumerWidget {
  const LiabilityDistributionTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilityService = ref.watch(liabilityServiceProvider);
    final liabilities = liabilityService.liabilities;
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    if (liabilities.isEmpty) {
      return Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          child: Center(child: Text(l10n?.noLiabilityRecords ?? '没有负债记录')),
        ),
      );
    }

    // 按类型统计负债（分期和非分期）
    final liabilitiesByType = <String, double>{};
    for (var liability in liabilities) {
      final type = liability.isInstallment ? (l10n?.installmentType ?? '分期') : (l10n?.nonInstallmentType ?? '非分期');
      liabilitiesByType[type] = (liabilitiesByType[type] ?? 0) + liability.remainingAmount;
    }
    
    // 生成饼图数据
    final sections = <PieChartSectionData>[];
    final colors = [
      const Color(0xFFE53935), // 红色
      const Color(0xFFFF9500), // 橙色
    ];
    
    int colorIndex = 0;
    liabilitiesByType.forEach((type, amount) {
      sections.add(
        PieChartSectionData(
          value: amount,
          title: type,
          color: colors[colorIndex % colors.length],
          radius: 100,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
      colorIndex++;
    });

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.liabilityDistribution ?? '负债分布',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${l10n?.totalLiabilities ?? '总负债'}: ${currencyFormatter.format(liabilityService.totalLiabilities)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 300, maxHeight: 300),
              child: PieChart(
                PieChartData(
                  sections: sections,
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  startDegreeOffset: 180,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n?.liabilityDetails ?? '负债明细',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...liabilitiesByType.entries.map((entry) {
              final type = entry.key;
              final amount = entry.value;
              final color = colors[liabilitiesByType.values.toList().indexOf(amount) % colors.length];
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(type),
                    ),
                    Text(
                      currencyFormatter.format(amount),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${(amount / liabilityService.totalLiabilities * 100).toStringAsFixed(1)}%)',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

class NetWorthTrendTab extends ConsumerWidget {
  const NetWorthTrendTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetService = ref.watch(assetServiceProvider);
    final liabilityService = ref.watch(liabilityServiceProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    
    final totalAssets = assetService.totalAssets;
    final totalLiabilities = liabilityService.totalLiabilities;
    final netWorth = totalAssets - totalLiabilities;
    final hideAmounts = assetService.hideAmounts;
    
    final currencyFormatter = NumberFormat.currency(locale: 'zh_CN', symbol: '¥');
    
    // 格式化金额，如果hideAmounts为true则显示星号
    String formatAmount(double amount, {bool isNetAsset = false}) {
      if (hideAmounts) {
        return '¥ ******';
      } else {
        if (isNetAsset && amount < 0) {
          // 净资产为负值时不显示负号
          return currencyFormatter.format(amount.abs());
        } else {
          return currencyFormatter.format(amount);
        }
      }
    }
    
    // 生成过去12个月的净资产趋势数据（模拟数据，实际应用中应从数据库获取历史数据）
    final now = DateTime.now();
    final months = <DateTime>[];
    final assetData = <double>[];
    final liabilityData = <double>[];
    final netWorthData = <double>[];
    
    // 模拟过去12个月的数据
    for (int i = 11; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      months.add(month);
      
      // 这里使用模拟数据，实际应用中应该从数据库获取历史数据
      // 假设资产随时间略有增长，负债略有减少
      final assetFactor = 1 + (0.02 * (12 - i) / 12); // 资产增长因子
      final liabilityFactor = 1 - (0.03 * (12 - i) / 12); // 负债减少因子
      
      final monthlyAsset = totalAssets / assetFactor;
      final monthlyLiability = totalLiabilities / liabilityFactor;
      final monthlyNetWorth = monthlyAsset - monthlyLiability;
      
      assetData.add(monthlyAsset);
      liabilityData.add(monthlyLiability);
      netWorthData.add(monthlyNetWorth);
    }
    
    // 添加当前月份的实际数据
    assetData.add(totalAssets);
    liabilityData.add(totalLiabilities);
    netWorthData.add(netWorth);
    months.add(now);
    
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.netWorthTrend ?? '净资产趋势',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            _buildNetWorthItem(
              l10n?.totalAssets ?? '总资产',
              totalAssets,
              colorScheme.primary,
              hideAmounts,
              formatAmount,
              theme,
            ),
            const Divider(height: 24),
            _buildNetWorthItem(
              l10n?.totalLiabilities ?? '总负债',
              totalLiabilities,
              Colors.red,
              hideAmounts,
              formatAmount,
              theme,
            ),
            const Divider(height: 24),
            _buildNetWorthItem(
              l10n?.netAssets ?? '净资产',
              netWorth,
              netWorth >= 0 ? Colors.green : Colors.red,
              hideAmounts,
              (amount, {isNetAsset = true}) => formatAmount(amount, isNetAsset: isNetAsset),
              theme,
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 300, maxHeight: 300),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    horizontalInterval: 10000,
                    verticalInterval: 1,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                    getDrawingVerticalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index % 3 == 0 && index < months.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat('yy/MM').format(months[index]),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            NumberFormat.compact().format(value),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          );
                        },
                        reservedSize: 40,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  minX: 0,
                  maxX: (months.length - 1).toDouble(),
                  minY: netWorthData.reduce((a, b) => a < b ? a : b) < 0 
                      ? netWorthData.reduce((a, b) => a < b ? a : b) * 1.2 
                      : 0,
                  maxY: [
                    assetData.reduce((a, b) => a > b ? a : b),
                    liabilityData.reduce((a, b) => a > b ? a : b),
                    netWorthData.reduce((a, b) => a > b ? a : b)
                  ].reduce((a, b) => a > b ? a : b) * 1.2,
                  lineBarsData: [
                    // 总资产线
                    LineChartBarData(
                      spots: List.generate(
                        months.length,
                        (i) => FlSpot(i.toDouble(), assetData[i]),
                      ),
                      isCurved: true,
                      color: colorScheme.primary,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 3,
                            color: colorScheme.primary,
                            strokeWidth: 1,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: colorScheme.primary.withOpacity(0.1),
                      ),
                    ),
                    // 总负债线
                    LineChartBarData(
                      spots: List.generate(
                        months.length,
                        (i) => FlSpot(i.toDouble(), liabilityData[i]),
                      ),
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 3,
                            color: Colors.red,
                            strokeWidth: 1,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.red.withOpacity(0.1),
                      ),
                    ),
                    // 净资产线
                    LineChartBarData(
                      spots: List.generate(
                        months.length,
                        (i) => FlSpot(i.toDouble(), netWorthData[i]),
                      ),
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 3,
                            color: Colors.green,
                            strokeWidth: 1,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 图例
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(l10n?.totalAssets ?? '总资产', colorScheme.primary),
                const SizedBox(width: 16),
                _buildLegendItem(l10n?.totalLiabilities ?? '总负债', Colors.red),
                const SizedBox(width: 16),
                _buildLegendItem(l10n?.netAssets ?? '净资产', Colors.green),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
  
  Widget _buildNetWorthItem(
    String title, 
    double amount, 
    Color valueColor,
    bool hideAmounts,
    String Function(double, {bool isNetAsset}) formatAmount,
    ThemeData theme,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Text(
          formatAmount(amount),
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            color: hideAmounts ? null : valueColor,
          ),
        ),
      ],
    );
  }
}

class PaymentProgressTab extends ConsumerWidget {
  final String? liabilityId;

  const PaymentProgressTab({super.key, this.liabilityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilityService = ref.watch(liabilityServiceProvider);
    final liabilities = liabilityId != null 
        ? [liabilityService.getLiabilityById(liabilityId!)].whereType<Liability>().toList()
        : liabilityService.liabilities;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    
    if (liabilities.isEmpty) {
      return Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          child: Center(child: Text(l10n?.noLiabilityRecords ?? '没有负债记录')),
        ),
      );
    }

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.paymentProgress ?? '还款进度',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...liabilities.map((liability) => 
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (liabilities.length > 1) const Divider(height: 32),
                  if (liabilities.length > 1) 
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      child: Text(
                        liability.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (liability.isInstallment && liability.installmentCount != null) ...[
                    // 圆形进度指示器
                    Center(
                      child: SizedBox(
                        width: 150,
                        height: 150,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            PieChart(
                              PieChartData(
                                startDegreeOffset: 270,
                                sections: [
                                  PieChartSectionData(
                                    value: liability.paymentProgress,
                                    color: colorScheme.primary,
                                    radius: 20,
                                    showTitle: false,
                                  ),
                                  PieChartSectionData(
                                    value: 100 - liability.paymentProgress,
                                    color: Colors.grey.withOpacity(0.2),
                                    radius: 20,
                                    showTitle: false,
                                  ),
                                ],
                                sectionsSpace: 0,
                                centerSpaceRadius: 60,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${liability.paymentProgress.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(l10n?.paymentProgress ?? '还款进度'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // 付款信息
                    _buildPaymentInfoRow(
                      l10n?.paidAmount ?? '已还款',
                      NumberFormat.currency(locale: 'zh_CN', symbol: '¥')
                          .format(liability.totalAmount - liability.remainingAmount),
                      Colors.green,
                      theme,
                    ),
                    const SizedBox(height: 8),
                    _buildPaymentInfoRow(
                      l10n?.remainingAmount ?? '待还款',
                      NumberFormat.currency(locale: 'zh_CN', symbol: '¥')
                          .format(liability.remainingAmount),
                      Colors.red,
                      theme,
                    ),
                    const SizedBox(height: 8),
                    _buildPaymentInfoRow(
                      l10n?.totalAmount ?? '总金额',
                      NumberFormat.currency(locale: 'zh_CN', symbol: '¥')
                          .format(liability.totalAmount),
                      colorScheme.primary,
                      theme,
                    ),
                    const SizedBox(height: 8),
                    _buildPaymentInfoRow(
                      l10n?.installmentCount ?? '期数',
                      '${((liability.totalAmount - liability.remainingAmount) / (liability.totalAmount / liability.installmentCount!)).round()}/${liability.installmentCount}',
                      colorScheme.primary,
                      theme,
                    ),
                    // 添加下次还款日
                    if (liability.nextPaymentDate != null) ...[
                      const SizedBox(height: 8),
                      _buildPaymentInfoRow(
                        l10n?.nextPaymentDate ?? '下次还款日',
                        DateFormat('yyyy-MM-dd').format(liability.nextPaymentDate!),
                        colorScheme.primary,
                        theme,
                      ),
                    ],
                  ] else ...[
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32.0),
                        child: Text(l10n?.nonInstallmentType ?? '非分期负债，无还款进度图表'),
                      ),
                    ),
                  ],
                ],
              ),
            ).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfoRow(String label, String value, Color valueColor, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: valueColor,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class MonthlyTrendTab extends ConsumerWidget {
  final String? liabilityId;

  const MonthlyTrendTab({super.key, this.liabilityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilityService = ref.watch(liabilityServiceProvider);
    final plans = liabilityId != null
        ? liabilityService.getPaymentPlansByLiabilityId(liabilityId!)
        : liabilityService.paymentPlans;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    
    if (plans.isEmpty) {
      return Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          child: Center(child: Text(l10n?.noUpcomingPayments ?? '没有还款计划记录')),
        ),
      );
    }

    // 按月份分组还款计划
    final monthlyData = <DateTime, double>{};
    for (var plan in plans) {
      if (plan.isPaid && plan.paidDate != null) {
        final month = DateTime(plan.paidDate!.year, plan.paidDate!.month, 1);
        monthlyData[month] = (monthlyData[month] ?? 0) + plan.amount;
      }
    }

    // 排序月份
    final sortedMonths = monthlyData.keys.toList()..sort();
    
    // 如果没有已还款的计划，显示提示
    if (sortedMonths.isEmpty) {
      return Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          child: Center(child: Text(l10n?.noCompletedPayments ?? '暂无已还款记录')),
        ),
      );
    }

    // 生成图表数据
    final spots = <FlSpot>[];
    for (var i = 0; i < sortedMonths.length; i++) {
      final month = sortedMonths[i];
      final amount = monthlyData[month] ?? 0;
      spots.add(FlSpot(i.toDouble(), amount));
    }

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.monthlyPaymentTrend ?? '月度还款趋势',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 300, maxHeight: 300),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    horizontalInterval: 1000,
                    verticalInterval: 1,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                    getDrawingVerticalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < sortedMonths.length) {
                            final month = sortedMonths[value.toInt()];
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat('yy/MM').format(month),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            NumberFormat.compact().format(value),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          );
                        },
                        reservedSize: 40,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  minX: 0,
                  maxX: (sortedMonths.length - 1).toDouble(),
                  minY: 0,
                  maxY: spots.isEmpty ? 1000 : (spots.map((e) => e.y).reduce((a, b) => a > b ? a : b) * 1.2),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: colorScheme.primary,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: colorScheme.primary,
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: colorScheme.primary.withOpacity(0.2),
                      ),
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
}

class TotalTrendTab extends ConsumerWidget {
  final String? liabilityId;

  const TotalTrendTab({super.key, this.liabilityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilityService = ref.watch(liabilityServiceProvider);
    final liabilities = liabilityId != null 
        ? [liabilityService.getLiabilityById(liabilityId!)].whereType<Liability>().toList()
        : liabilityService.liabilities.where((l) => l.isInstallment).toList();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    if (liabilities.isEmpty) {
      return Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          child: Center(child: Text(l10n?.noLiabilityRecords ?? '没有分期负债记录')),
        ),
      );
    }

    // 计算总负债趋势
    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month - 11, 1); // 从11个月前开始
    final endDate = DateTime(now.year, now.month + 12, 1); // 到12个月后结束
    
    // 按月份生成时间点
    final months = <DateTime>[];
    var currentDate = startDate;
    while (currentDate.isBefore(endDate)) {
      months.add(currentDate);
      currentDate = DateTime(currentDate.year, currentDate.month + 1, 1);
    }

    // 计算每个月的总负债
    final totalDebtByMonth = <DateTime, double>{};
    for (var month in months) {
      double totalDebt = 0;
      
      for (var liability in liabilities) {
        if (!liability.isInstallment || liability.installmentCount == null || 
            liability.installmentAmount == null || liability.nextPaymentDate == null) {
          continue;
        }
        
        // 计算该负债在当前月的剩余金额
        final plans = liabilityService.getPaymentPlansByLiabilityId(liability.id);
        final paidPlans = plans.where((p) => p.isPaid && p.paidDate != null && p.paidDate!.isBefore(month)).toList();
        final paidAmount = paidPlans.fold(0.0, (sum, plan) => sum + plan.amount);
        final remainingAmount = liability.totalAmount - paidAmount;
        
        if (remainingAmount > 0) {
          totalDebt += remainingAmount;
        }
      }
      
      totalDebtByMonth[month] = totalDebt;
    }

    // 生成图表数据
    final spots = <FlSpot>[];
    for (var i = 0; i < months.length; i++) {
      final month = months[i];
      final amount = totalDebtByMonth[month] ?? 0;
      spots.add(FlSpot(i.toDouble(), amount));
    }

    // 确定最大值防止空列表
    final maxY = spots.isEmpty 
        ? 1000.0 
        : spots.map((e) => e.y).reduce((a, b) => a > b ? a : b) * 1.2;

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.totalLiabilityTrend ?? '总负债趋势',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 300, maxHeight: 300),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    horizontalInterval: 10000,
                    verticalInterval: 3,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                    getDrawingVerticalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index % 3 == 0 && index < months.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat('yy/MM').format(months[index]),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            NumberFormat.compact().format(value),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          );
                        },
                        reservedSize: 40,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  minX: 0,
                  maxX: (months.length - 1).toDouble(),
                  minY: 0,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(
                        show: false,
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.red.withOpacity(0.2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            _buildCurrentMonthInfo(months, totalDebtByMonth, theme, l10n),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCurrentMonthInfo(List<DateTime> months, Map<DateTime, double> totalDebtByMonth, ThemeData theme, AppLocalizations? l10n) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    final currentMonthIndex = months.indexWhere((m) => m.year == currentMonth.year && m.month == currentMonth.month);
    
    if (currentMonthIndex >= 0 && currentMonthIndex < months.length - 1) {
      final currentDebt = totalDebtByMonth[currentMonth] ?? 0;
      final nextMonth = DateTime(currentMonth.year, currentMonth.month + 1, 1);
      final nextMonthDebt = totalDebtByMonth[nextMonth] ?? 0;
      final difference = currentDebt - nextMonthDebt;
      final percentChange = currentDebt > 0 ? (difference / currentDebt * 100).abs() : 0;
      
      final isDecreasing = difference > 0;
      final color = isDecreasing ? Colors.green : Colors.red;
      
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              isDecreasing ? Icons.arrow_downward : Icons.arrow_upward,
              color: color,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${l10n?.month ?? '本月'}${l10n?.liabilities ?? '负债'}${isDecreasing ? (l10n?.decrease ?? '减少') : (l10n?.increase ?? '增加')} ${NumberFormat.compact().format(difference.abs())}'
                ' (${percentChange.toStringAsFixed(1)}%)',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    return const SizedBox.shrink();
  }
} 