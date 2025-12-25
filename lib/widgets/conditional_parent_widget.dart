import 'package:flutter/material.dart';

/// 条件包装组件
///
/// 根据条件决定是否包装子组件
class ConditionalParentWidget extends StatelessWidget {
  final Widget child;
  final bool condition;
  final Widget Function(Widget child) conditionalBuilder;

  const ConditionalParentWidget({
    super.key,
    required this.child,
    required this.condition,
    required this.conditionalBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return condition ? conditionalBuilder(child) : child;
  }
} 