import '../app_localizations.dart';

class AppLocalizationsEn implements AppLocalizations {
  // General
  @override
  String get appTitle => 'Whale Wallet';
  
  @override
  String get loading => 'Loading...';
  
  @override
  String get next => 'Next';
  
  @override
  String get skip => 'Skip';
  
  @override
  String get finish => 'Finish';
  
  @override
  String get start => 'Get Started';
  
  @override
  String get save => 'Save';
  
  @override
  String get delete => 'Delete';
  
  @override
  String get edit => 'Edit';
  
  @override
  String get add => 'Add';
  
  @override
  String get search => 'Search';
  
  @override
  String get retry => 'Retry';
  
  @override
  String get confirm => 'Confirm';
  
  @override
  String get cancel => 'Cancel';
  
  @override
  String get error => 'Error';
  
  @override
  String get success => 'Success';
  
  @override
  String get warning => 'Warning';
  
  @override
  String get yes => 'Yes';
  
  @override
  String get no => 'No';
  
  @override
  String get increase => 'Increase';
  
  @override
  String get decrease => 'Decrease';
  
  @override
  String get item => 'item';
  
  @override
  String get items => 'items';
  
  @override
  String get itemList => 'Item List';
  
  // Settings
  @override
  String get settings => 'Settings';
  
  @override
  String get language => 'Language';
  
  @override
  String get languageSettings => 'Language Settings';
  
  @override
  String get notification => 'Notification';
  
  @override
  String get notificationSettings => 'Notification Settings';
  
  @override
  String get biometric => 'Biometric';
  
  @override
  String get biometricUnlock => 'Biometric Unlock';
  
  @override
  String get biometricDisableWarning => 'After disabling biometric authentication, the app will no longer require identity verification. This may reduce your data security. Are you sure you want to disable it?';
  
  @override
  String get biometricSkipWarning => 'Are you sure you want to skip biometric verification? This will reduce the security of the application.';
  
  @override
  String get enabled => 'Enabled';
  
  @override
  String get disabled => 'Disabled';
  
  @override
  String get dataManagement => 'Data Management';
  
  @override
  String get cloudSync => 'Cloud Sync';
  
  @override
  String get backupAndRestore => 'Backup and Restore';
  
  @override
  String get about => 'About';
  
  @override
  String get aboutApp => 'About Whale Wallet';
  
  @override
  String get version => 'Version';
  
  // Onboarding
  @override
  String get welcome => 'Welcome';
  
  @override
  String get welcomeToApp => 'Welcome to Whale Wallet';
  
  @override
  String get welcomeDescription1 => 'A simple and easy-to-use personal asset management tool';
  
  @override
  String get welcomeDescription2 => 'Help you easily manage assets and liabilities';
  
  @override
  String get setupBiometric => 'Setup Biometric';
  
  @override
  String get biometricDescription => 'Use biometric (fingerprint/face) to protect your application security';
  
  @override
  String get biometricNotSupported => 'Your device does not support biometric features';
  
  @override
  String get enableBiometricUnlock => 'Enable Biometric Unlock';
  
  @override
  String get biometricSubtitle => 'Verify identity each time you open the app';
  
  @override
  String get settingUp => 'Setting up...';
  
  // Authentication
  @override
  String get verifyIdentity => 'Verifying identity...';
  
  @override
  String get authenticationFailed => 'Biometric authentication failed';
  
  @override
  String get authenticationError => 'An error occurred during authentication';
  
  @override
  String get skipAuthentication => 'Skip Authentication';
  
  @override
  String get skipAuthenticationWarning => 'Are you sure you want to skip biometric verification? This will reduce the security of the application.';
  
  // Assets
  @override
  String get assets => 'Assets';
  
  @override
  String get liabilities => 'Liabilities';
  
  @override
  String get paymentPlans => 'Plans';
  
  @override
  String get charts => 'Charts';
  
  @override
  String get sortByBalanceAsc => 'Sort by balance low to high';
  
  @override
  String get sortByBalanceDesc => 'Sort by balance high to low';
  
  @override
  String get hideAmounts => 'Hide Amounts';
  
  @override
  String get showAmounts => 'Show Amounts';
  
  @override
  String get amountsHidden => 'Amounts hidden';
  
  @override
  String get amountsShown => 'Amounts shown';
  
  @override
  String get totalAssets => 'Total Assets';
  
  @override
  String get netAssets => 'Net Assets';
  
  @override
  String get hiddenAssets => 'hidden';
  
  @override
  String get showHiddenAssets => 'Including hidden assets';
  
  @override
  String get defaultGroup => 'Default';
  
  @override
  String get emptyAssetMessage => 'No asset accounts recorded';
  
  @override
  String get addYourFirstAsset => 'Add your first asset account';
  
  // Liabilities
  @override
  String get totalLiabilities => 'Total Liabilities';
  
  @override
  String get totalPaid => 'Total Paid';
  
  @override
  String get emptyLiabilityMessage => 'No liability records';
  
  @override
  String get addYourFirstLiability => 'Add your first liability';
  
  @override
  String get installmentLiabilities => 'Installment Liabilities';
  
  @override
  String get nonInstallmentLiabilities => 'Non-installment Liabilities';
  
  // Cloud Sync
  @override
  String get cloudNotConnected => 'Not connected to cloud service';
  
  @override
  String get connectCloud => 'Connect to cloud service';
  
  @override
  String get syncToCloud => 'Sync to cloud';
  
  @override
  String get syncFromCloud => 'Sync from cloud';
  
  @override
  String get syncComplete => 'Data synced successfully';
  
  @override
  String get syncFailed => 'Sync failed';
  
  @override
  String get lastSync => 'Last sync';
  
  @override
  String get never => 'Never';
  
  @override
  String get confirmSyncFromCloud => 'Sync from cloud';
  
  @override
  String get confirmSyncFromCloudMessage => 'Syncing from cloud will overwrite local data. Are you sure you want to continue?';
  
  @override
  String get logout => 'Logout';
  
  @override
  String get loginStatus => 'Login Status - ';
  
  @override
  String get syncOperations => 'Sync Operations';
  
  @override
  String get defaultUsername => 'User';
  
  @override
  String get errorMessage => 'Error Message';
  
  @override
  String get syncSuccessful => 'Data successfully synchronized to cloud';
  
  @override
  String get syncFromCloudSuccessful => 'Data successfully synchronized from cloud';
  
  @override
  String get logoutFailed => 'Logout failed';
  
  // Cloud Authorization Page
  @override
  String get authorizeService => 'Authorize';
  
  @override
  String get authorizationFailed => 'Authorization Failed';
  
  @override
  String get preparingAuthorization => 'Preparing authorization...';
  
  @override
  String get completeAuthorizationInBrowser => 'Please complete the authorization process in the popup browser. After authorization, you will be redirected back to the app.';
  
  @override
  String get authorizationCompleted => 'I have completed authorization';
  
  @override
  String get authorizationFailedRetry => 'Authorization failed, please retry';
  
  @override
  String get processingAuthorizationFailed => 'Processing authorization callback failed';
  
  @override
  String get startAuthorizationFailed => 'Failed to start authorization process';
  
  // Cloud Service Error Messages
  @override
  String get notLoggedIn => 'Not logged in';
  
  @override
  String get cannotOpenBrowser => 'Cannot open browser for authorization';
  
  @override
  String get loadingCredentialsFailed => 'Failed to load authentication status';
  
  @override
  String get syncToCloudFailed => 'Failed to sync to cloud';
  
  @override
  String get cloudFetchNotImplemented => 'Cloud data retrieval not yet implemented';
  
  @override
  String get cloudFetchFailed => 'Failed to fetch data from cloud';
  
  @override
  String get iCloudUser => 'iCloud User';
  
  @override
  String get userAppleId => 'User\'s Apple ID';
  
  // Edit Asset Screen
  @override
  String get editAsset => 'Edit Asset';
  
  @override
  String get addAsset => 'Add Asset';
  
  @override
  String get accountName => 'Account Name';
  
  @override
  String get accountNameHint => 'e.g. Bank Savings Account';
  
  @override
  String get accountBalance => 'Account Balance';
  
  @override
  String get accountBalanceHint => 'e.g. 10000';
  
  @override
  String get group => 'Group';
  
  @override
  String get groupHint => 'Select or create a group';
  
  @override
  String get includeInAssetsCalc => 'Include in Assets';
  
  @override
  String get includeInAssetsDesc => 'Include this account in total assets calculation';
  
  @override
  String get remark => 'Remark (Optional)';
  
  @override
  String get remarkHint => 'e.g. Salary Account';
  
  @override
  String get saveChanges => 'Save Changes';
  
  @override
  String get addAssetButton => 'Add Asset';
  
  @override
  String get deleteAsset => 'Delete';
  
  @override
  String get pleaseEnterAccountName => 'Please enter account name';
  
  @override
  String get pleaseEnterAccountBalance => 'Please enter account balance';
  
  @override
  String get pleaseEnterValidAmount => 'Please enter a valid amount';
  
  // Delete Confirmation Dialog
  @override
  String get confirmDelete => 'Confirm Delete';
  
  @override
  String get confirmDeleteAssetMessage => 'Are you sure you want to delete this asset account? This action cannot be undone.';
  
  @override
  String get deleteConfirm => 'Delete';
  
  @override
  String get savingAssetFailed => 'Failed to save asset';
  
  @override
  String get savingAssetError => 'Error saving asset';
  
  @override
  String get unableToSaveAsset => 'Unable to save asset information';
  
  // Edit Liability Screen
  @override
  String get editLiability => 'Edit Liability';
  
  @override
  String get addLiability => 'Add Liability';
  
  @override
  String get liabilityName => 'Liability Name';
  
  @override
  String get liabilityNameHint => 'e.g. Mortgage/Car Loan/Credit Card';
  
  @override
  String get totalAmount => 'Total Amount';
  
  @override
  String get totalAmountHint => 'e.g. 100000';
  
  @override
  String get remainingAmount => 'Remaining Amount';
  
  @override
  String get remainingAmountHint => 'e.g. 100000 (defaults to total amount)';
  
  @override
  String get installment => 'Installment';
  
  @override
  String get installmentCount => 'Number of Installments';
  
  @override
  String get installmentAmount => 'Amount per Installment';
  
  @override
  String get nextPaymentDate => 'Next Payment Date';
  
  @override
  String get selectDate => 'Select Date';
  
  @override
  String get autoCalculate => 'Auto Calculate';
  
  @override
  String get includeInLiabilitiesCalc => 'Include in Liabilities';
  
  @override
  String get includeInLiabilitiesDesc => 'Include this liability in total liabilities calculation';
  
  @override
  String get pleaseEnterLiabilityName => 'Please enter liability name';
  
  @override
  String get pleaseEnterTotalAmount => 'Please enter total amount';
  
  @override
  String get pleaseEnterRemainingAmount => 'Please enter remaining amount';
  
  @override
  String get pleaseEnterInstallmentCount => 'Please enter number of installments';
  
  @override
  String get pleaseEnterInstallmentAmount => 'Please enter amount per installment';
  
  @override
  String get savingLiabilityFailed => 'Failed to save liability';
  
  @override
  String get savingLiabilityError => 'Error saving liability';
  
  @override
  String get unableToSaveLiability => 'Unable to save liability information';
  
  @override
  String get confirmDeleteLiabilityMessage => 'Are you sure you want to delete this liability? This action cannot be undone.';
  
  // Payment Plan Screen
  @override
  String get paymentPlanTitle => 'Plans';
  
  @override
  String get upcomingPayments => 'Upcoming';
  
  @override
  String get completedPayments => 'Completed';
  
  @override
  String get noUpcomingPayments => 'No upcoming payments';
  
  @override
  String get noCompletedPayments => 'No completed payments';
  
  @override
  String get addPayment => 'Add Payment';
  
  @override
  String get editPayment => 'Edit Payment';
  
  @override
  String get paymentAmount => 'Payment Amount';
  
  @override
  String get paymentDate => 'Payment Date';
  
  @override
  String get paymentStatus => 'Payment Status';
  
  @override
  String get paid => 'Paid';
  
  @override
  String get unpaid => 'Unpaid';
  
  @override
  String get overdue => 'Overdue';
  
  @override
  String get markAsPaid => 'Mark as Paid';
  
  @override
  String get markAsUnpaid => 'Mark as Unpaid';
  
  @override
  String get deletePayment => 'Delete Payment';
  
  @override
  String get confirmDeletePaymentMessage => 'Are you sure you want to delete this payment record? This action cannot be undone.';
  
  @override
  String get paymentHistory => 'History';
  
  @override
  String get paymentSchedule => 'Schedule';
  
  @override
  String get days => 'days';
  
  @override
  String get confirmMarkAsPaid => 'Confirm marking this payment as paid?';
  
  @override
  String get securitySettings => 'Security Settings';
  
  @override
  String get webNotificationUnsupported => 'Note: Web platform does not support local notifications';
  
  // Compound Interest Calculator
  @override
  String get compoundInterestCalculator => 'Compound Interest Calculator';
  
  @override
  String get calculateReturn => 'Calculate Return';
  
  @override
  String get calculatePrincipal => 'Calculate Principal';
  
  @override
  String get principal => 'Principal';
  
  @override
  String get targetAmount => 'Target Amount';
  
  @override
  String get annualInterestRate => 'Annual Interest Rate (%)';
  
  @override
  String get years => 'Years';
  
  @override
  String get compoundFrequency => 'Compound Frequency per Year';
  
  @override
  String get compoundMethod => 'Compound Method';
  
  @override
  String get yearlyAdditionalDeposit => 'Yearly Additional Deposit';
  
  @override
  String get regularDeposit => 'Regular Deposit (Amount)';
  
  @override
  String get calculate => 'Calculate';
  
  @override
  String get calculationResults => 'Calculation Results';
  
  @override
  String get futureValue => 'Future Value';
  
  @override
  String get totalDeposit => 'Total Deposit';
  
  @override
  String get totalInterest => 'Total Interest';
  
  @override
  String get yearlyBreakdown => 'Yearly Breakdown';
  
  @override
  String get year => 'Year';
  
  @override
  String get value => 'Value';
  
  @override
  String get deposit => 'Deposit';
  
  @override
  String get interest => 'Interest';
  
  @override
  String get importAsAsset => 'Import as Asset';
  
  @override
  String get importedAsAsset => 'Successfully imported as asset';
  
  @override
  String get pleaseEnterPrincipal => 'Please enter principal amount';
  
  @override
  String get pleaseEnterInterestRate => 'Please enter interest rate';
  
  @override
  String get pleaseEnterValidRate => 'Please enter a valid rate';
  
  @override
  String get pleaseEnterYears => 'Please enter number of years';
  
  @override
  String get pleaseEnterValidYears => 'Please enter valid number of years';
  
  @override
  String get pleaseEnterCompoundFrequency => 'Please enter compound frequency';
  
  @override
  String get pleaseEnterValidFrequency => 'Please enter a valid frequency';
  
  @override
  String get investment => 'Investment';
  
  @override
  String get requiredPrincipal => 'Required Principal';
  
  @override
  String get pleaseEnterTargetAmount => 'Please enter target amount';
  
  // Mortgage Calculator
  @override
  String get mortgageCalculator => 'Mortgage Calculator';
  
  @override
  String get loanAmount => 'Loan Amount (¥)';
  
  @override
  String get loanTerm => 'Loan Term';
  
  @override
  String get loanTermYears => 'years';
  
  @override
  String get equalPayment => 'Equal Payment';
  
  @override
  String get equalPrincipal => 'Equal Principal';
  
  @override
  String get monthlyPayment => 'Monthly Payment';
  
  @override
  String get firstMonthlyPayment => 'First Monthly Payment';
  
  @override
  String get totalPayment => 'Total Payment';
  
  @override
  String get mortgagePaymentSchedule => 'Schedule';
  
  @override
  String get month => 'Month';
  
  @override
  String get payment => 'Payment';
  
  @override
  String get remainingPrincipal => 'Remaining Principal';
  
  @override
  String get importAsLiability => 'Import as Liability';
  
  @override
  String get importedAsLiability => 'Successfully imported as installment liability';
  
  @override
  String get pleaseEnterLoanAmount => 'Please enter loan amount';
  
  @override
  String get pleaseEnterLoanTerm => 'Please enter loan term';
  
  @override
  String get pleaseEnterValidTerm => 'Please enter a valid term';
  
  @override
  String get mortgage => 'Mortgage';
  
  // Asset Detail Screen
  @override
  String get assetDetail => 'Asset Detail';
  
  @override
  String get assetNotFound => 'Asset account not found';
  
  @override
  String get accountInfo => 'Account Information';
  
  @override
  String get createdTime => 'Created Time';
  
  @override
  String get lastUpdated => 'Last Updated';
  
  @override
  String get updateBalance => 'Update Balance';
  
  @override
  String get newBalance => 'New Balance';
  
  @override
  String get displayStatus => 'Display Status';
  
  @override
  String get visible => 'Visible';
  
  @override
  String get hidden => 'Hidden';
  
  @override
  String get accountDeleted => 'Account deleted';
  
  @override
  String get deleteAccountFailed => 'Delete failed';
  
  // Liability Detail Screen
  @override
  String get liabilityDetail => 'Liability Detail';
  
  @override
  String get liabilityNotFound => 'Liability record not found';
  
  @override
  String get liabilityInfo => 'Liability Information';
  
  @override
  String get paymentProgress => 'Payment Progress';
  
  @override
  String get paidAmount => 'Paid Amount';
  
  @override
  String get paidCount => 'Paid {0}/{1} Installments';
  
  @override
  String get swipeToMarkAsPaid => 'Tap or swipe left to mark as paid';
  
  @override
  String get confirmPayment => 'Confirm Payment';
  
  @override
  String get paymentNumber => 'Payment Number';
  
  @override
  String get paymentAmountDetail => 'Payment Amount';
  
  @override
  String get paymentDateDetail => 'Payment Date';
  
  @override
  String get confirmMarkAsComplete => 'Confirm marking this payment as complete?';
  
  @override
  String get markAsComplete => 'Mark as Complete';
  
  @override
  String get type => 'Type';
  
  @override
  String get installmentType => 'Installment';
  
  @override
  String get nonInstallmentType => 'Non-installment';
  
  @override
  String get fixedPaymentDay => 'Fixed Payment Day';
  
  @override
  String get daysOverdue => '{0} days overdue';
  
  @override
  String get daysUntilDue => 'Due in {0} days';
  
  @override
  String get statusPaid => 'Paid';
  
  @override
  String get statusOverdue => 'Overdue';
  
  @override
  String get statusUpcoming => 'Upcoming';
  
  @override
  String get statusPending => 'Pending';
  
  @override
  String get day => '';
  
  // Chart Screen
  @override
  String get paymentChart => 'Payment Chart';
  
  @override
  String get chartNotFound => 'Liability record not found';
  
  @override
  String get paymentChartFor => 'Payment Chart for {0}';
  
  @override
  String get assetLiabilityOverview => 'Assets and Liabilities Overview';
  
  @override
  String get assetDistribution => 'Asset Distribution';
  
  @override
  String get liabilityDistribution => 'Liability Distribution';
  
  @override
  String get netWorthTrend => 'Net Worth Trend';
  
  @override
  String get noAssetRecords => 'No asset records';
  
  @override
  String get noLiabilityRecords => 'No liability records';
  
  @override
  String get assetDetails => 'Asset Details';
  
  @override
  String get liabilityDetails => 'Liability Details';
  
  @override
  String get monthlyPaymentTrend => 'Monthly Payment Trend';
  
  @override
  String get totalLiabilityTrend => 'Total Liability Trend';
  
  // 组件通用文本
  @override
  String get hiddenAmountText => '¥ ******';
  
  @override
  String get percentageSymbol => '%';
  
  @override
  String get hiddenItemsDefault => 'Hidden Items';
  
  @override
  String get includingHiddenDefault => 'Including Hidden Items';
} 