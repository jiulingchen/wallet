import 'dart:io';
import 'package:wallet/services/android_cloud_service.dart';
import 'package:wallet/services/cloud_sync_interface.dart';
import 'package:wallet/services/dropbox_service.dart';
// import 'package:wallet/services/huawei_cloud_service.dart';
import 'package:wallet/services/icloud_service.dart';

/// 云同步服务工厂
/// 根据设备类型选择合适的云同步服务
class CloudSyncFactory {
  static CloudSyncInterface? _instance;
  
  /// 获取云同步服务实例
  static Future<CloudSyncInterface> getInstance() async {
    if (_instance != null) {
      return _instance!;
    }
    
    if (Platform.isIOS) {
      _instance = ICloudService();
    } else if (Platform.isAndroid) {
      // 所有Android设备都使用Google云备份
      _instance = AndroidCloudService();
    } else {
      // 默认使用Dropbox作为备选
      _instance = DropboxService();
    }
    
    return _instance!;
  }
}