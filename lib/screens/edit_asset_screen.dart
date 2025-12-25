import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/widgets/widgets.dart';

class EditAssetScreen extends ConsumerStatefulWidget {
  final AssetAccount? account;

  const EditAssetScreen({super.key, this.account});

  @override
  ConsumerState<EditAssetScreen> createState() => _EditAssetScreenState();
}

class _EditAssetScreenState extends ConsumerState<EditAssetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  final _remarkController = TextEditingController();
  final _groupController = TextEditingController();
  
  late bool _isEditing;
  bool _includeInAssets = true;
  String _selectedColor = "blue";
  bool _isSaving = false;
  
  @override
  void initState() {
    super.initState();
    _isEditing = widget.account != null;
    
    if (_isEditing) {
      // 编辑模式，加载现有数据
      _nameController.text = widget.account!.name;
      _balanceController.text = widget.account!.balance.toString();
      if (widget.account!.remark != null) {
        _remarkController.text = widget.account!.remark!;
      }
      if (widget.account!.group != null) {
        _groupController.text = widget.account!.group!;
      }
      _includeInAssets = widget.account!.includeInAssets;
      if (widget.account!.color != null) {
        _selectedColor = widget.account!.color!;
      }
    }
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    _remarkController.dispose();
    _groupController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final assetService = ref.read(assetServiceProvider);
    final groupSuggestions = assetService.groups;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? (l10n?.editAsset ?? '编辑资产') : (l10n?.addAsset ?? '新增资产')),
        centerTitle: true,
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _confirmDelete,
              tooltip: l10n?.deleteAsset ?? '删除',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n?.accountName ?? '账户名称',
                hintText: l10n?.accountNameHint ?? '如：招商银行储蓄卡',
                border: const OutlineInputBorder(),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'[^\u4e00-\u9fa5a-zA-Z0-9\s,.，。()]')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n?.pleaseEnterAccountName ?? '请输入账户名称';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _balanceController,
              decoration: InputDecoration(
                labelText: l10n?.accountBalance ?? '账户余额',
                hintText: l10n?.accountBalanceHint ?? '如：10000',
                border: const OutlineInputBorder(),
                prefixText: '¥ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n?.pleaseEnterAccountBalance ?? '请输入账户余额';
                }
                if (double.tryParse(value) == null) {
                  return l10n?.pleaseEnterValidAmount ?? '请输入有效的金额';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // 自定义分组输入，带有自动完成功能
            Autocomplete<String>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return const Iterable<String>.empty();
                }
                return groupSuggestions.where((group) =>
                    group.toLowerCase().contains(textEditingValue.text.toLowerCase()));
              },
              onSelected: (String selection) {
                _groupController.text = selection;
              },
              fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                // 同步控制器状态
                if (textEditingController.text != _groupController.text) {
                  textEditingController.text = _groupController.text;
                }
                return TextFormField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  onChanged: (value) => _groupController.text = value,
                  decoration: InputDecoration(
                    labelText: l10n?.group ?? '分组',
                    hintText: l10n?.groupHint ?? '选择或创建分组',
                    border: const OutlineInputBorder(),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp(r'[^\u4e00-\u9fa5a-zA-Z0-9\s,.，。()]')),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            // 颜色选择
            ColorSelector(
              initialValue: _selectedColor,
              onColorSelected: (color) {
                setState(() {
                  _selectedColor = color;
                });
              },
              colorOptions: AccountColors.getAllColors(),
            ),
            const SizedBox(height: 16),
            // 是否计入资产
            SwitchListTile(
              title: Text(l10n?.includeInAssetsCalc ?? '计入资产'),
              subtitle: Text(l10n?.includeInAssetsDesc ?? '将此账户纳入总资产计算'),
              value: _includeInAssets,
              onChanged: (value) {
                setState(() {
                  _includeInAssets = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _remarkController,
              decoration: InputDecoration(
                labelText: l10n?.remark ?? '备注（可选）',
                hintText: l10n?.remarkHint ?? '如：工资卡',
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'[^\u4e00-\u9fa5a-zA-Z0-9\s,.，。()]')),
              ],
            ),
            const SizedBox(height: 24),
            
            // 保存按钮
            ActionButtons.fullWidthButton(
              label: _isEditing ? (l10n?.saveChanges ?? '保存修改') : (l10n?.addAssetButton ?? '添加资产'),
              onPressed: _saveAsset,
              isLoading: _isSaving,
            ),
          ],
        ),
      ),
    );
  }

  void _saveAsset() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });
      
      final l10n = AppLocalizations.of(context);
      
      try {
        final assetService = ref.read(assetServiceProvider);
        
        final name = _nameController.text;
        final balance = double.parse(_balanceController.text);
        final remark = _remarkController.text.isEmpty ? null : _remarkController.text;
        final group = _groupController.text;

        if (_isEditing) {
          // 更新现有资产
          widget.account!.updateInfo(
            name: name,
            balance: balance,
            remark: remark,
            group: group,
            includeInAssets: _includeInAssets,
            color: _selectedColor,
          );
          await assetService.updateAssetAccount(widget.account!);
        } else {
          // 创建新资产
          final newAccount = AssetAccount(
            name: name,
            balance: balance,
            remark: remark,
            group: group,
            includeInAssets: _includeInAssets,
            color: _selectedColor,
          );
          await assetService.addAssetAccount(newAccount);
        }

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e, stack) {
        final errorService = ref.read(errorServiceProvider);
        await errorService.reportError(
          message: l10n?.savingAssetFailed ?? '保存资产失败',
          error: e,
          stackTrace: stack,
          source: 'EditAssetScreen',
        );
        
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
          
          AppBottomSheet.showError(
            context: context,
            title: l10n?.savingAssetError ?? '保存资产时出错',
            message: l10n?.unableToSaveAsset ?? '无法保存资产信息',
            error: e,
          );
        }
      }
    }
  }

  void _deleteAsset() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppBottomSheet.showConfirmation(
      context: context,
      title: l10n?.confirmDelete ?? '确认删除',
      message: l10n?.confirmDeleteAssetMessage ?? '确定要删除这个资产账户吗？此操作不可恢复。',
      confirmText: l10n?.deleteConfirm ?? '删除',
      cancelText: l10n?.cancel ?? '取消',
      confirmColor: Colors.red,
    );

    if (confirmed == true && widget.account != null) {
      final assetService = ref.read(assetServiceProvider);
      await assetService.deleteAssetAccount(widget.account!.id);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  void _confirmDelete() {
    _deleteAsset();
  }
} 