import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/services/log_service.dart';
import 'dart:io';

class LogViewerScreen extends ConsumerStatefulWidget {
  const LogViewerScreen({super.key});

  @override
  ConsumerState<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends ConsumerState<LogViewerScreen> {
  final ScrollController _scrollController = ScrollController();
  LogLevel _selectedMinLevel = LogLevel.info;
  String _logFileContent = '';
  bool _isLoadingFile = false;

  @override
  void initState() {
    super.initState();
    _loadLogFile();
  }

  Future<void> _loadLogFile() async {
    setState(() {
      _isLoadingFile = true;
    });

    try {
      final logService = ref.read(logServiceProvider);
      final content = await logService.readLogFile();
      
      // 检查组件是否仍然挂载
      if (!mounted) return;
      
      setState(() {
        _logFileContent = content;
        _isLoadingFile = false;
      });
      
      // 滚动到底部
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _logFileContent = '加载日志文件失败: $e';
        _isLoadingFile = false;
      });
    }
  }

  Future<void> _shareLogFile() async {
    final logService = ref.read(logServiceProvider);
    final path = await logService.getLogFilePath();
    
    if (!mounted) return;
    
    if (path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to share log file on Web platform')),
      );
      return;
    }
    
    final file = File(path);
    if (await file.exists()) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          subject: 'Wallet App Error Logs'
        )
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log file does not exist')),
      );
    }
  }
  
  Future<void> _copyLogsToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _logFileContent));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logs copied to clipboard')),
    );
  }

  Future<void> _clearLogs() async {
    final logService = ref.read(logServiceProvider);
    await logService.clearLogFile();
    await _loadLogFile();
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logs cleared')),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final logService = ref.watch(logServiceProvider);
    final LogLevel minLevel = _selectedMinLevel;
    final logs = logService.getLogs(minLevel: minLevel);
    final theme = Theme.of(context);
    
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Log Viewer'),
          centerTitle: true,
          actions: [
            PopupMenuButton<LogLevel>(
              tooltip: 'Select log level',
              icon: const Icon(Icons.filter_list),
              onSelected: (LogLevel level) {
                setState(() {
                  _selectedMinLevel = level;
                });
              },
              itemBuilder: (context) => const [
                PopupMenuItem<LogLevel>(
                  value: LogLevel.debug,
                  child: Text('Debug and above'),
                ),
                PopupMenuItem<LogLevel>(
                  value: LogLevel.info,
                  child: Text('Info and above'),
                ),
                PopupMenuItem<LogLevel>(
                  value: LogLevel.warning,
                  child: Text('Warning and above'),
                ),
                PopupMenuItem<LogLevel>(
                  value: LogLevel.error,
                  child: Text('Error and above'),
                ),
                PopupMenuItem<LogLevel>(
                  value: LogLevel.fatal,
                  child: Text('Fatal only'),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Clear Logs',
              onPressed: _clearLogs,
            ),
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Share Logs',
              onPressed: _shareLogFile,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Memory Logs'),
              Tab(text: 'Log File'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 内存日志标签页
            logs.isEmpty
                ? const Center(child: Text('No log records'))
                : ListView.builder(
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      return LogItem(log: log);
                    },
                  ),
            
            // 日志文件标签页
            _isLoadingFile
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            _logFileContent.isEmpty ? 'No error logs' : _logFileContent,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                      
                      // 底部工具栏
                      if (_logFileContent.isNotEmpty)
                        Container(
                          color: theme.colorScheme.surface,
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                icon: const Icon(Icons.copy),
                                label: const Text('Copy All'),
                                onPressed: _copyLogsToClipboard,
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                icon: const Icon(Icons.refresh),
                                label: const Text('Refresh'),
                                onPressed: _loadLogFile,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

class LogItem extends StatelessWidget {
  final LogEntry log;
  
  const LogItem({super.key, required this.log});
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeFormat = DateFormat('HH:mm:ss');
    
    // 根据日志级别选择颜色
    Color getLogLevelColor() {
      switch (log.level) {
        case LogLevel.debug:
          return Colors.grey;
        case LogLevel.info:
          return theme.colorScheme.primary;
        case LogLevel.warning:
          return Colors.orange;
        case LogLevel.error:
          return Colors.red;
        case LogLevel.fatal:
          return Colors.deepPurple;
      }
    }
    
    return ExpansionTile(
      title: Text(
        log.message,
        style: TextStyle(
          fontWeight: log.level.index >= LogLevel.warning.index 
              ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        '${timeFormat.format(log.timestamp)} - ${log.source ?? "Unknown Source"}',
        style: TextStyle(
          fontSize: 12,
          color: theme.textTheme.bodySmall?.color,
        ),
      ),
      leading: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: getLogLevelColor(),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(
            _getLogLevelIcon(),
            color: Colors.white,
            size: 16,
          ),
        ),
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (log.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Error: ${log.error}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
                if (log.stackTrace != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      log.stackTrace.toString(),
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        color: Colors.grey.shade800,
                      ),
                      maxLines: 15,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
  
  IconData _getLogLevelIcon() {
    switch (log.level) {
      case LogLevel.debug:
        return Icons.code;
      case LogLevel.info:
        return Icons.info_outline;
      case LogLevel.warning:
        return Icons.warning_amber_outlined;
      case LogLevel.error:
        return Icons.error_outline;
      case LogLevel.fatal:
        return Icons.dangerous_outlined;
    }
  }
} 