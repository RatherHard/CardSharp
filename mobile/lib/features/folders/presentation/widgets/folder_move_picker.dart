import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../domain/folder_repository.dart';
import 'folder_tile.dart';

/// 「移到哪里」的目标：首页（未分类）或某个文件夹。
class MoveTarget {
  const MoveTarget.home() : folderId = null;
  const MoveTarget.folder(String this.folderId);

  /// null = 首页（未分类）。
  final String? folderId;

  bool get isHome => folderId == null;
}

/// 把卡片集拖到「移动」投放区后弹的选择框。
///
/// 内容两段：先是首页（未分类），再是其他文件夹（不含[excludeFolderId]自己）。
/// 排布沿用搜索结果的「一行一项」：图标 + 名字，点一行就移过去。
Future<MoveTarget?> pickMoveTarget(
  BuildContext context, {
  required List<FolderSummary> folders,
  String? excludeFolderId,
}) {
  return showModalBottomSheet<MoveTarget>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext context) {
      final ThemeData theme = Theme.of(context);
      final List<FolderSummary> others = <FolderSummary>[
        for (final FolderSummary folder in folders)
          if (folder.id != excludeFolderId) folder,
      ];
      return SafeArea(
        child: ListView(
          key: const ValueKey<String>('move_target_list'),
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 8),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
              child: Text(AppStrings.folderMovePickerTitle, style: theme.textTheme.titleMedium),
            ),
            ListTile(
              key: const ValueKey<String>('move_target_home'),
              leading: Icon(Icons.home_outlined, color: theme.colorScheme.onSurfaceVariant),
              title: const Text(AppStrings.folderMoveTargetHome),
              onTap: () => Navigator.of(context).pop(const MoveTarget.home()),
            ),
            for (final FolderSummary folder in others)
              ListTile(
                key: ValueKey<String>('move_target_${folder.id}'),
                leading: Icon(Icons.folder_rounded, color: folderTint(folder.id)),
                title: Text(folder.name),
                onTap: () => Navigator.of(context).pop(MoveTarget.folder(folder.id)),
              ),
          ],
        ),
      );
    },
  );
}
