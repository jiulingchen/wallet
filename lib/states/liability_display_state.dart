/// 负债排序方式枚举
enum LiabilitySortOrder {
  balanceAsc,  // 按余额升序
  balanceDesc, // 按余额降序
}

/// 负债显示设置状态
/// 专注于UI显示相关的状态，如排序方式、是否隐藏金额等
class LiabilityDisplayState {
  final LiabilitySortOrder sortOrder;
  final bool hideAmounts;
  
  const LiabilityDisplayState({
    this.sortOrder = LiabilitySortOrder.balanceDesc,
    this.hideAmounts = false,
  });
  
  // 创建初始状态
  LiabilityDisplayState.initial() : 
    sortOrder = LiabilitySortOrder.balanceDesc,
    hideAmounts = false;
  
  // 创建状态的副本并更新指定字段
  LiabilityDisplayState copyWith({
    LiabilitySortOrder? sortOrder,
    bool? hideAmounts,
  }) {
    return LiabilityDisplayState(
      sortOrder: sortOrder ?? this.sortOrder,
      hideAmounts: hideAmounts ?? this.hideAmounts,
    );
  }
} 