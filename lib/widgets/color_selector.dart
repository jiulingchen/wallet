import 'package:flutter/material.dart';

/// 账户颜色选择器组件
/// 
/// 用于选择账户颜色的组件，提供预定义的颜色选项。
class ColorSelector extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onColorSelected;
  final List<Map<String, dynamic>>? colorOptions;

  const ColorSelector({
    super.key,
    required this.initialValue,
    required this.onColorSelected,
    this.colorOptions,
  });

  @override
  State<ColorSelector> createState() => _ColorSelectorState();
}

class _ColorSelectorState extends State<ColorSelector> {
  late String _selectedColor;

  // 预定义颜色选项
  static final List<Map<String, dynamic>> _defaultColorOptions = [
    {"name": "Blue", "value": "blue", "color": Colors.blue},
    {"name": "Red", "value": "red", "color": Colors.red},
    {"name": "Green", "value": "green", "color": Colors.green},
    {"name": "Orange", "value": "orange", "color": Colors.orange},
    {"name": "Purple", "value": "purple", "color": Colors.purple},
    {"name": "Pink", "value": "pink", "color": Colors.pink},
    {"name": "Teal", "value": "teal", "color": Colors.teal},
    {"name": "Brown", "value": "brown", "color": Colors.brown},
  ];

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    final colorOptions = widget.colorOptions ?? _defaultColorOptions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: colorOptions.map((colorOption) {
            final isSelected = _selectedColor == colorOption["value"];
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedColor = colorOption["value"];
                });
                widget.onColorSelected(_selectedColor);
              },
              child: Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: colorOption["color"],
                  shape: BoxShape.circle,
                  border: isSelected 
                    ? Border.all(color: Colors.white, width: 3) 
                    : null,
                  boxShadow: isSelected 
                    ? [BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 1,
                      )] 
                    : null,
                ),
                child: isSelected 
                  ? const Icon(Icons.check, color: Colors.white) 
                  : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// 获取账户颜色
/// 
/// 根据颜色名称获取对应的颜色对象。
class AccountColors {
  // 颜色缓存
  static final Map<String, Color> _colorCache = {};
  
  // 预定义的颜色映射
  static const Map<String, Color> _colorMap = {
    'blue': Colors.blue,
    'red': Colors.red,
    'green': Colors.green,
    'orange': Colors.orange,
    'purple': Colors.purple,
    'pink': Colors.pink,
    'teal': Colors.teal,
    'brown': Colors.brown,
  };

  /// 获取账户颜色
  static Color getColor(String? colorName) {
    // 如果颜色名为空，返回默认颜色
    if (colorName == null) {
      return Colors.blue;
    }
    
    // 检查缓存
    if (_colorCache.containsKey(colorName)) {
      return _colorCache[colorName]!;
    }
    
    // 从映射中获取颜色
    final color = _colorMap[colorName] ?? Colors.blue;
    
    // 添加到缓存
    _colorCache[colorName] = color;
    
    return color;
  }
  
  /// 获取所有可用颜色
  static List<Map<String, dynamic>> getAllColors() {
    return [
      {"name": "Blue", "value": "blue", "color": Colors.blue},
      {"name": "Red", "value": "red", "color": Colors.red},
      {"name": "Green", "value": "green", "color": Colors.green},
      {"name": "Orange", "value": "orange", "color": Colors.orange},
      {"name": "Purple", "value": "purple", "color": Colors.purple},
      {"name": "Pink", "value": "pink", "color": Colors.pink},
      {"name": "Teal", "value": "teal", "color": Colors.teal},
      {"name": "Brown", "value": "brown", "color": Colors.brown},
    ];
  }
} 