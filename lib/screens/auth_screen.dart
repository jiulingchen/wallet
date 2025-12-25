import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wallet/screens/home_screen.dart';
import 'package:wallet/services/biometric_service.dart';
import 'package:wallet/services/notification_service.dart';
import 'package:wallet/l10n/app_localizations.dart';

class AuthScreen extends StatefulWidget {
  // 添加认证成功回调
  final Function? onAuthSuccess;
  
  const AuthScreen({
    super.key,
    this.onAuthSuccess,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLoading = true;
  bool _authFailed = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    // 在页面加载后执行认证
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authenticate();
    });
  }

  // 执行生物识别认证
  Future<void> _authenticate() async {
    if (kIsWeb) {
      // Web平台不支持生物识别，直接进入应用
      _navigateToHome();
      return;
    }

    setState(() {
      _isLoading = true;
      _authFailed = false;
      _errorMessage = '';
    });

    try {
      final biometricService = BiometricService();
      
      // 检查是否启用了生物识别
      final isEnabled = await biometricService.isBiometricEnabled();
      
      if (!isEnabled) {
        // 未启用生物识别，直接进入应用
        _navigateToHome();
        return;
      }
      
      // 执行生物识别认证
      final l10n = AppLocalizations.of(context);
      final promptMessage = l10n?.verifyIdentity ?? 'Verify your identity to access Whale Wallet';
      final authenticated = await biometricService.authenticate(promptMessage);
      
      if (!mounted) return;
      
      if (authenticated) {
        // 认证成功，调用回调
        widget.onAuthSuccess?.call();
        
        // 进入应用
        _navigateToHome();
      } else {
        // 认证失败，显示错误
        final errorMessage = l10n?.authenticationFailed ?? 'Biometric authentication failed';
        setState(() {
          _isLoading = false;
          _authFailed = true;
          _errorMessage = errorMessage;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Biometric authentication error: $e');
      }
      
      if (!mounted) return;
      
      final l10n = AppLocalizations.of(context);
      final errorMessage = l10n?.authenticationError ?? 'An error occurred during authentication';
      setState(() {
        _isLoading = false;
        _authFailed = true;
        _errorMessage = errorMessage;
      });
    }
  }

  // 导航到主页
  void _navigateToHome() async {
    // 检查通知权限
    if (!kIsWeb) {
      final notificationService = NotificationService();
      await notificationService.checkAndRequestPermission(context);
    }
    
    // 导航到主页
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      body: Center(
        child: _isLoading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  Text(
                    l10n?.verifyIdentity ?? 'Verifying identity...',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              )
            : _authFailed
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 80,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _errorMessage,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: _authenticate,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 15,
                          ),
                        ),
                        child: Text(l10n?.retry ?? 'Retry'),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          // 显示确认对话框
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(l10n?.skipAuthentication ?? 'Skip Authentication'),
                              content: Text(l10n?.skipAuthenticationWarning ?? 'Are you sure you want to skip biometric authentication? This will reduce the security of the application.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(l10n?.cancel ?? 'Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    // 调用回调
                                    widget.onAuthSuccess?.call();
                                    _navigateToHome();
                                  },
                                  child: Text(l10n?.confirm ?? 'Confirm'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Text(l10n?.skipAuthentication ?? 'Skip Authentication'),
                      ),
                    ],
                  )
                : const SizedBox(), // 不应该到达这里
      ),
    );
  }
} 