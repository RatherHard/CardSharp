import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// 文件夹图标颜色：由文件夹 id 派生一个固定色相（`decisions-folders.md` F5
/// 「随机纯色」）。
///
/// 为什么不写死一张调色板：`DESIGN.md:9` 要求除品牌 seed 外不出现硬编码颜色。
/// 按 id 算色相能得到「看起来随机、但同一个文件夹每次都一样（重启也不变）」的
/// 效果，同时颜色仍然是从色相现算出来的，不是写死的字面量。
Color folderTint(String folderId) => _folderHue(folderId, saturation: 0.55, lightness: 0.58);

/// 同一色相但更深一档：叠在后面的那个文件夹用它，做出深浅两层。
Color folderTintDeep(String folderId) => _folderHue(folderId, saturation: 0.45, lightness: 0.40);

Color _folderHue(String folderId, {required double saturation, required double lightness}) {
  int hash = 0;
  for (final int unit in folderId.codeUnits) {
    // 取正数：右移清掉符号位，后续取模才不会出现负色相。
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  final double hue = (hash % 360).toDouble();
  return HSLColor.fromAHSL(1, hue, saturation, lightness).toColor();
}

/// 文件夹图标：同色系深浅两层叠放，按给定区域居中摆放。
///
/// **全项目只有这一处画文件夹图标**：首页瓦片、拖动时手指上的方块、
/// 搜索结果、回收站里的文件夹行都用它，保证「图标」永远是同一份画法。
/// 尺寸按可用区域的最短边算，所以无论塞进方形还是竖长方形，图标比例都一致。
class FolderStackIcon extends StatelessWidget {
  const FolderStackIcon({required this.folderId, super.key});

  final String folderId;

  @override
  Widget build(BuildContext context) {
    final Color front = folderTint(folderId);
    final Color back = folderTintDeep(folderId);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double side = math.min(constraints.maxWidth, constraints.maxHeight);
        // 后面那个大一点、偏左上；前面那个小一点、偏右下，露出层次。
        final double bigSize = side * 0.94;
        final double smallSize = side * 0.58;
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              left: (constraints.maxWidth - bigSize) / 2 - side * 0.04,
              top: (constraints.maxHeight - bigSize) / 2 - side * 0.08,
              child: Icon(Icons.folder_rounded, size: bigSize, color: back),
            ),
            Positioned(
              left: (constraints.maxWidth - smallSize) / 2 + side * 0.16,
              top: (constraints.maxHeight - smallSize) / 2 + side * 0.12,
              child: Icon(Icons.folder_rounded, size: smallSize, color: front),
            ),
          ],
        );
      },
    );
  }
}

/// 书架里的一格文件夹：**只画一个大文件夹图标**（没有背景方块），
/// 用同色系深浅两层叠放做出层次（2026-12-04 维护者选定）。
class FolderTile extends StatelessWidget {
  const FolderTile({
    required this.folderId,
    required this.name,
    required this.onTap,
    this.onLongPress,
    super.key,
  });

  final String folderId;
  final String name;
  final VoidCallback onTap;

  /// 长按进入编辑态（与卡片集同一入口，`decisions-folders.md` F8/F11）。
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    // 卡片集瓦片在名字下面还有一行卡片数，文件夹瓦片没有。这里留出等高的空白，
    // 让两类瓦片的图标上下沿对齐。
    // 不写死字号：行高完全按主题里的 bodySmall 现算（主题缺省时留 0，不影响对齐逻辑）。
    final TextStyle? line = theme.textTheme.bodySmall;
    final double secondLineHeight = (line?.fontSize ?? 0) * (line?.height ?? 1);

    return InkWell(
      key: ValueKey<String>('folder_tile_$folderId'),
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            // 图标画法统一在 `FolderStackIcon`：瓦片、拖动提示、搜索结果共用同一份。
            child: FolderStackIcon(folderId: folderId),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          SizedBox(height: secondLineHeight),
        ],
      ),
    );
  }
}
