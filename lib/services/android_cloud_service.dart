import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/base_cloud_service.dart';

/// Android设备通用云同步服务 - 使用Google Drive
class AndroidCloudService extends BaseCloudService {
  // Google Drive API配置
  static const String _clientId = 'YOUR_GOOGLE_CLIENT_ID'; // 需要替换为实际的Google应用ID
  static const String _redirectUri = 'https://localhost';
  static const String _authEndpoint = 'https://accounts.google.com/o/oauth2/v2/auth';
  
  // 存储密钥
  static const String _refreshTokenKey = 'google_drive_refresh_token';
  static const String _lastSyncTimeKey = 'google_drive_last_sync_time';
  static const String _userInfoKey = 'google_drive_user_info';
  static const String _credentialsKey = 'google_drive_credentials';
  
  // 覆盖基类属性
  @override
  String get lastSyncTimeKey => _lastSyncTimeKey;
  
  @override
  String get userInfoKey => _userInfoKey;
  
  @override
  String get isLoggedInKey => 'google_drive_is_logged_in';
  
  @override
  String get credentialsKey => _credentialsKey;
  
  // 实例变量
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _userInfo;
  DateTime? _lastSyncTime;
  String? _rootFolderId;
  
  @override
  String get serviceName => 'Google Drive';
  
  @override
  String get serviceIcon => 'google_drive';
  
  @override
  bool get isLoggedIn => _accessToken != null;
  
  @override
  Map<String, dynamic>? get currentUser => _userInfo;
  
  @override
  Future<bool> loadAuthState() async {
    try {
      _accessToken = await getCredentials();
      _refreshToken = await _secureStorage.read(key: _refreshTokenKey);
      
      final prefs = await SharedPreferences.getInstance();
      
      // 加载存储的数据
      await loadStoredData(prefs);
      
      // 如果有访问令牌，则验证令牌有效性
      if (_accessToken != null) {
        try {
          await _getUserInfo();
          setLoggedIn(true);
          return true;
        } catch (e) {
          // 如果令牌无效，尝试刷新
          if (_refreshToken != null) {
            try {
              await _refreshAccessToken();
              setLoggedIn(true);
              return true;
            } catch (e) {
              // 刷新失败，清除令牌
              await signOut();
            }
          } else {
            // 没有刷新令牌，清除数据
            await signOut();
          }
        }
      }
      
      return false;
    } catch (e) {
      return false;
    }
  }
  
  // 刷新访问令牌
  Future<void> _refreshAccessToken() async {
    if (_refreshToken == null) {
      throw Exception('没有刷新令牌');
    }
    
    // 实际实现应该使用dio或http包发送请求
    // 这里简单模拟刷新令牌成功
    _accessToken = 'new_access_token_${DateTime.now().millisecondsSinceEpoch}';
    await saveCredentials(_accessToken!);
  }
  
  // 获取用户信息
  Future<void> _getUserInfo() async {
    if (_accessToken == null) {
      throw Exception('未登录');
    }
    
    // 实际实现应该使用dio或http包发送请求
    // 这里简单模拟获取用户信息成功
    _userInfo = {
      'displayName': 'Google用户',
      'email': 'user@gmail.com',
    };
    
    // 保存用户信息
    await saveAuthState();
  }
  
  @override
  Future<void> startAuthFlow() async {
    final scope = Uri.encodeComponent('https://www.googleapis.com/auth/drive.file https://www.googleapis.com/auth/userinfo.profile https://www.googleapis.com/auth/userinfo.email');
    final authUrl = Uri.parse(
      '$_authEndpoint?client_id=$_clientId&response_type=code&redirect_uri=$_redirectUri&scope=$scope&access_type=offline&prompt=consent'
    );
    
    if (await canLaunchUrl(authUrl)) {
      await launchUrl(authUrl, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('无法打开浏览器进行授权');
    }
  }
  
  @override
  Future<bool> handleAuthCallback(String code) async {
    try {
      // 实际实现应该使用dio或http包发送请求
      // 这里简单模拟授权成功
      _accessToken = 'access_token_${DateTime.now().millisecondsSinceEpoch}';
      _refreshToken = 'refresh_token_${DateTime.now().millisecondsSinceEpoch}';
      
      // 保存令牌到安全存储
      await saveCredentials(_accessToken!);
      await _secureStorage.write(key: _refreshTokenKey, value: _refreshToken);
      
      // 获取用户信息
      await _getUserInfo();
      
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('OAuth处理失败: $e');
      }
      return false;
    }
  }
  
  @override
  Future<void> signOut() async {
    _accessToken = null;
    _refreshToken = null;
    _userInfo = null;
    _rootFolderId = null;
    
    await _secureStorage.delete(key: _refreshTokenKey);
    await clearAuthState();
  }
  
  @override
  Future<DateTime?> getLastSyncTime() async {
    return _lastSyncTime;
  }
  
  Future<void> _updateLastSyncTime() async {
    _lastSyncTime = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastSyncTimeKey, _lastSyncTime!.toIso8601String());
  }
  
  // 确保应用文件夹存在
  Future<String> _ensureAppFolderExists() async {
    if (_rootFolderId != null) {
      return _rootFolderId!;
    }
    
    // 实际实现应该使用dio或http包发送请求
    // 这里简单模拟创建文件夹成功
    _rootFolderId = 'folder_id_${DateTime.now().millisecondsSinceEpoch}';
    return _rootFolderId!;
  }
  
  @override
  Future<void> syncAllDataToCloud({
    required List<AssetAccount> assetAccounts,
    required List<Liability> liabilities,
    required List<PaymentPlan> paymentPlans,
  }) async {
    checkLoggedIn();
    
    try {
      // 确保应用文件夹存在
      await _ensureAppFolderExists();
      
      // 准备数据
      final dataPackage = prepareDataForSync(assetAccounts, liabilities, paymentPlans);
      
      // 模拟上传到Google Drive
      if (kDebugMode) {
        print('同步到Google Drive: 资产账户数据长度 ${dataPackage['assetAccounts']?.length}');
        print('同步到Google Drive: 负债数据长度 ${dataPackage['liabilities']?.length}');
        print('同步到Google Drive: 还款计划数据长度 ${dataPackage['paymentPlans']?.length}');
      }
      
      // 更新同步时间
      await _updateLastSyncTime();
    } catch (e) {
      if (kDebugMode) {
        print('同步到Google Drive失败: $e');
      }
      rethrow;
    }
  }
  
  @override
  Future<Map<String, dynamic>> getAllDataFromCloud() async {
    checkLoggedIn();
    
    // 实际实现应该使用dio或http包发送请求
    // 这里简单模拟从Google Drive获取数据失败
    
    throw Exception('从Google Drive获取数据功能尚未实现');
  }
} 