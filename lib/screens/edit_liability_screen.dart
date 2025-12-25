import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/screens/liability_screen.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/widgets/widgets.dart';

class EditLiabilityScreen extends ConsumerStatefulWidget {
  final Liability? liability;

  const EditLiabilityScreen({super.key, this.liability});

  @override
  ConsumerState<EditLiabilityScreen> createState() => _EditLiabilityScreenState();
}

class _EditLiabilityScreenState extends ConsumerState<EditLiabilityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _totalAmountController = TextEditingController();
  final _remainingAmountController = TextEditingController();
  final _installmentCountController = TextEditingController();
  final _installmentAmountController = TextEditingController();
  final _remarkController = TextEditingController();
  
  bool _isInstallment = false;
  DateTime? _nextPaymentDate;
  bool _isEditing = false;
  bool _autoCalculateInstallment = true;
  bool _includeInLiabilities = true;
  String? _selectedColor;
  
  // 可选的颜色选项
  final List<Map<String, dynamic>> _colorOptions = [
    {"name": "Red", "value": "#FF5252", "color": const Color(0xFFFF5252)},
    {"name": "Pink", "value": "#FF4081", "color": const Color(0xFFFF4081)},
    {"name": "Purple", "value": "#9C27B0", "color": const Color(0xFF9C27B0)},
    {"name": "Deep Purple", "value": "#673AB7", "color": const Color(0xFF673AB7)},
    {"name": "Indigo", "value": "#3F51B5", "color": const Color(0xFF3F51B5)},
    {"name": "Blue", "value": "#2196F3", "color": const Color(0xFF2196F3)},
    {"name": "Cyan", "value": "#00BCD4", "color": const Color(0xFF00BCD4)},
    {"name": "Teal", "value": "#009688", "color": const Color(0xFF009688)},
    {"name": "Green", "value": "#4CAF50", "color": const Color(0xFF4CAF50)},
    {"name": "Lime", "value": "#8BC34A", "color": const Color(0xFF8BC34A)},
    {"name": "Yellow", "value": "#FFEB3B", "color": const Color(0xFFFFEB3B)},
    {"name": "Amber", "value": "#FFC107", "color": const Color(0xFFFFC107)},
    {"name": "Orange", "value": "#FF9800", "color": const Color(0xFFFF9800)},
    {"name": "Deep Orange", "value": "#FF5722", "color": const Color(0xFFFF5722)},
    {"name": "Brown", "value": "#795548", "color": const Color(0xFF795548)},
    {"name": "Grey", "value": "#9E9E9E", "color": const Color(0xFF9E9E9E)},
    {"name": "Blue Grey", "value": "#607D8B", "color": const Color(0xFF607D8B)},
    {"name": "Black", "value": "#000000", "color": const Color(0xFF000000)},
  ];

  @override
  void initState() {
    super.initState();
    _isEditing = widget.liability != null;
    if (_isEditing) {
      _nameController.text = widget.liability!.name;
      _totalAmountController.text = widget.liability!.totalAmount.toString();
      _remainingAmountController.text = widget.liability!.remainingAmount.toString();
      _isInstallment = widget.liability!.isInstallment;
      _selectedColor = widget.liability!.color;
      _includeInLiabilities = widget.liability!.includeInLiabilities;
      
      if (_isInstallment) {
        _installmentCountController.text = widget.liability!.installmentCount?.toString() ?? '';
        _installmentAmountController.text = widget.liability!.installmentAmount?.toString() ?? '';
        _nextPaymentDate = widget.liability!.nextPaymentDate;
      }
      
      _remarkController.text = widget.liability!.remark ?? '';
    } else {
      // 默认设置一个颜色
      _selectedColor = "#FF5252";
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _totalAmountController.dispose();
    _remainingAmountController.dispose();
    _installmentCountController.dispose();
    _installmentAmountController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  void _calculateInstallmentAmount() {
    if (!_autoCalculateInstallment) return;
    
    final totalAmount = double.tryParse(_totalAmountController.text) ?? 0;
    final count = int.tryParse(_installmentCountController.text) ?? 0;
    
    if (totalAmount > 0 && count > 0) {
      final installmentAmount = totalAmount / count;
      _installmentAmountController.text = installmentAmount.toStringAsFixed(2);
    }
  }

  void _calculateInstallmentCount() {
    if (_autoCalculateInstallment) return;
    
    final totalAmount = double.tryParse(_totalAmountController.text) ?? 0;
    final installmentAmount = double.tryParse(_installmentAmountController.text) ?? 0;
    
    if (totalAmount > 0 && installmentAmount > 0) {
      final count = (totalAmount / installmentAmount).ceil();
      _installmentCountController.text = count.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? (l10n?.editLiability ?? '编辑负债') : (l10n?.addLiability ?? '添加负债')),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 基本信息
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n?.liabilityName ?? 'Liability Name',
                hintText: l10n?.liabilityNameHint ?? 'e.g. Mortgage/Car Loan/Credit Card',
                border: const OutlineInputBorder(),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'[^\u4e00-\u9fa5a-zA-Z0-9\s,.，。/()]')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n?.pleaseEnterLiabilityName ?? 'Please enter liability name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // 金额信息
            TextFormField(
              controller: _totalAmountController,
              decoration: InputDecoration(
                labelText: l10n?.totalAmount ?? 'Total Amount',
                hintText: l10n?.totalAmountHint ?? 'e.g. 100000',
                border: const OutlineInputBorder(),
                prefixText: '¥ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n?.pleaseEnterTotalAmount ?? 'Please enter total amount';
                }
                if (double.tryParse(value) == null) {
                  return l10n?.pleaseEnterValidAmount ?? 'Please enter a valid amount';
                }
                return null;
              },
              onChanged: (value) {
                // 当输入总金额时，自动填充相同的值到剩余金额
                if (value.isNotEmpty && double.tryParse(value) != null) {
                  _remainingAmountController.text = value;
                }
                
                if (_isInstallment) {
                  _calculateInstallmentAmount();
                }
              },
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _remainingAmountController,
              decoration: InputDecoration(
                labelText: l10n?.remainingAmount ?? 'Remaining Amount',
                hintText: l10n?.remainingAmountHint ?? 'e.g. 100000 (defaults to total amount)',
                border: const OutlineInputBorder(),
                prefixText: '¥ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n?.pleaseEnterRemainingAmount ?? 'Please enter remaining amount';
                }
                if (double.tryParse(value) == null) {
                  return l10n?.pleaseEnterValidAmount ?? 'Please enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // 分期开关
            SwitchListTile(
              title: Text(l10n?.installment ?? 'Installment'),
              value: _isInstallment,
              onChanged: (value) {
                setState(() {
                  _isInstallment = value;
                });
              },
            ),
            
            // 分期相关信息（仅当选择了分期时显示）
            if (_isInstallment) ...[
              const SizedBox(height: 16),
              
              // 自动计算开关
              SwitchListTile(
                title: Text(l10n?.autoCalculate ?? 'Auto Calculate'),
                value: _autoCalculateInstallment,
                onChanged: (value) {
                  setState(() {
                    _autoCalculateInstallment = value;
                  });
                },
              ),
              
              const SizedBox(height: 16),
              
              // 分期期数
              TextFormField(
                controller: _installmentCountController,
                decoration: InputDecoration(
                  labelText: l10n?.installmentCount ?? 'Installment Count',
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                validator: _isInstallment
                    ? (value) {
                        if (value == null || value.isEmpty) {
                          return l10n?.pleaseEnterInstallmentCount ?? 'Please enter installment count';
                        }
                        return null;
                      }
                    : null,
                onChanged: (value) {
                  if (_autoCalculateInstallment && value.isNotEmpty) {
                    _calculateInstallmentAmount();
                  }
                },
              ),
              
              const SizedBox(height: 16),
              
              // 每期金额
              TextFormField(
                controller: _installmentAmountController,
                decoration: InputDecoration(
                  labelText: l10n?.installmentAmount ?? 'Installment Amount',
                  border: const OutlineInputBorder(),
                  prefixText: '¥ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: _isInstallment
                    ? (value) {
                        if (value == null || value.isEmpty) {
                          return l10n?.pleaseEnterInstallmentAmount ?? 'Please enter installment amount';
                        }
                        return null;
                      }
                    : null,
                onChanged: (value) {
                  if (!_autoCalculateInstallment && value.isNotEmpty) {
                    _calculateInstallmentCount();
                  }
                },
              ),
              
              const SizedBox(height: 16),
              
              // 下次还款日期
              InkWell(
                onTap: () async {
                  // 使用底部上拉的方式显示日期选择器
                  final date = await showModalBottomSheet<DateTime>(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (BuildContext context) {
                      DateTime selectedDate = _nextPaymentDate ?? DateTime.now();
                      return Container(
                        height: 300,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(l10n?.cancel ?? '取消'),
                                ),
                                Text(
                                  l10n?.selectDate ?? '选择日期',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, selectedDate),
                                  child: Text(l10n?.confirm ?? '确定'),
                                ),
                              ],
                            ),
                            const Divider(),
                            Expanded(
                              child: CalendarDatePicker(
                                initialDate: selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                                onDateChanged: (DateTime date) {
                                  selectedDate = date;
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                  
                  if (date != null) {
                    setState(() {
                      _nextPaymentDate = date;
                    });
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n?.nextPaymentDate ?? 'Next Payment Date',
                    border: const OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _nextPaymentDate != null
                            ? DateFormat('yyyy-MM-dd').format(_nextPaymentDate!)
                            : l10n?.selectDate ?? 'Select Date',
                      ),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            
            // 是否计入负债
            SwitchListTile(
              title: Text(l10n?.includeInLiabilitiesCalc ?? 'Include in Liabilities'),
              subtitle: Text(l10n?.includeInLiabilitiesDesc ?? 'Include this liability in total liabilities calculation'),
              value: _includeInLiabilities,
              onChanged: (value) {
                setState(() {
                  _includeInLiabilities = value;
                });
              },
            ),
            
            const SizedBox(height: 16),
            
            // 备注
            TextFormField(
              controller: _remarkController,
              decoration: InputDecoration(
                labelText: l10n?.remark ?? 'Remark (Optional)',
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            
            const SizedBox(height: 24),
            
            // 颜色选择
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colorOptions.map((colorOption) {
                final isSelected = _selectedColor == colorOption['value'];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColor = colorOption['value'];
                    });
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colorOption['color'],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.transparent,
                        width: 2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 4,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 32),
            
            // 保存按钮
            ElevatedButton(
              onPressed: _saveLiability,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              child: Text(_isEditing ? (l10n?.saveChanges ?? '保存修改') : (l10n?.addLiability ?? '添加负债')),
            ),
            
            if (_isEditing) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _confirmDelete,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: Colors.red,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.delete_forever, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(l10n?.delete ?? 'Delete'),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _saveLiability() async {
    if (_formKey.currentState!.validate()) {
      try {
        final liabilityService = ref.read(liabilityServiceProvider);
        
        final name = _nameController.text;
        final totalAmount = double.parse(_totalAmountController.text);
        final remainingAmount = double.parse(_remainingAmountController.text);
        final remark = _remarkController.text.isEmpty ? null : _remarkController.text;
        
        int? installmentCount;
        double? installmentAmount;
        
        if (_isInstallment) {
          installmentCount = int.tryParse(_installmentCountController.text);
          installmentAmount = double.tryParse(_installmentAmountController.text);
        }
        
        if (_isEditing && widget.liability != null) {
          // 更新现有负债
          widget.liability!.updateInfo(
            name: name,
            totalAmount: totalAmount,
            remainingAmount: remainingAmount,
            isInstallment: _isInstallment,
            installmentCount: installmentCount,
            installmentAmount: installmentAmount,
            nextPaymentDate: _nextPaymentDate,
            remark: remark,
            color: _selectedColor,
            includeInLiabilities: _includeInLiabilities,
          );
          await liabilityService.updateLiability(widget.liability!);
        } else {
          // 创建新负债
          final newLiability = Liability(
            name: name,
            totalAmount: totalAmount,
            remainingAmount: remainingAmount,
            isInstallment: _isInstallment,
            installmentCount: installmentCount,
            installmentAmount: installmentAmount,
            nextPaymentDate: _nextPaymentDate,
            remark: remark,
            color: _selectedColor,
            includeInLiabilities: _includeInLiabilities,
          );
          await liabilityService.addLiability(newLiability);
        }
        
        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e, stack) {
        final errorService = ref.read(errorServiceProvider);
        final l10n = AppLocalizations.of(context);
        
        await errorService.reportError(
          message: l10n?.savingLiabilityFailed ?? 'Failed to save liability',
          error: e,
          stackTrace: stack,
          source: 'EditLiabilityScreen',
        );
        
        if (mounted) {
          AppBottomSheet.showError(
            context: context,
            title: l10n?.savingLiabilityError ?? 'Error saving liability',
            message: l10n?.unableToSaveLiability ?? 'Unable to save liability information',
            error: e,
          );
        }
      }
    }
  }
  
  void _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    
    final confirmed = await AppBottomSheet.showConfirmation(
      context: context,
      title: l10n?.confirmDelete ?? 'Confirm Delete',
      message: l10n?.confirmDeleteLiabilityMessage ?? 'Are you sure you want to delete this liability? This action cannot be undone.',
      confirmText: l10n?.delete ?? 'Delete',
      cancelText: l10n?.cancel ?? 'Cancel',
      confirmColor: Colors.red,
    );
    
    if (confirmed == true && widget.liability != null) {
      // 先返回到首页，然后再删除负债
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
      
      final liabilityService = ref.read(liabilityServiceProvider);
      await liabilityService.deleteLiability(widget.liability!.id);
      
      // 在删除操作完成后，保存一个本地变量用于后续操作
      final BuildContext? contextRef = mounted ? context : null;
      final snackBarText = l10n?.accountDeleted ?? '负债已删除';
      
      // 显示删除成功提示
      if (contextRef != null) {
        ScaffoldMessenger.of(contextRef).showSnackBar(
          SnackBar(content: Text(snackBarText)),
        );
      }
      
      // 触发首页的下拉刷新
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // 使用GlobalKey获取LiabilityScreen的状态并刷新数据
        if (liabilityScreenKey.currentState != null) {
          liabilityScreenKey.currentState!.refreshData();
        } else {
          // 如果无法通过key获取状态，则直接刷新数据
          liabilityService.refreshData();
        }
      });
    }
  }
} 