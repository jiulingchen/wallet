import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// 性能监控工具
/// 
/// 用于监控应用的性能，包括帧率、内存使用等。
class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  
  factory PerformanceMonitor() {
    return _instance;
  }
  
  PerformanceMonitor._internal();
  
  bool _isMonitoring = false;
  final Map<String, Stopwatch> _timers = {};
  
  /// 启用性能叠加层
  void enablePerformanceOverlay(BuildContext context) {
    if (kReleaseMode) return; // 仅在调试模式下启用
    
    // 显示性能叠加层
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          body: Center(
            child: PerformanceOverlay.allEnabled(),
          ),
        ),
      ),
    );
  }
  
  /// 开始监控性能
  void startMonitoring() {
    if (kReleaseMode || _isMonitoring) return;
    
    _isMonitoring = true;
    
    // 启用渲染树监控
    debugPrintLayouts = true;
    
    // 启用重绘监控
    debugPrintMarkNeedsLayoutStacks = true;
    debugPrintMarkNeedsPaintStacks = true;
    
    developer.Timeline.startSync('Performance Monitoring');
  }
  
  /// 停止监控性能
  void stopMonitoring() {
    if (!_isMonitoring) return;
    
    _isMonitoring = false;
    
    // 禁用渲染树监控
    debugPrintLayouts = false;
    
    // 禁用重绘监控
    debugPrintMarkNeedsLayoutStacks = false;
    debugPrintMarkNeedsPaintStacks = false;
    
    developer.Timeline.finishSync();
  }
  
  /// 记录性能事件
  void logEvent(String name, {Map<String, dynamic>? arguments}) {
    if (kReleaseMode) return;
    
    developer.Timeline.instantSync(
      name,
      arguments: arguments,
    );
  }
  
  /// 测量函数执行时间
  Future<T> measure<T>(String name, Future<T> Function() function) async {
    if (kReleaseMode) return function();
    
    final stopwatch = Stopwatch()..start();
    
    try {
      developer.Timeline.startSync(name);
      final result = await function();
      return result;
    } finally {
      developer.Timeline.finishSync();
      stopwatch.stop();
      
      if (kDebugMode) {
        print('$name 耗时: ${stopwatch.elapsedMilliseconds}ms');
      }
    }
  }
  
  /// 测量同步函数执行时间
  T measureSync<T>(String name, T Function() function) {
    if (kReleaseMode) return function();
    
    final stopwatch = Stopwatch()..start();
    
    try {
      developer.Timeline.startSync(name);
      final result = function();
      return result;
    } finally {
      developer.Timeline.finishSync();
      stopwatch.stop();
      
      if (kDebugMode) {
        print('$name 耗时: ${stopwatch.elapsedMilliseconds}ms');
      }
    }
  }
  
  /// 开始计时
  void startTimer(String name) {
    _timers[name] = Stopwatch()..start();
  }
  
  /// 结束计时并返回耗时（毫秒）
  int endTimer(String name) {
    if (_timers.containsKey(name)) {
      final timer = _timers[name]!;
      timer.stop();
      final elapsed = timer.elapsedMilliseconds;
      _timers.remove(name);
      return elapsed;
    }
    return -1;
  }
  
  /// 记录性能数据
  void logPerformance(String operation, int timeMs) {
    developer.log('Performance: $operation took $timeMs ms');
  }
}

/// 性能监控小部件
/// 
/// 用于在应用中显示性能信息的小部件。
class PerformanceMonitorWidget extends StatefulWidget {
  final Widget child;
  final bool showFPS;
  
  const PerformanceMonitorWidget({
    super.key,
    required this.child,
    this.showFPS = false,
  });
  
  @override
  State<PerformanceMonitorWidget> createState() => _PerformanceMonitorWidgetState();
}

class _PerformanceMonitorWidgetState extends State<PerformanceMonitorWidget> with SingleTickerProviderStateMixin {
  double _fps = 0;
  late Stopwatch _stopwatch;
  late int _frames;
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _frames = 0;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _controller.addListener(_updateFPS);
  }
  
  void _updateFPS() {
    _frames++;
    if (_stopwatch.elapsedMilliseconds >= 1000) {
      setState(() {
        _fps = _frames * 1000 / _stopwatch.elapsedMilliseconds;
      });
      _frames = 0;
      _stopwatch.reset();
      _stopwatch.start();
    }
  }
  
  @override
  void dispose() {
    _controller.dispose();
    _stopwatch.stop();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.showFPS)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${_fps.toStringAsFixed(1)} FPS',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ),
      ],
    );
  }
} 