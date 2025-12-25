import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wallet/utils/performance_monitor.dart';

/// 应用性能包装器
/// 
/// 用于包装整个应用或特定页面，监控性能并提供性能优化功能。
class PerformanceWrapper extends StatelessWidget {
  final Widget child;
  final bool showPerformanceOverlay;
  final bool showFPS;

  const PerformanceWrapper({
    super.key,
    this.showPerformanceOverlay = false,
    this.showFPS = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // 在发布模式下直接返回子组件
    if (kReleaseMode) {
      return child;
    }
    
    // 在调试模式下添加性能监控
    Widget result = child;
    
    // 添加FPS计数器
    if (showFPS) {
      result = PerformanceMonitorWidget(
        showFPS: true,
        child: result,
      );
    }
    
    return result;
  }
  
  /// 创建一个应用性能包装器实例
  static Widget wrap(Widget child, {bool showFPS = false}) {
    return PerformanceWrapper(
      showFPS: showFPS,
      child: child,
    );
  }
}

/// 性能优化的图片组件
/// 
/// 使用缓存和延迟加载优化图片加载性能。
class OptimizedImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const OptimizedImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    // 简单的图片加载优化，实际项目中可以使用cached_network_image等库
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        return placeholder ?? Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded / 
                    loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return errorWidget ?? Container(
          width: width,
          height: height,
          color: Colors.grey[300],
          child: const Icon(
            Icons.broken_image,
            color: Colors.grey,
          ),
        );
      },
    );
  }
}

/// 性能优化的列表组件
/// 
/// 使用ListView.builder和缓存优化列表性能。
class OptimizedList<T> extends StatelessWidget {
  final List<T> items;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final Widget? separator;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollController? controller;
  final String? cacheKey;

  const OptimizedList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.separator,
    this.physics,
    this.padding,
    this.shrinkWrap = false,
    this.controller,
    this.cacheKey,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: cacheKey != null ? PageStorageKey(cacheKey!) : null,
      itemCount: items.length,
      physics: physics,
      padding: padding,
      shrinkWrap: shrinkWrap,
      controller: controller,
      itemBuilder: (context, index) => itemBuilder(context, items[index], index),
      separatorBuilder: (context, index) => separator ?? const SizedBox(height: 8),
    );
  }
}

/// 延迟加载组件
/// 
/// 用于延迟加载不在视口内的组件，减少初始加载时间
class LazyLoadWidget extends StatefulWidget {
  final Widget child;
  final Widget? placeholder;
  final Duration delay;

  const LazyLoadWidget({
    super.key,
    required this.child,
    this.placeholder,
    this.delay = const Duration(milliseconds: 200),
  });

  @override
  State<LazyLoadWidget> createState() => _LazyLoadWidgetState();
}

class _LazyLoadWidgetState extends State<LazyLoadWidget> {
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAfterDelay();
  }

  Future<void> _loadAfterDelay() async {
    await Future.delayed(widget.delay);
    if (mounted) {
      setState(() {
        _isLoaded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoaded 
        ? widget.child 
        : widget.placeholder ?? const SizedBox();
  }
}

/// 性能监控包装组件
///
/// 用于在开发过程中监控组件的构建频率和性能
class BuildPerformanceMonitor extends StatefulWidget {
  /// 需要监控的子组件
  final Widget child;
  
  /// 监控标识，用于在日志中区分不同组件
  final String tag;
  
  /// 是否显示重建日志
  final bool showRebuildLogs;
  
  /// 是否测量构建时间
  final bool measureBuildTime;
  
  /// 构建时间警告阈值（毫秒）
  final int buildTimeWarningThresholdMs;
  
  /// 创建性能监控包装组件
  const BuildPerformanceMonitor({
    super.key,
    required this.child,
    required this.tag,
    this.showRebuildLogs = true,
    this.measureBuildTime = true,
    this.buildTimeWarningThresholdMs = 16, // 一帧的理想时间
  });

  @override
  State<BuildPerformanceMonitor> createState() => _BuildPerformanceMonitorState();
}

class _BuildPerformanceMonitorState extends State<BuildPerformanceMonitor> {
  int _buildCount = 0;
  Stopwatch? _stopwatch;

  @override
  void initState() {
    super.initState();
    _logMessage('Initialized');
  }

  @override
  Widget build(BuildContext context) {
    _buildCount++;
    
    if (widget.showRebuildLogs && kDebugMode) {
      _logMessage('Rebuilding (count: $_buildCount)');
    }
    
    if (widget.measureBuildTime && kDebugMode) {
      _stopwatch = Stopwatch()..start();
      final result = widget.child;
      final elapsed = _stopwatch!.elapsedMilliseconds;
      _stopwatch!.stop();
      
      if (elapsed > widget.buildTimeWarningThresholdMs) {
        _logMessage('⚠️ Slow build: ${elapsed}ms', isWarning: true);
      } else if (widget.showRebuildLogs) {
        _logMessage('Build time: ${elapsed}ms');
      }
      
      return result;
    }
    
    return widget.child;
  }
  
  void _logMessage(String message, {bool isWarning = false}) {
    if (kDebugMode) {
      final logPrefix = isWarning ? '❗ ' : '📊 ';
      print('$logPrefix[${widget.tag}] $message');
    }
  }

  @override
  void dispose() {
    if (kDebugMode && widget.showRebuildLogs) {
      _logMessage('Disposed after $_buildCount builds');
    }
    super.dispose();
  }
}

/// 内存使用情况监控组件
class AppMemoryMonitor extends StatefulWidget {
  /// 监控间隔（秒）
  final int intervalSeconds;
  
  /// 子组件
  final Widget child;

  const AppMemoryMonitor({
    super.key,
    this.intervalSeconds = 5,
    required this.child,
  });

  @override
  State<AppMemoryMonitor> createState() => _AppMemoryMonitorState();
}

class _AppMemoryMonitorState extends State<AppMemoryMonitor> {
  late final Stopwatch _stopwatch;
  int _lastLogTimeMs = 0;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
  }

  @override
  Widget build(BuildContext context) {
    // 按照指定间隔记录内存使用情况
    if (kDebugMode) {
      final currentTimeMs = _stopwatch.elapsedMilliseconds;
      if (currentTimeMs - _lastLogTimeMs > widget.intervalSeconds * 1000) {
        _lastLogTimeMs = currentTimeMs;
        _logMemoryUsage();
      }
    }
    
    return widget.child;
  }
  
  void _logMemoryUsage() {
    // 这里只是一个占位符，实际Flutter没有直接API获取内存使用
    // 在实际应用中，可以使用devtools或特定平台API获取内存信息
    print('📝 [MemoryMonitor] Logging memory usage at ${DateTime.now()}');
  }

  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }
} 