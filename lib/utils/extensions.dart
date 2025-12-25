import 'package:flutter/material.dart';

/// BuildContext扩展
/// 
/// 提供便捷的国际化访问方法
extension BuildContextExtensions on BuildContext {
  
  /// 获取主题
  ThemeData get theme => Theme.of(this);
  
  /// 获取文本主题
  TextTheme get textTheme => Theme.of(this).textTheme;
  
  /// 获取颜色方案
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  
  /// 获取媒体查询
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  
  /// 获取屏幕尺寸
  Size get screenSize => MediaQuery.of(this).size;
  
  /// 获取屏幕宽度
  double get screenWidth => MediaQuery.of(this).size.width;
  
  /// 获取屏幕高度
  double get screenHeight => MediaQuery.of(this).size.height;
  
  /// 获取导航栏
  NavigatorState get navigator => Navigator.of(this);
  
  /// 弹出页面
  void pop<T>([T? result]) => Navigator.of(this).pop<T>(result);
} 