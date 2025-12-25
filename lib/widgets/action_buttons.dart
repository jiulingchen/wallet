import 'package:flutter/material.dart';

/// 操作按钮组件
/// 
/// 提供统一样式的操作按钮，可用于各种操作场景。
class ActionButtons {
  // 按钮样式缓存
  static final Map<String, ButtonStyle> _styleCache = {};

  /// 获取主要按钮样式
  static ButtonStyle _getPrimaryButtonStyle({
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    final key = 'primary_${backgroundColor?.value ?? 0}_${foregroundColor?.value ?? 0}';
    
    if (_styleCache.containsKey(key)) {
      return _styleCache[key]!;
    }
    
    final style = ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
    
    _styleCache[key] = style;
    return style;
  }
  
  /// 获取次要按钮样式
  static ButtonStyle _getSecondaryButtonStyle({
    Color? foregroundColor,
    Color? borderColor,
  }) {
    final key = 'secondary_${foregroundColor?.value ?? 0}_${borderColor?.value ?? 0}';
    
    if (_styleCache.containsKey(key)) {
      return _styleCache[key]!;
    }
    
    final style = OutlinedButton.styleFrom(
      foregroundColor: foregroundColor,
      side: borderColor != null ? BorderSide(color: borderColor) : null,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
    
    _styleCache[key] = style;
    return style;
  }
  
  /// 获取危险按钮样式
  static ButtonStyle _getDangerButtonStyle({bool outlined = false}) {
    final key = 'danger_$outlined';
    
    if (_styleCache.containsKey(key)) {
      return _styleCache[key]!;
    }
    
    final style = outlined 
      ? OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        )
      : ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
    
    _styleCache[key] = style;
    return style;
  }

  /// 创建一个主要操作按钮
  static Widget primaryButton({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    bool isLoading = false,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: _getPrimaryButtonStyle(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
      ),
      child: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
    );
  }

  /// 创建一个次要操作按钮
  static Widget secondaryButton({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    Color? borderColor,
    Color? textColor,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: _getSecondaryButtonStyle(
        foregroundColor: textColor,
        borderColor: borderColor,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  /// 创建一个危险操作按钮
  static Widget dangerButton({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    bool outlined = false,
  }) {
    final buttonStyle = _getDangerButtonStyle(outlined: outlined);
    
    final buttonChild = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon),
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
    
    return outlined
      ? OutlinedButton(
          onPressed: onPressed,
          style: buttonStyle,
          child: buttonChild,
        )
      : ElevatedButton(
          onPressed: onPressed,
          style: buttonStyle,
          child: buttonChild,
        );
  }

  /// 创建一个全宽按钮
  static Widget fullWidthButton({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    bool isPrimary = true,
    bool isDanger = false,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: isDanger
          ? dangerButton(
              label: label,
              onPressed: onPressed,
              icon: icon,
              outlined: !isPrimary,
            )
          : isPrimary
              ? primaryButton(
                  label: label,
                  onPressed: onPressed,
                  icon: icon,
                  isLoading: isLoading,
                )
              : secondaryButton(
                  label: label,
                  onPressed: onPressed,
                  icon: icon,
                ),
    );
  }

  /// 创建一个按钮组
  static Widget buttonGroup({
    required List<Widget> buttons,
    bool vertical = false,
    double spacing = 16,
  }) {
    if (vertical) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(
          buttons.length * 2 - 1,
          (index) => index.isEven
              ? buttons[index ~/ 2]
              : SizedBox(height: spacing),
        ),
      );
    } else {
      return Row(
        children: List.generate(
          buttons.length * 2 - 1,
          (index) {
            if (index.isEven) {
              return Expanded(child: buttons[index ~/ 2]);
            } else {
              return SizedBox(width: spacing);
            }
          },
        ),
      );
    }
  }
} 