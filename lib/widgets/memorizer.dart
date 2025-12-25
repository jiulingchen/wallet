import 'package:flutter/material.dart';

/// 缓存计算结果的组件
///
/// 用于缓存计算结果，避免重复计算，提高性能
class Memorizer<T> extends StatefulWidget {
  final T Function() computation;
  final Widget Function(BuildContext, T) builder;
  final bool shouldRebuild;
  final Object? dependencies;

  const Memorizer({
    super.key,
    required this.computation,
    required this.builder,
    this.shouldRebuild = false,
    this.dependencies,
  });

  @override
  State<Memorizer<T>> createState() => _MemorizerState<T>();
}

class _MemorizerState<T> extends State<Memorizer<T>> {
  late T _cachedValue;
  Object? _lastDependencies;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _updateCache();
  }

  @override
  void didUpdateWidget(Memorizer<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldRebuild || 
        widget.dependencies != _lastDependencies) {
      _updateCache();
    }
  }

  void _updateCache() {
    _cachedValue = widget.computation();
    _lastDependencies = widget.dependencies;
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      _updateCache();
    }
    return widget.builder(context, _cachedValue);
  }
} 