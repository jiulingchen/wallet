import '../app_localizations.dart';

class AppLocalizationsZhHant implements AppLocalizations {
  // 通用
  @override
  String get appTitle => '鯨錢包';
  
  @override
  String get loading => '載入中...';
  
  @override
  String get next => '下一步';
  
  @override
  String get skip => '跳過';
  
  @override
  String get finish => '完成';
  
  @override
  String get start => '開始使用';
  
  @override
  String get save => '儲存';
  
  @override
  String get delete => '刪除';
  
  @override
  String get edit => '編輯';
  
  @override
  String get add => '新增';
  
  @override
  String get search => '搜尋';
  
  @override
  String get retry => '重試';
  
  @override
  String get confirm => '確定';
  
  @override
  String get cancel => '取消';
  
  @override
  String get error => '錯誤';
  
  @override
  String get success => '成功';
  
  @override
  String get warning => '警告';
  
  @override
  String get yes => '是';
  
  @override
  String get no => '否';
  
  @override
  String get increase => '增加';
  
  @override
  String get decrease => '減少';
  
  @override
  String get item => '項';
  
  @override
  String get items => '項';
  
  @override
  String get itemList => '項目清單';
  
  // 設置頁面
  @override
  String get settings => '設定';
  
  @override
  String get language => '語言';
  
  @override
  String get languageSettings => '語言設定';
  
  @override
  String get notification => '通知';
  
  @override
  String get notificationSettings => '通知設定';
  
  @override
  String get biometric => '生物識別';
  
  @override
  String get biometricUnlock => '生物識別解鎖';
  
  @override
  String get biometricDisableWarning => '關閉生物識別後，應用將不再要求身份驗證。這可能會降低您的資料安全性，確定要關閉嗎？';
  
  @override
  String get biometricSkipWarning => '您確定要跳過生物識別驗證嗎？這將降低應用的安全性。';
  
  @override
  String get enabled => '已開啟';
  
  @override
  String get disabled => '已關閉';
  
  @override
  String get dataManagement => '資料管理';
  
  @override
  String get cloudSync => '雲端同步';
  
  @override
  String get backupAndRestore => '備份和恢復資料';
  
  @override
  String get about => '關於';
  
  @override
  String get aboutApp => '關於鯨錢包';
  
  @override
  String get version => '版本';
  
  // 引導頁面
  @override
  String get welcome => '歡迎';
  
  @override
  String get welcomeToApp => '歡迎使用鯨錢包';
  
  @override
  String get welcomeDescription1 => '一款簡單易用的個人資產管理工具';
  
  @override
  String get welcomeDescription2 => '幫助您輕鬆管理資產和負債';
  
  @override
  String get setupBiometric => '設置生物識別';
  
  @override
  String get biometricDescription => '使用生物識別（指紋/面容）保護您的應用安全';
  
  @override
  String get biometricNotSupported => '您的裝置不支持生物識別功能';
  
  @override
  String get enableBiometricUnlock => '啟用生物識別解鎖';
  
  @override
  String get biometricSubtitle => '每次打開應用時進行身份驗證';
  
  @override
  String get settingUp => '正在設置...';
  
  // 認證頁面
  @override
  String get verifyIdentity => '正在驗證身份...';
  
  @override
  String get authenticationFailed => '生物識別認證失敗';
  
  @override
  String get authenticationError => '認證過程中出現錯誤';
  
  @override
  String get skipAuthentication => '跳過驗證';
  
  @override
  String get skipAuthenticationWarning => '您確定要跳過生物識別驗證嗎？這將降低應用的安全性。';
  
  // 資產頁面
  @override
  String get assets => '資產';
  
  @override
  String get liabilities => '負債';
  
  @override
  String get paymentPlans => '還款計劃';
  
  @override
  String get charts => '圖表';
  
  @override
  String get sortByBalanceAsc => '按餘額從低到高排序';
  
  @override
  String get sortByBalanceDesc => '按餘額從高到低排序';
  
  @override
  String get hideAmounts => '隱藏金額';
  
  @override
  String get showAmounts => '顯示金額';
  
  @override
  String get amountsHidden => '已隱藏資產金額';
  
  @override
  String get amountsShown => '已顯示資產金額';
  
  @override
  String get totalAssets => '總資產';
  
  @override
  String get netAssets => '淨資產';
  
  @override
  String get hiddenAssets => '個隱藏';
  
  @override
  String get showHiddenAssets => '含隱藏資產';
  
  @override
  String get defaultGroup => '預設';
  
  @override
  String get emptyAssetMessage => '暫無資產賬戶記錄';
  
  @override
  String get addYourFirstAsset => '添加您的第一個資產賬戶';
  
  // 負債頁面
  @override
  String get totalLiabilities => '總負債';
  
  @override
  String get totalPaid => '已還總額';
  
  @override
  String get emptyLiabilityMessage => '暫無負債記錄';
  
  @override
  String get addYourFirstLiability => '添加您的第一個負債';
  
  @override
  String get installmentLiabilities => '分期負債';
  
  @override
  String get nonInstallmentLiabilities => '不分期負債';
  
  // 雲同步頁面
  @override
  String get cloudNotConnected => '未連接雲服務';
  
  @override
  String get connectCloud => '連接雲服務';
  
  @override
  String get syncToCloud => '同步到雲端';
  
  @override
  String get syncFromCloud => '從雲端同步';
  
  @override
  String get syncComplete => '資料同步成功';
  
  @override
  String get syncFailed => '同步失敗';
  
  @override
  String get lastSync => '上次同步';
  
  @override
  String get never => '從未同步';
  
  @override
  String get confirmSyncFromCloud => '從雲端同步';
  
  @override
  String get confirmSyncFromCloudMessage => '從雲端同步將覆蓋本地資料，確定要繼續嗎？';
  
  @override
  String get logout => '退出登錄';
  
  @override
  String get loginStatus => '登錄狀態 - ';
  
  @override
  String get syncOperations => '同步操作';
  
  @override
  String get defaultUsername => '用戶';
  
  @override
  String get errorMessage => '錯誤信息';
  
  @override
  String get syncSuccessful => '數據已成功同步到雲端';
  
  @override
  String get syncFromCloudSuccessful => '數據已成功從雲端同步';
  
  @override
  String get logoutFailed => '退出登錄失敗';
  
  // 雲授權頁面
  @override
  String get authorizeService => '授權';
  
  @override
  String get authorizationFailed => '授權失敗';
  
  @override
  String get preparingAuthorization => '準備授權...';
  
  @override
  String get completeAuthorizationInBrowser => '請在彈出的瀏覽器中完成授權流程。授權完成後，您將被重定向回應用。';
  
  @override
  String get authorizationCompleted => '我已完成授權';
  
  @override
  String get authorizationFailedRetry => '授權失敗，請重試';
  
  @override
  String get processingAuthorizationFailed => '處理授權回調失敗';
  
  @override
  String get startAuthorizationFailed => '啟動授權流程失敗';
  
  // 雲服務錯誤信息
  @override
  String get notLoggedIn => '未登錄';
  
  @override
  String get cannotOpenBrowser => '無法打開瀏覽器進行授權';
  
  @override
  String get loadingCredentialsFailed => '載入認證狀態失敗';
  
  @override
  String get syncToCloudFailed => '同步到雲端失敗';
  
  @override
  String get cloudFetchNotImplemented => '從雲端獲取數據功能尚未實現';
  
  @override
  String get cloudFetchFailed => '從雲端獲取數據失敗';
  
  @override
  String get iCloudUser => 'iCloud用戶';
  
  @override
  String get userAppleId => '用戶的Apple ID';
  
  // 編輯資產頁面
  @override
  String get editAsset => '編輯資產';
  
  @override
  String get addAsset => '新增資產';
  
  @override
  String get accountName => '賬戶名稱';
  
  @override
  String get accountNameHint => '如：招商銀行儲蓄卡';
  
  @override
  String get accountBalance => '賬戶餘額';
  
  @override
  String get accountBalanceHint => '如：10000';
  
  @override
  String get group => '分組';
  
  @override
  String get groupHint => '選擇或創建分組';
  
  @override
  String get includeInAssetsCalc => '計入資產';
  
  @override
  String get includeInAssetsDesc => '將此賬戶納入總資產計算';
  
  @override
  String get remark => '備註（可選）';
  
  @override
  String get remarkHint => '如：工資卡';
  
  @override
  String get saveChanges => '保存修改';
  
  @override
  String get addAssetButton => '添加資產';
  
  @override
  String get deleteAsset => '刪除';
  
  @override
  String get pleaseEnterAccountName => '請輸入賬戶名稱';
  
  @override
  String get pleaseEnterAccountBalance => '請輸入賬戶餘額';
  
  @override
  String get pleaseEnterValidAmount => '請輸入有效的金額';
  
  // 刪除確認對話框
  @override
  String get confirmDelete => '確認刪除';
  
  @override
  String get confirmDeleteAssetMessage => '確定要刪除這個資產賬戶嗎？此操作不可恢復。';
  
  @override
  String get deleteConfirm => '刪除';
  
  @override
  String get savingAssetFailed => '保存資產失敗';
  
  @override
  String get savingAssetError => '保存資產時出錯';
  
  @override
  String get unableToSaveAsset => '無法保存資產信息';
  
  // 編輯負債頁面
  @override
  String get editLiability => '編輯負債';
  
  @override
  String get addLiability => '添加負債';
  
  @override
  String get liabilityName => '負債名稱';
  
  @override
  String get liabilityNameHint => '如：房貸/車貸/信用卡';
  
  @override
  String get totalAmount => '總金額';
  
  @override
  String get totalAmountHint => '如：100000';
  
  @override
  String get remainingAmount => '剩餘金額';
  
  @override
  String get remainingAmountHint => '如：100000（默認等於總金額）';
  
  @override
  String get installment => '分期';
  
  @override
  String get installmentCount => '分期期數';
  
  @override
  String get installmentAmount => '每期金額';
  
  @override
  String get nextPaymentDate => '下次還款日期';
  
  @override
  String get selectDate => '選擇日期';
  
  @override
  String get autoCalculate => '自動計算';
  
  @override
  String get includeInLiabilitiesCalc => '計入負債';
  
  @override
  String get includeInLiabilitiesDesc => '將此負債納入總負債計算';
  
  @override
  String get pleaseEnterLiabilityName => '請輸入負債名稱';
  
  @override
  String get pleaseEnterTotalAmount => '請輸入總金額';
  
  @override
  String get pleaseEnterRemainingAmount => '請輸入剩餘金額';
  
  @override
  String get pleaseEnterInstallmentCount => '請輸入分期期數';
  
  @override
  String get pleaseEnterInstallmentAmount => '請輸入每期金額';
  
  @override
  String get savingLiabilityFailed => '保存負債失敗';
  
  @override
  String get savingLiabilityError => '保存負債時出錯';
  
  @override
  String get unableToSaveLiability => '無法保存負債信息';
  
  @override
  String get confirmDeleteLiabilityMessage => '確定要刪除這個負債嗎？此操作不可恢復。';
  
  // 支付計劃頁面
  @override
  String get paymentPlanTitle => '還款計劃';
  
  @override
  String get upcomingPayments => '即將到期';
  
  @override
  String get completedPayments => '已完成';
  
  @override
  String get noUpcomingPayments => '沒有即將到期的還款';
  
  @override
  String get noCompletedPayments => '沒有已完成的還款記錄';
  
  @override
  String get addPayment => '添加還款';
  
  @override
  String get editPayment => '編輯還款';
  
  @override
  String get paymentAmount => '還款金額';
  
  @override
  String get paymentDate => '還款日期';
  
  @override
  String get paymentStatus => '還款狀態';
  
  @override
  String get paid => '已還款';
  
  @override
  String get unpaid => '未還款';
  
  @override
  String get overdue => '已逾期';
  
  @override
  String get markAsPaid => '標記為已還款';
  
  @override
  String get markAsUnpaid => '標記為未還款';
  
  @override
  String get deletePayment => '刪除還款';
  
  @override
  String get confirmDeletePaymentMessage => '確定要刪除這條還款記錄嗎？此操作不可恢復。';
  
  @override
  String get paymentHistory => '還款歷史';
  
  @override
  String get paymentSchedule => '還款計劃';
  
  @override
  String get days => '天';
  
  @override
  String get confirmMarkAsPaid => '確認將此期還款標記為已還？';
  
  @override
  String get securitySettings => '安全設定';
  
  @override
  String get webNotificationUnsupported => '注意: Web平台不支持本地通知功能';
  
  // 複利計算器頁面
  @override
  String get compoundInterestCalculator => '複利計算器';
  
  @override
  String get calculateReturn => '計算收益';
  
  @override
  String get calculatePrincipal => '計算本金';
  
  @override
  String get principal => '本金（元）';
  
  @override
  String get targetAmount => '目標金額（元）';
  
  @override
  String get annualInterestRate => '年利率（%）';
  
  @override
  String get years => '年限';
  
  @override
  String get compoundFrequency => '每年複利次數';
  
  @override
  String get compoundMethod => '複利方式';
  
  @override
  String get yearlyAdditionalDeposit => '每年追加本金';
  
  @override
  String get regularDeposit => '定期存入金額（元）';
  
  @override
  String get calculate => '計算';
  
  @override
  String get calculationResults => '計算結果';
  
  @override
  String get futureValue => '最終金額';
  
  @override
  String get totalDeposit => '存入總額';
  
  @override
  String get totalInterest => '利息總額';
  
  @override
  String get yearlyBreakdown => '年度明細';
  
  @override
  String get year => '年';
  
  @override
  String get value => '金額';
  
  @override
  String get deposit => '存入';
  
  @override
  String get interest => '利息';
  
  @override
  String get importAsAsset => '導入為資產';
  
  @override
  String get importedAsAsset => '已成功導入為資產';
  
  @override
  String get pleaseEnterPrincipal => '請輸入本金';
  
  @override
  String get pleaseEnterInterestRate => '請輸入年利率';
  
  @override
  String get pleaseEnterValidRate => '請輸入有效的利率';
  
  @override
  String get pleaseEnterYears => '請輸入年限';
  
  @override
  String get pleaseEnterValidYears => '請輸入有效的年限';
  
  @override
  String get pleaseEnterCompoundFrequency => '請輸入複利次數';
  
  @override
  String get pleaseEnterValidFrequency => '請輸入有效的次數';
  
  @override
  String get investment => '理財';
  
  @override
  String get requiredPrincipal => '所需本金';
  
  @override
  String get pleaseEnterTargetAmount => '請輸入目標金額';
  
  // 房貸計算器頁面
  @override
  String get mortgageCalculator => '房貸計算器';
  
  @override
  String get loanAmount => '貸款金額（¥）';
  
  @override
  String get loanTerm => '貸款期限';
  
  @override
  String get loanTermYears => '年';
  
  @override
  String get equalPayment => '等額本息';
  
  @override
  String get equalPrincipal => '等額本金';
  
  @override
  String get monthlyPayment => '每月還款';
  
  @override
  String get firstMonthlyPayment => '首月還款';
  
  @override
  String get totalPayment => '總還款額';
  
  @override
  String get mortgagePaymentSchedule => '還款計劃';
  
  @override
  String get month => '月';
  
  @override
  String get payment => '還款額';
  
  @override
  String get remainingPrincipal => '剩餘本金';
  
  @override
  String get importAsLiability => '導入為負債';
  
  @override
  String get importedAsLiability => '已成功導入為分期負債';
  
  @override
  String get pleaseEnterLoanAmount => '請輸入貸款金額';
  
  @override
  String get pleaseEnterLoanTerm => '請輸入貸款期限';
  
  @override
  String get pleaseEnterValidTerm => '請輸入有效的期限';
  
  @override
  String get mortgage => '房貸';
  
  // 資產詳情頁面
  @override
  String get assetDetail => '資產詳情';
  
  @override
  String get assetNotFound => '未找到資產賬戶';
  
  @override
  String get accountInfo => '賬戶信息';
  
  @override
  String get createdTime => '創建時間';
  
  @override
  String get lastUpdated => '最後更新';
  
  @override
  String get updateBalance => '更新餘額';
  
  @override
  String get newBalance => '新餘額';
  
  @override
  String get displayStatus => '顯示狀態';
  
  @override
  String get visible => '可見';
  
  @override
  String get hidden => '隱藏';
  
  @override
  String get accountDeleted => '賬戶已刪除';
  
  @override
  String get deleteAccountFailed => '刪除失敗';
  
  // 負債詳情頁面
  @override
  String get liabilityDetail => '負債詳情';
  
  @override
  String get liabilityNotFound => '找不到該負債記錄';
  
  @override
  String get liabilityInfo => '負債信息';
  
  @override
  String get paymentProgress => '還款進度';
  
  @override
  String get paidAmount => '已還款';
  
  @override
  String get paidCount => '已還 {0}/{1} 期';
  
  @override
  String get swipeToMarkAsPaid => '點擊或向左滑動可以標記為已還款';
  
  @override
  String get confirmPayment => '確認還款';
  
  @override
  String get paymentNumber => '還款期數';
  
  @override
  String get paymentAmountDetail => '還款金額';
  
  @override
  String get paymentDateDetail => '還款日期';
  
  @override
  String get confirmMarkAsComplete => '確認將此期還款標記為已還？';
  
  @override
  String get markAsComplete => '標記為已還款';
  
  @override
  String get type => '類型';
  
  @override
  String get installmentType => '分期';
  
  @override
  String get nonInstallmentType => '非分期';
  
  @override
  String get fixedPaymentDay => '固定還款日';
  
  @override
  String get daysOverdue => '已逾期 {0} 天';
  
  @override
  String get daysUntilDue => '即將到期 {0} 天後';
  
  @override
  String get statusPaid => '已還款';
  
  @override
  String get statusOverdue => '已逾期';
  
  @override
  String get statusUpcoming => '即將到期';
  
  @override
  String get statusPending => '待還款';
  
  @override
  String get day => '號';
  
  // 圖表頁面
  @override
  String get paymentChart => '還款圖表';
  
  @override
  String get chartNotFound => '找不到該負債記錄';
  
  @override
  String get paymentChartFor => '{0}的還款圖表';
  
  @override
  String get assetLiabilityOverview => '資產和負債概覽';
  
  @override
  String get assetDistribution => '資產分佈';
  
  @override
  String get liabilityDistribution => '負債分佈';
  
  @override
  String get netWorthTrend => '淨資產趨勢';
  
  @override
  String get noAssetRecords => '沒有資產記錄';
  
  @override
  String get noLiabilityRecords => '沒有負債記錄';
  
  @override
  String get assetDetails => '資產明細';
  
  @override
  String get liabilityDetails => '負債明細';
  
  @override
  String get monthlyPaymentTrend => '月度還款趨勢';
  
  @override
  String get totalLiabilityTrend => '總負債趨勢';

  @override
  String get hiddenAmountText => '******';

  @override
  String get hiddenItemsDefault => '個隱藏';

  @override
  String get includingHiddenDefault => '含隱藏資產';

  @override
  String get percentageSymbol => '%';
} 