import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/widgets/formatted_amount_text.dart';

/// 通用的可折叠分组卡片组件
///
/// 用于显示资产或负债的分组，支持展开/折叠功能
class CollapsibleGroupCard extends StatefulWidget {
  /// 分组标题
  final String title;
  
  /// 分组图标
  final IconData icon;
  
  /// 分组颜色
  final Color color;
  
  /// 分组总金额
  final double totalAmount;
  
  /// 是否隐藏金额
  final bool hideAmounts;
  
  /// 项目数量
  final int itemCount;
  
  /// 本地化对象，用于国际化
  final AppLocalizations? l10n;
  
  /// 子组件列表，通常是该分组下的资产或负债项
  final List<Widget> children;
  
  /// 是否默认展开
  final bool initiallyExpanded;
  
  /// 是否显示项目数量
  final bool showItemCount;

  const CollapsibleGroupCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.totalAmount,
    required this.hideAmounts,
    required this.itemCount,
    required this.children,
    this.l10n,
    this.initiallyExpanded = true,
    this.showItemCount = true,
  });

  @override
  State<CollapsibleGroupCard> createState() => _CollapsibleGroupCardState();
}

class _CollapsibleGroupCardState extends State<CollapsibleGroupCard> with SingleTickerProviderStateMixin {
  late bool _isExpanded;
  late AnimationController _animationController;
  late Animation<double> _expansionAnimation;
  
  @override
  void initState() {
    super.initState();
    
    // 初始展开状态
    _isExpanded = widget.initiallyExpanded;
    
    // 初始化动画控制器
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    // 创建展开/折叠动画
    _expansionAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    
    // 设置初始动画状态
    if (_isExpanded) {
      _animationController.value = 1.0;
    }
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  // 切换展开/折叠状态
  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // 标题栏（可点击切换展开/折叠）
          InkWell(
            onTap: _toggleExpanded,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // 图标
                  Icon(
                    widget.icon,
                    color: widget.color,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  // 标题
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  
                  // 展开/折叠图标
                  const Spacer(),
                  RotationTransition(
                    turns: Tween(begin: 0.0, end: 0.5).animate(_animationController),
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // 统计信息
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: InkWell(
              onTap: _toggleExpanded,
              child: Row(
                children: [
                  // 总金额
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 使用通用的金额格式化组件
                      FormattedAmountText(
                        amount: widget.totalAmount,
                        hideAmounts: widget.hideAmounts,
                        isNegative: true,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      if (widget.showItemCount) ...[
                        Text(
                          '${widget.itemCount} ${widget.itemCount > 1 ? (widget.l10n?.items ?? "items") : (widget.l10n?.item ?? "item")}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // 分割线
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.grey.shade200,
            indent: 20,
            endIndent: 20,
          ),
          
          // 内容列表（可折叠）
          SizeTransition(
            sizeFactor: _expansionAnimation,
            child: Column(
              children: widget.children.map((child) {
                // 为每个子项添加错误边界处理
                return Builder(
                  builder: (context) {
                    try {
                      return child;
                    } catch (e) {
                      // 如果子项渲染失败，显示错误提示
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text('渲染错误: $e', style: TextStyle(color: Colors.red)),
                      );
                    }
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
} 