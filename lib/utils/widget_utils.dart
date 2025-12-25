import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// 小部件优化工具类
class WidgetUtils {
  /// 私有构造函数，防止实例化
  WidgetUtils._();

  /// 延迟构建小部件
  /// 
  /// 在帧结束时构建小部件，避免在同一帧内构建过多小部件
  static Widget deferredBuild(BuildContext context, Widget Function() builder) {
    return _DeferredBuildWidget(builder: builder);
  }

  /// 条件构建小部件
  /// 
  /// 根据条件决定是否构建小部件，避免不必要的构建
  static Widget conditionalBuild(bool condition, Widget Function() builder, {Widget? fallback}) {
    return condition ? builder() : (fallback ?? const SizedBox());
  }

  /// 检查小部件是否可见
  /// 
  /// 使用RenderObject的paintBounds和localToGlobal方法检查小部件是否在视口内
  static bool isWidgetVisible(BuildContext context) {
    final RenderObject? renderObject = context.findRenderObject();
    if (renderObject == null || !renderObject.attached) {
      return false;
    }

    final RenderAbstractViewport? viewport = RenderAbstractViewport.of(renderObject);
    if (viewport == null) {
      return true;
    }

    final RenderBox box = renderObject as RenderBox;
    final Rect rect = Rect.fromPoints(
      box.localToGlobal(Offset.zero, ancestor: viewport),
      box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: viewport),
    );

    final Rect viewportRect = Rect.fromLTWH(0, 0, viewport.paintBounds.width, viewport.paintBounds.height);
    return rect.overlaps(viewportRect);
  }
}

/// 延迟构建小部件
class _DeferredBuildWidget extends StatefulWidget {
  final Widget Function() builder;

  const _DeferredBuildWidget({required this.builder});

  @override
  State<_DeferredBuildWidget> createState() => _DeferredBuildWidgetState();
}

class _DeferredBuildWidgetState extends State<_DeferredBuildWidget> {
  Widget? _child;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _child = widget.builder();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _child ?? const SizedBox();
  }
} 