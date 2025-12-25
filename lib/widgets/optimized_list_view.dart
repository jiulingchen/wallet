import 'package:flutter/material.dart';

/// 优化的列表视图组件
///
/// 用于提高列表渲染性能，支持懒加载、项目复用、按需渲染等优化
class OptimizedListView<T> extends StatefulWidget {
  /// 列表数据项
  final List<T> items;
  
  /// 项目构建器
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  
  /// 分隔构建器
  final Widget Function(BuildContext context, int index)? separatorBuilder;
  
  /// 列表为空时显示的组件
  final Widget? emptyWidget;
  
  /// 是否需要滚动物理效果
  final ScrollPhysics? physics;
  
  /// 列表内边距
  final EdgeInsetsGeometry? padding;
  
  /// 列表收缩包裹内容
  final bool shrinkWrap;
  
  /// 滚动方向
  final Axis scrollDirection;
  
  /// 是否保持状态
  final bool keepAlive;
  
  /// 列表滚动控制器
  final ScrollController? controller;
  
  /// 预加载项目数量
  final double? cacheExtent;
  
  /// 是否显示滚动条
  final bool showScrollbar;
  
  /// 主轴间距
  final double? mainAxisSpacing;
  
  /// 交叉轴间距
  final double? crossAxisSpacing;
  
  /// 项目最小高度（用于SliverChildBuilderDelegate的估计高度）
  final double? itemExtent;
  
  /// 滚动结束回调
  final void Function()? onScrollEnd;
  
  /// 创建优化的列表视图
  const OptimizedListView({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.separatorBuilder,
    this.emptyWidget,
    this.physics,
    this.padding,
    this.shrinkWrap = false,
    this.scrollDirection = Axis.vertical,
    this.keepAlive = false,
    this.controller,
    this.cacheExtent,
    this.showScrollbar = true,
    this.mainAxisSpacing,
    this.crossAxisSpacing,
    this.itemExtent,
    this.onScrollEnd,
  });

  @override
  State<OptimizedListView<T>> createState() => _OptimizedListViewState<T>();
}

class _OptimizedListViewState<T> extends State<OptimizedListView<T>> {
  ScrollController? _internalController;
  
  ScrollController get _effectiveController => widget.controller ?? _internalController!;
  
  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = ScrollController();
    }
    
    if (widget.onScrollEnd != null) {
      _effectiveController.addListener(_handleScrollEnd);
    }
  }
  
  @override
  void didUpdateWidget(OptimizedListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // 处理控制器变更
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.onScrollEnd != null) {
        oldWidget.controller?.removeListener(_handleScrollEnd);
      }
      
      if (widget.controller == null && _internalController == null) {
        _internalController = ScrollController();
      }
      
      if (widget.onScrollEnd != null) {
        _effectiveController.addListener(_handleScrollEnd);
      }
    }
    
    // 处理回调变更
    else if (oldWidget.onScrollEnd != widget.onScrollEnd) {
      if (oldWidget.onScrollEnd != null) {
        _effectiveController.removeListener(_handleScrollEnd);
      }
      
      if (widget.onScrollEnd != null) {
        _effectiveController.addListener(_handleScrollEnd);
      }
    }
  }
  
  void _handleScrollEnd() {
    if (_effectiveController.position.pixels == _effectiveController.position.maxScrollExtent) {
      widget.onScrollEnd?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    // 检查列表是否为空
    if (widget.items.isEmpty) {
      return widget.emptyWidget ?? const SizedBox();
    }

    // 基本列表构建
    Widget listView;
    
    if (widget.separatorBuilder != null) {
      // 带分隔符的列表
      listView = ListView.separated(
        physics: widget.physics,
        padding: widget.padding,
        shrinkWrap: widget.shrinkWrap,
        scrollDirection: widget.scrollDirection,
        controller: _effectiveController,
        cacheExtent: widget.cacheExtent,
        itemCount: widget.items.length,
        itemBuilder: (context, index) => widget.itemBuilder(context, widget.items[index], index),
        separatorBuilder: widget.separatorBuilder!,
      );
    } else if (widget.itemExtent != null) {
      // 固定高度的列表（性能更好）
      listView = ListView.builder(
        physics: widget.physics,
        padding: widget.padding,
        shrinkWrap: widget.shrinkWrap,
        scrollDirection: widget.scrollDirection,
        controller: _effectiveController,
        cacheExtent: widget.cacheExtent,
        itemCount: widget.items.length,
        itemExtent: widget.itemExtent,
        itemBuilder: (context, index) => widget.itemBuilder(context, widget.items[index], index),
      );
    } else {
      // 标准列表
      listView = ListView.builder(
        physics: widget.physics,
        padding: widget.padding,
        shrinkWrap: widget.shrinkWrap,
        scrollDirection: widget.scrollDirection,
        controller: _effectiveController,
        cacheExtent: widget.cacheExtent,
        itemCount: widget.items.length,
        itemBuilder: (context, index) => widget.itemBuilder(context, widget.items[index], index),
      );
    }
    
    // 应用保持状态（如果需要）
    if (widget.keepAlive) {
      listView = _KeepAliveWrapper(child: listView);
    }
    
    // 应用滚动条（如果需要）
    if (widget.showScrollbar) {
      listView = Scrollbar(
        controller: _effectiveController,
        child: listView,
      );
    }
    
    return listView;
  }
  
  @override
  void dispose() {
    if (widget.onScrollEnd != null) {
      _effectiveController.removeListener(_handleScrollEnd);
    }
    
    _internalController?.dispose();
    super.dispose();
  }
}

/// 保持状态包装器
///
/// 用于保持列表项的状态，防止滚动时重新构建
class _KeepAliveWrapper extends StatefulWidget {
  final Widget child;
  
  const _KeepAliveWrapper({required this.child});
  
  @override
  _KeepAliveWrapperState createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<_KeepAliveWrapper> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// 带有懒加载功能的优化列表
class LazyLoadListView<T> extends StatefulWidget {
  /// 列表数据项
  final List<T> items;
  
  /// 项目构建器
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  
  /// 分隔构建器
  final Widget Function(BuildContext context, int index)? separatorBuilder;
  
  /// 是否还有更多数据
  final bool hasMore;
  
  /// 加载更多回调
  final Future<void> Function() onLoadMore;
  
  /// 加载中组件
  final Widget? loadingWidget;
  
  /// 列表为空时显示的组件
  final Widget? emptyWidget;
  
  /// 是否需要滚动物理效果
  final ScrollPhysics? physics;
  
  /// 列表内边距
  final EdgeInsetsGeometry? padding;
  
  /// 列表收缩包裹内容
  final bool shrinkWrap;
  
  /// 创建带有懒加载功能的优化列表
  const LazyLoadListView({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.separatorBuilder,
    required this.hasMore,
    required this.onLoadMore,
    this.loadingWidget,
    this.emptyWidget,
    this.physics,
    this.padding,
    this.shrinkWrap = false,
  });

  @override
  State<LazyLoadListView<T>> createState() => _LazyLoadListViewState<T>();
}

class _LazyLoadListViewState<T> extends State<LazyLoadListView<T>> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      _loadMoreItems();
    }
  }

  Future<void> _loadMoreItems() async {
    if (!_isLoading && widget.hasMore) {
      setState(() {
        _isLoading = true;
      });
      
      await widget.onLoadMore();
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return OptimizedListView<T>(
      controller: _scrollController,
      items: widget.items,
      itemBuilder: widget.itemBuilder,
      separatorBuilder: widget.separatorBuilder,
      emptyWidget: widget.emptyWidget,
      physics: widget.physics,
      padding: widget.padding,
      shrinkWrap: widget.shrinkWrap,
    );
  }
  
  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }
}

/// 优化的网格视图组件
///
/// 使用缓存和懒加载机制优化网格性能
class OptimizedGridView<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollController? controller;
  final String? cacheKey;
  final bool keepAlive;
  final int preloadItemCount;
  final Widget? emptyWidget;
  final double? childAspectRatio;
  final bool showScrollbar;

  const OptimizedGridView({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.crossAxisCount = 2,
    this.mainAxisSpacing = 8.0,
    this.crossAxisSpacing = 8.0,
    this.physics,
    this.padding,
    this.shrinkWrap = false,
    this.controller,
    this.cacheKey,
    this.keepAlive = false,
    this.preloadItemCount = 10,
    this.emptyWidget,
    this.childAspectRatio,
    this.showScrollbar = true,
  });

  @override
  State<OptimizedGridView<T>> createState() => _OptimizedGridViewState<T>();
}

class _OptimizedGridViewState<T> extends State<OptimizedGridView<T>>
    with AutomaticKeepAliveClientMixin {
  ScrollController? _internalController;
  
  ScrollController get _effectiveController => widget.controller ?? _internalController!;
  
  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = ScrollController();
    }
  }
  
  @override
  void didUpdateWidget(OptimizedGridView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // 处理控制器变更
    if (oldWidget.controller != widget.controller) {
      if (widget.controller == null && _internalController == null) {
        _internalController = ScrollController();
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (widget.items.isEmpty) {
      return widget.emptyWidget ?? const SizedBox();
    }
    
    // 创建网格委托，提供固定的网格布局
    final gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: widget.crossAxisCount,
      mainAxisSpacing: widget.mainAxisSpacing,
      crossAxisSpacing: widget.crossAxisSpacing,
      childAspectRatio: widget.childAspectRatio ?? 1.0,
    );
    
    // 使用Key保持滚动位置
    final pageStorageKey = widget.cacheKey != null 
        ? PageStorageKey(widget.cacheKey!) 
        : null;

    // 构建GridView
    Widget gridView = GridView.builder(
      key: pageStorageKey,
      gridDelegate: gridDelegate,
      itemCount: widget.items.length,
      physics: widget.physics,
      padding: widget.padding,
      shrinkWrap: widget.shrinkWrap,
      controller: _effectiveController,
      itemBuilder: (context, index) {
        // 使用记忆化组件避免不必要的重建
        return _MemorizedGridItem(
          key: ValueKey('${widget.cacheKey ?? ''}_$index'),
          index: index,
          item: widget.items[index],
          builder: widget.itemBuilder,
        );
      },
    );
    
    // 应用滚动条（如果需要）
    if (widget.showScrollbar) {
      gridView = Scrollbar(
        controller: _effectiveController,
        child: gridView,
      );
    }
    
    return gridView;
  }

  @override
  bool get wantKeepAlive => widget.keepAlive;
  
  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }
}

/// 记忆化网格项
///
/// 使用记忆化技术避免网格项的重复构建
class _MemorizedGridItem<T> extends StatefulWidget {
  final int index;
  final T item;
  final Widget Function(BuildContext, T, int) builder;

  const _MemorizedGridItem({
    super.key,
    required this.index,
    required this.item,
    required this.builder,
  });

  @override
  State<_MemorizedGridItem<T>> createState() => _MemorizedGridItemState<T>();
}

class _MemorizedGridItemState<T> extends State<_MemorizedGridItem<T>> {
  late Widget _child;
  bool _built = false;

  @override
  void didUpdateWidget(_MemorizedGridItem<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 仅当项目或索引变化时重建
    if (oldWidget.item != widget.item || oldWidget.index != widget.index) {
      _built = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_built) {
      _child = widget.builder(context, widget.item, widget.index);
      _built = true;
    }
    return _child;
  }
} 