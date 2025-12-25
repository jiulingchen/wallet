import 'dart:async';

/// 防抖动工具类
///
/// 用于延迟执行频繁触发的操作，直到用户停止操作一段时间后才执行
/// 常用于搜索框输入、滚动事件等场景
class Debouncer {
  final Duration delay;
  Timer? _timer;
  
  /// 创建一个防抖动实例
  ///
  /// [delay] 延迟执行的时间
  Debouncer({this.delay = const Duration(milliseconds: 300)});
  
  /// 执行操作
  ///
  /// 如果在延迟时间内再次调用，则取消上一次的操作，重新计时
  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }
  
  /// 立即执行操作，取消延迟
  void runNow(void Function() action) {
    _timer?.cancel();
    action();
  }
  
  /// 取消延迟执行的操作
  void cancel() {
    _timer?.cancel();
  }
  
  /// 销毁防抖动实例，释放资源
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

/// 节流工具类
///
/// 用于限制操作的执行频率，确保在一定时间内只执行一次
/// 常用于按钮点击、窗口调整大小等场景
class Throttler {
  final Duration interval;
  Timer? _timer;
  DateTime? _lastExecutionTime;
  
  /// 创建一个节流实例
  ///
  /// [interval] 操作执行的最小间隔时间
  Throttler({this.interval = const Duration(milliseconds: 300)});
  
  /// 执行操作
  ///
  /// 如果距离上次执行的时间小于间隔时间，则不执行
  void run(void Function() action) {
    final now = DateTime.now();
    
    if (_lastExecutionTime == null || 
        now.difference(_lastExecutionTime!) > interval) {
      _lastExecutionTime = now;
      action();
    } else {
      _timer?.cancel();
      _timer = Timer(
        interval - now.difference(_lastExecutionTime!),
        () {
          _lastExecutionTime = DateTime.now();
          action();
        },
      );
    }
  }
  
  /// 取消延迟执行的操作
  void cancel() {
    _timer?.cancel();
  }
  
  /// 销毁节流实例，释放资源
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
} 