import 'package:material_ui/material_ui.dart';

import '../../domain/deck.dart';
import 'deck_cover.dart';
import 'deck_drag.dart';

/// 首页与文件夹页共用的「卡片集格子」。
///
/// 两页原来各写了一份完全相同的包装逻辑：算「这次拖哪些」、拖起来手指上的封面堆、
/// 选中角标、被带走格子的压黑遮罩、以及「编辑态点一下是选中、否则打开详情」。
/// 规则只保留在这里，两页只提供数据与回调，免得改一处漏一处。
class ShelfDeckTile extends StatelessWidget {
  const ShelfDeckTile({
    required this.deck,
    required this.index,
    required this.visible,
    required this.selectedIds,
    required this.draggingIds,
    required this.editing,
    required this.onOpen,
    required this.onSelect,
    required this.onDragStarted,
    required this.onDragEnded,
    required this.onReorder,
    super.key,
  });

  final Deck deck;

  /// 在本页可见列表里的位置，换位时作为落点。
  final int index;

  /// 本页当前可见的卡片集（算「整批拖」时要用它排序与筛选）。
  final List<Deck> visible;

  /// 编辑态里被选中的卡片集 id。
  final Set<String> selectedIds;

  /// 正在被拖的 id（页面记的，松手后清空）。
  final Set<String> draggingIds;

  final bool editing;

  /// 非编辑态点格子：打开详情。
  final VoidCallback onOpen;

  /// 编辑态点格子：选中 / 取消选中。
  final VoidCallback onSelect;

  final ValueChanged<List<String>> onDragStarted;
  final VoidCallback onDragEnded;

  /// 放到别的格子上：把这批 id 挪到目标位置。
  final void Function(List<String> ids, int targetIndex, List<Deck> visible) onReorder;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool selected = selectedIds.contains(deck.id);
    final Widget tile = DeckTile(
      deckId: deck.id,
      title: deck.title,
      cardCount: deck.cardCount,
      color: deck.color,
      // 编辑态里点格子 = 选中/取消选中，不打开详情（免得拖到一半手滑跳走）。
      onTap: editing ? onSelect : onOpen,
    );
    // 拖被选中的那一张 = 拖整批；拖没被选中的只拖它自己。
    final List<String> dragIds = selected && selectedIds.isNotEmpty
        ? <String>[
            for (final Deck item in visible)
              if (selectedIds.contains(item.id)) item.id,
          ]
        : <String>[deck.id];
    final List<Deck> dragDecks = <Deck>[
      for (final String id in dragIds)
        for (final Deck item in visible)
          if (item.id == id) item,
    ];
    return ShelfDropTarget(
      accept: (ShelfDragItem item) => (editing || draggingIds.isNotEmpty) && !item.isFolder,
      onDrop: (ShelfDragItem item) => onReorder(item.ids, index, visible),
      child: DraggableShelfTile(
        item: ShelfDragItem(ids: dragIds, kind: ShelfItemKind.deck),
        // 拖起来时手指上是一摞封面（多选就是选中的那几张叠在一起）。
        feedback: DeckStackDragFeedback(decks: dragDecks),
        longPress: !editing,
        onDragStarted: () => onDragStarted(dragIds),
        onDragEnded: onDragEnded,
        child: Stack(
          children: <Widget>[
            tile,
            if (selected)
              Positioned(
                top: 4,
                left: 4,
                child: Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 20),
              ),
            if (draggingIds.contains(deck.id))
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    key: const ValueKey<String>('deck_drag_mask'),
                    decoration: BoxDecoration(
                      // 被带走的格子压黑，一眼看出「这一批正在被搬」。
                      color: theme.colorScheme.scrim.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
