import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/screens/cloud_auth_screen.dart';
import 'package:wallet/services/cloud_sync_interface.dart';
import 'package:wallet/services/base_cloud_service.dart';
import 'package:wallet/services/providers.dart';

class CloudSyncScreen extends ConsumerStatefulWidget {
  const CloudSyncScreen({super.key});

  @override
  ConsumerState<CloudSyncScreen> createState() => _CloudSyncScreenState();
}

class _CloudSyncScreenState extends ConsumerState<CloudSyncScreen> {
  bool _isLoading = false;
  DateTime? _lastSyncTime;
  String? _errorMessage;
  
  @override
  void initState() {
    super.initState();
    // 延迟执行以确保context已经可用
    WidgetsBinding.instance.addPostFrameCallback((_) {
    _checkLoginStatus();
    });
  }
  
  Future<void> _checkLoginStatus() async {
    final cloudSyncServiceAsync = ref.read(cloudSyncServiceProvider);
    cloudSyncServiceAsync.whenData((cloudSyncService) async {
      // 设置上下文以获取本地化资源
      if (cloudSyncService is BaseCloudService) {
        cloudSyncService.setContext(context);
      }
      
      if (cloudSyncService.isLoggedIn) {
        _fetchLastSyncTime();
      } else {
        // 尝试从本地加载认证状态
        final isLoggedIn = await cloudSyncService.loadAuthState();
        if (isLoggedIn) {
          _fetchLastSyncTime();
        }
      }
    });
  }
  
  Future<void> _fetchLastSyncTime() async {
    try {
      final cloudSyncServiceAsync = ref.read(cloudSyncServiceProvider);
      cloudSyncServiceAsync.whenData((cloudSyncService) async {
        final lastSyncTime = await cloudSyncService.getLastSyncTime();
        if (mounted) {
          setState(() {
            _lastSyncTime = lastSyncTime;
          });
        }
      });
    } catch (e) {
      // 获取同步时间失败
    }
  }
  
  Future<void> _login() async {
    final cloudSyncServiceAsync = ref.read(cloudSyncServiceProvider);
    cloudSyncServiceAsync.whenData((cloudSyncService) async {
      // 设置上下文以获取本地化资源
      if (cloudSyncService is BaseCloudService) {
        cloudSyncService.setContext(context);
      }
      
      final result = await Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) => CloudAuthScreen(cloudSyncService: cloudSyncService),
        ),
      );
      
      if (result == true) {
        _fetchLastSyncTime();
        if (mounted) {
          setState(() {});
        }
      }
    });
  }
  
  Future<void> _logout() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final cloudSyncServiceAsync = ref.read(cloudSyncServiceProvider);
      cloudSyncServiceAsync.whenData((cloudSyncService) async {
        // 设置上下文以获取本地化资源
        if (cloudSyncService is BaseCloudService) {
          cloudSyncService.setContext(context);
        }
        
        await cloudSyncService.signOut();
        if (mounted) {
          setState(() {
            _lastSyncTime = null;
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = '${AppLocalizations.of(context)?.logoutFailed ?? 'Logout failed'}: ${e.toString()}';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  Future<void> _syncToCloud() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final assetService = ref.read(assetServiceProvider);
      final liabilityService = ref.read(liabilityServiceProvider);
      final cloudSyncServiceAsync = ref.read(cloudSyncServiceProvider);
      final l10n = AppLocalizations.of(context);
      
      cloudSyncServiceAsync.whenData((cloudSyncService) async {
        // 设置上下文以获取本地化资源
        if (cloudSyncService is BaseCloudService) {
          cloudSyncService.setContext(context);
        }
        
        await cloudSyncService.syncAllDataToCloud(
          assetAccounts: assetService.accounts,
          liabilities: liabilityService.liabilities,
          paymentPlans: liabilityService.paymentPlans,
        );
        
        await _fetchLastSyncTime();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n?.syncSuccessful ?? 'Data successfully synchronized to cloud')),
          );
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = '${AppLocalizations.of(context)?.syncFailed ?? 'Sync failed'}: ${e.toString()}';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  Future<void> _syncFromCloud() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final cloudSyncServiceAsync = ref.read(cloudSyncServiceProvider);
      
      cloudSyncServiceAsync.whenData((cloudSyncService) async {
        // 设置上下文以获取本地化资源
        if (cloudSyncService is BaseCloudService) {
          cloudSyncService.setContext(context);
        }
        
        // 显示确认对话框
        final confirmed = await showModalBottomSheet<bool>(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.cloud_download,
                        color: Theme.of(context).colorScheme.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n?.syncFromCloud ?? 'Download from Cloud',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(l10n?.confirmSyncFromCloudMessage ?? 'Downloading from cloud will overwrite your local data. Are you sure you want to continue?'),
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
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(l10n?.cancel ?? 'Cancel'),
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
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(l10n?.confirm ?? 'Confirm'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
        
        if (confirmed != true) {
          setState(() {
            _isLoading = false;
          });
          return;
        }
        
        // 获取云端数据
        final data = await cloudSyncService.getAllDataFromCloud();
        
        // 更新本地数据
        final assetService = ref.read(assetServiceProvider);
        final liabilityService = ref.read(liabilityServiceProvider);
        
        await assetService.replaceAllAccounts(data['assetAccounts']);
        await liabilityService.replaceAllLiabilities(data['liabilities']);
        await liabilityService.replaceAllPaymentPlans(data['paymentPlans']);
        
        await _fetchLastSyncTime();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)?.syncFromCloudSuccessful ?? 'Data successfully synchronized from cloud')),
          );
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = '${AppLocalizations.of(context)?.syncFailed ?? 'Sync failed'}: ${e.toString()}';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.cloudSync ?? 'Cloud Sync'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ref.watch(cloudSyncServiceProvider).when(
          data: (cloudSyncService) => _buildContent(cloudSyncService, context),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Text('${l10n?.error ?? 'Error'}: $error'),
          ),
        ),
      ),
    );
  }
  
  Widget _buildContent(CloudSyncInterface cloudSyncService, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLoggedIn = cloudSyncService.isLoggedIn;
    final user = cloudSyncService.currentUser;
    
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 登录状态
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${l10n?.loginStatus ?? 'Login Status - '}${cloudSyncService.serviceName}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          _getServiceIcon(cloudSyncService.serviceIcon),
                          color: Colors.blue,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (isLoggedIn && user != null) ...[
                      ListTile(
                        leading: user['avatarUrl'] != null ? 
                          // 显示用户头像
                          ClipOval(
                            child: Image.network(
                              user['avatarUrl'],
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(
                                Icons.cloud_done,
                                size: 40, 
                                color: Colors.blue,
                              ),
                            ),
                          ) : 
                          // 显示默认图标
                          const Icon(Icons.cloud_done, size: 40, color: Colors.blue),
                        title: Text(user['displayName'] ?? l10n?.defaultUsername ?? 'User'),
                        subtitle: Text(user['email'] ?? ''),
                        contentPadding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 8),
                      if (_lastSyncTime != null) ...[
                        Row(
                          children: [
                            Text(l10n?.lastSync ?? 'Last sync: '),
                            Text(DateFormat('yyyy-MM-dd HH:mm').format(_lastSyncTime!)),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      ElevatedButton(
                        onPressed: _logout,
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.red,
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        child: Text(l10n?.logout ?? 'Logout'),
                      ),
                    ] else ...[
                      Text(l10n?.cloudNotConnected ?? 'You are not logged in. Please log in to use cloud sync.'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _login,
                        child: Text(l10n?.connectCloud ?? 'Connect to Cloud'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // 同步操作
            if (isLoggedIn) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.syncOperations ?? 'Sync Operations',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      // 同步按钮
                      Row(
                        children: [
                          // 上传数据按钮
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _syncToCloud,
                              icon: const Icon(Icons.cloud_upload),
                              label: Text(l10n?.syncToCloud ?? 'Upload to Cloud'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // 下载数据按钮
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _syncFromCloud,
                              icon: const Icon(Icons.cloud_download),
                              label: Text(l10n?.syncFromCloud ?? 'Download from Cloud'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            // 错误信息
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          const SizedBox(width: 8),
                          Text(
                            l10n?.errorMessage ?? 'Error Message',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_errorMessage!),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  IconData _getServiceIcon(String iconName) {
    switch (iconName) {
      case 'dropbox':
        return Icons.folder;
      case 'apple':
        return Icons.apple;
      case 'huawei':
        return Icons.phone_android;
      case 'google_drive':
        return Icons.drive_folder_upload;
      default:
        return Icons.cloud;
    }
  }
} 