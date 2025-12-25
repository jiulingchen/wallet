import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:wallet/models/payment_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart' hide openAppSettings;
import 'package:permission_handler/permission_handler.dart' as permission show openAppSettings;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  
  factory NotificationService() => _instance;
  
  NotificationService._internal();
  
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  // 通知设置方法通道
  static const MethodChannel _channel = MethodChannel('com.wallet.wallet/notification_settings');
  
  // 首次运行标识的键
  static const String _firstRunKey = 'notification_first_run';
  // 权限请求计数键
  static const String _permissionRequestCountKey = 'notification_permission_request_count';
  
  Future<void> init() async {
    try {
      // 初始化时区数据
      tz_data.initializeTimeZones();
      
      // 设置本地时区 - 使用更健壮的方法
      try {
        // 尝试使用设备时区名称
        final String timeZoneName = DateTime.now().timeZoneName;
        tz.setLocalLocation(tz.getLocation(timeZoneName));
      } catch (e) {
        // 如果失败，使用UTC偏移量来推断时区
        final now = DateTime.now();
        final utcOffset = now.timeZoneOffset;
        final hours = utcOffset.inHours;
        final minutes = (utcOffset.inMinutes % 60).abs();
        
        // 构建类似 Etc/GMT+8 或 Etc/GMT-5:30 的时区名称
        final sign = hours >= 0 ? '-' : '+'; // IANA时区中符号是相反的
        final formattedHours = hours.abs();
        final timeZone = minutes == 0
            ? 'Etc/GMT$sign$formattedHours'
            : 'Etc/GMT$sign$formattedHours:$minutes';
        
        try {
          tz.setLocalLocation(tz.getLocation(timeZone));
        } catch (e2) {
          // 最后的后备方案：使用UTC
          tz.setLocalLocation(tz.getLocation('UTC'));
          if (kDebugMode) {
            print('无法设置本地时区，使用UTC作为默认值: $e2');
          }
        }
        
        if (kDebugMode) {
          print('使用时区偏移量设置时区: $timeZone');
        }
      }
      
      // 初始化通知插件
      final AndroidInitializationSettings androidSettings = 
          AndroidInitializationSettings('@mipmap/launcher_icon');
      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      
      final InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      
      await _notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // 处理通知点击事件
          if (kDebugMode) {
            print('通知点击: ${response.payload}');
          }
        },
      );
      
      // 创建默认通知渠道（Android）
      if (Platform.isAndroid) {
        await _createNotificationChannel();
      }
      
      if (kDebugMode) {
        print('通知服务初始化成功');
      }
    } catch (e) {
      if (kDebugMode) {
        print('通知服务初始化失败: $e');
      }
    }
  }
  
  // 检查是否首次运行
  Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    return !prefs.containsKey(_firstRunKey);
  }
  
  // 标记已经不是首次运行
  Future<void> markNotFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstRunKey, false);
  }
  
  // 获取权限请求计数
  Future<int> _getPermissionRequestCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_permissionRequestCountKey) ?? 0;
  }
  
  // 增加权限请求计数
  Future<void> _incrementPermissionRequestCount() async {
    final prefs = await SharedPreferences.getInstance();
    final count = await _getPermissionRequestCount();
    await prefs.setInt(_permissionRequestCountKey, count + 1);
  }
  
  // 显示首次运行的通知权限请求对话框
  Future<bool> showFirstRunPermissionDialog(BuildContext context) async {
    if (kIsWeb) return false; // Web平台不支持通知
    
    // 检查是否首次运行
    final isFirst = await isFirstRun();
    if (!isFirst) {
      // 检查权限状态，如果没有权限且请求次数少于3次，仍然显示对话框
      final hasPermission = await checkPermissionStatus();
      final requestCount = await _getPermissionRequestCount();
      
      if (!hasPermission && requestCount < 3) {
        return await _showPermissionRequestDialog(context);
      }
      return false; // 不是首次运行，不显示对话框
    }
    
    // 标记为非首次运行
    await markNotFirstRun();
    
    // 显示权限请求对话框
    return await _showPermissionRequestDialog(context);
  }
  
  // 显示权限请求对话框
  Future<bool> _showPermissionRequestDialog(BuildContext context) async {
    // 增加权限请求计数
    await _incrementPermissionRequestCount();
    
    // 显示权限请求对话框
    final result = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: const [
                  Icon(
                    Icons.notifications_active,
                    size: 24,
                    color: Colors.blue,
                  ),
                  SizedBox(width: 10),
                  Text(
                    '开启通知提醒',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Image.asset(
                'assets/icons/notification_icon.png',
                height: 80,
                width: 80,
                errorBuilder: (ctx, err, _) => const Icon(
                  Icons.notifications_active,
                  size: 80,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '鲸钱包需要通知权限来提醒您按时还款和重要财务事项。\n\n是否允许鲸钱包发送通知？',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('暂不开启'),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('允许'),
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    
    // 如果用户同意，请求权限
    if (result == true) {
      final granted = await requestPermission();
      if (!granted) {
        // 权限请求失败，提示用户手动开启
        if (context.mounted) {
          await showManualPermissionDialog(context);
        }
      }
      return granted;
    }
    
    return false;
  }
  
  // 显示手动开启权限的对话框
  Future<void> showManualPermissionDialog(BuildContext context) async {
    String settingsPath = '';
    String iconDescription = '';
    
    if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      final sdkInt = androidInfo.version.sdkInt;
      
      if (sdkInt >= 33) { // Android 13+
        settingsPath = '设置 > 应用 > 鲸钱包 > 通知';
        iconDescription = '在权限页面中，找到"通知"选项并开启';
      } else if (sdkInt >= 26) { // Android 8.0+
        settingsPath = '设置 > 应用和通知 > 鲸钱包 > 通知';
        iconDescription = '在通知设置中开启"显示通知"选项';
      } else { // 低版本Android
        settingsPath = '设置 > 应用 > 鲸钱包 > 通知';
        iconDescription = '在通知设置中开启通知权限';
      }
    } else if (Platform.isIOS) {
      settingsPath = '设置 > 鲸钱包 > 通知';
      iconDescription = '在通知设置中开启"允许通知"选项';
    }
    
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: const [
                  Icon(
                    Icons.notification_important,
                    size: 24,
                    color: Colors.orange,
                  ),
                  SizedBox(width: 10),
                  Text(
                    '需要通知权限',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Icon(
                Icons.notification_important,
                size: 64,
                color: Colors.orange,
              ),
              const SizedBox(height: 16),
              Text(
                '无法获取通知权限，请在系统设置中手动开启通知权限。\n\n路径：$settingsPath\n\n$iconDescription',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('取消'),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('去设置'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        _openSettings();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
  
  // 打开应用设置
  Future<void> _openSettings() async {
    try {
      if (Platform.isAndroid) {
        // Android平台打开应用设置
        final androidInfo = await _deviceInfo.androidInfo;
        final sdkInt = androidInfo.version.sdkInt;
        
        if (sdkInt >= 33) { // Android 13+
          // 尝试直接打开通知设置
          await _openAndroidNotificationSettings();
        } else {
          // 打开应用设置
          final result = await permission.openAppSettings();
          if (kDebugMode) {
            print('打开应用设置结果: $result');
          }
        }
      } else if (Platform.isIOS) {
        // iOS平台打开应用设置
        final url = Uri.parse('app-settings:');
        await launchUrl(url);
      }
    } catch (e) {
      if (kDebugMode) {
        print('无法打开应用设置: $e');
      }
      
      // 尝试使用备用方法打开设置
      try {
        final result = await permission.openAppSettings();
        if (kDebugMode) {
          print('备用方法打开应用设置结果: $result');
        }
      } catch (e2) {
        if (kDebugMode) {
          print('备用方法也无法打开设置: $e2');
        }
      }
    }
  }
  
  // 打开Android通知设置（Android 13+）
  Future<void> openAndroidNotificationSettings() async {
    await _openAndroidNotificationSettings();
  }
  
  // 内部方法：打开Android通知设置
  Future<void> _openAndroidNotificationSettings() async {
    try {
      // 尝试使用原生方法通道打开通知设置
      if (Platform.isAndroid) {
        await _channel.invokeMethod('openNotificationSettings');
      } else {
        // 回退到普通应用设置
        final result = await permission.openAppSettings();
        if (kDebugMode) {
          print('打开应用设置结果: $result');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('无法打开通知设置: $e');
      }
      
      // 回退到普通应用设置
      final result = await permission.openAppSettings();
      if (kDebugMode) {
        print('备用方法打开应用设置结果: $result');
      }
    }
  }
  
  // 请求通知权限
  Future<bool> requestPermission() async {
    bool granted = false;
    try {
      if (Platform.isIOS || Platform.isMacOS) {
        // iOS权限请求
        final settings = await _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
              critical: true, // 允许重要通知
            );
        granted = settings ?? false;
        
        if (kDebugMode) {
          print('iOS通知权限请求结果: $granted');
        }
      } else if (Platform.isAndroid) {
        // 检查Android版本
        final androidInfo = await _deviceInfo.androidInfo;
        final sdkInt = androidInfo.version.sdkInt;
        
        if (sdkInt >= 33) { // Android 13+ (API 33)
          // 使用permission_handler请求权限
          final status = await Permission.notification.request();
          granted = status.isGranted;
          
          if (kDebugMode) {
            print('Android 13+通知权限请求结果: $granted (状态: $status)');
          }
          
          // 如果权限被拒绝，尝试创建通知渠道，这可能会提示用户
          if (!granted) {
            await _createNotificationChannel();
            // 再次检查权限状态
            final newStatus = await Permission.notification.status;
            granted = newStatus.isGranted;
            
            // 如果仍然没有权限，尝试使用原生方法打开设置
            if (!granted) {
              try {
                // 通知用户需要手动开启权限
                if (kDebugMode) {
                  print('尝试打开系统设置以手动授权通知权限');
                }
              } catch (e) {
                if (kDebugMode) {
                  print('打开设置失败: $e');
                }
              }
            }
          }
        } else {
          // 旧版Android使用flutter_local_notifications
          final androidPlugin = _notificationsPlugin
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>();
          
          if (androidPlugin != null) {
            try {
              // 直接尝试请求权限
              granted = await androidPlugin.areNotificationsEnabled() ?? false;
              
              if (kDebugMode) {
                print('Android通知权限状态: $granted');
              }
            } catch (e) {
              if (kDebugMode) {
                print('检查Android通知权限失败: $e');
              }
              // 尝试使用备用方法
              try {
                // 创建通知渠道，可能会提示用户授权
                await _createNotificationChannel();
                
                // 再次检查权限状态
                granted = await androidPlugin.areNotificationsEnabled() ?? false;
              } catch (e2) {
                if (kDebugMode) {
                  print('备用权限检查也失败: $e2');
                }
                granted = false;
              }
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('请求通知权限时发生错误: $e');
      }
      granted = false;
    }
    
    return granted;
  }
  
  // 创建通知渠道（Android）
  Future<void> _createNotificationChannel() async {
    if (!Platform.isAndroid) return;
    
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin == null) return;
    
    // 重要通知渠道 - 还款提醒
    const AndroidNotificationChannel paymentChannel = AndroidNotificationChannel(
      'payment_reminder_channel',
      '还款提醒',
      description: '用于显示负债还款提醒的通知',
      importance: Importance.high,
      enableVibration: true,
      enableLights: true,
      playSound: true,
      showBadge: true,
    );
    
    await androidPlugin.createNotificationChannel(paymentChannel);
    
    // 一般信息渠道
    const AndroidNotificationChannel infoChannel = AndroidNotificationChannel(
      'info_channel',
      '一般信息',
      description: '用于显示一般信息的通知',
      importance: Importance.low,
      enableVibration: false,
      showBadge: false,
    );
    
    await androidPlugin.createNotificationChannel(infoChannel);
    
    // 交易渠道
    const AndroidNotificationChannel transactionChannel = AndroidNotificationChannel(
      'transaction_channel',
      '交易通知',
      description: '用于显示交易相关的通知',
      importance: Importance.defaultImportance,
      enableVibration: true,
      showBadge: true,
    );
    
    await androidPlugin.createNotificationChannel(transactionChannel);
    
    if (kDebugMode) {
      print('通知渠道创建成功');
    }
  }
  
  // 检查通知权限状态
  Future<bool> checkPermissionStatus() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        final sdkInt = androidInfo.version.sdkInt;
        
        if (sdkInt >= 33) { // Android 13+
          // 使用permission_handler检查权限
          final status = await Permission.notification.status;
          return status.isGranted;
        } else {
          // 旧版Android
          final androidPlugin = _notificationsPlugin
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>();
          
          if (androidPlugin != null) {
            try {
              final permissionStatus = await androidPlugin.areNotificationsEnabled();
              return permissionStatus ?? false;
            } catch (e) {
              // 如果方法不存在，则假设有权限（旧版Android）
              return true;
            }
          }
        }
      } else if (Platform.isIOS) {
        // iOS需要检查通知设置
        final iosPlugin = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();
        
        if (iosPlugin != null) {
          // 在iOS上，我们可以通过请求权限来检查状态
          final result = await iosPlugin.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
          return result ?? false;
        }
      }
      
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('检查通知权限状态失败: $e');
      }
      return false;
    }
  }
  
  // 通知详情
  NotificationDetails _getNotificationDetails({bool isImportant = true, String? channelId}) {
    String actualChannelId = channelId ?? (isImportant ? 'payment_reminder_channel' : 'info_channel');
    
    if (Platform.isAndroid) {
      return NotificationDetails(
        android: AndroidNotificationDetails(
          actualChannelId,
          _getChannelNameFromId(actualChannelId),
          channelDescription: _getChannelDescriptionFromId(actualChannelId),
          importance: isImportant ? Importance.high : Importance.low,
          priority: isImportant ? Priority.high : Priority.low,
          enableVibration: isImportant,
          enableLights: isImportant,
          color: isImportant ? const Color(0xFF2196F3) : null,
          category: _getCategoryFromChannelId(actualChannelId),
          styleInformation: BigTextStyleInformation(''),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: isImportant 
              ? InterruptionLevel.timeSensitive 
              : InterruptionLevel.active,
        ),
      );
    } else {
      return NotificationDetails(
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: isImportant 
              ? InterruptionLevel.timeSensitive 
              : InterruptionLevel.active,
        ),
      );
    }
  }
  
  // 获取渠道名称
  String _getChannelNameFromId(String channelId) {
    switch (channelId) {
      case 'payment_reminder_channel':
        return '还款提醒';
      case 'info_channel':
        return '一般信息';
      case 'transaction_channel':
        return '交易通知';
      default:
        return '通知';
    }
  }
  
  // 获取渠道描述
  String _getChannelDescriptionFromId(String channelId) {
    switch (channelId) {
      case 'payment_reminder_channel':
        return '用于显示负债还款提醒的通知';
      case 'info_channel':
        return '用于显示一般信息的通知';
      case 'transaction_channel':
        return '用于显示交易相关的通知';
      default:
        return '应用通知';
    }
  }
  
  // 获取通知类别
  AndroidNotificationCategory? _getCategoryFromChannelId(String channelId) {
    switch (channelId) {
      case 'payment_reminder_channel':
        return AndroidNotificationCategory.reminder;
      case 'info_channel':
        return AndroidNotificationCategory.social;
      case 'transaction_channel':
        return AndroidNotificationCategory.event;
      default:
        return null;
    }
  }
  
  // 显示即时通知
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    bool isImportant = true,
    String? channelId,
  }) async {
    try {
      // 检查权限
      final hasPermission = await checkPermissionStatus();
      if (!hasPermission) {
        if (kDebugMode) {
          print('没有通知权限，无法显示通知');
        }
        return;
      }
      
      await _notificationsPlugin.show(
        id,
        title,
        body,
        _getNotificationDetails(isImportant: isImportant, channelId: channelId),
        payload: payload,
      );
      
      if (kDebugMode) {
        print('显示通知成功: ID=$id, 标题=$title');
      }
    } catch (e) {
      if (kDebugMode) {
        print('显示通知失败: $e');
      }
    }
  }
  
  // 为还款计划设置通知
  Future<void> schedulePaymentPlanNotification(PaymentPlan plan, String liabilityName) async {
    if (plan.isPaid) return; // 已还款不需要通知
    
    try {
      // 首先检查权限
      final hasPermission = await checkPermissionStatus();
      if (!hasPermission) {
        if (kDebugMode) {
          print('没有通知权限，无法设置通知');
        }
        return;
      }
      
      final scheduledDate = tz.TZDateTime.from(
        plan.dueDate.subtract(const Duration(days: 1)), // 提前一天通知
        tz.local,
      );
      
      // 如果通知时间已经过去，就不设置通知
      if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
        if (kDebugMode) {
          print('通知时间已过期，不设置: ${plan.id}');
        }
        return;
      }
      
      final notificationId = plan.id.hashCode;
      final notificationTitle = '还款提醒';
      final notificationBody = '明天是 $liabilityName 的第 ${plan.installmentNumber} 期还款日，金额：${plan.amount} 元';
      
      if (kDebugMode) {
        print('正在设置还款通知: ID=$notificationId, 计划ID=${plan.id}, 时间=${scheduledDate.toString()}');
      }
      
      await _notificationsPlugin.zonedSchedule(
        notificationId,
        notificationTitle,
        notificationBody,
        scheduledDate,
        _getNotificationDetails(isImportant: true, channelId: 'payment_reminder_channel'),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      
      if (kDebugMode) {
        print('成功设置还款通知: ID=$notificationId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('设置还款通知失败: ${plan.id}, 错误: $e');
      }
    }
  }
  
  // 取消还款计划的提醒
  Future<void> cancelPaymentReminder(PaymentPlan plan) async {
    try {
      final notificationId = plan.id.hashCode;
      await _notificationsPlugin.cancel(notificationId);
      if (kDebugMode) {
        print('成功取消还款通知: ID=$notificationId, 计划ID=${plan.id}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('取消还款通知失败: ${plan.id}, 错误: $e');
      }
    }
  }
  
  // 取消所有提醒
  Future<void> cancelAllReminders() async {
    try {
      await _notificationsPlugin.cancelAll();
      if (kDebugMode) {
        print('成功取消所有通知');
      }
    } catch (e) {
      if (kDebugMode) {
        print('取消所有通知失败: $e');
      }
    }
  }
  
  // 为所有未还款的计划设置提醒
  Future<void> scheduleAllReminders(List<PaymentPlan> plans) async {
    if (kDebugMode) {
      print('准备设置所有计划通知，共${plans.length}个计划');
    }
    
    // 首先检查权限
    final hasPermission = await checkPermissionStatus();
    if (!hasPermission) {
      if (kDebugMode) {
        print('没有通知权限，无法设置通知');
      }
      return;
    }
    
    int successCount = 0;
    for (var plan in plans) {
      if (!plan.isPaid) {
        // 获取负债名称（简化处理，实际应从LiabilityService获取）
        final liabilityName = "负债";
        try {
          await schedulePaymentPlanNotification(plan, liabilityName);
          successCount++;
        } catch (e) {
          if (kDebugMode) {
            print('为计划设置通知失败: ${plan.id}, 错误: $e');
          }
        }
      }
    }
    
    if (kDebugMode) {
      print('通知设置完成，成功: $successCount/${plans.length}');
    }
  }
  
  // 为单个计划设置提醒（兼容旧方法）
  Future<void> schedulePaymentReminder(PaymentPlan plan) async {
    // 获取负债名称（简化处理，实际应从LiabilityService获取）
    final liabilityName = "负债";
    await schedulePaymentPlanNotification(plan, liabilityName);
  }
  
  // 显示一个测试通知，用于验证权限
  Future<void> showTestNotification() async {
    await showNotification(
      id: 9999,
      title: '测试通知',
      body: '如果您看到此通知，说明通知权限已成功开启',
      isImportant: false,
      channelId: 'info_channel',
    );
  }
  
  // 检查并请求通知权限
  Future<bool> checkAndRequestPermission(BuildContext context) async {
    // 检查权限状态
    final hasPermission = await checkPermissionStatus();
    
    // 如果已经有权限，直接返回
    if (hasPermission) {
      return true;
    }
    
    // 显示权限请求对话框
    return await showFirstRunPermissionDialog(context);
  }
}
