import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../community/presentation/my_community_page.dart';
import '../../../core/l10n/app_strings.dart';
import 'shelf_page.dart';

/// 卡片 Tab 内的横向页码：0 = 书架，1 = 我的社区。
///
/// 放在 provider 里是为了「从详情页返回时保持原来的页」以及「发布成功后
/// 页内提示可以跳回书架」这两类跨页面联动。
final NotifierProvider<ShelfPagerIndex, int> shelfPagerIndexProvider =
    NotifierProvider<ShelfPagerIndex, int>(ShelfPagerIndex.new);

/// 书架/我的社区的当前页码；用 Notifier 而不是已移除的 StateProvider。
class ShelfPagerIndex extends Notifier<int> {
  @override
  int build() => 0;

  /// 跳到指定页（0 = 书架，1 = 我的社区）。
  void moveTo(int index) {
    if (state != index) {
      state = index;
    }
  }
}

/// 卡片 Tab 的根：书架与「我的社区」左右两页（决策 D10/D11）。
///
/// 左滑进我的社区，右滑回书架；页面本身不切 Tab，底部导航保持不动。
class DecksHomeView extends ConsumerStatefulWidget {
  const DecksHomeView({super.key});

  @override
  ConsumerState<DecksHomeView> createState() => _DecksHomeViewState();
}

class _DecksHomeViewState extends ConsumerState<DecksHomeView> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: ref.read(shelfPagerIndexProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    ref.read(shelfPagerIndexProvider.notifier).moveTo(index);
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final int index = ref.watch(shelfPagerIndexProvider);
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Expanded(
          child: PageView(
            key: const ValueKey<String>('decks_home_pager'),
            controller: _controller,
            onPageChanged: (int value) => ref.read(shelfPagerIndexProvider.notifier).moveTo(value),
            children: <Widget>[
              _KeepAlivePage(
                child: ShelfPage(onOpenDrawer: () => Scaffold.of(context).openDrawer()),
              ),
              _KeepAlivePage(child: MyCommunityBody(onBackToShelf: () => _goTo(0))),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _PagerDot(
                key: const ValueKey<String>('decks_pager_shelf'),
                active: index == 0,
                onTap: () => _goTo(0),
              ),
              Text(
                index == 0
                    ? AppStringsCommunity.communityPagerShelf
                    : AppStringsCommunity.communityPagerMine,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              _PagerDot(
                key: const ValueKey<String>('decks_pager_mine'),
                active: index == 1,
                onTap: () => _goTo(1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PagerDot extends StatelessWidget {
  const _PagerDot({required this.active, required this.onTap, super.key});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: active ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? scheme.primary : scheme.outlineVariant,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

/// PageView 里的页默认会被回收；书架与我的社区都要保留滚动位置与加载状态。
class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
