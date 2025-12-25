import 'package:wallet/states/asset_data_state.dart';

/// 资产显示设置状态
/// 专注于UI显示相关的状态，如排序方式、是否显示隐藏资产等
class AssetDisplayState {
  final AssetSortOrder sortOrder;
  final bool showHidden;
  final bool hideAmounts;
  
  const AssetDisplayState({
    this.sortOrder = AssetSortOrder.balanceDesc,
    this.showHidden = false,
    this.hideAmounts = false,
  });
  
  // 创建初始状态
  AssetDisplayState.initial() : 
    sortOrder = AssetSortOrder.balanceDesc,
    showHidden = false,
    hideAmounts = false;
  
  // 创建状态的副本并更新指定字段
  AssetDisplayState copyWith({
    AssetSortOrder? sortOrder,
    bool? showHidden,
    bool? hideAmounts,
  }) {
    return AssetDisplayState(
      sortOrder: sortOrder ?? this.sortOrder,
      showHidden: showHidden ?? this.showHidden,
      hideAmounts: hideAmounts ?? this.hideAmounts,
    );
  }
} 