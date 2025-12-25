import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallet/states/asset_display_state.dart';
import 'package:wallet/states/asset_data_state.dart';

/// 资产显示设置的专用Notifier
/// 专注于处理显示相关的状态变更
class AssetDisplayNotifier extends Notifier<AssetDisplayState> {
  
  @override
  AssetDisplayState build() {
    // 可以从providers.dart中获取依赖
    // _logService = ref.watch(logServiceProvider);
    
    return AssetDisplayState.initial();
  }
  
  // 设置排序方式
  void setSortOrder(AssetSortOrder sortOrder) {
    state = state.copyWith(sortOrder: sortOrder);
  }
  
  // 切换排序方向（升序/降序）
  void toggleSortDirection() {
    final newSortOrder = state.sortOrder == AssetSortOrder.balanceAsc
        ? AssetSortOrder.balanceDesc
        : AssetSortOrder.balanceAsc;
    state = state.copyWith(sortOrder: newSortOrder);
  }
  
  // 切换是否显示隐藏资产
  void toggleShowHidden() {
    state = state.copyWith(showHidden: !state.showHidden);
  }
  
  // 切换是否隐藏资产金额
  void toggleHideAmounts() {
    state = state.copyWith(hideAmounts: !state.hideAmounts);
  }
} 