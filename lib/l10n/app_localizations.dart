import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

// 导入生成的本地化文件
import 'translations/app_localizations_en.dart';
import 'translations/app_localizations_ja.dart';
import 'translations/app_localizations_zh.dart';
import 'translations/app_localizations_zh_hant.dart';
import 'translations/app_localizations_ko.dart';
// import 'translations/app_localizations_ko.dart';

abstract class AppLocalizations {
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }
  
  static const List<Locale> supportedLocales = [
    Locale('zh'),
    Locale('zh', 'Hant'),
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
  ];
  
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    AppLocalizationsDelegate(),
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
  
  // 通用
  String get appTitle;
  String get loading;
  String get next;
  String get skip;
  String get finish;
  String get start;
  String get save;
  String get delete;
  String get edit;
  String get add;
  String get search;
  String get retry;
  String get confirm;
  String get cancel;
  String get error;
  String get success;
  String get warning;
  String get yes;
  String get no;
  String get increase;
  String get decrease;
  String get item;
  String get items;
  String get itemList;
  
  // 设置页面
  String get settings;
  String get language;
  String get languageSettings;
  String get notification;
  String get notificationSettings;
  String get biometric;
  String get biometricUnlock;
  String get biometricDisableWarning;
  String get biometricSkipWarning;
  String get enabled;
  String get disabled;
  String get dataManagement;
  String get cloudSync;
  String get backupAndRestore;
  String get about;
  String get aboutApp;
  String get version;
  String get securitySettings;
  String get webNotificationUnsupported;
  
  // 引导页面
  String get welcome;
  String get welcomeToApp;
  String get welcomeDescription1;
  String get welcomeDescription2;
  String get setupBiometric;
  String get biometricDescription;
  String get biometricNotSupported;
  String get enableBiometricUnlock;
  String get biometricSubtitle;
  String get settingUp;
  
  // 认证页面
  String get verifyIdentity;
  String get authenticationFailed;
  String get authenticationError;
  String get skipAuthentication;
  String get skipAuthenticationWarning;
  
  // 资产页面
  String get assets;
  String get liabilities;
  String get paymentPlans;
  String get charts;
  String get sortByBalanceAsc;
  String get sortByBalanceDesc;
  String get hideAmounts;
  String get showAmounts;
  String get amountsHidden;
  String get amountsShown;
  String get totalAssets;
  String get netAssets;
  String get hiddenAssets;
  String get showHiddenAssets;
  String get defaultGroup;
  String get emptyAssetMessage;
  String get addYourFirstAsset;
  
  // 负债页面
  String get totalLiabilities;
  String get totalPaid;
  String get emptyLiabilityMessage;
  String get addYourFirstLiability;
  String get installmentLiabilities;
  String get nonInstallmentLiabilities;
  
  // 云同步页面
  String get cloudNotConnected;
  String get connectCloud;
  String get syncToCloud;
  String get syncFromCloud;
  String get syncComplete;
  String get syncFailed;
  String get lastSync;
  String get never;
  String get confirmSyncFromCloud;
  String get confirmSyncFromCloudMessage;
  String get logout;
  String get loginStatus;
  String get syncOperations;
  String get defaultUsername;
  String get errorMessage;
  String get syncSuccessful;
  String get syncFromCloudSuccessful;
  String get logoutFailed;
  
  // 编辑资产页面
  String get editAsset;
  String get addAsset;
  String get accountName;
  String get accountNameHint;
  String get accountBalance;
  String get accountBalanceHint;
  String get group;
  String get groupHint;
  String get includeInAssetsCalc;
  String get includeInAssetsDesc;
  String get remark;
  String get remarkHint;
  String get saveChanges;
  String get addAssetButton;
  String get deleteAsset;
  String get pleaseEnterAccountName;
  String get pleaseEnterAccountBalance;
  String get pleaseEnterValidAmount;
  
  // 删除确认对话框
  String get confirmDelete;
  String get confirmDeleteAssetMessage;
  String get deleteConfirm;
  String get savingAssetFailed;
  String get savingAssetError;
  String get unableToSaveAsset;
  
  // 编辑负债页面
  String get editLiability;
  String get addLiability;
  String get liabilityName;
  String get liabilityNameHint;
  String get totalAmount;
  String get totalAmountHint;
  String get remainingAmount;
  String get remainingAmountHint;
  String get installment;
  String get installmentCount;
  String get installmentAmount;
  String get nextPaymentDate;
  String get selectDate;
  String get autoCalculate;
  String get includeInLiabilitiesCalc;
  String get includeInLiabilitiesDesc;
  String get pleaseEnterLiabilityName;
  String get pleaseEnterTotalAmount;
  String get pleaseEnterRemainingAmount;
  String get pleaseEnterInstallmentCount;
  String get pleaseEnterInstallmentAmount;
  String get savingLiabilityFailed;
  String get savingLiabilityError;
  String get unableToSaveLiability;
  String get confirmDeleteLiabilityMessage;
  
  // 支付计划页面
  String get paymentPlanTitle;
  String get upcomingPayments;
  String get completedPayments;
  String get noUpcomingPayments;
  String get noCompletedPayments;
  String get addPayment;
  String get editPayment;
  String get paymentAmount;
  String get paymentDate;
  String get paymentStatus;
  String get paid;
  String get unpaid;
  String get overdue;
  String get markAsPaid;
  String get markAsUnpaid;
  String get deletePayment;
  String get confirmDeletePaymentMessage;
  String get paymentHistory;
  String get paymentSchedule;
  String get days;
  String get confirmMarkAsPaid;
  
  // 复利计算器页面
  String get compoundInterestCalculator;
  String get calculateReturn;
  String get calculatePrincipal;
  String get principal;
  String get targetAmount;
  String get annualInterestRate;
  String get years;
  String get compoundFrequency;
  String get compoundMethod;
  String get yearlyAdditionalDeposit;
  String get regularDeposit;
  String get calculate;
  String get calculationResults;
  String get futureValue;
  String get totalDeposit;
  String get totalInterest;
  String get yearlyBreakdown;
  String get year;
  String get value;
  String get deposit;
  String get interest;
  String get importAsAsset;
  String get importedAsAsset;
  String get pleaseEnterPrincipal;
  String get pleaseEnterInterestRate;
  String get pleaseEnterValidRate;
  String get pleaseEnterYears;
  String get pleaseEnterValidYears;
  String get pleaseEnterCompoundFrequency;
  String get pleaseEnterValidFrequency;
  String get investment;
  String get requiredPrincipal;
  String get pleaseEnterTargetAmount;
  
  // 房贷计算器页面
  String get mortgageCalculator;
  String get loanAmount;
  String get loanTerm;
  String get loanTermYears;
  String get equalPayment;
  String get equalPrincipal;
  String get monthlyPayment;
  String get firstMonthlyPayment;
  String get totalPayment;
  String get mortgagePaymentSchedule;
  String get month;
  String get payment;
  String get remainingPrincipal;
  String get importAsLiability;
  String get importedAsLiability;
  String get pleaseEnterLoanAmount;
  String get pleaseEnterLoanTerm;
  String get pleaseEnterValidTerm;
  String get mortgage;
  
  // 资产详情页面
  String get assetDetail;
  String get assetNotFound;
  String get accountInfo;
  String get createdTime;
  String get lastUpdated;
  String get updateBalance;
  String get newBalance;
  String get displayStatus;
  String get visible;
  String get hidden;
  String get accountDeleted;
  String get deleteAccountFailed;
  
  // 负债详情页面
  String get liabilityDetail;
  String get liabilityNotFound;
  String get liabilityInfo;
  String get paymentProgress;
  String get paidAmount;
  String get paidCount;
  String get swipeToMarkAsPaid;
  String get confirmPayment;
  String get paymentNumber;
  String get paymentAmountDetail;
  String get paymentDateDetail;
  String get confirmMarkAsComplete;
  String get markAsComplete;
  String get type;
  String get installmentType;
  String get nonInstallmentType;
  String get fixedPaymentDay;
  String get daysOverdue;
  String get daysUntilDue;
  String get statusPaid;
  String get statusOverdue;
  String get statusUpcoming;
  String get statusPending;
  String get day;
  
  // 图表页面
  String get paymentChart;
  String get chartNotFound;
  String get paymentChartFor;
  String get assetLiabilityOverview;
  String get assetDistribution;
  String get liabilityDistribution;
  String get netWorthTrend;
  String get noAssetRecords;
  String get noLiabilityRecords;
  String get assetDetails;
  String get liabilityDetails;
  String get monthlyPaymentTrend;
  String get totalLiabilityTrend;
  
  // 云授权页面
  String get authorizeService;
  String get authorizationFailed;
  String get preparingAuthorization;
  String get completeAuthorizationInBrowser;
  String get authorizationCompleted;
  String get authorizationFailedRetry;
  String get processingAuthorizationFailed;
  String get startAuthorizationFailed;
  
  // 云服务错误信息
  String get notLoggedIn;
  String get cannotOpenBrowser;
  String get loadingCredentialsFailed;
  String get syncToCloudFailed;
  String get cloudFetchNotImplemented;
  String get cloudFetchFailed;
  String get iCloudUser;
  String get userAppleId;
  
  // 组件通用文本
  String get hiddenAmountText;
  String get percentageSymbol;
  String get hiddenItemsDefault;
  String get includingHiddenDefault;
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) {
    return ['zh', 'en', 'ja', 'ko'].contains(locale.languageCode);
  }
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    Intl.defaultLocale = locale.toString();
    
    // 首先尝试加载完整的本地化实现
    try {
      switch (locale.languageCode) {
        case 'zh':
          if (locale.countryCode == 'Hant') {
            // 繁体中文
            return AppLocalizationsZhHant();
          }
          return AppLocalizationsZh();
        case 'en':
          return AppLocalizationsEn();
        case 'ja':
          return AppLocalizationsJa();
        case 'ko':
          // 韩语
          return AppLocalizationsKo();
        default:
          return AppLocalizationsZh();
      }
    } catch (e) {
      // 如果加载失败，使用默认实现
      debugPrint('加载本地化失败: $e，使用默认语言');
      return AppLocalizationsZh();
    }
  }
  
  @override
  bool shouldReload(LocalizationsDelegate<AppLocalizations> old) => false;
} 