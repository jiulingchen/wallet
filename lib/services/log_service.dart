import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal
}

class LogService {
  static final LogService _instance = LogService._internal();
  
  factory LogService() {
    return _instance;
  }
  
  LogService._internal();
  
  final List<LogEntry> _memoryLogs = [];
  static const int _maxMemoryLogs = 1000; // 内存中保留的最大日志数量
  final DateFormat _timeFormat = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
  
  Future<void> log(String message, {
    LogLevel level = LogLevel.info,
    Object? error,
    StackTrace? stackTrace,
    String? source,
  }) async {
    final timestamp = DateTime.now();
    final formattedTime = _timeFormat.format(timestamp);
    final logEntry = LogEntry(
      level: level,
      message: message,
      timestamp: timestamp,
      error: error,
      stackTrace: stackTrace,
      source: source,
    );
    
    // 添加到内存缓存
    _memoryLogs.add(logEntry);
    if (_memoryLogs.length > _maxMemoryLogs) {
      _memoryLogs.removeAt(0);
    }
    
    // 控制台输出
    final String consoleLog = '[$formattedTime] ${_getLevelTag(level)}: $message';
    if (kDebugMode) {
      if (error != null) {
        print('$consoleLog\nError: $error');
        if (stackTrace != null) {
          print('StackTrace: $stackTrace');
        }
      } else {
        print(consoleLog);
      }
    }
    
    // 如果是严重错误，写入文件
    if (level == LogLevel.error || level == LogLevel.fatal) {
      await _writeToFile(logEntry);
    }
  }
  
  Future<void> _writeToFile(LogEntry entry) async {
    try {
      if (!kIsWeb) {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/wallet_error_logs.txt');
        
        final String logString = '[${_timeFormat.format(entry.timestamp)}] '
            '${_getLevelTag(entry.level)}: ${entry.message}' 
            '${entry.error != null ? '\nError: ${entry.error}' : ''}'
            '${entry.stackTrace != null ? '\nStackTrace: ${entry.stackTrace}' : ''}';
        
        await file.writeAsString('$logString\n\n', mode: FileMode.append);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error writing log to file: $e');
      }
    }
  }
  
  String _getLevelTag(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 'DEBUG';
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARN';
      case LogLevel.error:
        return 'ERROR';
      case LogLevel.fatal:
        return 'FATAL';
    }
  }
  
  List<LogEntry> getLogs({LogLevel? minLevel}) {
    if (minLevel == null) {
      return List.from(_memoryLogs.reversed);
    }
    
    return _memoryLogs
        .where((log) => log.level.index >= minLevel.index)
        .toList()
        .reversed
        .toList();
  }
  
  Future<String> getLogFilePath() async {
    if (kIsWeb) return '';
    
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/wallet_error_logs.txt';
  }
  
  Future<String> readLogFile() async {
    try {
      if (kIsWeb) return '';
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/wallet_error_logs.txt');
      
      if (await file.exists()) {
        return await file.readAsString();
      } else {
        return '暂无错误日志';
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error reading log file: $e');
      }
      return '读取日志文件失败: $e';
    }
  }
  
  Future<void> clearLogFile() async {
    try {
      if (kIsWeb) return;
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/wallet_error_logs.txt');
      
      if (await file.exists()) {
        await file.writeAsString('');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing log file: $e');
      }
    }
  }
}

class LogEntry {
  final LogLevel level;
  final String message;
  final DateTime timestamp;
  final Object? error;
  final StackTrace? stackTrace;
  final String? source;
  
  LogEntry({
    required this.level,
    required this.message,
    required this.timestamp,
    this.error,
    this.stackTrace,
    this.source,
  });
} 