import 'package:material_ui/material_ui.dart';

/// 书架网格：每行固定 3 个（人类已确认的排版）。
const int kShelfColumns = 3;

/// 瓦片宽高比。竖长一点，留出「封面 + 名字」两行的位置。
const double kShelfTileAspectRatio = 0.72;

/// 书架与文件夹页共用的瓦片网格。
///
/// 只负责排版：瓦片由调用方给（首页是「文件夹 + 未分类卡片集」混排，
/// 文件夹页只有卡片集），这样列数、间距、宽高比不会在两处各写一份而漂移。
class ShelfGridView extends StatelessWidget {
  const ShelfGridView({required this.tiles, this.overlay, super.key});

  final List<Widget> tiles;

  /// 叠在网格上方的元素（首页加载下一页时的进度条）；null 表示没有。
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: kShelfColumns,
            mainAxisSpacing: 16,
            crossAxisSpacing: 12,
            childAspectRatio: kShelfTileAspectRatio,
          ),
          itemCount: tiles.length,
          itemBuilder: (BuildContext context, int index) => tiles[index],
        ),
        if (overlay != null) Positioned(left: 0, right: 0, bottom: 0, child: overlay!),
      ],
    );
  }
}
