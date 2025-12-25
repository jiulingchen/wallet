import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 支持的语言列表
class SupportedLocale {
  final String code;
  final String name;
  final Locale locale;

  const SupportedLocale({
    required this.code,
    required this.name,
    required this.locale,
  });
}

/// 所有支持的语言
final supportedLocales = [
  const SupportedLocale(
    code: 'zh',
    name: '简体中文',
    locale: Locale('zh'),
  ),
  const SupportedLocale(
    code: 'zh_Hant',
    name: '繁體中文',
    locale: Locale('zh', 'Hant'),
  ),
  const SupportedLocale(
    code: 'en',
    name: 'English',
    locale: Locale('en'),
  ),
  const SupportedLocale(
    code: 'ja',
    name: '日本語',
    locale: Locale('ja'),
  ),
  const SupportedLocale(
    code: 'ko',
    name: '한국어',
    locale: Locale('ko'),
  ),
];

/// 语言服务
class LanguageService extends StateNotifier<Locale> {
  static const String _localeKey = 'app_locale';
  
  LanguageService() : super(const Locale('zh')) {
    _loadSavedLocale();
  }
  
  /// 加载保存的语言设置
  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLocale = prefs.getString(_localeKey);
      
      if (savedLocale != null) {
        final parts = savedLocale.split('_');
        if (parts.length == 1) {
          state = Locale(parts[0]);
        } else if (parts.length == 2) {
          state = Locale(parts[0], parts[1]);
        }
      }
    } catch (e) {
      debugPrint('加载语言设置失败: $e');
    }
  }
  
  /// 更改应用语言
  Future<void> changeLocale(Locale locale) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localeStr = locale.countryCode == null
          ? locale.languageCode
          : '${locale.languageCode}_${locale.countryCode}';
      
      await prefs.setString(_localeKey, localeStr);
      state = locale;
    } catch (e) {
      debugPrint('保存语言设置失败: $e');
    }
  }
  
  /// 获取当前语言名称
  String getCurrentLanguageName() {
    final currentLocale = state;
    final matchedLocale = supportedLocales.firstWhere(
      (locale) => 
        locale.locale.languageCode == currentLocale.languageCode && 
        locale.locale.countryCode == currentLocale.countryCode,
      orElse: () => supportedLocales.first,
    );
    return matchedLocale.name;
  }
}

/// 语言服务提供者
final languageServiceProvider = StateNotifierProvider<LanguageService, Locale>((ref) {
  return LanguageService();
}); 