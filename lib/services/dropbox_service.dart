import 'dart:convert';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/services/base_cloud_service.dart';

class DropboxService extends BaseCloudService {
  // Dropbox API配置
  static const String _clientId = 'YOUR_DROPBOX_CLIENT_ID'; // 需要替换为实际的Dropbox应用ID
  static const String _redirectUri = 'https://localhost';
  static const String _tokenEndpoint = 'https://api.dropboxapi.com/oauth2/token';
  static const String _authEndpoint = 'https://www.dropbox.com/oauth2/authorize';
  static const String _userInfoEndpoint = 'https://api.dropboxapi.com/2/users/get_current_account';
  static const String _uploadEndpoint = 'https://content.dropboxapi.com/2/files/upload';
  static const String _downloadEndpoint = 'https://content.dropboxapi.com/2/files/download';
  
  // 存储密钥
  static const String _accessTokenKey = 'dropbox_access_token';
  static const String _refreshTokenKey = 'dropbox_refresh_token';
  static const String _lastSyncTimeKey = 'dropbox_last_sync_time';
  static const String _userInfoKey = 'dropbox_user_info';
  static const String _isLoggedInKey = 'dropbox_is_logged_in';
  
  // 文件路径配置
  static const String _rootFolder = '/wallet';
  static const String _assetAccountsFile = '$_rootFolder/asset_accounts.json';
  static const String _liabilitiesFile = '$_rootFolder/liabilities.json';
  static const String _paymentPlansFile = '$_rootFolder/payment_plans.json';
  
  // 实例变量
  final dio.Dio _dio = dio.Dio();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _userInfo;
  DateTime? _lastSyncTime;
  
  // 获取本地化资源
  AppLocalizations? _l10n;
  
  // 设置上下文以获取本地化资源
  void setContext(BuildContext context) {
    _l10n = AppLocalizations.of(context);
  }
  
  // 构造函数
  DropboxService() {
    _dio.options.headers['Content-Type'] = 'application/json';
  }
  
  // CloudSyncInterface实现
  @override
  String get serviceName => 'Dropbox';
  
  @override
  String get serviceIcon => 'dropbox';
  
  // 获取登录状态
  @override
  bool get isLoggedIn => _accessToken != null;
  
  // 获取当前用户信息
  @override
  Map<String, dynamic>? get currentUser => _userInfo;
  
  // 加载认证状态
  @override
  Future<bool> loadAuthState() async {
    try {
      _accessToken = await _secureStorage.read(key: _accessTokenKey);
      _refreshToken = await _secureStorage.read(key: _refreshTokenKey);
      
      final prefs = await SharedPreferences.getInstance();
      
      // 加载上次同步时间
      final lastSyncTimeStr = prefs.getString(_lastSyncTimeKey);
      if (lastSyncTimeStr != null) {
        _lastSyncTime = DateTime.parse(lastSyncTimeStr);
      }
      
      // 加载用户信息
      final userInfoStr = prefs.getString(_userInfoKey);
      if (userInfoStr != null) {
        _userInfo = jsonDecode(userInfoStr) as Map<String, dynamic>;
      }
      
      // 如果有访问令牌，则验证令牌有效性
      if (_accessToken != null) {
        try {
          await _getUserInfo();
          return true;
        } catch (e) {
          // 如果令牌无效，尝试刷新
          if (_refreshToken != null) {
            try {
              await _refreshAccessToken();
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
  
  // 开始OAuth流程
  @override
  Future<void> startAuthFlow() async {
    final authUrl = Uri.parse(
      '$_authEndpoint?client_id=$_clientId&response_type=code&redirect_uri=$_redirectUri'
    );
    
    if (await canLaunchUrl(authUrl)) {
      await launchUrl(authUrl, mode: LaunchMode.externalApplication);
    } else {
      throw Exception(_l10n?.cannotOpenBrowser ?? 'Cannot open browser for authorization');
    }
  }
  
  // 处理OAuth回调
  @override
  Future<bool> handleAuthCallback(String code) async {
    try {
      // 使用授权码获取访问令牌
      final response = await _dio.post(
        _tokenEndpoint,
        data: {
          'code': code,
          'grant_type': 'authorization_code',
          'client_id': _clientId,
          'redirect_uri': _redirectUri,
        },
        options: dio.Options(
          contentType: dio.Headers.formUrlEncodedContentType,
        ),
      );
      
      _accessToken = response.data['access_token'] as String;
      _refreshToken = response.data['refresh_token'] as String;
      
      // 保存令牌到安全存储
      await _secureStorage.write(key: _accessTokenKey, value: _accessToken);
      await _secureStorage.write(key: _refreshTokenKey, value: _refreshToken);
      
      // 获取用户信息
      await _getUserInfo();
      
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('${_l10n?.authorizationFailed ?? 'Authorization Failed'}: $e');
      }
      return false;
    }
  }
  
  // 刷新访问令牌
  Future<void> _refreshAccessToken() async {
    if (_refreshToken == null) {
      throw Exception(_l10n?.notLoggedIn ?? 'Not logged in');
    }
    
    final response = await _dio.post(
      _tokenEndpoint,
      data: {
        'grant_type': 'refresh_token',
        'refresh_token': _refreshToken,
        'client_id': _clientId,
      },
      options: dio.Options(
        contentType: dio.Headers.formUrlEncodedContentType,
      ),
    );
    
    _accessToken = response.data['access_token'] as String;
    if (response.data['refresh_token'] != null) {
      _refreshToken = response.data['refresh_token'] as String;
      await _secureStorage.write(key: _refreshTokenKey, value: _refreshToken);
    }
    
    await _secureStorage.write(key: _accessTokenKey, value: _accessToken);
  }
  
  // 获取用户信息
  Future<void> _getUserInfo() async {
    if (_accessToken == null) {
      throw Exception(_l10n?.notLoggedIn ?? 'Not logged in');
    }
    
    final response = await _dio.post(
      _userInfoEndpoint,
      options: dio.Options(
        headers: {
          'Authorization': 'Bearer $_accessToken',
        },
      ),
    );
    
    _userInfo = {
      'displayName': response.data['name']['display_name'],
      'email': response.data['email'],
    };
    
    // 保存用户信息
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userInfoKey, jsonEncode(_userInfo));
  }
  
  // 退出登录
  @override
  Future<void> signOut() async {
    _accessToken = null;
    _refreshToken = null;
    _userInfo = null;
    
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userInfoKey);
  }
  
  // 获取上次同步时间
  @override
  Future<DateTime?> getLastSyncTime() async {
    return _lastSyncTime;
  }
  
  // 设置上次同步时间
  Future<void> _updateLastSyncTime() async {
    _lastSyncTime = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastSyncTimeKey, _lastSyncTime!.toIso8601String());
  }
  
  // 确保文件夹存在
  Future<void> _ensureFolderExists() async {
    try {
      // 尝试创建根文件夹，如果已存在会抛出异常，我们忽略这个异常
      await _dio.post(
        'https://api.dropboxapi.com/2/files/create_folder_v2',
        data: {
          'path': _rootFolder,
          'autorename': false,
        },
        options: dio.Options(
          headers: {
            'Authorization': 'Bearer $_accessToken',
            'Content-Type': 'application/json',
          },
        ),
      );
    } catch (e) {
      // 忽略文件夹已存在的错误
    }
  }
  
  // 上传文件
  Future<void> _uploadFile(String path, String content) async {
    if (_accessToken == null) {
      throw Exception(_l10n?.notLoggedIn ?? 'Not logged in');
    }
    
    await _dio.post(
      _uploadEndpoint,
      data: content,
      options: dio.Options(
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Dropbox-API-Arg': jsonEncode({
            'path': path,
            'mode': 'overwrite',
          }),
          'Content-Type': 'application/octet-stream',
        },
      ),
    );
  }
  
  // 下载文件
  Future<String> _downloadFile(String path) async {
    if (_accessToken == null) {
      throw Exception(_l10n?.notLoggedIn ?? 'Not logged in');
    }
    
    final response = await _dio.post(
      _downloadEndpoint,
      options: dio.Options(
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Dropbox-API-Arg': jsonEncode({
            'path': path,
          }),
        },
        responseType: dio.ResponseType.plain,
      ),
    );
    
    return response.data as String;
  }
  
  // 同步所有数据到云
  @override
  Future<void> syncAllDataToCloud({
    required List<AssetAccount> assetAccounts,
    required List<Liability> liabilities,
    required List<PaymentPlan> paymentPlans,
  }) async {
    if (_accessToken == null) {
      throw Exception(_l10n?.notLoggedIn ?? 'Not logged in');
    }
    
    // 确保文件夹存在
    await _ensureFolderExists();
    
    // 资产账户
    final accountMaps = assetAccounts.map((acc) {
      return {
        'id': acc.id,
        'name': acc.name,
        'balance': acc.balance,
        'remark': acc.remark,
        'createdAt': acc.createdAt.toIso8601String(),
        'lastUpdated': acc.lastUpdated.toIso8601String(),
        'isHidden': acc.isHidden,
        'group': acc.group,
        'includeInAssets': acc.includeInAssets,
        'color': acc.color,
      };
    }).toList();
    
    final assetAccountsJson = jsonEncode({
      'version': 1,
      'accounts': accountMaps,
    });
    await _uploadFile(_assetAccountsFile, assetAccountsJson);
    
    // 负债
    final liabilityMaps = liabilities.map((liab) {
      return {
        'id': liab.id,
        'name': liab.name,
        'totalAmount': liab.totalAmount,
        'remainingAmount': liab.remainingAmount,
        'isInstallment': liab.isInstallment,
        'installmentCount': liab.installmentCount,
        'installmentAmount': liab.installmentAmount,
        'nextPaymentDate': liab.nextPaymentDate?.toIso8601String(),
        'paymentDay': liab.paymentDay,
        'remark': liab.remark,
        'createdAt': liab.createdAt.toIso8601String(),
        'lastUpdated': liab.lastUpdated.toIso8601String(),
        'color': liab.color,
        'includeInLiabilities': liab.includeInLiabilities,
      };
    }).toList();
    
    final liabilitiesJson = jsonEncode({
      'version': 1,
      'liabilities': liabilityMaps,
    });
    await _uploadFile(_liabilitiesFile, liabilitiesJson);
    
    // 还款计划
    final planMaps = paymentPlans.map((plan) {
      return {
        'id': plan.id,
        'liabilityId': plan.liabilityId,
        'installmentNumber': plan.installmentNumber,
        'amount': plan.amount,
        'dueDate': plan.dueDate.toIso8601String(),
        'isPaid': plan.isPaid,
        'paidDate': plan.paidDate?.toIso8601String(),
        'remark': plan.remark,
        'createdAt': plan.createdAt.toIso8601String(),
        'lastUpdated': plan.lastUpdated.toIso8601String(),
      };
    }).toList();
    
    final paymentPlansJson = jsonEncode({
      'version': 1,
      'plans': planMaps,
    });
    await _uploadFile(_paymentPlansFile, paymentPlansJson);
    
    // 更新同步时间
    await _updateLastSyncTime();
  }
  
  // 从云获取所有数据
  @override
  Future<Map<String, dynamic>> getAllDataFromCloud() async {
    if (_accessToken == null) {
      throw Exception(_l10n?.notLoggedIn ?? 'Not logged in');
    }
    
    try {
      // 获取资产账户
      final assetAccountsJson = await _downloadFile(_assetAccountsFile);
      final assetAccountsData = jsonDecode(assetAccountsJson) as Map<String, dynamic>;
      final accountMaps = (assetAccountsData['accounts'] as List).cast<Map<String, dynamic>>();
      
      final assetAccounts = accountMaps.map((map) => AssetAccount(
        id: map['id'] as String,
        name: map['name'] as String,
        balance: (map['balance'] as num).toDouble(),
        remark: map['remark'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
        lastUpdated: DateTime.parse(map['lastUpdated'] as String),
        isHidden: map['isHidden'] as bool,
        group: map['group'] as String?,
        includeInAssets: map['includeInAssets'] as bool,
        color: map['color'] as String?,
      )).toList();
      
      // 获取负债
      final liabilitiesJson = await _downloadFile(_liabilitiesFile);
      final liabilitiesData = jsonDecode(liabilitiesJson) as Map<String, dynamic>;
      final liabilityMaps = (liabilitiesData['liabilities'] as List).cast<Map<String, dynamic>>();
      
      final liabilities = liabilityMaps.map((map) => Liability(
        id: map['id'] as String,
        name: map['name'] as String,
        totalAmount: (map['totalAmount'] as num).toDouble(),
        remainingAmount: (map['remainingAmount'] as num).toDouble(),
        isInstallment: map['isInstallment'] as bool,
        installmentCount: map['installmentCount'] as int?,
        installmentAmount: map['installmentAmount'] != null ? (map['installmentAmount'] as num).toDouble() : null,
        nextPaymentDate: map['nextPaymentDate'] != null ? DateTime.parse(map['nextPaymentDate'] as String) : null,
        paymentDay: map['paymentDay'] as int?,
        remark: map['remark'] as String?,
        color: map['color'] as String?,
        includeInLiabilities: map['includeInLiabilities'] as bool? ?? true,
        createdAt: DateTime.parse(map['createdAt'] as String),
        lastUpdated: DateTime.parse(map['lastUpdated'] as String),
      )).toList();
      
      // 获取还款计划
      final paymentPlansJson = await _downloadFile(_paymentPlansFile);
      final paymentPlansData = jsonDecode(paymentPlansJson) as Map<String, dynamic>;
      final planMaps = (paymentPlansData['plans'] as List).cast<Map<String, dynamic>>();
      
      final paymentPlans = planMaps.map((map) => PaymentPlan(
        id: map['id'] as String,
        liabilityId: map['liabilityId'] as String,
        installmentNumber: map['installmentNumber'] as int,
        amount: (map['amount'] as num).toDouble(),
        dueDate: DateTime.parse(map['dueDate'] as String),
        isPaid: map['isPaid'] as bool,
        paidDate: map['paidDate'] != null ? DateTime.parse(map['paidDate'] as String) : null,
        remark: map['remark'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
        lastUpdated: DateTime.parse(map['lastUpdated'] as String),
      )).toList();
      
      // 更新同步时间
      await _updateLastSyncTime();
      
      return {
        'assetAccounts': assetAccounts,
        'liabilities': liabilities,
        'paymentPlans': paymentPlans,
      };
    } catch (e) {
      throw Exception('${_l10n?.cloudFetchFailed ?? 'Failed to fetch data from cloud'}: $e');
    }
  }
  
  // 实现BaseCloudService要求的getter
  @override
  String get lastSyncTimeKey => _lastSyncTimeKey;
  
  @override
  String get userInfoKey => _userInfoKey;
  
  @override
  String get isLoggedInKey => _isLoggedInKey;
  
  @override
  String get credentialsKey => _accessTokenKey;
} 