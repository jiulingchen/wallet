import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'dart:math' as math;

// 复利方式枚举
enum CompoundMethod {
  daily,    // 每日复利
  weekly,   // 每周复利
  monthly,  // 每月复利
  quarterly,// 每季复利
  semiAnnual,// 半年复利
  annual    // 年复利
}

class CompoundInterestCalculatorScreen extends ConsumerStatefulWidget {
  const CompoundInterestCalculatorScreen({super.key});

  @override
  ConsumerState<CompoundInterestCalculatorScreen> createState() => _CompoundInterestCalculatorScreenState();
}

class _CompoundInterestCalculatorScreenState extends ConsumerState<CompoundInterestCalculatorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final _principalFormKey = GlobalKey<FormState>();
  final _principalController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _yearsController = TextEditingController();
  final _compoundTimesController = TextEditingController(text: '12'); // 默认每年12次（每月）
  final _yearlyAdditionalDepositController = TextEditingController(text: '0'); // 每年追加本金
  
  // 复利方式
  CompoundMethod _selectedCompoundMethod = CompoundMethod.monthly;
  
  // 计算本金相关控制器
  final _targetAmountController = TextEditingController();
  final _targetYearsController = TextEditingController();
  final _targetInterestRateController = TextEditingController();
  final _targetCompoundTimesController = TextEditingController(text: '12');
  
  // 计算本金的复利方式
  CompoundMethod _targetSelectedCompoundMethod = CompoundMethod.monthly;
  
  double _futureValue = 0;
  double _totalInterest = 0;
  double _totalDeposit = 0;
  List<Map<String, dynamic>> _yearlyBreakdown = [];
  bool _hasCalculated = false;
  
  // 计算本金结果
  double _requiredPrincipal = 0;
  bool _hasCalculatedPrincipal = false;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // 根据复利方式设置复利次数
    _updateCompoundTimesFromMethod(_selectedCompoundMethod);
    _updateTargetCompoundTimesFromMethod(_targetSelectedCompoundMethod);
  }
  
  // 根据复利方式更新复利次数
  void _updateCompoundTimesFromMethod(CompoundMethod method) {
    switch (method) {
      case CompoundMethod.daily:
        _compoundTimesController.text = '365';
        break;
      case CompoundMethod.weekly:
        _compoundTimesController.text = '52';
        break;
      case CompoundMethod.monthly:
        _compoundTimesController.text = '12';
        break;
      case CompoundMethod.quarterly:
        _compoundTimesController.text = '4';
        break;
      case CompoundMethod.semiAnnual:
        _compoundTimesController.text = '2';
        break;
      case CompoundMethod.annual:
        _compoundTimesController.text = '1';
        break;
    }
  }
  
  // 根据复利方式更新计算本金选项卡的复利次数
  void _updateTargetCompoundTimesFromMethod(CompoundMethod method) {
    switch (method) {
      case CompoundMethod.daily:
        _targetCompoundTimesController.text = '365';
        break;
      case CompoundMethod.weekly:
        _targetCompoundTimesController.text = '52';
        break;
      case CompoundMethod.monthly:
        _targetCompoundTimesController.text = '12';
        break;
      case CompoundMethod.quarterly:
        _targetCompoundTimesController.text = '4';
        break;
      case CompoundMethod.semiAnnual:
        _targetCompoundTimesController.text = '2';
        break;
      case CompoundMethod.annual:
        _targetCompoundTimesController.text = '1';
        break;
    }
  }
  
  // 获取复利方式的本地化名称
  String _getCompoundMethodName(CompoundMethod method, AppLocalizations? l10n) {
    switch (method) {
      case CompoundMethod.daily:
        return '每日复利';
      case CompoundMethod.weekly:
        return '每周复利';
      case CompoundMethod.monthly:
        return '每月复利';
      case CompoundMethod.quarterly:
        return '每季复利';
      case CompoundMethod.semiAnnual:
        return '半年复利';
      case CompoundMethod.annual:
        return '年复利';
    }
  }
  
  @override
  void dispose() {
    _principalController.dispose();
    _interestRateController.dispose();
    _yearsController.dispose();
    _compoundTimesController.dispose();
    _yearlyAdditionalDepositController.dispose();
    
    _targetAmountController.dispose();
    _targetYearsController.dispose();
    _targetInterestRateController.dispose();
    _targetCompoundTimesController.dispose();
    
    _tabController.dispose();
    super.dispose();
  }
  
  void _calculate() {
    if (_formKey.currentState!.validate()) {
      final principal = double.parse(_principalController.text);
      final annualInterestRate = double.parse(_interestRateController.text) / 100;
      final years = int.parse(_yearsController.text);
      final compoundTimesPerYear = int.parse(_compoundTimesController.text);
      final yearlyAdditionalDeposit = double.parse(_yearlyAdditionalDepositController.text);
      
      // 计算复利
      _calculateCompoundInterest(
        principal: principal,
        annualInterestRate: annualInterestRate,
        years: years,
        compoundTimesPerYear: compoundTimesPerYear,
        regularDeposit: 0, // 不再使用定期存入
        yearlyAdditionalDeposit: yearlyAdditionalDeposit,
      );
      
      setState(() {
        _hasCalculated = true;
      });
    }
  }
  
  void _calculatePrincipal() {
    if (_principalFormKey.currentState!.validate()) {
      final targetAmount = double.parse(_targetAmountController.text);
      final annualInterestRate = double.parse(_targetInterestRateController.text) / 100;
      final years = int.parse(_targetYearsController.text);
      final compoundTimesPerYear = int.parse(_targetCompoundTimesController.text);
      
      // 计算所需本金
      final ratePerPeriod = annualInterestRate / compoundTimesPerYear;
      final totalPeriods = years * compoundTimesPerYear;
      
      // 直接使用复利公式的逆运算
      double requiredPrincipal = targetAmount / math.pow(1 + ratePerPeriod, totalPeriods);
      
      setState(() {
        _requiredPrincipal = requiredPrincipal;
        _hasCalculatedPrincipal = true;
      });
    }
  }
  
  void _calculateCompoundInterest({
    required double principal,
    required double annualInterestRate,
    required int years,
    required int compoundTimesPerYear,
    required double regularDeposit,
    required double yearlyAdditionalDeposit,
  }) {
    final ratePerPeriod = annualInterestRate / compoundTimesPerYear;
    final totalPeriods = years * compoundTimesPerYear;
    
    double currentValue = principal;
    double totalDeposit = principal;
    List<Map<String, dynamic>> yearlyBreakdown = [];
    
    for (int period = 1; period <= totalPeriods; period++) {
      // 计算利息
      final interest = currentValue * ratePerPeriod;
      
      // 添加定期存入金额
      currentValue += interest + regularDeposit;
      totalDeposit += regularDeposit;
      
      // 每年结束时添加追加本金
      if (period % compoundTimesPerYear == 0 && yearlyAdditionalDeposit > 0) {
        currentValue += yearlyAdditionalDeposit;
        totalDeposit += yearlyAdditionalDeposit;
      }
      
      // 每年记录一次
      if (period % compoundTimesPerYear == 0) {
        final year = period ~/ compoundTimesPerYear;
        yearlyBreakdown.add({
          'year': year,
          'value': currentValue,
          'deposit': totalDeposit,
          'interest': currentValue - totalDeposit,
        });
      }
    }
    
    setState(() {
      _futureValue = currentValue;
      _totalDeposit = totalDeposit;
      _totalInterest = currentValue - totalDeposit;
      _yearlyBreakdown = yearlyBreakdown;
    });
  }

  // 显示复利方式选择底部弹窗
  void _showCompoundMethodPicker(BuildContext context, bool isTargetTab) {
    final l10n = AppLocalizations.of(context);
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  l10n?.compoundMethod ?? '复利方式',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  shrinkWrap: true,
                  children: CompoundMethod.values.map((method) {
                    return ListTile(
                      title: Text(_getCompoundMethodName(method, l10n)),
                      trailing: (isTargetTab ? _targetSelectedCompoundMethod : _selectedCompoundMethod) == method
                          ? const Icon(Icons.check, color: Colors.blue)
                          : null,
                      onTap: () {
                        setState(() {
                          if (isTargetTab) {
                            _targetSelectedCompoundMethod = method;
                            _updateTargetCompoundTimesFromMethod(method);
                          } else {
                            _selectedCompoundMethod = method;
                            _updateCompoundTimesFromMethod(method);
                          }
                        });
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.compoundInterestCalculator ?? '复利计算器'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n?.calculateReturn ?? '计算收益'),
            Tab(text: l10n?.calculatePrincipal ?? '计算本金'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 计算收益选项卡
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 输入表单
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // 本金
                      TextFormField(
                        controller: _principalController,
                        decoration: InputDecoration(
                          labelText: l10n?.principal ?? '本金（元）',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.attach_money),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n?.pleaseEnterPrincipal ?? '请输入本金';
                          }
                          if (double.tryParse(value) == null) {
                            return l10n?.pleaseEnterValidAmount ?? '请输入有效的金额';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 存入年限
                      TextFormField(
                        controller: _yearsController,
                        decoration: InputDecoration(
                          labelText: l10n?.years ?? '存入年限',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.calendar_today),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n?.pleaseEnterYears ?? '请输入年限';
                          }
                          final years = int.tryParse(value);
                          if (years == null || years <= 0) {
                            return l10n?.pleaseEnterValidYears ?? '请输入有效的年限';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 年利率
                      TextFormField(
                        controller: _interestRateController,
                        decoration: InputDecoration(
                          labelText: l10n?.annualInterestRate ?? '年利率（%）',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.percent),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n?.pleaseEnterInterestRate ?? '请输入年利率';
                          }
                          if (double.tryParse(value) == null) {
                            return l10n?.pleaseEnterValidRate ?? '请输入有效的利率';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 复利方式
                      InkWell(
                        onTap: () => _showCompoundMethodPicker(context, false),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n?.compoundMethod ?? '复利方式',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.sync_alt),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_getCompoundMethodName(_selectedCompoundMethod, l10n)),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // 每年追加本金
                      TextFormField(
                        controller: _yearlyAdditionalDepositController,
                        decoration: InputDecoration(
                          labelText: l10n?.yearlyAdditionalDeposit ?? '每年追加本金',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.add_circle_outline),
                          hintText: '0',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // 计算按钮
                      ElevatedButton(
                        onPressed: _calculate,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                        ),
                        child: Text(l10n?.calculate ?? '计算'),
                      ),
                    ],
                  ),
                ),
                
                // 计算结果
                if (_hasCalculated) ...[
                  const SizedBox(height: 32),
                  Text(
                    l10n?.calculationResults ?? '计算结果',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  
                  // 结果卡片
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildResultRow(
                            label: l10n?.futureValue ?? '最终金额',
                            value: _futureValue,
                            isTotal: true,
                          ),
                          const Divider(),
                          _buildResultRow(
                            label: l10n?.totalDeposit ?? '存入总额',
                            value: _totalDeposit,
                          ),
                          const SizedBox(height: 8),
                          _buildResultRow(
                            label: l10n?.totalInterest ?? '利息总额',
                            value: _totalInterest,
                            isInterest: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // 年度明细
                  Text(
                    l10n?.yearlyBreakdown ?? '年度明细',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  
                  // 年度明细表格
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text(l10n?.year ?? '年')),
                          DataColumn(label: Text(l10n?.value ?? '金额')),
                          DataColumn(label: Text(l10n?.deposit ?? '存入')),
                          DataColumn(label: Text(l10n?.interest ?? '利息')),
                        ],
                        rows: _yearlyBreakdown.map((data) {
                          return DataRow(
                            cells: [
                              DataCell(Text('${data['year']}')),
                              DataCell(Text('¥${data['value'].toStringAsFixed(2)}')),
                              DataCell(Text('¥${data['deposit'].toStringAsFixed(2)}')),
                              DataCell(Text(
                                '¥${data['interest'].toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.green),
                              )),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
                
                const SizedBox(height: 32),
              ],
            ),
          ),
          
          // 计算本金选项卡
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 输入表单
                Form(
                  key: _principalFormKey,
                  child: Column(
                    children: [
                      // 最终总资产
                      TextFormField(
                        controller: _targetAmountController,
                        decoration: InputDecoration(
                          labelText: l10n?.targetAmount ?? '最终总资产（元）',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.attach_money),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n?.pleaseEnterTargetAmount ?? '请输入最终总资产';
                          }
                          if (double.tryParse(value) == null) {
                            return l10n?.pleaseEnterValidAmount ?? '请输入有效的金额';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 存入年限
                      TextFormField(
                        controller: _targetYearsController,
                        decoration: InputDecoration(
                          labelText: l10n?.years ?? '存入年限',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.calendar_today),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n?.pleaseEnterYears ?? '请输入年限';
                          }
                          final years = int.tryParse(value);
                          if (years == null || years <= 0) {
                            return l10n?.pleaseEnterValidYears ?? '请输入有效的年限';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 年利率
                      TextFormField(
                        controller: _targetInterestRateController,
                        decoration: InputDecoration(
                          labelText: l10n?.annualInterestRate ?? '年利率（%）',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.percent),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n?.pleaseEnterInterestRate ?? '请输入年利率';
                          }
                          if (double.tryParse(value) == null) {
                            return l10n?.pleaseEnterValidRate ?? '请输入有效的利率';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // 复利方式
                      InkWell(
                        onTap: () => _showCompoundMethodPicker(context, true),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n?.compoundMethod ?? '复利方式',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.sync_alt),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_getCompoundMethodName(_targetSelectedCompoundMethod, l10n)),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // 计算按钮
                      ElevatedButton(
                        onPressed: _calculatePrincipal,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                        ),
                        child: Text(l10n?.calculate ?? '计算'),
                      ),
                    ],
                  ),
                ),
                
                // 计算结果
                if (_hasCalculatedPrincipal) ...[
                  const SizedBox(height: 32),
                  Text(
                    l10n?.calculationResults ?? '计算结果',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  
                  // 结果卡片
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildResultRow(
                            label: l10n?.requiredPrincipal ?? '所需本金',
                            value: _requiredPrincipal,
                            isTotal: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildResultRow({
    required String label,
    required double value,
    bool isTotal = false,
    bool isInterest = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '¥${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: isTotal ? 20 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isInterest ? Colors.green : null,
            ),
          ),
        ],
      ),
    );
  }
} 