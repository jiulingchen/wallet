import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'dart:math';

// 贷款类型枚举
enum LoanType {
  commercial, // 商业贷款
  housingFund, // 公积金贷款
  combined    // 组合贷款
}

// 计算方式枚举
enum CalculationMethod {
  byLoanAmount, // 按贷款金额
  byHousePrice  // 按房屋总价
}

class MortgageCalculatorScreen extends ConsumerStatefulWidget {
  const MortgageCalculatorScreen({super.key});

  @override
  ConsumerState<MortgageCalculatorScreen> createState() => _MortgageCalculatorScreenState();
}

class _MortgageCalculatorScreenState extends ConsumerState<MortgageCalculatorScreen> with SingleTickerProviderStateMixin {
  // 当前选择的贷款类型
  LoanType _currentLoanType = LoanType.commercial;
  
  // TabController用于管理Tab切换
  late TabController _tabController;
  
  // 贷款期限选项列表（年数和对应期数）
  final List<Map<String, dynamic>> _loanTermOptions = [
    {'years': 1, 'months': 12},
    {'years': 2, 'months': 24},
    {'years': 3, 'months': 36},
    {'years': 5, 'months': 60},
    {'years': 10, 'months': 120},
    {'years': 15, 'months': 180},
    {'years': 20, 'months': 240},
    {'years': 25, 'months': 300},
    {'years': 30, 'months': 360},
  ];
  
  // 商业贷款参数
  final _commercialFormKey = GlobalKey<FormState>();
  final _commercialLoanAmountController = TextEditingController();
  int _commercialLoanTerm = 30; // 默认30年
  final _commercialInterestRateController = TextEditingController(text: '4.30'); // 默认商贷利率4.30%
  CalculationMethod _commercialCalculationMethod = CalculationMethod.byLoanAmount;
  final _commercialHousePriceController = TextEditingController();
  final _commercialDownPaymentRatioController = TextEditingController(text: '30'); // 默认首付30%
  bool _isCommercialEqualPayment = true; // 等额本息
  DateTime _commercialFirstPaymentDate = DateTime.now().add(const Duration(days: 30)); // 默认一个月后首次还款
  
  // 公积金贷款参数
  final _housingFundFormKey = GlobalKey<FormState>();
  final _housingFundLoanAmountController = TextEditingController();
  int _housingFundLoanTerm = 30; // 默认30年
  final _housingFundInterestRateController = TextEditingController(text: '3.10'); // 默认公积金利率3.10%
  CalculationMethod _housingFundCalculationMethod = CalculationMethod.byLoanAmount;
  final _housingFundHousePriceController = TextEditingController();
  final _housingFundDownPaymentRatioController = TextEditingController(text: '30'); // 默认首付30%
  bool _isHousingFundEqualPayment = true; // 等额本息
  DateTime _housingFundFirstPaymentDate = DateTime.now().add(const Duration(days: 30)); // 默认一个月后首次还款
  
  // 组合贷款参数
  final _combinedFormKey = GlobalKey<FormState>();
  final _combinedCommercialLoanAmountController = TextEditingController();
  final _combinedHousingFundLoanAmountController = TextEditingController();
  int _combinedLoanTerm = 30; // 默认30年
  final _combinedCommercialInterestRateController = TextEditingController(text: '4.30');
  final _combinedHousingFundInterestRateController = TextEditingController(text: '3.10');
  bool _isCombinedEqualPayment = true; // 等额本息
  DateTime _combinedFirstPaymentDate = DateTime.now().add(const Duration(days: 30)); // 默认一个月后首次还款
  
  // 计算结果
  double _monthlyPayment = 0;
  double _totalPayment = 0;
  double _totalInterest = 0;
  List<Map<String, dynamic>> _paymentSchedule = [];
  bool _hasCalculated = false;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          switch (_tabController.index) {
            case 0:
              _currentLoanType = LoanType.commercial;
              break;
            case 1:
              _currentLoanType = LoanType.housingFund;
              break;
            case 2:
              _currentLoanType = LoanType.combined;
              break;
          }
          _hasCalculated = false;
        });
      }
    });
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    
    // 商业贷款控制器
    _commercialLoanAmountController.dispose();
    _commercialInterestRateController.dispose();
    _commercialHousePriceController.dispose();
    _commercialDownPaymentRatioController.dispose();
    
    // 公积金贷款控制器
    _housingFundLoanAmountController.dispose();
    _housingFundInterestRateController.dispose();
    _housingFundHousePriceController.dispose();
    _housingFundDownPaymentRatioController.dispose();
    
    // 组合贷款控制器
    _combinedCommercialLoanAmountController.dispose();
    _combinedHousingFundLoanAmountController.dispose();
    _combinedCommercialInterestRateController.dispose();
    _combinedHousingFundInterestRateController.dispose();
    
    super.dispose();
  }
  
  void _calculate() {
    // 根据当前贷款类型调用对应的计算方法
    switch (_currentLoanType) {
      case LoanType.commercial:
        if (!_commercialFormKey.currentState!.validate()) return;
        _calculateCommercialLoan();
        break;
      case LoanType.housingFund:
        if (!_housingFundFormKey.currentState!.validate()) return;
        _calculateHousingFundLoan();
        break;
      case LoanType.combined:
        if (!_combinedFormKey.currentState!.validate()) return;
        _calculateCombinedLoan();
        break;
    }
    
    setState(() {
      _hasCalculated = true;
    });
  }
  
  // 计算商业贷款
  void _calculateCommercialLoan() {
    double loanAmount;
    
    // 根据计算方式确定贷款金额
    if (_commercialCalculationMethod == CalculationMethod.byLoanAmount) {
      loanAmount = double.parse(_commercialLoanAmountController.text);
    } else {
      // 按房屋总价计算
      final housePrice = double.parse(_commercialHousePriceController.text);
      final downPaymentRatio = double.parse(_commercialDownPaymentRatioController.text) / 100;
      loanAmount = housePrice * (1 - downPaymentRatio);
    }
    
    final loanTerm = _commercialLoanTerm * 12; // 转换为月
    final annualInterestRate = double.parse(_commercialInterestRateController.text) / 100;
    final monthlyInterestRate = annualInterestRate / 12;
    
    if (_isCommercialEqualPayment) {
      // 等额本息计算
      _calculateEqualPayment(loanAmount, loanTerm, monthlyInterestRate);
    } else {
      // 等额本金计算
      _calculateEqualPrincipal(loanAmount, loanTerm, monthlyInterestRate);
    }
  }
  
  // 计算公积金贷款
  void _calculateHousingFundLoan() {
    double loanAmount;
    
    // 根据计算方式确定贷款金额
    if (_housingFundCalculationMethod == CalculationMethod.byLoanAmount) {
      loanAmount = double.parse(_housingFundLoanAmountController.text);
    } else {
      // 按房屋总价计算
      final housePrice = double.parse(_housingFundHousePriceController.text);
      final downPaymentRatio = double.parse(_housingFundDownPaymentRatioController.text) / 100;
      loanAmount = housePrice * (1 - downPaymentRatio);
    }
    
    final loanTerm = _housingFundLoanTerm * 12; // 转换为月
    final annualInterestRate = double.parse(_housingFundInterestRateController.text) / 100;
    final monthlyInterestRate = annualInterestRate / 12;
    
    if (_isHousingFundEqualPayment) {
      // 等额本息计算
      _calculateEqualPayment(loanAmount, loanTerm, monthlyInterestRate);
    } else {
      // 等额本金计算
      _calculateEqualPrincipal(loanAmount, loanTerm, monthlyInterestRate);
    }
  }
  
  // 计算组合贷款
  void _calculateCombinedLoan() {
    if (!_combinedFormKey.currentState!.validate()) return;
    
    double commercialLoanAmount;
    double housingFundLoanAmount;
    
    // 直接使用贷款金额方式计算
    commercialLoanAmount = double.parse(_combinedCommercialLoanAmountController.text);
    housingFundLoanAmount = double.parse(_combinedHousingFundLoanAmountController.text);
    
    final loanTerm = _combinedLoanTerm * 12; // 转换为月
    final commercialAnnualRate = double.parse(_combinedCommercialInterestRateController.text) / 100;
    final housingFundAnnualRate = double.parse(_combinedHousingFundInterestRateController.text) / 100;
    final commercialMonthlyRate = commercialAnnualRate / 12;
    final housingFundMonthlyRate = housingFundAnnualRate / 12;
    
    // 分别计算商业贷款和公积金贷款的月供
    double commercialMonthlyPayment = 0;
    double housingFundMonthlyPayment = 0;
    double totalPayment = 0;
    double totalInterest = 0;
    
    if (_isCombinedEqualPayment) {
      // 等额本息计算
      // 计算商业贷款部分
      commercialMonthlyPayment = commercialLoanAmount * commercialMonthlyRate * 
          pow(1 + commercialMonthlyRate, loanTerm) / 
          (pow(1 + commercialMonthlyRate, loanTerm) - 1);
      
      // 计算公积金贷款部分
      housingFundMonthlyPayment = housingFundLoanAmount * housingFundMonthlyRate * 
          pow(1 + housingFundMonthlyRate, loanTerm) / 
          (pow(1 + housingFundMonthlyRate, loanTerm) - 1);
      
      // 计算总还款额和总利息
      final commercialTotalPayment = commercialMonthlyPayment * loanTerm;
      final housingFundTotalPayment = housingFundMonthlyPayment * loanTerm;
      totalPayment = commercialTotalPayment + housingFundTotalPayment;
      totalInterest = totalPayment - (commercialLoanAmount + housingFundLoanAmount);
      
      // 合并两部分的月供
      _monthlyPayment = commercialMonthlyPayment + housingFundMonthlyPayment;
      _totalPayment = totalPayment;
      _totalInterest = totalInterest;
      
      // 生成还款计划
      _paymentSchedule = _generateCombinedEqualPaymentSchedule(
        commercialLoanAmount, housingFundLoanAmount, 
        loanTerm, commercialMonthlyRate, housingFundMonthlyRate,
        commercialMonthlyPayment, housingFundMonthlyPayment
      );
    } else {
      // 等额本金计算
      _calculateCombinedEqualPrincipal(
        commercialLoanAmount, housingFundLoanAmount,
        loanTerm, commercialMonthlyRate, housingFundMonthlyRate
      );
    }
  }
  
  // 组合贷款等额本金计算
  void _calculateCombinedEqualPrincipal(
    double commercialLoanAmount, double housingFundLoanAmount,
    int loanTerm, double commercialMonthlyRate, double housingFundMonthlyRate
  ) {
    // 计算每月应还本金
    final commercialMonthlyPrincipal = commercialLoanAmount / loanTerm;
    final housingFundMonthlyPrincipal = housingFundLoanAmount / loanTerm;
    
    double totalPayment = 0;
    List<Map<String, dynamic>> schedule = [];
    
    for (int i = 1; i <= loanTerm; i++) {
      // 计算商业贷款部分
      final commercialRemainingPrincipal = commercialLoanAmount - commercialMonthlyPrincipal * (i - 1);
      final commercialMonthlyInterest = commercialRemainingPrincipal * commercialMonthlyRate;
      final commercialPayment = commercialMonthlyPrincipal + commercialMonthlyInterest;
      
      // 计算公积金贷款部分
      final housingFundRemainingPrincipal = housingFundLoanAmount - housingFundMonthlyPrincipal * (i - 1);
      final housingFundMonthlyInterest = housingFundRemainingPrincipal * housingFundMonthlyRate;
      final housingFundPayment = housingFundMonthlyPrincipal + housingFundMonthlyInterest;
      
      // 合计
      final totalMonthlyPayment = commercialPayment + housingFundPayment;
      totalPayment += totalMonthlyPayment;
      
      if (i <= 12 || i == loanTerm || i % 12 == 0) {
        schedule.add({
          'month': i,
          'payment': totalMonthlyPayment,
          'principal': commercialMonthlyPrincipal + housingFundMonthlyPrincipal,
          'interest': commercialMonthlyInterest + housingFundMonthlyInterest,
          'remainingPrincipal': (commercialRemainingPrincipal - commercialMonthlyPrincipal) + 
                               (housingFundRemainingPrincipal - housingFundMonthlyPrincipal),
          'commercialPayment': commercialPayment,
          'housingFundPayment': housingFundPayment,
        });
      }
    }
    
    final totalInterest = totalPayment - (commercialLoanAmount + housingFundLoanAmount);
    final firstMonthPayment = (commercialMonthlyPrincipal + commercialLoanAmount * commercialMonthlyRate) +
                             (housingFundMonthlyPrincipal + housingFundLoanAmount * housingFundMonthlyRate);
    
    setState(() {
      _monthlyPayment = firstMonthPayment; // 第一个月的还款额
      _totalPayment = totalPayment;
      _totalInterest = totalInterest;
      _paymentSchedule = schedule;
    });
  }
  
  // 生成组合贷款等额本息的还款计划
  List<Map<String, dynamic>> _generateCombinedEqualPaymentSchedule(
    double commercialLoanAmount, double housingFundLoanAmount,
    int loanTerm, double commercialMonthlyRate, double housingFundMonthlyRate,
    double commercialMonthlyPayment, double housingFundMonthlyPayment
  ) {
    List<Map<String, dynamic>> schedule = [];
    double commercialRemainingPrincipal = commercialLoanAmount;
    double housingFundRemainingPrincipal = housingFundLoanAmount;
    
    for (int i = 1; i <= loanTerm; i++) {
      // 计算商业贷款部分
      final commercialMonthlyInterest = commercialRemainingPrincipal * commercialMonthlyRate;
      final commercialMonthlyPrincipal = commercialMonthlyPayment - commercialMonthlyInterest;
      commercialRemainingPrincipal -= commercialMonthlyPrincipal;
      
      // 计算公积金贷款部分
      final housingFundMonthlyInterest = housingFundRemainingPrincipal * housingFundMonthlyRate;
      final housingFundMonthlyPrincipal = housingFundMonthlyPayment - housingFundMonthlyInterest;
      housingFundRemainingPrincipal -= housingFundMonthlyPrincipal;
      
      if (i <= 12 || i == loanTerm || i % 12 == 0) {
        schedule.add({
          'month': i,
          'payment': commercialMonthlyPayment + housingFundMonthlyPayment,
          'principal': commercialMonthlyPrincipal + housingFundMonthlyPrincipal,
          'interest': commercialMonthlyInterest + housingFundMonthlyInterest,
          'remainingPrincipal': commercialRemainingPrincipal + housingFundRemainingPrincipal,
          'commercialPayment': commercialMonthlyPayment,
          'housingFundPayment': housingFundMonthlyPayment,
        });
      }
    }
    
    return schedule;
  }
  
  // 保留原有的单一贷款计算方法，供商业贷款和公积金贷款使用
  void _calculateEqualPayment(double loanAmount, int loanTerm, double monthlyInterestRate) {
    // 等额本息公式：每月还款额 = 贷款本金 × 月利率 × (1+月利率)^还款月数 / [(1+月利率)^还款月数 - 1]
    final monthlyPayment = loanAmount * monthlyInterestRate * pow(1 + monthlyInterestRate, loanTerm) / 
                          (pow(1 + monthlyInterestRate, loanTerm) - 1);
    
    final totalPayment = monthlyPayment * loanTerm;
    final totalInterest = totalPayment - loanAmount;
    
    setState(() {
      _monthlyPayment = monthlyPayment;
      _totalPayment = totalPayment;
      _totalInterest = totalInterest;
      _paymentSchedule = _generateEqualPaymentSchedule(loanAmount, loanTerm, monthlyInterestRate, monthlyPayment);
    });
  }
  
  void _calculateEqualPrincipal(double loanAmount, int loanTerm, double monthlyInterestRate) {
    // 等额本金公式：每月还款额 = (贷款本金 / 还款月数) + (贷款本金 - 已归还本金累计额) × 月利率
    final monthlyPrincipal = loanAmount / loanTerm;
    double totalPayment = 0;
    List<Map<String, dynamic>> schedule = [];
    
    for (int i = 1; i <= loanTerm; i++) {
      final remainingPrincipal = loanAmount - monthlyPrincipal * (i - 1);
      final monthlyInterest = remainingPrincipal * monthlyInterestRate;
      final payment = monthlyPrincipal + monthlyInterest;
      totalPayment += payment;
      
      if (i <= 12 || i == loanTerm || i % 12 == 0) {
        schedule.add({
          'month': i,
          'payment': payment,
          'principal': monthlyPrincipal,
          'interest': monthlyInterest,
          'remainingPrincipal': remainingPrincipal - monthlyPrincipal,
        });
      }
    }
    
    final totalInterest = totalPayment - loanAmount;
    final firstMonthPayment = monthlyPrincipal + loanAmount * monthlyInterestRate;
    
    setState(() {
      _monthlyPayment = firstMonthPayment; // 第一个月的还款额
      _totalPayment = totalPayment;
      _totalInterest = totalInterest;
      _paymentSchedule = schedule;
    });
  }
  
  List<Map<String, dynamic>> _generateEqualPaymentSchedule(
    double loanAmount, int loanTerm, double monthlyInterestRate, double monthlyPayment) {
    List<Map<String, dynamic>> schedule = [];
    double remainingPrincipal = loanAmount;
    
    for (int i = 1; i <= loanTerm; i++) {
      final monthlyInterest = remainingPrincipal * monthlyInterestRate;
      final monthlyPrincipal = monthlyPayment - monthlyInterest;
      remainingPrincipal -= monthlyPrincipal;
      
      if (i <= 12 || i == loanTerm || i % 12 == 0) {
        schedule.add({
          'month': i,
          'payment': monthlyPayment,
          'principal': monthlyPrincipal,
          'interest': monthlyInterest,
          'remainingPrincipal': remainingPrincipal,
        });
      }
    }
    
    return schedule;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.mortgageCalculator ?? '房贷计算器'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
          tabs: const [
            Tab(
              height: 56,
              icon: Icon(Icons.account_balance),
              text: '商业贷款',
            ),
            Tab(
              height: 56,
              icon: Icon(Icons.home),
              text: '公积金贷款',
            ),
            Tab(
              height: 56,
              icon: Icon(Icons.merge_type),
              text: '组合贷款',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 商业贷款表单
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildCommercialLoanForm(l10n),
                
                const SizedBox(height: 24),
                
                // 计算按钮
                ElevatedButton(
                  onPressed: _calculate,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: Text(l10n?.calculate ?? 'Calculate'),
                ),
                
                // 显示计算结果
                if (_hasCalculated && _currentLoanType == LoanType.commercial)
                  _buildCalculationResults(l10n),
              ],
            ),
          ),
          
          // 公积金贷款表单
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHousingFundLoanForm(l10n),
                
                const SizedBox(height: 24),
                
                // 计算按钮
                ElevatedButton(
                  onPressed: _calculate,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: Text(l10n?.calculate ?? 'Calculate'),
                ),
                
                // 显示计算结果
                if (_hasCalculated && _currentLoanType == LoanType.housingFund)
                  _buildCalculationResults(l10n),
              ],
            ),
          ),
          
          // 组合贷款表单
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildCombinedLoanForm(l10n),
                
                const SizedBox(height: 24),
                
                // 计算按钮
                ElevatedButton(
                  onPressed: _calculate,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: Text(l10n?.calculate ?? 'Calculate'),
                ),
                
                // 显示计算结果
                if (_hasCalculated && _currentLoanType == LoanType.combined)
                  _buildCalculationResults(l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // 提取计算结果显示为独立方法
  Widget _buildCalculationResults(AppLocalizations? l10n) {
    // 根据当前贷款类型获取首次还款日期
    final DateTime firstPaymentDate = _currentLoanType == LoanType.commercial 
        ? _commercialFirstPaymentDate 
        : (_currentLoanType == LoanType.housingFund 
            ? _housingFundFirstPaymentDate 
            : _combinedFirstPaymentDate);
            
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            l10n?.calculationResults ?? '计算结果',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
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
                  label: (_currentLoanType == LoanType.commercial && _isCommercialEqualPayment) ||
                         (_currentLoanType == LoanType.housingFund && _isHousingFundEqualPayment) ||
                         (_currentLoanType == LoanType.combined && _isCombinedEqualPayment)
                      ? (l10n?.monthlyPayment ?? '月供') 
                      : (l10n?.firstMonthlyPayment ?? '首月还款额'),
                  value: _monthlyPayment,
                  isTotal: true,
                ),
                const Divider(),
                _buildResultRow(
                  label: l10n?.totalPayment ?? '总还款额',
                  value: _totalPayment,
                ),
                const SizedBox(height: 8),
                _buildResultRow(
                  label: l10n?.totalInterest ?? '总利息',
                  value: _totalInterest,
                  isInterest: true,
                ),
                const Divider(),
                // 添加首次还款日期显示
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '首次还款日期',
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      '${firstPaymentDate.year}-${firstPaymentDate.month.toString().padLeft(2, '0')}-${firstPaymentDate.day.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // 还款计划标题和提示
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                l10n?.mortgagePaymentSchedule ?? '还款计划',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                '首次还款日期: ${firstPaymentDate.year}-${firstPaymentDate.month.toString().padLeft(2, '0')}-${firstPaymentDate.day.toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        
        // 还款计划表格
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(l10n?.month ?? '月份')),
                DataColumn(label: Text('还款日')),
                DataColumn(label: Text(l10n?.payment ?? '月供')),
                DataColumn(label: Text(l10n?.principal ?? '本金')),
                DataColumn(label: Text(l10n?.interest ?? '利息')),
                DataColumn(label: Text(l10n?.remainingPrincipal ?? '剩余本金')),
              ],
              rows: _paymentSchedule.map((data) {
                // 计算每期的还款日期
                final monthNumber = data['month'] as int;
                final paymentDate = DateTime(
                  firstPaymentDate.year,
                  firstPaymentDate.month + monthNumber - 1,
                  firstPaymentDate.day,
                );
                
                return DataRow(
                  cells: [
                    DataCell(Text('${data['month']}')),
                    DataCell(Text('${paymentDate.month.toString().padLeft(2, '0')}-${paymentDate.day.toString().padLeft(2, '0')}')),
                    DataCell(Text('¥${data['payment'].toStringAsFixed(2)}')),
                    DataCell(Text('¥${data['principal'].toStringAsFixed(2)}')),
                    DataCell(Text(
                      '¥${data['interest'].toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.green),
                    )),
                    DataCell(Text('¥${data['remainingPrincipal'].toStringAsFixed(2)}')),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
        
        const SizedBox(height: 32),
      ],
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
  
  // 构建商业贷款表单
  Widget _buildCommercialLoanForm(AppLocalizations? l10n) {
    return Form(
      key: _commercialFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 计算方式选择
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                    child: Text(
                      '计算方式',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<CalculationMethod>(
                          title: const Text('按贷款金额'),
                          value: CalculationMethod.byLoanAmount,
                          groupValue: _commercialCalculationMethod,
                          onChanged: (value) {
                            setState(() {
                              _commercialCalculationMethod = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<CalculationMethod>(
                          title: const Text('按房屋总价'),
                          value: CalculationMethod.byHousePrice,
                          groupValue: _commercialCalculationMethod,
                          onChanged: (value) {
                            setState(() {
                              _commercialCalculationMethod = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 根据计算方式显示不同的输入表单
          if (_commercialCalculationMethod == CalculationMethod.byLoanAmount)
            // 贷款金额输入
            TextFormField(
              controller: _commercialLoanAmountController,
              decoration: InputDecoration(
                labelText: l10n?.loanAmount ?? '贷款金额（¥）',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.attach_money),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n?.pleaseEnterLoanAmount ?? '请输入贷款金额';
                }
                if (double.tryParse(value) == null) {
                  return l10n?.pleaseEnterValidAmount ?? '请输入有效的金额';
                }
                return null;
              },
            )
          else
            // 按房屋总价计算时的输入
            Column(
              children: [
                // 房屋总价输入
                TextFormField(
                  controller: _commercialHousePriceController,
                  decoration: const InputDecoration(
                    labelText: '房屋总价（¥）',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.home),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入房屋总价';
                    }
                    if (double.tryParse(value) == null) {
                      return '请输入有效的金额';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // 首付比例输入
                TextFormField(
                  controller: _commercialDownPaymentRatioController,
                  decoration: const InputDecoration(
                    labelText: '首付比例（%）',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.percent),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入首付比例';
                    }
                    final ratio = double.tryParse(value);
                    if (ratio == null || ratio < 0 || ratio >= 100) {
                      return '请输入有效的比例（0-100）';
                    }
                    return null;
                  },
                ),
              ],
            ),
          
          const SizedBox(height: 16),
          
          // 贷款期限选择器（点击底部弹出）
          InkWell(
            onTap: () => _showCommercialLoanTermPicker(),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: '贷款期限',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 显示当前选择的贷款期限
                  Text(
                    '${_commercialLoanTerm}年(${_commercialLoanTerm * 12}期)',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 首次还款日期选择
          InkWell(
            onTap: () => _showCommercialFirstPaymentDatePicker(),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: '首次还款日期',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.event),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_commercialFirstPaymentDate.year}-${_commercialFirstPaymentDate.month.toString().padLeft(2, '0')}-${_commercialFirstPaymentDate.day.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 年利率
          TextFormField(
            controller: _commercialInterestRateController,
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
          
          // 还款方式选择
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0, top: 8.0),
                    child: Text(
                      '还款方式',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('等额本息'),
                          value: true,
                          groupValue: _isCommercialEqualPayment,
                          onChanged: (value) {
                            setState(() {
                              _isCommercialEqualPayment = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('等额本金'),
                          value: false,
                          groupValue: _isCommercialEqualPayment,
                          onChanged: (value) {
                            setState(() {
                              _isCommercialEqualPayment = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 构建公积金贷款表单
  Widget _buildHousingFundLoanForm(AppLocalizations? l10n) {
    return Form(
      key: _housingFundFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 计算方式选择
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                    child: Text(
                      '计算方式',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<CalculationMethod>(
                          title: const Text('按贷款金额'),
                          value: CalculationMethod.byLoanAmount,
                          groupValue: _housingFundCalculationMethod,
                          onChanged: (value) {
                            setState(() {
                              _housingFundCalculationMethod = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<CalculationMethod>(
                          title: const Text('按房屋总价'),
                          value: CalculationMethod.byHousePrice,
                          groupValue: _housingFundCalculationMethod,
                          onChanged: (value) {
                            setState(() {
                              _housingFundCalculationMethod = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 根据计算方式显示不同的输入表单
          if (_housingFundCalculationMethod == CalculationMethod.byLoanAmount)
            // 贷款金额输入
            TextFormField(
              controller: _housingFundLoanAmountController,
              decoration: InputDecoration(
                labelText: l10n?.loanAmount ?? '贷款金额（¥）',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.attach_money),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n?.pleaseEnterLoanAmount ?? '请输入贷款金额';
                }
                if (double.tryParse(value) == null) {
                  return l10n?.pleaseEnterValidAmount ?? '请输入有效的金额';
                }
                return null;
              },
            )
          else
            // 按房屋总价计算时的输入
            Column(
              children: [
                // 房屋总价输入
                TextFormField(
                  controller: _housingFundHousePriceController,
                  decoration: const InputDecoration(
                    labelText: '房屋总价（¥）',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.home),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入房屋总价';
                    }
                    if (double.tryParse(value) == null) {
                      return '请输入有效的金额';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // 首付比例输入
                TextFormField(
                  controller: _housingFundDownPaymentRatioController,
                  decoration: const InputDecoration(
                    labelText: '首付比例（%）',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.percent),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入首付比例';
                    }
                    final ratio = double.tryParse(value);
                    if (ratio == null || ratio < 0 || ratio >= 100) {
                      return '请输入有效的比例（0-100）';
                    }
                    return null;
                  },
                ),
              ],
            ),
          
          const SizedBox(height: 16),
          
          // 贷款期限选择器（点击底部弹出）
          InkWell(
            onTap: () => _showHousingFundLoanTermPicker(),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: '贷款期限',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 显示当前选择的贷款期限
                  Text(
                    '${_housingFundLoanTerm}年(${_housingFundLoanTerm * 12}期)',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 首次还款日期选择
          InkWell(
            onTap: () => _showHousingFundFirstPaymentDatePicker(),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: '首次还款日期',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.event),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_housingFundFirstPaymentDate.year}-${_housingFundFirstPaymentDate.month.toString().padLeft(2, '0')}-${_housingFundFirstPaymentDate.day.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 年利率
          TextFormField(
            controller: _housingFundInterestRateController,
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
          
          // 还款方式选择
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0, top: 8.0),
                    child: Text(
                      '还款方式',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('等额本息'),
                          value: true,
                          groupValue: _isHousingFundEqualPayment,
                          onChanged: (value) {
                            setState(() {
                              _isHousingFundEqualPayment = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('等额本金'),
                          value: false,
                          groupValue: _isHousingFundEqualPayment,
                          onChanged: (value) {
                            setState(() {
                              _isHousingFundEqualPayment = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 构建组合贷款表单
  Widget _buildCombinedLoanForm(AppLocalizations? l10n) {
    return Form(
      key: _combinedFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 商业贷款金额
          TextFormField(
            controller: _combinedCommercialLoanAmountController,
            decoration: const InputDecoration(
              labelText: '商业贷款金额（¥）',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.attach_money),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '请输入商业贷款金额';
              }
              if (double.tryParse(value) == null) {
                return '请输入有效的金额';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // 公积金贷款金额
          TextFormField(
            controller: _combinedHousingFundLoanAmountController,
            decoration: const InputDecoration(
              labelText: '公积金贷款金额（¥）',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.attach_money),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '请输入公积金贷款金额';
              }
              if (double.tryParse(value) == null) {
                return '请输入有效的金额';
              }
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          // 贷款期限选择器（点击底部弹出）
          InkWell(
            onTap: () => _showCombinedLoanTermPicker(),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: '贷款期限',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 显示当前选择的贷款期限
                  Text(
                    '${_combinedLoanTerm}年(${_combinedLoanTerm * 12}期)',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 首次还款日期选择
          InkWell(
            onTap: () => _showCombinedFirstPaymentDatePicker(),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: '首次还款日期',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.event),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_combinedFirstPaymentDate.year}-${_combinedFirstPaymentDate.month.toString().padLeft(2, '0')}-${_combinedFirstPaymentDate.day.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 商业贷款年利率
          TextFormField(
            controller: _combinedCommercialInterestRateController,
            decoration: const InputDecoration(
              labelText: '商业贷款年利率（%）',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.percent),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '请输入商业贷款年利率';
              }
              if (double.tryParse(value) == null) {
                return '请输入有效的利率';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // 公积金贷款年利率
          TextFormField(
            controller: _combinedHousingFundInterestRateController,
            decoration: const InputDecoration(
              labelText: '公积金贷款年利率（%）',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.percent),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '请输入公积金贷款年利率';
              }
              if (double.tryParse(value) == null) {
                return '请输入有效的利率';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // 还款方式选择
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0, top: 8.0),
                    child: Text(
                      '还款方式',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('等额本息'),
                          value: true,
                          groupValue: _isCombinedEqualPayment,
                          onChanged: (value) {
                            setState(() {
                              _isCombinedEqualPayment = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('等额本金'),
                          value: false,
                          groupValue: _isCombinedEqualPayment,
                          onChanged: (value) {
                            setState(() {
                              _isCombinedEqualPayment = value!;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 商业贷款期限选择
  void _showCommercialLoanTermPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const Text(
                    '选择贷款期限',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('确定'),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: _loanTermOptions.length,
                  itemBuilder: (context, index) {
                    final option = _loanTermOptions[index];
                    final years = option['years'] as int;
                    final months = option['months'] as int;
                    
                    return ListTile(
                      title: Center(
                        child: Text(
                          '$years年($months期)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: _commercialLoanTerm == years 
                                ? FontWeight.bold 
                                : FontWeight.normal,
                            color: _commercialLoanTerm == years 
                                ? Colors.blue 
                                : null,
                          ),
                        ),
                      ),
                      trailing: _commercialLoanTerm == years 
                          ? const Icon(Icons.check_circle, color: Colors.blue)
                          : null,
                      onTap: () {
                        setState(() {
                          _commercialLoanTerm = years;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  // 公积金贷款期限选择
  void _showHousingFundLoanTermPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const Text(
                    '选择贷款期限',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('确定'),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: _loanTermOptions.length,
                  itemBuilder: (context, index) {
                    final option = _loanTermOptions[index];
                    final years = option['years'] as int;
                    final months = option['months'] as int;
                    
                    return ListTile(
                      title: Center(
                        child: Text(
                          '$years年($months期)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: _housingFundLoanTerm == years 
                                ? FontWeight.bold 
                                : FontWeight.normal,
                            color: _housingFundLoanTerm == years 
                                ? Colors.blue 
                                : null,
                          ),
                        ),
                      ),
                      trailing: _housingFundLoanTerm == years 
                          ? const Icon(Icons.check_circle, color: Colors.blue)
                          : null,
                      onTap: () {
                        setState(() {
                          _housingFundLoanTerm = years;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  // 组合贷款期限选择
  void _showCombinedLoanTermPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const Text(
                    '选择贷款期限',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('确定'),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: _loanTermOptions.length,
                  itemBuilder: (context, index) {
                    final option = _loanTermOptions[index];
                    final years = option['years'] as int;
                    final months = option['months'] as int;
                    
                    return ListTile(
                      title: Center(
                        child: Text(
                          '$years年($months期)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: _combinedLoanTerm == years 
                                ? FontWeight.bold 
                                : FontWeight.normal,
                            color: _combinedLoanTerm == years 
                                ? Colors.blue 
                                : null,
                          ),
                        ),
                      ),
                      trailing: _combinedLoanTerm == years 
                          ? const Icon(Icons.check_circle, color: Colors.blue)
                          : null,
                      onTap: () {
                        setState(() {
                          _combinedLoanTerm = years;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 商业贷款首次还款日期选择
  void _showCommercialFirstPaymentDatePicker() {
    // 准备年份、月份和日期数据
    final now = DateTime.now();
    // 生成前后30年的年份列表
    final years = List.generate(61, (index) => now.year - 30 + index);
    final months = List.generate(12, (index) => index + 1);
    final days = List.generate(31, (index) => index + 1);
    
    // 找到当前选择的年月日在列表中的索引
    int selectedYearIndex = years.indexOf(_commercialFirstPaymentDate.year);
    if (selectedYearIndex < 0) selectedYearIndex = 30; // 默认选择当前年份
    
    int selectedMonthIndex = _commercialFirstPaymentDate.month - 1;
    int selectedDayIndex = _commercialFirstPaymentDate.day - 1;
    if (selectedDayIndex >= days.length) selectedDayIndex = days.length - 1;
    
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 250,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const Text(
                    '选择首次还款日期',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        // 更新选择的日期（保证日期有效）
                        final year = years[selectedYearIndex];
                        final month = months[selectedMonthIndex];
                        final maxDays = DateTime(year, month + 1, 0).day;
                        final day = days[selectedDayIndex] > maxDays ? maxDays : days[selectedDayIndex];
                        
                        _commercialFirstPaymentDate = DateTime(year, month, day);
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('确定'),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: Row(
                  children: [
                    // 年份选择器
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(initialItem: selectedYearIndex),
                        onSelectedItemChanged: (index) {
                          selectedYearIndex = index;
                        },
                        children: years.map((year) => Center(
                          child: Text('$year年', style: const TextStyle(fontSize: 16)),
                        )).toList(),
                      ),
                    ),
                    // 月份选择器
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(initialItem: selectedMonthIndex),
                        onSelectedItemChanged: (index) {
                          selectedMonthIndex = index;
                        },
                        children: months.map((month) => Center(
                          child: Text('$month月', style: const TextStyle(fontSize: 16)),
                        )).toList(),
                      ),
                    ),
                    // 日期选择器
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(initialItem: selectedDayIndex),
                        onSelectedItemChanged: (index) {
                          selectedDayIndex = index;
                        },
                        children: days.map((day) => Center(
                          child: Text('$day日', style: const TextStyle(fontSize: 16)),
                        )).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  // 公积金贷款首次还款日期选择
  void _showHousingFundFirstPaymentDatePicker() {
    // 准备年份、月份和日期数据
    final now = DateTime.now();
    // 生成前后30年的年份列表
    final years = List.generate(61, (index) => now.year - 30 + index);
    final months = List.generate(12, (index) => index + 1);
    final days = List.generate(31, (index) => index + 1);
    
    // 找到当前选择的年月日在列表中的索引
    int selectedYearIndex = years.indexOf(_housingFundFirstPaymentDate.year);
    if (selectedYearIndex < 0) selectedYearIndex = 30; // 默认选择当前年份
    
    int selectedMonthIndex = _housingFundFirstPaymentDate.month - 1;
    int selectedDayIndex = _housingFundFirstPaymentDate.day - 1;
    if (selectedDayIndex >= days.length) selectedDayIndex = days.length - 1;
    
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 250,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const Text(
                    '选择首次还款日期',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        // 更新选择的日期（保证日期有效）
                        final year = years[selectedYearIndex];
                        final month = months[selectedMonthIndex];
                        final maxDays = DateTime(year, month + 1, 0).day;
                        final day = days[selectedDayIndex] > maxDays ? maxDays : days[selectedDayIndex];
                        
                        _housingFundFirstPaymentDate = DateTime(year, month, day);
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('确定'),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: Row(
                  children: [
                    // 年份选择器
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(initialItem: selectedYearIndex),
                        onSelectedItemChanged: (index) {
                          selectedYearIndex = index;
                        },
                        children: years.map((year) => Center(
                          child: Text('$year年', style: const TextStyle(fontSize: 16)),
                        )).toList(),
                      ),
                    ),
                    // 月份选择器
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(initialItem: selectedMonthIndex),
                        onSelectedItemChanged: (index) {
                          selectedMonthIndex = index;
                        },
                        children: months.map((month) => Center(
                          child: Text('$month月', style: const TextStyle(fontSize: 16)),
                        )).toList(),
                      ),
                    ),
                    // 日期选择器
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(initialItem: selectedDayIndex),
                        onSelectedItemChanged: (index) {
                          selectedDayIndex = index;
                        },
                        children: days.map((day) => Center(
                          child: Text('$day日', style: const TextStyle(fontSize: 16)),
                        )).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  // 组合贷款首次还款日期选择
  void _showCombinedFirstPaymentDatePicker() {
    // 准备年份、月份和日期数据
    final now = DateTime.now();
    // 生成前后30年的年份列表
    final years = List.generate(61, (index) => now.year - 30 + index);
    final months = List.generate(12, (index) => index + 1);
    final days = List.generate(31, (index) => index + 1);
    
    // 找到当前选择的年月日在列表中的索引
    int selectedYearIndex = years.indexOf(_combinedFirstPaymentDate.year);
    if (selectedYearIndex < 0) selectedYearIndex = 30; // 默认选择当前年份
    
    int selectedMonthIndex = _combinedFirstPaymentDate.month - 1;
    int selectedDayIndex = _combinedFirstPaymentDate.day - 1;
    if (selectedDayIndex >= days.length) selectedDayIndex = days.length - 1;
    
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 250,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const Text(
                    '选择首次还款日期',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        // 更新选择的日期（保证日期有效）
                        final year = years[selectedYearIndex];
                        final month = months[selectedMonthIndex];
                        final maxDays = DateTime(year, month + 1, 0).day;
                        final day = days[selectedDayIndex] > maxDays ? maxDays : days[selectedDayIndex];
                        
                        _combinedFirstPaymentDate = DateTime(year, month, day);
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('确定'),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: Row(
                  children: [
                    // 年份选择器
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(initialItem: selectedYearIndex),
                        onSelectedItemChanged: (index) {
                          selectedYearIndex = index;
                        },
                        children: years.map((year) => Center(
                          child: Text('$year年', style: const TextStyle(fontSize: 16)),
                        )).toList(),
                      ),
                    ),
                    // 月份选择器
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(initialItem: selectedMonthIndex),
                        onSelectedItemChanged: (index) {
                          selectedMonthIndex = index;
                        },
                        children: months.map((month) => Center(
                          child: Text('$month月', style: const TextStyle(fontSize: 16)),
                        )).toList(),
                      ),
                    ),
                    // 日期选择器
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(initialItem: selectedDayIndex),
                        onSelectedItemChanged: (index) {
                          selectedDayIndex = index;
                        },
                        children: days.map((day) => Center(
                          child: Text('$day日', style: const TextStyle(fontSize: 16)),
                        )).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
} 