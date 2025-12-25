import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/l10n/app_localizations.dart';

/// 通用的可见性切换组件
///
/// 用于显示/隐藏资产或负债，并显示隐藏项目的数量
class VisibilityToggle extends ConsumerWidget {
  /// 是否显示隐藏的项目
  final bool showHidden;
  
  /// 隐藏项目的数量
  final int hiddenCount;
  
  /// 切换可见性时的回调函数
  final void Function() onToggle;
  
  /// 显示隐藏项目时的文本
  final String? showHiddenText;
  
  /// 隐藏项目时的文本模板，{count}将被替换为hiddenCount
  final String? hiddenItemsText;
  
  /// 本地化对象，用于国际化
  final AppLocalizations? l10n;

  const VisibilityToggle({
    super.key,
    required this.showHidden,
    required this.hiddenCount,
    required this.onToggle,
    this.showHiddenText,
    this.hiddenItemsText,
    this.l10n,
  });

  /// 资产页面的可见性切换
  factory VisibilityToggle.asset({
    required bool showHidden,
    required int hiddenCount,
    required void Function() onToggle,
    AppLocalizations? l10n,
    Key? key,
  }) {
    return VisibilityToggle(
      key: key,
      showHidden: showHidden,
      hiddenCount: hiddenCount,
      onToggle: onToggle,
      showHiddenText: l10n?.showHiddenAssets,
      hiddenItemsText: l10n?.hiddenAssets,
      l10n: l10n,
    );
  }

  /// 负债页面的可见性切换
  factory VisibilityToggle.liability({
    required bool showHidden,
    required int hiddenCount,
    required void Function() onToggle,
    AppLocalizations? l10n,
    Key? key,
  }) {
    return VisibilityToggle(
      key: key,
      showHidden: showHidden,
      hiddenCount: hiddenCount,
      onToggle: onToggle,
      showHiddenText: l10n?.showHiddenAssets,
      hiddenItemsText: l10n?.hiddenAssets,
      l10n: l10n,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final String displayText = showHidden 
        ? '(${showHiddenText ?? (localizations?.includingHiddenDefault ?? '')})' 
        : '($hiddenCount ${hiddenItemsText ?? (localizations?.hiddenItemsDefault ?? '')})';
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            displayText,
            style: TextStyle(
              color: showHidden ? CupertinoTheme.of(context).primaryColor : CupertinoColors.systemGrey,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onToggle,
            child: Icon(
              showHidden ? Icons.visibility : Icons.visibility_off,
              size: 16,
              color: showHidden ? CupertinoTheme.of(context).primaryColor : CupertinoColors.systemGrey,
            ),
          ),
        ],
      ),
    );
  }
} 