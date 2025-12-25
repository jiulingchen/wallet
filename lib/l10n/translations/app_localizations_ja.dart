import '../app_localizations.dart';

class AppLocalizationsJa implements AppLocalizations {
  // 一般
  @override
  String get appTitle => 'クジラウォレット';
  
  @override
  String get loading => '読み込み中...';
  
  @override
  String get next => '次へ';
  
  @override
  String get skip => 'スキップ';
  
  @override
  String get finish => '完了';
  
  @override
  String get start => '始める';
  
  @override
  String get save => '保存';
  
  @override
  String get delete => '削除';
  
  @override
  String get edit => '編集';
  
  @override
  String get add => '追加';
  
  @override
  String get search => '検索';
  
  @override
  String get retry => '再試行';
  
  @override
  String get confirm => '確認';
  
  @override
  String get cancel => 'キャンセル';
  
  @override
  String get error => 'エラー';
  
  @override
  String get success => '成功';
  
  @override
  String get warning => '警告';
  
  @override
  String get yes => 'はい';
  
  @override
  String get no => 'いいえ';
  
  @override
  String get increase => '増加';
  
  @override
  String get decrease => '減少';
  
  @override
  String get item => '項目';
  
  @override
  String get items => '項目';
  
  @override
  String get itemList => '項目リスト';
  
  // 設定
  @override
  String get settings => '設定';
  
  @override
  String get language => '言語';
  
  @override
  String get languageSettings => '言語設定';
  
  @override
  String get notification => '通知';
  
  @override
  String get notificationSettings => '通知設定';
  
  @override
  String get biometric => '生体認証';
  
  @override
  String get biometricUnlock => '生体認証でロック解除';
  
  @override
  String get biometricDisableWarning => '生体認証を無効にすると、アプリは身元確認を要求しなくなります。これによりデータのセキュリティが低下する可能性があります。無効にしてもよろしいですか？';
  
  @override
  String get biometricSkipWarning => '生体認証をスキップしてもよろしいですか？アプリのセキュリティが低下します。';
  
  @override
  String get enabled => '有効';
  
  @override
  String get disabled => '無効';
  
  @override
  String get dataManagement => 'データ管理';
  
  @override
  String get cloudSync => 'クラウド同期';
  
  @override
  String get backupAndRestore => 'バックアップと復元';
  
  @override
  String get about => 'アプリについて';
  
  @override
  String get aboutApp => 'クジラウォレットについて';
  
  @override
  String get version => 'バージョン';
  
  // 初期設定
  @override
  String get welcome => 'ようこそ';
  
  @override
  String get welcomeToApp => 'クジラウォレットへようこそ';
  
  @override
  String get welcomeDescription1 => 'シンプルで使いやすい個人資産管理ツール';
  
  @override
  String get welcomeDescription2 => '資産と負債を簡単に管理できます';
  
  @override
  String get setupBiometric => '生体認証の設定';
  
  @override
  String get biometricDescription => '生体認証（指紋/顔）を使用してアプリのセキュリティを保護する';
  
  @override
  String get biometricNotSupported => 'お使いのデバイスは生体認証機能をサポートしていません';
  
  @override
  String get enableBiometricUnlock => '生体認証によるロック解除を有効にする';
  
  @override
  String get biometricSubtitle => 'アプリを開くたびに本人確認を行う';
  
  @override
  String get settingUp => '設定中...';
  
  // 認証
  @override
  String get verifyIdentity => '本人確認中...';
  
  @override
  String get authenticationFailed => '生体認証に失敗しました';
  
  @override
  String get authenticationError => '認証中にエラーが発生しました';
  
  @override
  String get skipAuthentication => '認証をスキップ';
  
  @override
  String get skipAuthenticationWarning => '生体認証をスキップしてもよろしいですか？アプリのセキュリティが低下します。';
  
  // 資産
  @override
  String get assets => '資産';
  
  @override
  String get liabilities => '負債';
  
  @override
  String get paymentPlans => '返済計画';
  
  @override
  String get charts => 'チャート';
  
  @override
  String get sortByBalanceAsc => '残高の低い順に並べ替え';
  
  @override
  String get sortByBalanceDesc => '残高の高い順に並べ替え';
  
  @override
  String get hideAmounts => '金額を非表示';
  
  @override
  String get showAmounts => '金額を表示';
  
  @override
  String get amountsHidden => '金額が非表示になりました';
  
  @override
  String get amountsShown => '金額が表示されました';
  
  @override
  String get totalAssets => '総資産';
  
  @override
  String get netAssets => '純資産';
  
  @override
  String get hiddenAssets => '件の非表示';
  
  @override
  String get showHiddenAssets => '非表示の資産を含む';
  
  @override
  String get defaultGroup => 'デフォルト';
  
  @override
  String get emptyAssetMessage => '資産口座の記録はありません';
  
  @override
  String get addYourFirstAsset => '最初の資産口座を追加する';
  
  // 負債
  @override
  String get totalLiabilities => '総負債';
  
  @override
  String get totalPaid => '返済済み総額';
  
  @override
  String get emptyLiabilityMessage => '負債の記録はありません';
  
  @override
  String get addYourFirstLiability => '最初の負債を追加する';
  
  @override
  String get installmentLiabilities => '分割払い負債';
  
  @override
  String get nonInstallmentLiabilities => '一括払い負債';
  
  // クラウド同期
  @override
  String get cloudNotConnected => 'クラウドサービスに接続されていません';
  
  @override
  String get connectCloud => 'クラウドサービスに接続';
  
  @override
  String get syncToCloud => 'クラウドに同期';
  
  @override
  String get syncFromCloud => 'クラウドから同期';
  
  @override
  String get syncComplete => 'データの同期が完了しました';
  
  @override
  String get syncFailed => '同期に失敗しました';
  
  @override
  String get lastSync => '最終同期';
  
  @override
  String get never => '未同期';
  
  @override
  String get confirmSyncFromCloud => 'クラウドから同期';
  
  @override
  String get confirmSyncFromCloudMessage => 'クラウドから同期するとローカルデータが上書きされます。続行しますか？';
  
  @override
  String get logout => 'ログアウト';
  
  @override
  String get loginStatus => 'ログイン状態 - ';
  
  @override
  String get syncOperations => '同期操作';
  
  @override
  String get defaultUsername => 'ユーザー';
  
  @override
  String get errorMessage => 'エラーメッセージ';
  
  @override
  String get syncSuccessful => 'データがクラウドに正常に同期されました';
  
  @override
  String get syncFromCloudSuccessful => 'データがクラウドから正常に同期されました';
  
  @override
  String get logoutFailed => 'ログアウトに失敗しました';
  
  // 資産編集画面
  @override
  String get editAsset => '資産を編集';
  
  @override
  String get addAsset => '資産を追加';
  
  @override
  String get accountName => '口座名';
  
  @override
  String get accountNameHint => '例：普通預金口座';
  
  @override
  String get accountBalance => '口座残高';
  
  @override
  String get accountBalanceHint => '例：10000';
  
  @override
  String get group => 'グループ';
  
  @override
  String get groupHint => 'グループを選択または作成';
  
  @override
  String get includeInAssetsCalc => '資産に含める';
  
  @override
  String get includeInAssetsDesc => 'この口座を総資産計算に含める';
  
  @override
  String get remark => '備考（任意）';
  
  @override
  String get remarkHint => '例：給与口座';
  
  @override
  String get saveChanges => '変更を保存';
  
  @override
  String get addAssetButton => '資産を追加';
  
  @override
  String get deleteAsset => '削除';
  
  @override
  String get pleaseEnterAccountName => '口座名を入力してください';
  
  @override
  String get pleaseEnterAccountBalance => '口座残高を入力してください';
  
  @override
  String get pleaseEnterValidAmount => '有効な金額を入力してください';
  
  // 削除確認ダイアログ
  @override
  String get confirmDelete => '削除の確認';
  
  @override
  String get confirmDeleteAssetMessage => 'この資産口座を削除してもよろしいですか？この操作は元に戻せません。';
  
  @override
  String get deleteConfirm => '削除する';
  
  @override
  String get savingAssetFailed => '資産の保存に失敗しました';
  
  @override
  String get savingAssetError => '資産の保存中にエラーが発生しました';
  
  @override
  String get unableToSaveAsset => '資産情報を保存できません';
  
  // 負債編集画面
  @override
  String get editLiability => '負債を編集';
  
  @override
  String get addLiability => '負債を追加';
  
  @override
  String get liabilityName => '負債名';
  
  @override
  String get liabilityNameHint => '例：住宅ローン/車ローン/クレジットカード';
  
  @override
  String get totalAmount => '総額';
  
  @override
  String get totalAmountHint => '例：100000';
  
  @override
  String get remainingAmount => '残額';
  
  @override
  String get remainingAmountHint => '例：100000（デフォルトは総額と同じ）';
  
  @override
  String get installment => '分割払い';
  
  @override
  String get installmentCount => '分割回数';
  
  @override
  String get installmentAmount => '毎回の支払額';
  
  @override
  String get nextPaymentDate => '次回支払日';
  
  @override
  String get selectDate => '日付を選択';
  
  @override
  String get autoCalculate => '自動計算';
  
  @override
  String get includeInLiabilitiesCalc => '負債に含める';
  
  @override
  String get includeInLiabilitiesDesc => 'この負債を総負債計算に含める';
  
  @override
  String get pleaseEnterLiabilityName => '負債名を入力してください';
  
  @override
  String get pleaseEnterTotalAmount => '総額を入力してください';
  
  @override
  String get pleaseEnterRemainingAmount => '残額を入力してください';
  
  @override
  String get pleaseEnterInstallmentCount => '分割回数を入力してください';
  
  @override
  String get pleaseEnterInstallmentAmount => '毎回の支払額を入力してください';
  
  @override
  String get savingLiabilityFailed => '負債の保存に失敗しました';
  
  @override
  String get savingLiabilityError => '負債の保存中にエラーが発生しました';
  
  @override
  String get unableToSaveLiability => '負債情報を保存できません';
  
  @override
  String get confirmDeleteLiabilityMessage => 'この負債を削除してもよろしいですか？この操作は元に戻せません。';
  
  // 支払い計画画面
  @override
  String get paymentPlanTitle => '返済計画';
  
  @override
  String get upcomingPayments => '予定の支払い';
  
  @override
  String get completedPayments => '完了した支払い';
  
  @override
  String get noUpcomingPayments => '予定されている支払いはありません';
  
  @override
  String get noCompletedPayments => '完了した支払い履歴はありません';
  
  @override
  String get addPayment => '支払いを追加';
  
  @override
  String get editPayment => '支払いを編集';
  
  @override
  String get paymentAmount => '支払い金額';
  
  @override
  String get paymentDate => '支払い日';
  
  @override
  String get paymentStatus => '支払い状況';
  
  @override
  String get paid => '支払い済み';
  
  @override
  String get unpaid => '未払い';
  
  @override
  String get overdue => '支払い遅延';
  
  @override
  String get markAsPaid => '支払い済みとしてマーク';
  
  @override
  String get markAsUnpaid => '未払いとしてマーク';
  
  @override
  String get deletePayment => '支払いを削除';
  
  @override
  String get confirmDeletePaymentMessage => 'この支払い記録を削除してもよろしいですか？この操作は元に戻せません。';
  
  @override
  String get paymentHistory => '支払い履歴';
  
  @override
  String get paymentSchedule => '支払いスケジュール';
  
  @override
  String get day => '日';
  
  @override
  String get confirmMarkAsPaid => 'この支払いを支払い済みとしてマークしますか？';
  
  @override
  String get securitySettings => 'セキュリティ設定';
  
  @override
  String get webNotificationUnsupported => '注意：Webプラットフォームはローカル通知をサポートしていません';
  
  // 複利計算機
  @override
  String get compoundInterestCalculator => '複利計算機';
  
  @override
  String get calculateReturn => '収益計算';
  
  @override
  String get calculatePrincipal => '元本計算';
  
  @override
  String get principal => '元本';
  
  @override
  String get targetAmount => '目標金額';
  
  @override
  String get annualInterestRate => '年利率（%）';
  
  @override
  String get years => '年数';
  
  @override
  String get compoundFrequency => '年間複利回数';
  
  @override
  String get compoundMethod => '複利方式';
  
  @override
  String get yearlyAdditionalDeposit => '毎年追加元本';
  
  @override
  String get regularDeposit => '定期預入金額';
  
  @override
  String get calculate => '計算';
  
  @override
  String get calculationResults => '計算結果';
  
  @override
  String get futureValue => '将来価値';
  
  @override
  String get totalDeposit => '総預入額';
  
  @override
  String get totalInterest => '総利息';
  
  @override
  String get yearlyBreakdown => '年間内訳';
  
  @override
  String get year => '年';
  
  @override
  String get value => '金額';
  
  @override
  String get deposit => '預入';
  
  @override
  String get interest => '利息';
  
  @override
  String get importAsAsset => '資産としてインポート';
  
  @override
  String get importedAsAsset => '資産として正常にインポートされました';
  
  @override
  String get pleaseEnterPrincipal => '元本を入力してください';
  
  @override
  String get pleaseEnterInterestRate => '利率を入力してください';
  
  @override
  String get pleaseEnterValidRate => '有効な利率を入力してください';
  
  @override
  String get pleaseEnterYears => '年数を入力してください';
  
  @override
  String get pleaseEnterValidYears => '有効な年数を入力してください';
  
  @override
  String get pleaseEnterCompoundFrequency => '複利回数を入力してください';
  
  @override
  String get pleaseEnterValidFrequency => '有効な回数を入力してください';
  
  @override
  String get investment => '投資';
  
  @override
  String get requiredPrincipal => '必要元本';
  
  @override
  String get pleaseEnterTargetAmount => '目標金額を入力してください';
  
  // 住宅ローン計算機
  @override
  String get mortgageCalculator => '住宅ローン計算機';
  
  @override
  String get loanAmount => 'ローン金額（¥）';
  
  @override
  String get loanTerm => 'ローン期間';
  
  @override
  String get loanTermYears => '年';
  
  @override
  String get equalPayment => '元利均等返済';
  
  @override
  String get equalPrincipal => '元金均等返済';
  
  @override
  String get monthlyPayment => '毎月の返済額';
  
  @override
  String get firstMonthlyPayment => '初回返済額';
  
  @override
  String get totalPayment => '総返済額';
  
  @override
  String get mortgagePaymentSchedule => '返済予定表';
  
  @override
  String get month => '月';
  
  @override
  String get payment => '返済額';
  
  @override
  String get remainingPrincipal => '残元金';
  
  @override
  String get importAsLiability => '負債としてインポート';
  
  @override
  String get importedAsLiability => '分割払い負債として正常にインポートされました';
  
  @override
  String get pleaseEnterLoanAmount => 'ローン金額を入力してください';
  
  @override
  String get pleaseEnterLoanTerm => 'ローン期間を入力してください';
  
  @override
  String get pleaseEnterValidTerm => '有効な期間を入力してください';
  
  @override
  String get mortgage => '住宅ローン';
  
  // 資産詳細画面
  @override
  String get assetDetail => '資産詳細';
  
  @override
  String get assetNotFound => '資産アカウントが見つかりません';
  
  @override
  String get accountInfo => 'アカウント情報';
  
  @override
  String get createdTime => '作成時間';
  
  @override
  String get lastUpdated => '最終更新';
  
  @override
  String get updateBalance => '残高を更新';
  
  @override
  String get newBalance => '新しい残高';
  
  @override
  String get displayStatus => '表示状態';
  
  @override
  String get visible => '表示';
  
  @override
  String get hidden => '非表示';
  
  @override
  String get accountDeleted => 'アカウントが削除されました';
  
  @override
  String get deleteAccountFailed => '削除に失敗しました';
  
  // 負債詳細画面
  @override
  String get liabilityDetail => '負債詳細';
  
  @override
  String get liabilityNotFound => '負債記録が見つかりません';
  
  @override
  String get liabilityInfo => '負債情報';
  
  @override
  String get paymentProgress => '返済進捗';
  
  @override
  String get paidAmount => '返済済み金額';
  
  @override
  String get paidCount => '{0}/{1}回返済済み';
  
  @override
  String get swipeToMarkAsPaid => 'タップまたは左スワイプで返済済みにする';
  
  @override
  String get confirmPayment => '返済確認';
  
  @override
  String get paymentNumber => '返済回数';
  
  @override
  String get paymentAmountDetail => '返済金額';
  
  @override
  String get paymentDateDetail => '返済日';
  
  @override
  String get confirmMarkAsComplete => 'この返済を完了としてマークしますか？';
  
  @override
  String get markAsComplete => '返済済みとしてマーク';
  
  @override
  String get type => 'タイプ';
  
  @override
  String get installmentType => '分割払い';
  
  @override
  String get nonInstallmentType => '一括払い';
  
  @override
  String get fixedPaymentDay => '固定返済日';
  
  @override
  String get daysOverdue => '{0}日延滞';
  
  @override
  String get daysUntilDue => 'あと{0}日で期限';
  
  @override
  String get statusPaid => '返済済み';
  
  @override
  String get statusOverdue => '延滞';
  
  @override
  String get statusUpcoming => '期限間近';
  
  @override
  String get statusPending => '未返済';
  
  @override
  String get days => '日';
  
  // チャート画面
  @override
  String get paymentChart => '返済チャート';
  
  @override
  String get chartNotFound => '負債記録が見つかりません';
  
  @override
  String get paymentChartFor => '{0}の返済チャート';
  
  @override
  String get assetLiabilityOverview => '資産と負債の概要';
  
  @override
  String get assetDistribution => '資産分布';
  
  @override
  String get liabilityDistribution => '負債分布';
  
  @override
  String get netWorthTrend => '純資産推移';
  
  @override
  String get noAssetRecords => '資産記録がありません';
  
  @override
  String get noLiabilityRecords => '負債記録がありません';
  
  @override
  String get assetDetails => '資産詳細';
  
  @override
  String get liabilityDetails => '負債詳細';
  
  @override
  String get monthlyPaymentTrend => '月次返済傾向';
  
  @override
  String get totalLiabilityTrend => '総負債傾向';
  
  // クラウド認証ページ
  @override
  String get authorizeService => '認証';
  
  @override
  String get authorizationFailed => '認証に失敗しました';
  
  @override
  String get preparingAuthorization => '認証の準備中...';
  
  @override
  String get completeAuthorizationInBrowser => 'ポップアップブラウザで認証プロセスを完了してください。認証後、アプリに戻ります。';
  
  @override
  String get authorizationCompleted => '認証が完了しました';
  
  @override
  String get authorizationFailedRetry => '認証に失敗しました。再試行してください';
  
  @override
  String get processingAuthorizationFailed => '認証コールバックの処理に失敗しました';
  
  @override
  String get startAuthorizationFailed => '認証プロセスの開始に失敗しました';
  
  // クラウドサービスエラーメッセージ
  @override
  String get notLoggedIn => 'ログインしていません';
  
  @override
  String get cannotOpenBrowser => '認証のためのブラウザを開けません';
  
  @override
  String get loadingCredentialsFailed => '認証状態の読み込みに失敗しました';
  
  @override
  String get syncToCloudFailed => 'クラウドへの同期に失敗しました';
  
  @override
  String get cloudFetchNotImplemented => 'クラウドからのデータ取得機能はまだ実装されていません';
  
  @override
  String get cloudFetchFailed => 'クラウドからのデータ取得に失敗しました';
  
  @override
  String get iCloudUser => 'iCloudユーザー';
  
  @override
  String get userAppleId => 'ユーザーのApple ID';

  @override
  String get hiddenAmountText => '******';

  @override
  String get hiddenItemsDefault => '件の非表示';

  @override
  String get includingHiddenDefault => '非表示の資産を含む';

  @override
  String get percentageSymbol => '%';
} 