import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet/screens/home_screen.dart';
import 'package:wallet/services/biometric_service.dart';
import 'package:wallet/l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isBiometricAvailable = false;
  bool _enableBiometric = false;
  bool _isLoading = false;
  
  static const int _totalPages = 2;
  
  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
  }
  
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  
  // 检查设备是否支持生物识别
  Future<void> _checkBiometricAvailability() async {
    if (kIsWeb) return; // Web平台不支持生物识别
    
    try {
      final biometricService = BiometricService();
      final isAvailable = await biometricService.isBiometricAvailable();
      
      setState(() {
        _isBiometricAvailable = isAvailable;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Biometric availability check failed: $e');
      }
    }
  }
  
  // 完成引导流程
  Future<void> _finishOnboarding() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // 保存引导完成状态
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_completed', true);
      
      // 设置生物识别状态
      if (_isBiometricAvailable && _enableBiometric) {
        final biometricService = BiometricService();
        final l10n = AppLocalizations.of(context);
        
        // 尝试进行一次认证，确保用户已设置生物识别
        final authenticated = await biometricService.authenticate(
          l10n?.verifyIdentity ?? 'Verify your identity to enable biometric authentication'
        );
        
        if (authenticated) {
          // 认证成功，启用生物识别
          await biometricService.setBiometricEnabled(true);
        } else {
          // 认证失败，不启用生物识别
          await biometricService.setBiometricEnabled(false);
        }
      }
      
      // 导航到主页
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to complete onboarding: $e');
      }
      
      setState(() {
        _isLoading = false;
      });
      
      // 显示错误提示
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n?.error ?? 'Setup failed'}: $e')),
        );
      }
    }
  }
  
  // 切换到下一页
  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  Text(
                    l10n?.settingUp ?? 'Setting up...',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            )
          : SafeArea(
              child: Column(
                children: [
                  // 页面指示器
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _totalPages,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _currentPage
                                ? theme.colorScheme.primary
                                : Colors.grey.shade300,
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  // 页面内容
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (page) {
                        setState(() {
                          _currentPage = page;
                        });
                      },
                      children: [
                        // 欢迎页面
                        _buildWelcomePage(theme, l10n),
                        
                        // 生物识别设置页面
                        _buildBiometricPage(theme, l10n),
                      ],
                    ),
                  ),
                  
                  // 底部按钮
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // 跳过按钮
                        TextButton(
                          onPressed: _finishOnboarding,
                          child: Text(
                            _currentPage == _totalPages - 1 ? (l10n?.finish ?? 'Finish') : (l10n?.skip ?? 'Skip'),
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        
                        // 下一步按钮
                        ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _currentPage == _totalPages - 1 ? (l10n?.start ?? 'Get Started') : (l10n?.next ?? 'Next'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
  
  // 欢迎页面
  Widget _buildWelcomePage(ThemeData theme, AppLocalizations? l10n) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 应用图标
          Icon(
            Icons.account_balance_wallet,
            size: 80,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 32),
          
          // 欢迎标题
          Text(
            l10n?.welcomeToApp ?? 'Welcome to Whale Wallet',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          
          // 欢迎说明
          Text(
            l10n?.welcomeDescription1 ?? 'A simple and easy to use personal asset management tool',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n?.welcomeDescription2 ?? 'Help you manage your assets and liabilities easily',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  // 生物识别设置页面
  Widget _buildBiometricPage(ThemeData theme, AppLocalizations? l10n) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 生物识别图标
          Icon(
            Icons.fingerprint,
            size: 80,
            color: _isBiometricAvailable
                ? theme.colorScheme.primary
                : Colors.grey,
          ),
          const SizedBox(height: 32),
          
          // 生物识别标题
          Text(
            l10n?.setupBiometric ?? 'Setup Biometric Authentication',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          
          // 生物识别说明
          Text(
            _isBiometricAvailable
                ? (l10n?.biometricDescription ?? 'Use biometric authentication (fingerprint/face) to secure your app')
                : (l10n?.biometricNotSupported ?? 'Your device does not support biometric authentication'),
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          
          if (_isBiometricAvailable) ...[
            const SizedBox(height: 32),
            
            // 开关选项
            SwitchListTile(
              title: Text(l10n?.enableBiometricUnlock ?? 'Enable Biometric Unlock'),
              subtitle: Text(l10n?.biometricSubtitle ?? 'Authenticate each time you open the app'),
              value: _enableBiometric,
              onChanged: (value) {
                setState(() {
                  _enableBiometric = value;
                });
              },
              secondary: Icon(
                _enableBiometric
                    ? Icons.security
                    : Icons.security_outlined,
                color: _enableBiometric
                    ? theme.colorScheme.primary
                    : Colors.grey,
              ),
            ),
          ],
        ],
      ),
    );
  }
} 