import '../app_localizations.dart';

class AppLocalizationsZh implements AppLocalizations {
  // 通用
  @override
  String get appTitle => '鲸钱包';
  
  @override
  String get loading => '加载中...';
  
  @override
  String get next => '下一步';
  
  @override
  String get skip => '跳过';
  
  @override
  String get finish => '完成';
  
  @override
  String get start => '开始使用';
  
  @override
  String get save => '保存';
  
  @override
  String get delete => '删除';
  
  @override
  String get edit => '编辑';
  
  @override
  String get add => '添加';
  
  @override
  String get search => '搜索';
  
  @override
  String get retry => '重试';
  
  @override
  String get confirm => '确定';
  
  @override
  String get cancel => '取消';
  
  @override
  String get error => '错误';
  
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
  String get decrease => '减少';
  
  @override
  String get item => '项';
  
  @override
  String get items => '项';
  
  @override
  String get itemList => '项目清单';
  
  // 设置页面
  @override
  String get settings => '设置';
  
  @override
  String get language => '语言';
  
  @override
  String get languageSettings => '语言设置';
  
  @override
  String get notification => '通知';
  
  @override
  String get notificationSettings => '通知设置';
  
  @override
  String get biometric => '生物识别';
  
  @override
  String get biometricUnlock => '生物识别解锁';
  
  @override
  String get biometricDisableWarning => '关闭生物识别后，应用将不再要求身份验证。这可能会降低您的数据安全性，确定要关闭吗？';
  
  @override
  String get biometricSkipWarning => '您确定要跳过生物识别验证吗？这将降低应用的安全性。';
  
  @override
  String get enabled => '已开启';
  
  @override
  String get disabled => '已关闭';
  
  @override
  String get dataManagement => '数据管理';
  
  @override
  String get cloudSync => '云同步';
  
  @override
  String get backupAndRestore => '备份和恢复数据';
  
  @override
  String get about => '关于';
  
  @override
  String get aboutApp => '关于鲸钱包';
  
  @override
  String get version => '版本';
  
  // 引导页面
  @override
  String get welcome => '欢迎';
  
  @override
  String get welcomeToApp => '欢迎使用鲸钱包';
  
  @override
  String get welcomeDescription1 => '一款简单易用的个人资产管理工具';
  
  @override
  String get welcomeDescription2 => '帮助您轻松管理资产和负债';
  
  @override
  String get setupBiometric => '设置生物识别';
  
  @override
  String get biometricDescription => '使用生物识别（指纹/面容）保护您的应用安全';
  
  @override
  String get biometricNotSupported => '您的设备不支持生物识别功能';
  
  @override
  String get enableBiometricUnlock => '启用生物识别解锁';
  
  @override
  String get biometricSubtitle => '每次打开应用时进行身份验证';
  
  @override
  String get settingUp => '正在设置...';
  
  // 认证页面
  @override
  String get verifyIdentity => '正在验证身份...';
  
  @override
  String get authenticationFailed => '生物识别认证失败';
  
  @override
  String get authenticationError => '认证过程中出现错误';
  
  @override
  String get skipAuthentication => '跳过验证';
  
  @override
  String get skipAuthenticationWarning => '您确定要跳过生物识别验证吗？这将降低应用的安全性。';
  
  // 资产页面
  @override
  String get assets => '资产';
  
  @override
  String get liabilities => '负债';
  
  @override
  String get paymentPlans => '还款计划';
  
  @override
  String get charts => '图表';
  
  @override
  String get sortByBalanceAsc => '按余额从低到高排序';
  
  @override
  String get sortByBalanceDesc => '按余额从高到低排序';
  
  @override
  String get hideAmounts => '隐藏金额';
  
  @override
  String get showAmounts => '显示金额';
  
  @override
  String get amountsHidden => '已隐藏资产金额';
  
  @override
  String get amountsShown => '已显示资产金额';
  
  @override
  String get totalAssets => '总资产';
  
  @override
  String get netAssets => '净资产';
  
  @override
  String get hiddenAssets => '个隐藏';
  
  @override
  String get showHiddenAssets => '含隐藏资产';
  
  @override
  String get defaultGroup => '默认';
  
  @override
  String get emptyAssetMessage => '暂无资产账户记录';
  
  @override
  String get addYourFirstAsset => '添加您的第一个资产账户';
  
  // 负债页面
  @override
  String get totalLiabilities => '总负债';
  
  @override
  String get totalPaid => '已还总额';
  
  @override
  String get emptyLiabilityMessage => '暂无负债记录';
  
  @override
  String get addYourFirstLiability => '添加您的第一个负债';
  
  @override
  String get installmentLiabilities => '分期负债';
  
  @override
  String get nonInstallmentLiabilities => '不分期负债';
  
  // 云同步页面
  @override
  String get cloudNotConnected => '未连接云服务';
  
  @override
  String get connectCloud => '连接云服务';
  
  @override
  String get syncToCloud => '同步到云端';
  
  @override
  String get syncFromCloud => '从云端同步';
  
  @override
  String get syncComplete => '数据同步成功';
  
  @override
  String get syncFailed => '同步失败';
  
  @override
  String get lastSync => '上次同步';
  
  @override
  String get never => '从未同步';
  
  @override
  String get confirmSyncFromCloud => '从云端同步';
  
  @override
  String get confirmSyncFromCloudMessage => '从云端同步将覆盖本地数据，确定要继续吗？';
  
  @override
  String get logout => '退出登录';
  
  @override
  String get loginStatus => '登录状态 - ';
  
  @override
  String get syncOperations => '同步操作';
  
  @override
  String get defaultUsername => '用户';
  
  @override
  String get errorMessage => '错误信息';
  
  @override
  String get syncSuccessful => '数据已成功同步到云端';
  
  @override
  String get syncFromCloudSuccessful => '数据已成功从云端同步';
  
  @override
  String get logoutFailed => '退出登录失败';
  
  // 云授权页面
  @override
  String get authorizeService => '授权';
  
  @override
  String get authorizationFailed => '授权失败';
  
  @override
  String get preparingAuthorization => '准备授权...';
  
  @override
  String get completeAuthorizationInBrowser => '请在弹出的浏览器中完成授权流程。授权完成后，您将被重定向回应用。';
  
  @override
  String get authorizationCompleted => '我已完成授权';
  
  @override
  String get authorizationFailedRetry => '授权失败，请重试';
  
  @override
  String get processingAuthorizationFailed => '处理授权回调失败';
  
  @override
  String get startAuthorizationFailed => '启动授权流程失败';
  
  // 云服务错误信息
  @override
  String get notLoggedIn => '未登录';
  
  @override
  String get cannotOpenBrowser => '无法打开浏览器进行授权';
  
  @override
  String get loadingCredentialsFailed => '加载认证状态失败';
  
  @override
  String get syncToCloudFailed => '同步到云端失败';
  
  @override
  String get cloudFetchNotImplemented => '从云端获取数据功能尚未实现';
  
  @override
  String get cloudFetchFailed => '从云端获取数据失败';
  
  @override
  String get iCloudUser => 'iCloud用户';
  
  @override
  String get userAppleId => '用户的Apple ID';
  
  // 编辑资产页面
  @override
  String get editAsset => '编辑资产';
  
  @override
  String get addAsset => '新增资产';
  
  @override
  String get accountName => '账户名称';
  
  @override
  String get accountNameHint => '如：招商银行储蓄卡';
  
  @override
  String get accountBalance => '账户余额';
  
  @override
  String get accountBalanceHint => '如：10000';
  
  @override
  String get group => '分组';
  
  @override
  String get groupHint => '选择或创建分组';
  
  @override
  String get includeInAssetsCalc => '计入资产';
  
  @override
  String get includeInAssetsDesc => '将此账户纳入总资产计算';
  
  @override
  String get remark => '备注（可选）';
  
  @override
  String get remarkHint => '如：工资卡';
  
  @override
  String get saveChanges => '保存修改';
  
  @override
  String get addAssetButton => '添加资产';
  
  @override
  String get deleteAsset => '删除';
  
  @override
  String get pleaseEnterAccountName => '请输入账户名称';
  
  @override
  String get pleaseEnterAccountBalance => '请输入账户余额';
  
  @override
  String get pleaseEnterValidAmount => '请输入有效的金额';
  
  // 删除确认对话框
  @override
  String get confirmDelete => '确认删除';
  
  @override
  String get confirmDeleteAssetMessage => '确定要删除这个资产账户吗？此操作不可恢复。';
  
  @override
  String get deleteConfirm => '删除';
  
  @override
  String get savingAssetFailed => '保存资产失败';
  
  @override
  String get savingAssetError => '保存资产时出错';
  
  @override
  String get unableToSaveAsset => '无法保存资产信息';
  
  // 编辑负债页面
  @override
  String get editLiability => '编辑负债';
  
  @override
  String get addLiability => '添加负债';
  
  @override
  String get liabilityName => '负债名称';
  
  @override
  String get liabilityNameHint => '如：房贷/车贷/信用卡';
  
  @override
  String get totalAmount => '总金额';
  
  @override
  String get totalAmountHint => '如：100000';
  
  @override
  String get remainingAmount => '剩余金额';
  
  @override
  String get remainingAmountHint => '如：100000（默认等于总金额）';
  
  @override
  String get installment => '分期';
  
  @override
  String get installmentCount => '分期期数';
  
  @override
  String get installmentAmount => '每期金额';
  
  @override
  String get nextPaymentDate => '下次还款日期';
  
  @override
  String get selectDate => '选择日期';
  
  @override
  String get autoCalculate => '自动计算';
  
  @override
  String get includeInLiabilitiesCalc => '计入负债';
  
  @override
  String get includeInLiabilitiesDesc => '将此负债纳入总负债计算';
  
  @override
  String get pleaseEnterLiabilityName => '请输入负债名称';
  
  @override
  String get pleaseEnterTotalAmount => '请输入总金额';
  
  @override
  String get pleaseEnterRemainingAmount => '请输入剩余金额';
  
  @override
  String get pleaseEnterInstallmentCount => '请输入分期期数';
  
  @override
  String get pleaseEnterInstallmentAmount => '请输入每期金额';
  
  @override
  String get savingLiabilityFailed => '保存负债失败';
  
  @override
  String get savingLiabilityError => '保存负债时出错';
  
  @override
  String get unableToSaveLiability => '无法保存负债信息';
  
  @override
  String get confirmDeleteLiabilityMessage => '确定要删除这个负债吗？此操作不可恢复。';
  
  // 支付计划页面
  @override
  String get paymentPlanTitle => '还款计划';
  
  @override
  String get upcomingPayments => '即将到期';
  
  @override
  String get completedPayments => '已完成';
  
  @override
  String get noUpcomingPayments => '没有即将到期的还款';
  
  @override
  String get noCompletedPayments => '没有已完成的还款记录';
  
  @override
  String get addPayment => '添加还款';
  
  @override
  String get editPayment => '编辑还款';
  
  @override
  String get paymentAmount => '还款金额';
  
  @override
  String get paymentDate => '还款日期';
  
  @override
  String get paymentStatus => '还款状态';
  
  @override
  String get paid => '已还款';
  
  @override
  String get unpaid => '未还款';
  
  @override
  String get overdue => '已逾期';
  
  @override
  String get markAsPaid => '标记为已还款';
  
  @override
  String get markAsUnpaid => '标记为未还款';
  
  @override
  String get deletePayment => '删除还款';
  
  @override
  String get confirmDeletePaymentMessage => '确定要删除这条还款记录吗？此操作不可恢复。';
  
  @override
  String get paymentHistory => '还款历史';
  
  @override
  String get paymentSchedule => '还款计划';
  
  @override
  String get days => '天';
  
  @override
  String get confirmMarkAsPaid => '确认将此期还款标记为已还？';
  
  @override
  String get securitySettings => '安全设置';
  
  @override
  String get webNotificationUnsupported => '注意: Web平台不支持本地通知功能';
  
  // 复利计算器页面
  @override
  String get compoundInterestCalculator => '复利计算器';
  
  @override
  String get calculateReturn => '计算收益';
  
  @override
  String get calculatePrincipal => '计算本金';
  
  @override
  String get principal => '本金（元）';
  
  @override
  String get targetAmount => '目标金额（元）';
  
  @override
  String get annualInterestRate => '年利率（%）';
  
  @override
  String get years => '年限';
  
  @override
  String get compoundFrequency => '每年复利次数';
  
  @override
  String get compoundMethod => '复利方式';
  
  @override
  String get yearlyAdditionalDeposit => '每年追加本金';
  
  @override
  String get regularDeposit => '定期存入金额（元）';
  
  @override
  String get calculate => '计算';
  
  @override
  String get calculationResults => '计算结果';
  
  @override
  String get futureValue => '最终金额';
  
  @override
  String get totalDeposit => '存入总额';
  
  @override
  String get totalInterest => '利息总额';
  
  @override
  String get yearlyBreakdown => '年度明细';
  
  @override
  String get year => '年';
  
  @override
  String get value => '金额';
  
  @override
  String get deposit => '存入';
  
  @override
  String get interest => '利息';
  
  @override
  String get importAsAsset => '导入为资产';
  
  @override
  String get importedAsAsset => '已成功导入为资产';
  
  @override
  String get pleaseEnterPrincipal => '请输入本金';
  
  @override
  String get pleaseEnterInterestRate => '请输入年利率';
  
  @override
  String get pleaseEnterValidRate => '请输入有效的利率';
  
  @override
  String get pleaseEnterYears => '请输入年限';
  
  @override
  String get pleaseEnterValidYears => '请输入有效的年限';
  
  @override
  String get pleaseEnterCompoundFrequency => '请输入复利次数';
  
  @override
  String get pleaseEnterValidFrequency => '请输入有效的次数';
  
  @override
  String get investment => '理财';
  
  @override
  String get requiredPrincipal => '所需本金';
  
  @override
  String get pleaseEnterTargetAmount => '请输入目标金额';
  
  // 房贷计算器页面
  @override
  String get mortgageCalculator => '房贷计算器';
  
  @override
  String get loanAmount => '贷款金额（¥）';
  
  @override
  String get loanTerm => '贷款期限';
  
  @override
  String get loanTermYears => '年';
  
  @override
  String get equalPayment => '等额本息';
  
  @override
  String get equalPrincipal => '等额本金';
  
  @override
  String get monthlyPayment => '每月还款';
  
  @override
  String get firstMonthlyPayment => '首月还款';
  
  @override
  String get totalPayment => '总还款额';
  
  @override
  String get mortgagePaymentSchedule => '还款计划';
  
  @override
  String get month => '月';
  
  @override
  String get payment => '还款额';
  
  @override
  String get remainingPrincipal => '剩余本金';
  
  @override
  String get importAsLiability => '导入为负债';
  
  @override
  String get importedAsLiability => '已成功导入为分期负债';
  
  @override
  String get pleaseEnterLoanAmount => '请输入贷款金额';
  
  @override
  String get pleaseEnterLoanTerm => '请输入贷款期限';
  
  @override
  String get pleaseEnterValidTerm => '请输入有效的期限';
  
  @override
  String get mortgage => '房贷';
  
  // 资产详情页面
  @override
  String get assetDetail => '资产详情';
  
  @override
  String get assetNotFound => '未找到资产账户';
  
  @override
  String get accountInfo => '账户信息';
  
  @override
  String get createdTime => '创建时间';
  
  @override
  String get lastUpdated => '最后更新';
  
  @override
  String get updateBalance => '更新余额';
  
  @override
  String get newBalance => '新余额';
  
  @override
  String get displayStatus => '显示状态';
  
  @override
  String get visible => '可见';
  
  @override
  String get hidden => '隐藏';
  
  @override
  String get accountDeleted => '账户已删除';
  
  @override
  String get deleteAccountFailed => '删除失败';
  
  // 负债详情页面
  @override
  String get liabilityDetail => '负债详情';
  
  @override
  String get liabilityNotFound => '找不到该负债记录';
  
  @override
  String get liabilityInfo => '负债信息';
  
  @override
  String get paymentProgress => '还款进度';
  
  @override
  String get paidAmount => '已还款';
  
  @override
  String get paidCount => '已还 {0}/{1} 期';
  
  @override
  String get swipeToMarkAsPaid => '点击或向左滑动可以标记为已还款';
  
  @override
  String get confirmPayment => '确认还款';
  
  @override
  String get paymentNumber => '还款期数';
  
  @override
  String get paymentAmountDetail => '还款金额';
  
  @override
  String get paymentDateDetail => '还款日期';
  
  @override
  String get confirmMarkAsComplete => '确认将此期还款标记为已还？';
  
  @override
  String get markAsComplete => '标记为已还款';
  
  @override
  String get type => '类型';
  
  @override
  String get installmentType => '分期';
  
  @override
  String get nonInstallmentType => '非分期';
  
  @override
  String get fixedPaymentDay => '固定还款日';
  
  @override
  String get daysOverdue => '已逾期 {0} 天';
  
  @override
  String get daysUntilDue => '即将到期 {0} 天后';
  
  @override
  String get statusPaid => '已还款';
  
  @override
  String get statusOverdue => '已逾期';
  
  @override
  String get statusUpcoming => '即将到期';
  
  @override
  String get statusPending => '待还款';
  
  @override
  String get day => '号';
  
  // 图表页面
  @override
  String get paymentChart => '还款图表';
  
  @override
  String get chartNotFound => '找不到该负债记录';
  
  @override
  String get paymentChartFor => '{0}的还款图表';
  
  @override
  String get assetLiabilityOverview => '资产和负债概览';
  
  @override
  String get assetDistribution => '资产分布';
  
  @override
  String get liabilityDistribution => '负债分布';
  
  @override
  String get netWorthTrend => '净资产趋势';
  
  @override
  String get noAssetRecords => '没有资产记录';
  
  @override
  String get noLiabilityRecords => '没有负债记录';
  
  @override
  String get assetDetails => '资产明细';
  
  @override
  String get liabilityDetails => '负债明细';
  
  @override
  String get monthlyPaymentTrend => '月度还款趋势';
  
  @override
  String get totalLiabilityTrend => '总负债趋势';
  
  // 组件通用文本
  @override
  String get hiddenAmountText => '¥ ******';
  
  @override
  String get percentageSymbol => '%';
  
  @override
  String get hiddenItemsDefault => '隐藏项目';
  
  @override
  String get includingHiddenDefault => '包含隐藏项目';
} 