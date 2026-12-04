import 'folder_repository.dart';

/// 回收站里的一个文件夹：文件夹本身 + 删除时间。
///
/// 与卡片集的 `TrashedDeck` 同一个思路：回收站只多一个「什么时候删的」，
/// 其余信息仍是文件夹自己的。
class TrashedFolder {
  const TrashedFolder({required this.folder, required this.deletedAt});

  final FolderSummary folder;
  final DateTime deletedAt;
}
