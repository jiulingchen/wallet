import '../app_localizations.dart';

class AppLocalizationsKo implements AppLocalizations {
  // 通用
  @override
  String get appTitle => '웨일 월렛';
  
  @override
  String get loading => '로딩 중...';
  
  @override
  String get next => '다음';
  
  @override
  String get skip => '건너뛰기';
  
  @override
  String get finish => '완료';
  
  @override
  String get start => '시작하기';
  
  @override
  String get save => '저장';
  
  @override
  String get delete => '삭제';
  
  @override
  String get edit => '편집';
  
  @override
  String get add => '추가';
  
  @override
  String get search => '검색';
  
  @override
  String get retry => '재시도';
  
  @override
  String get confirm => '확인';
  
  @override
  String get cancel => '취소';
  
  @override
  String get error => '오류';
  
  @override
  String get success => '성공';
  
  @override
  String get warning => '경고';
  
  @override
  String get yes => '예';
  
  @override
  String get no => '아니오';
  
  @override
  String get increase => '증가';
  
  @override
  String get decrease => '감소';
  
  @override
  String get item => '항목';
  
  @override
  String get items => '항목';
  
  @override
  String get itemList => '항목 목록';
  
  // 설정 페이지
  @override
  String get settings => '설정';
  
  @override
  String get language => '언어';
  
  @override
  String get languageSettings => '언어 설정';
  
  @override
  String get notification => '알림';
  
  @override
  String get notificationSettings => '알림 설정';
  
  @override
  String get biometric => '생체 인식';
  
  @override
  String get biometricUnlock => '생체 인식 잠금 해제';
  
  @override
  String get biometricDisableWarning => '생체 인식을 비활성화하면 앱이 더 이상 인증을 요구하지 않습니다. 이로 인해 데이터 보안이 저하될 수 있습니다. 비활성화하시겠습니까?';
  
  @override
  String get biometricSkipWarning => '생체 인식 인증을 건너뛰시겠습니까? 앱의 보안이 저하됩니다.';
  
  @override
  String get enabled => '활성화됨';
  
  @override
  String get disabled => '비활성화됨';
  
  @override
  String get dataManagement => '데이터 관리';
  
  @override
  String get cloudSync => '클라우드 동기화';
  
  @override
  String get backupAndRestore => '백업 및 복원';
  
  @override
  String get about => '정보';
  
  @override
  String get aboutApp => '웨일 월렛 정보';
  
  @override
  String get version => '버전';
  
  // 가이드 페이지
  @override
  String get welcome => '환영합니다';
  
  @override
  String get welcomeToApp => '웨일 월렛에 오신 것을 환영합니다';
  
  @override
  String get welcomeDescription1 => '간단하고 사용하기 쉬운 개인 자산 관리 도구';
  
  @override
  String get welcomeDescription2 => '자산과 부채를 쉽게 관리할 수 있도록 도와드립니다';
  
  @override
  String get setupBiometric => '생체 인식 설정';
  
  @override
  String get biometricDescription => '생체 인식(지문/얼굴)을 사용하여 앱을 안전하게 보호하세요';
  
  @override
  String get biometricNotSupported => '기기가 생체 인식 기능을 지원하지 않습니다';
  
  @override
  String get enableBiometricUnlock => '생체 인식 잠금 해제 활성화';
  
  @override
  String get biometricSubtitle => '앱을 열 때마다 인증';
  
  @override
  String get settingUp => '설정 중...';
  
  // 인증 페이지
  @override
  String get verifyIdentity => '신원 확인 중...';
  
  @override
  String get authenticationFailed => '생체 인식 인증 실패';
  
  @override
  String get authenticationError => '인증 과정에서 오류가 발생했습니다';
  
  @override
  String get skipAuthentication => '인증 건너뛰기';
  
  @override
  String get skipAuthenticationWarning => '생체 인식 인증을 건너뛰시겠습니까? 앱의 보안이 저하됩니다.';
  
  // 자산 페이지
  @override
  String get assets => '자산';
  
  @override
  String get liabilities => '부채';
  
  @override
  String get paymentPlans => '상환 계획';
  
  @override
  String get charts => '차트';
  
  @override
  String get sortByBalanceAsc => '잔액 낮은순 정렬';
  
  @override
  String get sortByBalanceDesc => '잔액 높은순 정렬';
  
  @override
  String get hideAmounts => '금액 숨기기';
  
  @override
  String get showAmounts => '금액 표시';
  
  @override
  String get amountsHidden => '자산 금액이 숨겨졌습니다';
  
  @override
  String get amountsShown => '자산 금액이 표시되었습니다';
  
  @override
  String get totalAssets => '총 자산';
  
  @override
  String get netAssets => '순 자산';
  
  @override
  String get hiddenAssets => '개 숨김';
  
  @override
  String get showHiddenAssets => '숨겨진 자산 포함';
  
  @override
  String get defaultGroup => '기본';
  
  @override
  String get emptyAssetMessage => '자산 계좌 기록이 없습니다';
  
  @override
  String get addYourFirstAsset => '첫 번째 자산 계정 추가하기';
  
  // 부채 페이지
  @override
  String get totalLiabilities => '총 부채';
  
  @override
  String get totalPaid => '총 상환액';
  
  @override
  String get emptyLiabilityMessage => '부채 기록이 없습니다';
  
  @override
  String get addYourFirstLiability => '첫 번째 부채 추가하기';
  
  @override
  String get installmentLiabilities => '할부 부채';
  
  @override
  String get nonInstallmentLiabilities => '비할부 부채';
  
  // 클라우드 동기화 페이지
  @override
  String get cloudNotConnected => '클라우드 서비스에 연결되지 않음';
  
  @override
  String get connectCloud => '클라우드 서비스 연결';
  
  @override
  String get syncToCloud => '클라우드에 동기화';
  
  @override
  String get syncFromCloud => '클라우드에서 동기화';
  
  @override
  String get syncComplete => '데이터 동기화 성공';
  
  @override
  String get syncFailed => '동기화 실패';
  
  @override
  String get lastSync => '마지막 동기화';
  
  @override
  String get never => '동기화 기록 없음';
  
  @override
  String get confirmSyncFromCloud => '클라우드에서 동기화';
  
  @override
  String get confirmSyncFromCloudMessage => '클라우드에서 동기화하면 로컬 데이터가 덮어쓰기됩니다. 계속하시겠습니까?';
  
  @override
  String get logout => '로그아웃';
  
  @override
  String get loginStatus => '로그인 상태 - ';
  
  @override
  String get syncOperations => '동기화 작업';
  
  @override
  String get defaultUsername => '사용자';
  
  @override
  String get errorMessage => '오류 메시지';
  
  @override
  String get syncSuccessful => '데이터가 클라우드에 성공적으로 동기화되었습니다';
  
  @override
  String get syncFromCloudSuccessful => '데이터가 클라우드에서 성공적으로 동기화되었습니다';
  
  @override
  String get logoutFailed => '로그아웃 실패';
  
  // 자산 편집 페이지
  @override
  String get editAsset => '자산 편집';
  
  @override
  String get addAsset => '자산 추가';
  
  @override
  String get accountName => '계정 이름';
  
  @override
  String get accountNameHint => '예: 신한은행 저축 계좌';
  
  @override
  String get accountBalance => '계좌 잔액';
  
  @override
  String get accountBalanceHint => '예: 10000';
  
  @override
  String get group => '그룹';
  
  @override
  String get groupHint => '그룹 선택 또는 생성';
  
  @override
  String get includeInAssetsCalc => '자산에 포함';
  
  @override
  String get includeInAssetsDesc => '이 계정을 총 자산 계산에 포함';
  
  @override
  String get remark => '비고 (선택사항)';
  
  @override
  String get remarkHint => '예: 급여 계좌';
  
  @override
  String get saveChanges => '변경사항 저장';
  
  @override
  String get addAssetButton => '자산 추가';
  
  @override
  String get deleteAsset => '삭제';
  
  @override
  String get pleaseEnterAccountName => '계정 이름을 입력하세요';
  
  @override
  String get pleaseEnterAccountBalance => '계좌 잔액을 입력하세요';
  
  @override
  String get pleaseEnterValidAmount => '유효한 금액을 입력하세요';
  
  // 삭제 확인 대화상자
  @override
  String get confirmDelete => '삭제 확인';
  
  @override
  String get confirmDeleteAssetMessage => '이 자산 계정을 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.';
  
  @override
  String get deleteConfirm => '삭제';
  
  @override
  String get savingAssetFailed => '자산 저장 실패';
  
  @override
  String get savingAssetError => '자산 저장 중 오류 발생';
  
  @override
  String get unableToSaveAsset => '자산 정보를 저장할 수 없습니다';
  
  // 부채 편집 페이지
  @override
  String get editLiability => '부채 편집';
  
  @override
  String get addLiability => '부채 추가';
  
  @override
  String get liabilityName => '부채 이름';
  
  @override
  String get liabilityNameHint => '예: 주택담보대출/자동차대출/신용카드';
  
  @override
  String get totalAmount => '총액';
  
  @override
  String get totalAmountHint => '예: 100000';
  
  @override
  String get remainingAmount => '잔여 금액';
  
  @override
  String get remainingAmountHint => '예: 100000 (기본값은 총액과 동일)';
  
  @override
  String get installment => '할부';
  
  @override
  String get installmentCount => '할부 횟수';
  
  @override
  String get installmentAmount => '할부 금액';
  
  @override
  String get nextPaymentDate => '다음 상환 날짜';
  
  @override
  String get selectDate => '날짜 선택';
  
  @override
  String get autoCalculate => '자동 계산';
  
  @override
  String get includeInLiabilitiesCalc => '부채에 포함';
  
  @override
  String get includeInLiabilitiesDesc => '이 부채를 총 부채 계산에 포함';
  
  @override
  String get pleaseEnterLiabilityName => '부채 이름을 입력하세요';
  
  @override
  String get pleaseEnterTotalAmount => '총액을 입력하세요';
  
  @override
  String get pleaseEnterRemainingAmount => '잔여 금액을 입력하세요';
  
  @override
  String get pleaseEnterInstallmentCount => '할부 횟수를 입력하세요';
  
  @override
  String get pleaseEnterInstallmentAmount => '할부 금액을 입력하세요';
  
  @override
  String get savingLiabilityFailed => '부채 저장 실패';
  
  @override
  String get savingLiabilityError => '부채 저장 중 오류 발생';
  
  @override
  String get unableToSaveLiability => '부채 정보를 저장할 수 없습니다';
  
  @override
  String get confirmDeleteLiabilityMessage => '이 부채를 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.';
  
  // 결제 계획 페이지
  @override
  String get paymentPlanTitle => '상환 계획';
  
  @override
  String get upcomingPayments => '예정된 결제';
  
  @override
  String get completedPayments => '완료된 결제';
  
  @override
  String get noUpcomingPayments => '예정된 결제가 없습니다';
  
  @override
  String get noCompletedPayments => '완료된 결제 기록이 없습니다';
  
  @override
  String get addPayment => '결제 추가';
  
  @override
  String get editPayment => '결제 편집';
  
  @override
  String get paymentAmount => '결제 금액';
  
  @override
  String get paymentDate => '결제 날짜';
  
  @override
  String get paymentStatus => '결제 상태';
  
  @override
  String get paid => '결제 완료';
  
  @override
  String get unpaid => '미결제';
  
  @override
  String get overdue => '연체';
  
  @override
  String get markAsPaid => '결제 완료로 표시';
  
  @override
  String get markAsUnpaid => '미결제로 표시';
  
  @override
  String get deletePayment => '결제 삭제';
  
  @override
  String get confirmDeletePaymentMessage => '이 결제 기록을 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.';
  
  @override
  String get paymentHistory => '결제 내역';
  
  @override
  String get paymentSchedule => '결제 일정';
  
  @override
  String get days => '일';
  
  @override
  String get confirmMarkAsPaid => '이 결제를 완료로 표시하시겠습니까?';
  
  @override
  String get securitySettings => '보안 설정';
  
  @override
  String get webNotificationUnsupported => '참고: 웹 플랫폼은 로컬 알림을 지원하지 않습니다';
  
  // 복리 계산기 페이지
  @override
  String get compoundInterestCalculator => '복리 계산기';
  
  @override
  String get calculateReturn => '수익 계산';
  
  @override
  String get calculatePrincipal => '원금 계산';
  
  @override
  String get principal => '원금';
  
  @override
  String get targetAmount => '목표 금액';
  
  @override
  String get annualInterestRate => '연이율 (%)';
  
  @override
  String get years => '기간 (년)';
  
  @override
  String get compoundFrequency => '연간 복리 횟수';
  
  @override
  String get compoundMethod => '복리 방식';
  
  @override
  String get yearlyAdditionalDeposit => '매년 추가 원금';
  
  @override
  String get regularDeposit => '정기 예금액 (원)';
  
  @override
  String get calculate => '계산';
  
  @override
  String get calculationResults => '계산 결과';
  
  @override
  String get futureValue => '최종 금액';
  
  @override
  String get totalDeposit => '총 예금액';
  
  @override
  String get totalInterest => '총 이자';
  
  @override
  String get yearlyBreakdown => '연간 내역';
  
  @override
  String get year => '년';
  
  @override
  String get value => '금액';
  
  @override
  String get deposit => '예금';
  
  @override
  String get interest => '이자';
  
  @override
  String get importAsAsset => '자산으로 가져오기';
  
  @override
  String get importedAsAsset => '자산으로 성공적으로 가져왔습니다';
  
  @override
  String get pleaseEnterPrincipal => '원금을 입력하세요';
  
  @override
  String get pleaseEnterInterestRate => '연이율을 입력하세요';
  
  @override
  String get pleaseEnterValidRate => '유효한 이율을 입력하세요';
  
  @override
  String get pleaseEnterYears => '기간을 입력하세요';
  
  @override
  String get pleaseEnterValidYears => '유효한 기간을 입력하세요';
  
  @override
  String get pleaseEnterCompoundFrequency => '복리 횟수를 입력하세요';
  
  @override
  String get pleaseEnterValidFrequency => '유효한 횟수를 입력하세요';
  
  @override
  String get investment => '투자';
  
  @override
  String get requiredPrincipal => '필요 원금';
  
  @override
  String get pleaseEnterTargetAmount => '목표 금액을 입력하세요';
  
  // 주택담보대출 계산기 페이지
  @override
  String get mortgageCalculator => '주택담보대출 계산기';
  
  @override
  String get loanAmount => '대출 금액 (원)';
  
  @override
  String get loanTerm => '대출 기간';
  
  @override
  String get loanTermYears => '년';
  
  @override
  String get equalPayment => '원리금균등상환';
  
  @override
  String get equalPrincipal => '원금균등상환';
  
  @override
  String get monthlyPayment => '월 상환액';
  
  @override
  String get firstMonthlyPayment => '첫 달 상환액';
  
  @override
  String get totalPayment => '총 상환액';
  
  @override
  String get mortgagePaymentSchedule => '상환 일정';
  
  @override
  String get month => '월';
  
  @override
  String get payment => '상환액';
  
  @override
  String get remainingPrincipal => '잔여 원금';
  
  @override
  String get importAsLiability => '부채로 가져오기';
  
  @override
  String get importedAsLiability => '할부 부채로 성공적으로 가져왔습니다';
  
  @override
  String get pleaseEnterLoanAmount => '대출 금액을 입력하세요';
  
  @override
  String get pleaseEnterLoanTerm => '대출 기간을 입력하세요';
  
  @override
  String get pleaseEnterValidTerm => '유효한 기간을 입력하세요';
  
  @override
  String get mortgage => '주택담보대출';
  
  // 자산 상세 페이지
  @override
  String get assetDetail => '자산 상세';
  
  @override
  String get assetNotFound => '자산 계정을 찾을 수 없습니다';
  
  @override
  String get accountInfo => '계정 정보';
  
  @override
  String get createdTime => '생성 시간';
  
  @override
  String get lastUpdated => '마지막 업데이트';
  
  @override
  String get updateBalance => '잔액 업데이트';
  
  @override
  String get newBalance => '새 잔액';
  
  @override
  String get displayStatus => '표시 상태';
  
  @override
  String get visible => '표시';
  
  @override
  String get hidden => '숨김';
  
  @override
  String get accountDeleted => '계정이 삭제되었습니다';
  
  @override
  String get deleteAccountFailed => '삭제 실패';
  
  // 부채 상세 페이지
  @override
  String get liabilityDetail => '부채 상세';
  
  @override
  String get liabilityNotFound => '부채 기록을 찾을 수 없습니다';
  
  @override
  String get liabilityInfo => '부채 정보';
  
  @override
  String get paymentProgress => '상환 진행';
  
  @override
  String get paidAmount => '상환액';
  
  @override
  String get paidCount => '{0}/{1} 회 상환 완료';
  
  @override
  String get swipeToMarkAsPaid => '탭하거나 왼쪽으로 스와이프하여 상환 완료로 표시';
  
  @override
  String get confirmPayment => '상환 확인';
  
  @override
  String get paymentNumber => '상환 회차';
  
  @override
  String get paymentAmountDetail => '상환 금액';
  
  @override
  String get paymentDateDetail => '상환 날짜';
  
  @override
  String get confirmMarkAsComplete => '이 회차를 상환 완료로 표시하시겠습니까?';
  
  @override
  String get markAsComplete => '상환 완료로 표시';
  
  @override
  String get type => '유형';
  
  @override
  String get installmentType => '할부';
  
  @override
  String get nonInstallmentType => '비할부';
  
  @override
  String get fixedPaymentDay => '고정 상환일';
  
  @override
  String get daysOverdue => '{0}일 연체';
  
  @override
  String get daysUntilDue => '{0}일 후 만기';
  
  @override
  String get statusPaid => '상환 완료';
  
  @override
  String get statusOverdue => '연체';
  
  @override
  String get statusUpcoming => '만기 예정';
  
  @override
  String get statusPending => '상환 대기';
  
  @override
  String get day => '일';
  
  // 차트 페이지
  @override
  String get paymentChart => '상환 차트';
  
  @override
  String get chartNotFound => '부채 기록을 찾을 수 없습니다';
  
  @override
  String get paymentChartFor => '{0}의 상환 차트';
  
  @override
  String get assetLiabilityOverview => '자산 및 부채 개요';
  
  @override
  String get assetDistribution => '자산 분포';
  
  @override
  String get liabilityDistribution => '부채 분포';
  
  @override
  String get netWorthTrend => '순자산 추이';
  
  @override
  String get noAssetRecords => '자산 기록 없음';
  
  @override
  String get noLiabilityRecords => '부채 기록 없음';
  
  @override
  String get assetDetails => '자산 상세';
  
  @override
  String get liabilityDetails => '부채 상세';
  
  @override
  String get monthlyPaymentTrend => '월별 상환 추이';
  
  @override
  String get totalLiabilityTrend => '총 부채 추이';
  
  // 클라우드 인증 페이지
  @override
  String get authorizeService => '인증';
  
  @override
  String get authorizationFailed => '인증 실패';
  
  @override
  String get preparingAuthorization => '인증 준비 중...';
  
  @override
  String get completeAuthorizationInBrowser => '팝업 브라우저에서 인증 프로세스를 완료하세요. 인증 후 앱으로 리디렉션됩니다.';
  
  @override
  String get authorizationCompleted => '인증을 완료했습니다';
  
  @override
  String get authorizationFailedRetry => '인증에 실패했습니다. 다시 시도하세요';
  
  @override
  String get processingAuthorizationFailed => '인증 콜백 처리 실패';
  
  @override
  String get startAuthorizationFailed => '인증 프로세스 시작 실패';
  
  // 클라우드 서비스 오류 메시지
  @override
  String get notLoggedIn => '로그인되지 않음';
  
  @override
  String get cannotOpenBrowser => '인증을 위한 브라우저를 열 수 없습니다';
  
  @override
  String get loadingCredentialsFailed => '인증 상태 로드 실패';
  
  @override
  String get syncToCloudFailed => '클라우드에 동기화 실패';
  
  @override
  String get cloudFetchNotImplemented => '클라우드에서 데이터 검색 기능이 아직 구현되지 않았습니다';
  
  @override
  String get cloudFetchFailed => '클라우드에서 데이터 가져오기 실패';
  
  @override
  String get iCloudUser => 'iCloud 사용자';
  
  @override
  String get userAppleId => '사용자의 Apple ID';

  @override
  String get hiddenAmountText => '******';

  @override
  String get hiddenItemsDefault => '개 숨김';

  @override
  String get includingHiddenDefault => '숨겨진 자산 포함';

  @override
  String get percentageSymbol => '%';
} 