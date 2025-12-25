import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/states/liability_display_state.dart';

/// 负债显示设置的专用Notifier
/// 专注于处理显示相关的状态变更
class LiabilityDisplayNotifier extends Notifier<LiabilityDisplayState> {
  
  @override
  LiabilityDisplayState build() {
    // 可以从providers.dart中获取依赖
    // _logService = ref.watch(logServiceProvider);
    
    return LiabilityDisplayState.initial();
  }
  
  // 设置排序方式
  void setSortOrder(LiabilitySortOrder sortOrder) {
    state = state.copyWith(sortOrder: sortOrder);
  }
  
  // 切换排序方向（升序/降序）
  void toggleSortDirection() {
    final newSortOrder = state.sortOrder == LiabilitySortOrder.balanceAsc
        ? LiabilitySortOrder.balanceDesc
        : LiabilitySortOrder.balanceAsc;
    state = state.copyWith(sortOrder: newSortOrder);
  }
  
  // 切换是否隐藏资产金额
  void toggleHideAmounts() {
    state = state.copyWith(hideAmounts: !state.hideAmounts);
  }
} 