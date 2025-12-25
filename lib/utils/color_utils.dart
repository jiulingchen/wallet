import 'package:flutter/material.dart';

/// 颜色工具类
/// 
/// 提供颜色解析和转换相关的实用方法
class ColorUtils {
  /// 从十六进制颜色代码解析颜色
  /// 
  /// [hexColor] 十六进制颜色代码，例如 "#FF0000" 或 "FF0000"
  /// [defaultColor] 解析失败时返回的默认颜色
  /// 
  /// 返回解析后的颜色，如果解析失败则返回默认颜色
  static Color parseHexColor(String? hexColor, Color defaultColor) {
    if (hexColor == null || hexColor.isEmpty) {
      return defaultColor;
    }
    
    String colorStr = hexColor;
    if (colorStr.startsWith('#')) {
      colorStr = colorStr.substring(1);
    }
    
    if (colorStr.length == 6) {
      try {
        return Color(int.parse('0xFF$colorStr'));
      } catch (e) {
        return defaultColor;
      }
    }
    
    return defaultColor;
  }
  
  /// 获取与特定进度相关的颜色
  /// 
  /// [progress] 进度值（0-100）
  /// 
  /// 返回代表进度的颜色（红色、橙色或绿色等）
  static Color getProgressColor(double progress) {
    if (progress >= 100) {
      return Colors.green;
    } else if (progress >= 75) {
      return Colors.green.shade600;
    } else if (progress >= 50) {
      return Colors.orange;
    } else if (progress >= 25) {
      return Colors.orange.shade700;
    } else {
      return Colors.red;
    }
  }
  
  /// 根据日期接近程度获取颜色
  /// 
  /// [date] 要检查的日期
  /// [theme] 当前主题
  /// 
  /// 返回基于日期接近程度的颜色（红色=已过期，橙色=即将到期，正常颜色=未到期）
  static Color getDateProximityColor(DateTime date, ThemeData theme) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    
    if (difference < 0) {
      return Colors.red; // 已过期
    } else if (difference <= 7) {
      return Colors.orange; // 即将到期
    } else {
      return theme.colorScheme.primary; // 正常
    }
  }
  
  /// 获取颜色的对比色（用于在背景上显示文字）
  static Color contrastColor(Color backgroundColor) {
    // 计算亮度，亮度大于128时返回黑色，否则返回白色
    return ThemeData.estimateBrightnessForColor(backgroundColor) == Brightness.light
        ? Colors.black
        : Colors.white;
  }
  
  /// 从颜色生成一个浅色背景颜色
  static Color lightColorFrom(Color baseColor) {
    return Color.fromRGBO(
      baseColor.red,
      baseColor.green,
      baseColor.blue,
      0.1,
    );
  }
  
  /// 从颜色生成一个深色背景颜色
  static Color darkColorFrom(Color baseColor) {
    // 将基础色调暗
    final hslColor = HSLColor.fromColor(baseColor);
    return hslColor.withLightness((hslColor.lightness - 0.2).clamp(0.0, 1.0)).toColor();
  }
} 