import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/screens/auth_screen.dart';
import 'package:wallet/screens/home_screen.dart';
import 'package:wallet/screens/onboarding_screen.dart';
import 'package:wallet/services/app_lifecycle_service.dart';
import 'package:wallet/services/biometric_service.dart';
import 'package:wallet/services/error_service.dart';
import 'package:wallet/services/language_service.dart';
import 'package:wallet/services/notification_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:wallet/models/asset_account.dart';
import 'package:wallet/models/asset_type.dart';
import 'package:wallet/models/liability.dart';
import 'package:wallet/models/payment_plan.dart';
import 'package:wallet/widgets/performance_wrapper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

// 主题模式提供者
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// 预定义主题以提高性能
final _lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF3366FF),
    brightness: Brightness.light,
  ),
);

final _darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF3366FF),
    brightness: Brightness.dark,
  ),
);

void main() async {
  // 确保Flutter绑定初始化
  WidgetsFlutterBinding.ensureInitialized();
  
  // 并行执行初始化任务
  await Future.wait([
    // 初始化错误处理服务
    Future(() => ErrorService().init()),
    
    // 初始化Hive数据库
    _initHive(),
    
    // 初始化通知服务
    Future(() => NotificationService().init()),
  ]);
  
  // 运行应用
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

// 初始化Hive数据库
Future<void> _initHive() async {
  // 初始化Hive
  await Hive.initFlutter();
  
  // 注册Hive适配器
  Hive.registerAdapter(AssetAccountAdapter());
  Hive.registerAdapter(AssetTypeAdapter());
  Hive.registerAdapter(LiabilityAdapter());
  Hive.registerAdapter(PaymentPlanAdapter());
  
  // 并行打开Hive盒子以提高性能
  await Future.wait([
    Hive.openBox<AssetAccount>('asset_accounts'),
    Hive.openBox<AssetType>('asset_types'),
    Hive.openBox<Liability>('liabilities'),
    Hive.openBox<PaymentPlan>('payment_plans'),
  ]);
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  bool _isLoading = true;
  bool _isFirstLaunch = true;
  bool _isBiometricEnabled = false;
  bool _needsAuth = false;

  @override
  void initState() {
    super.initState();
    _checkAppState();
    _initAppLifecycleService();
  }
  
  // 初始化应用生命周期服务
  void _initAppLifecycleService() {
    if (kIsWeb) return; // Web平台不需要初始化
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 使用Provider获取服务实例
      final appLifecycleService = ref.read(appLifecycleServiceProvider);
      
      // 初始化服务
      appLifecycleService.init();
      
      // 设置认证回调
      appLifecycleService.setAuthCallback(_handleAppLifecycleAuth);
    });
  }
  
  // 处理应用生命周期认证回调
  void _handleAppLifecycleAuth(bool isAuthenticated) {
    if (!isAuthenticated) {
      // 认证失败，重新显示认证页面
      setState(() {
        _needsAuth = true;
      });
    }
  }

  // 检查应用状态
  Future<void> _checkAppState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
      
      // 检查是否启用了生物识别
      bool biometricEnabled = false;
      if (!kIsWeb && onboardingCompleted) {
        final biometricService = BiometricService();
        biometricEnabled = await biometricService.isBiometricEnabled();
      }
      
      setState(() {
        _isFirstLaunch = !onboardingCompleted;
        _isBiometricEnabled = biometricEnabled;
        _isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        print('检查应用状态失败: $e');
      }
      
      setState(() {
        _isLoading = false;
        _isFirstLaunch = true; // 出错时默认显示引导页面
      });
    }
  }
  
  // 记录认证成功
  void _recordSuccessfulAuth() {
    if (kIsWeb) return;
    
    final appLifecycleService = ref.read(appLifecycleServiceProvider);
    appLifecycleService.recordAuthTime();
    
    setState(() {
      _needsAuth = false;
    });
  }
  
  // 认证成功后的处理
  void _onAuthSuccess() {
    _recordSuccessfulAuth();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(languageServiceProvider);
    final l10n = AppLocalizations.of(context);
    
    // 使用性能包装器包装应用
    return PerformanceWrapper(
      child: MaterialApp(
        title: l10n?.appTitle ?? '鲸钱包',
        theme: _lightTheme,
        darkTheme: _darkTheme,
        themeMode: themeMode,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _buildHomeScreen(),
        // 禁用调试标志，提高性能
        debugShowCheckedModeBanner: false,
        // 预热路由，提高页面切换性能
        builder: (context, child) {
          // 确保文本缩放不会破坏布局
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.0),
            ),
            child: child!,
          );
        },
      ),
    );
  }
  
  // 构建主屏幕
  Widget _buildHomeScreen() {
    if (_isLoading) {
      return const _LoadingScreen();
    }
    
    if (_isFirstLaunch) {
      return const OnboardingScreen();
    }
    
    if (_isBiometricEnabled || _needsAuth) {
      return AuthScreen(
        onAuthSuccess: _onAuthSuccess,
      );
    }
    
    return const HomeScreen();
  }
}

// 加载页面
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
