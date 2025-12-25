import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/screens/cloud_sync_screen.dart';
import 'package:wallet/screens/language_screen.dart';
import 'package:wallet/screens/mortgage_calculator_screen.dart';
import 'package:wallet/screens/compound_interest_calculator_screen.dart';
// import 'package:wallet/screens/log_viewer_screen.dart';
// import 'package:wallet/screens/error_monitor_screen.dart';
// import 'package:wallet/screens/biometric_test_screen.dart';
import 'package:wallet/services/notification_service.dart';
// import 'package:wallet/services/auth_service.dart';
import 'package:wallet/services/providers.dart';
import 'package:wallet/services/biometric_service.dart';
import 'package:wallet/services/language_service.dart';
import 'package:wallet/widgets/keep_alive_wrapper.dart';
import 'package:wallet/widgets/memorizer.dart';
import 'package:wallet/l10n/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isNotificationEnabled = false;
  bool _isLoading = false;
  bool _isBiometricEnabled = false;
  bool _isBiometricAvailable = false;
  
  @override
  void initState() {
    super.initState();
    _checkNotificationPermission();
    _loadBiometricSettings();
  }
  
  Future<void> _checkNotificationPermission() async {
    if (kIsWeb) return; // Web平台不支持本地通知
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final notificationService = NotificationService();
      final granted = await notificationService.requestPermission();
      
      if (kDebugMode) {
        print('Notification permission check result: $granted');
      }
      
      setState(() {
        _isNotificationEnabled = granted;
      });
    } catch (e) {
      // 权限检查失败
      if (kDebugMode) {
        print('Failed to check notification permission: $e');
      }
      _showErrorDialog(AppLocalizations.of(context)?.error ?? 'An error occurred while checking notification permissions. Please enable notifications in system settings manually.');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  Future<void> _loadBiometricSettings() async {
    if (kIsWeb) return; // Web平台不支持生物识别
    
    try {
      final biometricService = BiometricService();
      final isAvailable = await biometricService.isBiometricAvailable();
      final isEnabled = await biometricService.isBiometricEnabled();
      
      setState(() {
        _isBiometricAvailable = isAvailable;
        _isBiometricEnabled = isEnabled;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Biometric settings loading failed: $e');
      }
    }
  }
  
  Future<void> _toggleBiometric(bool value) async {
    if (kIsWeb) return; // Web平台不支持生物识别
    
    try {
      final biometricService = BiometricService();
      final l10n = AppLocalizations.of(context);
      
      if (value) {
        // 开启生物识别
        final promptMessage = l10n?.verifyIdentity ?? 'Verify your identity to enable biometric authentication';
        final authenticated = await biometricService.authenticate(promptMessage);
        
        if (!mounted) return;
        
        if (authenticated) {
          await biometricService.setBiometricEnabled(true);
          setState(() {
            _isBiometricEnabled = true;
          });
        }
      } else {
        // 关闭生物识别前显示警告
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return AlertDialog(
              title: Text(l10n?.biometricUnlock ?? 'Disable Biometric Authentication'),
              content: Text(l10n?.biometricDisableWarning ?? 'After disabling biometric authentication, the app will no longer require identity verification. This may reduce the security of your data. Are you sure you want to disable it?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n?.cancel ?? 'Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n?.confirm ?? 'Confirm'),
                ),
              ],
            );
          },
        ) ?? false;
        
        if (!mounted) return;
        
        if (confirmed) {
          // 用户确认关闭
          await biometricService.setBiometricEnabled(false);
          setState(() {
            _isBiometricEnabled = false;
          });
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to toggle biometric: $e');
      }
      
      if (!mounted) return;
      
      _showErrorDialog(AppLocalizations.of(context)?.error ?? 'An error occurred while using the biometric feature');
    }
  }
  
  Future<void> _toggleNotifications() async {
    if (kIsWeb) return; // Web平台不支持本地通知
    
    try {
      final notificationService = NotificationService();
      final granted = await notificationService.requestPermission();
      
      if (granted) {
        setState(() {
          _isNotificationEnabled = true;
        });
      } else {
        _showPermissionDialog();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to toggle notification permission: $e');
      }
      _showErrorDialog(AppLocalizations.of(context)?.error ?? 'An error occurred while managing notification permissions');
    }
  }
  
  void _showErrorDialog(String message) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Theme.of(context).colorScheme.error,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      l10n?.error ?? 'Error',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(message),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n?.confirm ?? 'OK'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPermissionDialog() {
    final notificationService = NotificationService();
    notificationService.showManualPermissionDialog(context);
  }
  
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return KeepAliveWrapper(
      child: Memorizer<ThemeData>(
        computation: () => Theme.of(context),
        dependencies: Theme.of(context),
        builder: (context, theme) {
          final cloudSyncServiceAsync = ref.watch(cloudSyncServiceProvider);
          
          return Scaffold(
            body: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : CustomScrollView(
                    slivers: [
                      // 账户头部
                      SliverToBoxAdapter(
                        child: _AccountHeader(
                          theme: theme,
                          cloudSyncServiceAsync: cloudSyncServiceAsync,
                        ),
                      ),
                      
                      // 设置项列表
                      SliverList(
                        delegate: SliverChildListDelegate([
                          const SizedBox(height: 20),
                          
                          // 通知设置
                          _buildSectionHeader(context, l10n?.notificationSettings ?? 'Notification Settings'),
                          _NotificationSettingCard(
                            isNotificationEnabled: _isNotificationEnabled,
                            theme: theme,
                            onToggle: kIsWeb ? null : (value) => _toggleNotifications(),
                          ),
                          
                          if (kIsWeb)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                              child: Text(
                                l10n?.webNotificationUnsupported ?? 'Note: Web platform does not support local notifications',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          
                          // 安全设置
                          _buildSectionHeader(context, l10n?.securitySettings ?? 'Security Settings'),
                          
                          if (_isBiometricAvailable && !kIsWeb)
                            Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                              child: ListTile(
                                leading: Icon(
                                  _isBiometricEnabled ? Icons.fingerprint : Icons.fingerprint_outlined,
                                  color: _isBiometricEnabled ? theme.colorScheme.primary : Colors.grey,
                                ),
                                title: Text(l10n?.biometricUnlock ?? 'Biometric Unlock'),
                                subtitle: Text(_isBiometricEnabled ? (l10n?.enabled ?? 'Enabled') : (l10n?.disabled ?? 'Disabled')),
                                trailing: Switch(
                                  value: _isBiometricEnabled,
                                  onChanged: (value) => _toggleBiometric(value),
                                ),
                              ),
                            ),
                          
                          // 数据管理
                          _buildSectionHeader(context, l10n?.dataManagement ?? 'Data Management'),
                          _DataManagementCard(theme: theme),
                          
                          // 语言设置
                          _buildSectionHeader(context, l10n?.languageSettings ?? 'Language Settings'),
                          _LanguageSettingCard(theme: theme),
                          
                          // 关于
                          _buildSectionHeader(context, l10n?.about ?? 'About'),
                          _AboutAppCard(theme: theme),
                          
                          const SizedBox(height: 40),
                        ]),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
  
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// 账户头部组件
class _AccountHeader extends StatelessWidget {
  final ThemeData theme;
  final AsyncValue cloudSyncServiceAsync;

  const _AccountHeader({
    required this.theme,
    required this.cloudSyncServiceAsync,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.05),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: cloudSyncServiceAsync.when(
        data: (cloudSyncService) => Column(
          children: [
            const SizedBox(height: 16),
            // 用户头像
            CircleAvatar(
              radius: 40,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
              child: cloudSyncService.isLoggedIn && cloudSyncService.currentUser != null && 
                    cloudSyncService.currentUser!['avatarUrl'] != null ?
                // 显示用户头像
                ClipOval(
                  child: Image.network(
                    cloudSyncService.currentUser!['avatarUrl'],
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.cloud_done,
                      size: 60,
                      color: Colors.blue,
                    ),
                  ),
                ) :
                // 显示默认图标
                Icon(
                  cloudSyncService.isLoggedIn ? Icons.cloud_done : Icons.cloud_off,
                  size: 60,
                  color: cloudSyncService.isLoggedIn ? Colors.blue : theme.colorScheme.primary,
                ),
            ),
            const SizedBox(height: 16),
            // 用户信息
            Text(
              cloudSyncService.isLoggedIn && cloudSyncService.currentUser != null ? 
                cloudSyncService.currentUser!['displayName'] ?? l10n?.connectCloud ?? 'Connected' : 
                l10n?.cloudNotConnected ?? 'Not connected to cloud service',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              cloudSyncService.isLoggedIn && cloudSyncService.currentUser != null ? 
                cloudSyncService.currentUser!['email'] ?? cloudSyncService.serviceName : 
                l10n?.cloudNotConnected ?? 'Connect to cloud service to backup and sync data',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),
            // 连接/断开按钮
            if (!cloudSyncService.isLoggedIn)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CloudSyncScreen()),
                  );
                },
                icon: const Icon(Icons.cloud),
                label: Text(l10n?.connectCloud ?? 'Connect to Cloud'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('${l10n?.error ?? 'Error'}: $error'),
        ),
      ),
    );
  }
}

/// 通知设置卡片
class _NotificationSettingCard extends StatelessWidget {
  final bool isNotificationEnabled;
  final ThemeData theme;
  final void Function(bool)? onToggle;

  const _NotificationSettingCard({
    required this.isNotificationEnabled,
    required this.theme,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: ListTile(
        leading: Icon(
          isNotificationEnabled ? Icons.notifications_active : Icons.notifications_off,
          color: isNotificationEnabled ? theme.colorScheme.primary : Colors.grey,
        ),
        title: Text(l10n?.notification ?? 'Payment Reminders'),
        subtitle: Text(isNotificationEnabled ? (l10n?.enabled ?? 'Enabled') : (l10n?.disabled ?? 'Disabled')),
        trailing: Switch(
          value: isNotificationEnabled,
          onChanged: onToggle,
        ),
      ),
    );
  }
}

/// 数据管理卡片
class _DataManagementCard extends StatelessWidget {
  final ThemeData theme;

  const _DataManagementCard({required this.theme});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.cloud_sync,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n?.cloudSync ?? 'Cloud Sync'),
            subtitle: Text(l10n?.backupAndRestore ?? 'Backup and restore data'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CloudSyncScreen()),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.home,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n?.mortgageCalculator ?? 'Mortgage Calculator'),
            subtitle: Text(l10n?.mortgage ?? 'Mortgage'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MortgageCalculatorScreen()),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.trending_up,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n?.compoundInterestCalculator ?? 'Compound Interest Calculator'),
            subtitle: Text(l10n?.investment ?? 'Investment'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CompoundInterestCalculatorScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 语言设置卡片
class _LanguageSettingCard extends ConsumerWidget {
  final ThemeData theme;

  const _LanguageSettingCard({required this.theme});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageService = ref.watch(languageServiceProvider.notifier);
    final l10n = AppLocalizations.of(context);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: ListTile(
        leading: Icon(
          Icons.language,
          color: theme.colorScheme.primary,
        ),
        title: Text(l10n?.language ?? 'Language'),
        subtitle: Text(languageService.getCurrentLanguageName()),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const LanguageScreen()),
          );
        },
      ),
    );
  }
}

/// 关于应用卡片
class _AboutAppCard extends StatelessWidget {
  final ThemeData theme;

  const _AboutAppCard({required this.theme});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: ListTile(
        leading: Icon(
          Icons.info_outline,
          color: theme.colorScheme.primary,
        ),
        title: Text(l10n?.aboutApp ?? 'About Whale Wallet'),
        subtitle: Text('${l10n?.version ?? 'Version'} 1.0.0'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          _showAboutDialog(context, theme, l10n);
        },
      ),
    );
  }
  
  void _showAboutDialog(BuildContext context, ThemeData theme, AppLocalizations? l10n) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: theme.colorScheme.primary,
                  size: 30,
                ),
                const SizedBox(width: 10),
                Text(
                  l10n?.aboutApp ?? 'About Wallet',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('${l10n?.version ?? 'Version'}: 1.0.0'),
            const SizedBox(height: 16),
            Text(l10n?.welcomeDescription1 ?? 'A simple and easy to use personal asset management tool'),
            const SizedBox(height: 8),
            Text('© 2023 Wallet Team'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n?.confirm ?? 'OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
