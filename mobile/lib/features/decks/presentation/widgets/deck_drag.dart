import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../folders/presentation/widgets/folder_tile.dart';
import '../../domain/deck.dart';
import 'deck_cover.dart';
import 'demo_deck_covers.dart';

/// 拖动的是什么：卡片集还是文件夹。
///
/// 垃圾桶两种都收（卡片集进回收站、文件夹进回收站）；换位与「移进文件夹」
/// 只收对应种类，所以拖动数据必须带上种类，不能只传一个 id。
enum ShelfItemKind { deck, folder }

/// 一次拖动携带的数据。
///
/// [ids] 可能是一批：编辑态里选中多个卡片集后拖任意一个，拖的就是整批
/// （批量拖进文件夹 / 批量删除 / 整批挪位置都靠它）。
@immutable
class ShelfDragItem {
  const ShelfDragItem({required this.ids, required this.kind});

  /// 单个卡片集 / 文件夹。
  ShelfDragItem.one({required String id, required this.kind}) : ids = <String>[id];

  final List<String> ids;
  final ShelfItemKind kind;

  bool get isFolder => kind == ShelfItemKind.folder;

  /// 拖的是第一个（提示文案与单个场景用）。
  String get id => ids.first;

  /// 这一批有几个。
  int get count => ids.length;
}

/// 长按多久才算「拿起来了」。
///
/// 非编辑态：长按 0.35 秒拿起，松手没动就停在编辑态。
const Duration kShelfDragDelay = Duration(milliseconds: 350);

/// 拖动时跟着手指走的「一摞封面」：把被拖的卡片集封面错开叠起来。
///
/// 单选时就是一张封面；多选时按顺序叠 3 张，右下角标出总张数。
/// 入场有明显放大 + 倾斜，落回时复原。
class DeckStackDragFeedback extends StatelessWidget {
  const DeckStackDragFeedback({required this.decks, super.key});

  /// 这一批卡片集（顺序与界面上的先后一致）。
  final List<Deck> decks;

  static const double _side = 92;
  static const double _step = 10;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Deck> shown = decks.take(3).toList();
    final double extent = _side + _step * (shown.length - 1).clamp(0, 2);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.55, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? child) => Transform.rotate(
        angle: (1 - value) * -0.18,
        alignment: Alignment.bottomCenter,
        child: Transform.scale(
          scale: (0.75 + value * 0.3 + value * 0.02).clamp(0.0, 1.4),
          child: child,
        ),
      ),
      child: SizedBox(
        width: extent + 12,
        height: extent + 30,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            for (int i = 0; i < shown.length; i++)
              Positioned(
                left: i * _step,
                top: i * _step,
                width: _side,
                height: _side,
                child: DeckCover(
                  tint: deckTint(shown[i].color),
                  coverAsset: demoCoverFor(shown[i].title),
                ),
              ),
            if (decks.length > 1)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  key: const ValueKey<String>('deck_drag_count'),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    AppStrings.shelfDragCount(decks.length),
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onPrimary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 可以被拖走的格子（卡片集 / 文件夹都用它）。
///
/// 用「长按后拖动」：非编辑态长按一个格子就能直接把它拖走（同时进编辑态），
/// 不用先长按再按住拖第二次。松手没移动时 `onDragStarted` 已经把编辑态打开了，
/// 所以「只长按不拖」仍然是进编辑态。
class DraggableShelfTile extends StatelessWidget {
  const DraggableShelfTile({
    required this.item,
    required this.feedback,
    required this.child,
    this.longPress = true,
    this.onDragStarted,
    this.onDragEnded,
    super.key,
  });

  final ShelfDragItem item;
  final Widget feedback;
  final Widget child;

  /// 是否要「长按才拿起」。
  ///
  /// 非编辑态用 true（长按 0.35 秒拿起，同时进编辑态）；编辑态用 false
  /// （按下即可拖，轻点仍然算点击）——两者是不同的手势识别器，切换只发生在
  /// 一次拖动结束之后，不会把正在进行的拖动打断。
  final bool longPress;

  /// 拖动开始时的回调（页面记下「正在拖哪些」）。
  final VoidCallback? onDragStarted;

  /// 拖动结束（放下或被取消）时的回调：页面据此清掉「正在拖」的标记。
  final VoidCallback? onDragEnded;

  @override
  Widget build(BuildContext context) {
    // 原位置保持原样：被带走的格子统一由页面加那层黑色遮罩
    // （`_draggingIds` 里包含正在被拖的这一格），这样「手指下这一格」和
    // 「同一批的其它格子」暗度完全一致。这里不要再叠透明淡出，否则会一深一浅。
    if (longPress) {
      return LongPressDraggable<ShelfDragItem>(
        data: item,
        delay: kShelfDragDelay,
        feedback: feedback,
        onDragStarted: onDragStarted,
        onDragEnd: (DraggableDetails details) => onDragEnded?.call(),
        onDraggableCanceled: (Velocity velocity, Offset offset) => onDragEnded?.call(),
        childWhenDragging: child,
        child: child,
      );
    }
    return Draggable<ShelfDragItem>(
      data: item,
      feedback: feedback,
      onDragStarted: onDragStarted,
      onDragEnd: (DraggableDetails details) => onDragEnded?.call(),
      onDraggableCanceled: (Velocity velocity, Offset offset) => onDragEnded?.call(),
      childWhenDragging: child,
      child: child,
    );
  }
}

/// 拖动文件夹时手指上的方块：与卡片集封面同尺寸、同出场动画，
/// 方块里放的是**首页瓦片同一个图标**（FolderStackIcon），不是另画的样式。
class FolderDragFeedback extends StatelessWidget {
  const FolderDragFeedback({required this.folderId, this.size = 92, super.key});

  final String folderId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.55, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? child) => Transform.rotate(
        angle: (1 - value) * -0.18,
        alignment: Alignment.bottomCenter,
        child: Transform.scale(scale: (0.75 + value * 0.3).clamp(0.0, 1.4), child: child),
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          // 图标用首页瓦片同一份画法（`FolderStackIcon`），只是外面套了方块。
          child: SizedBox(
            width: size * 0.86,
            height: size * 0.86,
            child: FolderStackIcon(folderId: folderId),
          ),
        ),
      ),
    );
  }
}

/// 一个投放点：拖上来的东西符合 [accept] 就在松手时交给 [onDrop]。///
/// 拖到别的格子上 = 换位；拖到文件夹格子上 = 移进那个文件夹；拖到垃圾桶 = 删掉。
/// 三处共用这个组件，差别只在 [accept] 与 [onDrop]。
class ShelfDropTarget extends StatefulWidget {
  const ShelfDropTarget({
    required this.accept,
    required this.onDrop,
    required this.child,
    super.key,
  });

  final bool Function(ShelfDragItem item) accept;
  final ValueChanged<ShelfDragItem> onDrop;
  final Widget child;

  @override
  State<ShelfDropTarget> createState() => _ShelfDropTargetState();
}

class _ShelfDropTargetState extends State<ShelfDropTarget> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() => _hovered = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DragTarget<ShelfDragItem>(
      onWillAcceptWithDetails: (DragTargetDetails<ShelfDragItem> details) {
        final bool ok = widget.accept(details.data);
        _setHovered(ok);
        return ok;
      },
      onLeave: (ShelfDragItem? data) => _setHovered(false),
      onAcceptWithDetails: (DragTargetDetails<ShelfDragItem> details) {
        _setHovered(false);
        widget.onDrop(details.data);
      },
      builder: (BuildContext context, List<ShelfDragItem?> candidates, List<dynamic> rejected) {
        return AnimatedScale(
          // 被拖过时整格轻轻放大，比只描边更容易察觉。
          scale: _hovered ? 1.04 : 1,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              // 被拖过时：淡底色 + 描边，比只有描边更容易看清落点。
              color: _hovered ? scheme.primary.withValues(alpha: 0.10) : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _hovered ? scheme.primary : Colors.transparent, width: 2),
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}

/// 编辑态里的整块投放区（垃圾桶、移回首页）：拖到上面松手就执行动作。
class DragActionZone extends StatefulWidget {
  const DragActionZone({
    required this.icon,
    required this.label,
    required this.onAccept,
    this.danger = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final ValueChanged<ShelfDragItem> onAccept;

  /// 删除这类不可逆感更强的动作用红色系；移回首页用中性色。
  final bool danger;

  @override
  State<DragActionZone> createState() => _DragActionZoneState();
}

class _DragActionZoneState extends State<DragActionZone> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() => _hovered = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color background = widget.danger
        ? Color.alphaBlend(
            scheme.error.withValues(alpha: _hovered ? 0.32 : 0.16),
            scheme.surfaceContainerHighest,
          )
        : scheme.surfaceContainerHighest;
    final Color foreground = widget.danger ? scheme.error : scheme.onSurfaceVariant;

    return DragTarget<ShelfDragItem>(
      onWillAcceptWithDetails: (DragTargetDetails<ShelfDragItem> details) {
        _setHovered(true);
        return true;
      },
      onLeave: (ShelfDragItem? data) => _setHovered(false),
      onAcceptWithDetails: (DragTargetDetails<ShelfDragItem> details) {
        _setHovered(false);
        widget.onAccept(details.data);
      },
      builder: (BuildContext context, List<ShelfDragItem?> candidates, List<dynamic> rejected) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          height: 56,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _hovered ? foreground : Colors.transparent, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(widget.icon, size: 20, color: foreground),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
