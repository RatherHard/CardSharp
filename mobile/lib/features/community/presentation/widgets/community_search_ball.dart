import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/l10n/app_strings.dart';

/// 社区页的搜索占位悬浮球（决策 D12：本期只做可拖动、位置记忆、点击提示）。
///
/// 位置用「可用区间内的比例」持久化（0~1），换成不同分辨率也不会跑出屏幕。
/// 拖动距离小于 [tapSlop] 视为点击，弹「即将上线」提示，避免手抖拖不动时没反馈。
class CommunitySearchBall extends StatefulWidget {
  const CommunitySearchBall({required this.bounds, required this.onTap, super.key});

  /// 父层可用区域（通常就是页面 Stack 的尺寸）。
  final Size bounds;
  final VoidCallback onTap;

  @override
  State<CommunitySearchBall> createState() => _CommunitySearchBallState();
}

class _CommunitySearchBallState extends State<CommunitySearchBall> {
  static const double _size = 56;
  static const double _tapSlop = 8;
  static const String _dxKey = 'community.ball.dx';
  static const String _dyKey = 'community.ball.dy';

  /// 默认停在右下角，但避开底部导航与内容。
  static const Offset _defaultRatio = Offset(0.9, 0.85);

  Offset _ratio = _defaultRatio;
  bool _dragging = false;
  Offset _dragDelta = Offset.zero;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final double? dx = prefs.getDouble(_dxKey);
      final double? dy = prefs.getDouble(_dyKey);
      if (!mounted) return;
      if (dx == null || dy == null) return;
      setState(() => _ratio = Offset(dx.clamp(0.0, 1.0), dy.clamp(0.0, 1.0)));
    } on Object {
      // 测试或平台不支持持久化时保持默认位置，不影响拖动与点击。
    }
  }

  Future<void> _save() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_dxKey, _ratio.dx);
      await prefs.setDouble(_dyKey, _ratio.dy);
    } on Object {
      // 存不上只是下次回到默认位置，不必打断交互。
    }
  }

  Offset get _maxOffset =>
      Offset(math.max(0, widget.bounds.width - _size), math.max(0, widget.bounds.height - _size));

  Offset get _baseOffset => Offset(
    (_ratio.dx * _maxOffset.dx).clamp(0.0, _maxOffset.dx),
    (_ratio.dy * _maxOffset.dy).clamp(0.0, _maxOffset.dy),
  );

  Offset _clampOffset(Offset offset) =>
      Offset(offset.dx.clamp(0.0, _maxOffset.dx), offset.dy.clamp(0.0, _maxOffset.dy));

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _dragging = true;
      _dragDelta = Offset.zero;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() => _dragDelta += details.delta);
  }

  void _onPanEnd(DragEndDetails details) {
    final Offset finalOffset = _clampOffset(_baseOffset + _dragDelta);
    setState(() {
      _dragging = false;
      _dragDelta = Offset.zero;
      _ratio = Offset(
        _maxOffset.dx == 0 ? 0 : finalOffset.dx / _maxOffset.dx,
        _maxOffset.dy == 0 ? 0 : finalOffset.dy / _maxOffset.dy,
      );
    });
    _save();
  }

  void _onTap() {
    if (_dragDelta.distance >= _tapSlop) return;
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Offset position = _dragging ? _clampOffset(_baseOffset + _dragDelta) : _baseOffset;
    return Stack(
      children: <Widget>[
        Positioned(
          left: position.dx,
          top: position.dy,
          child: GestureDetector(
            key: const ValueKey<String>('community_search_ball'),
            onTap: _onTap,
            onPanStart: _onPanStart,
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            child: Material(
              color: theme.colorScheme.primaryContainer,
              elevation: 3,
              shape: const CircleBorder(),
              child: SizedBox(
                width: _size,
                height: _size,
                child: Icon(
                  Icons.search,
                  color: theme.colorScheme.onPrimaryContainer,
                  semanticLabel: AppStringsCommunity.communitySearchComingSoon,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
