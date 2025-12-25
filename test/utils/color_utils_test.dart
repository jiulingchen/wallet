import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet/utils/color_utils.dart';

void main() {
  group('ColorUtils', () {
    group('parseHexColor', () {
      test('应该正确解析带#号的十六进制颜色', () {
        const hexColor = '#FF5252';
        const expectedColor = Color(0xFFFF5252);
        final defaultColor = Colors.blue;
        
        final result = ColorUtils.parseHexColor(hexColor, defaultColor);
        
        expect(result, equals(expectedColor));
      });
      
      test('应该正确解析不带#号的十六进制颜色', () {
        const hexColor = 'FF5252';
        const expectedColor = Color(0xFFFF5252);
        final defaultColor = Colors.blue;
        
        final result = ColorUtils.parseHexColor(hexColor, defaultColor);
        
        expect(result, equals(expectedColor));
      });
      
      test('当输入为null时应该返回默认颜色', () {
        const String? hexColor = null;
        final defaultColor = Colors.blue;
        
        final result = ColorUtils.parseHexColor(hexColor, defaultColor);
        
        expect(result, equals(defaultColor));
      });
      
      test('当输入为空字符串时应该返回默认颜色', () {
        const hexColor = '';
        final defaultColor = Colors.blue;
        
        final result = ColorUtils.parseHexColor(hexColor, defaultColor);
        
        expect(result, equals(defaultColor));
      });
      
      test('当输入格式错误时应该返回默认颜色', () {
        const hexColor = 'ZZZZZZ'; // 非法十六进制字符
        final defaultColor = Colors.blue;
        
        final result = ColorUtils.parseHexColor(hexColor, defaultColor);
        
        expect(result, equals(defaultColor));
      });
    });
    
    group('contrastColor', () {
      test('当背景为浅色时应返回黑色文字', () {
        final backgroundColor = Colors.white;
        
        final result = ColorUtils.contrastColor(backgroundColor);
        
        expect(result, equals(Colors.black));
      });
      
      test('当背景为深色时应返回白色文字', () {
        final backgroundColor = Colors.black;
        
        final result = ColorUtils.contrastColor(backgroundColor);
        
        expect(result, equals(Colors.white));
      });
    });
    
    group('lightColorFrom', () {
      test('应该返回透明度为0.1的颜色', () {
        final baseColor = Colors.red;
        
        final result = ColorUtils.lightColorFrom(baseColor);
        
        // 检查结果是否为红色且透明度为0.1
        expect(result.red, baseColor.red);
        expect(result.green, baseColor.green);
        expect(result.blue, baseColor.blue);
        expect(result.opacity, closeTo(0.1, 0.01));
      });
    });
    
    group('darkColorFrom', () {
      test('应该返回深色调的颜色', () {
        final baseColor = Colors.red;
        
        final result = ColorUtils.darkColorFrom(baseColor);
        
        // 确保结果比原始颜色更暗
        final hslBase = HSLColor.fromColor(baseColor);
        final hslResult = HSLColor.fromColor(result);
        expect(hslResult.lightness, lessThan(hslBase.lightness));
      });
    });
  });
} 