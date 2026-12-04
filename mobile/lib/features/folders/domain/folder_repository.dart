import 'trashed_folder.dart';

/// 文件夹数据源接口（`docs/03` §4.2 `folders` 表）。
///
/// 与卡片集/卡片同一套思路：页面只认接口，接后端时新增 `HttpFolderRepository`
/// 并在组合根替换即可。
abstract interface class FolderRepository {
  /// 列出未删除的文件夹，按 `sortOrder` 升序。
  Future<List<FolderSummary>> fetchFolders();

  /// 新建文件夹（同名允许，`decisions-folders.md` 未要求唯一）。
  Future<FolderSummary> createFolder(String name);

  /// 软删除文件夹：把原本属于它的卡片集移回首页（`folder_id` 置空），
  /// 同时记住这些卡片集 id，便于恢复时归还（F12/F13）。
  ///
  /// **卡片集清单由仓储自己查**，不由调用方传：列表是分页的，页面只拿得到
  /// 已加载的那一小段，传进来会让第 21 个以后的卡片集留在已删除的文件夹上。
  Future<void> trashFolder(String id);

  /// 从回收站恢复文件夹，返回需要归还归属的卡片集 id。
  Future<List<String>> restoreFolder(String id);

  /// 永久删除文件夹（物理删除那一行，不影响卡片集）。
  Future<void> purgeFolder(String id);

  /// 保存拖动后的文件夹先后顺序（第一个排最前）。
  Future<void> saveFolderOrder(List<String> orderedIds);

  /// 回收站里的文件夹，按删除时间倒序。
  Future<List<TrashedFolder>> fetchTrashedFolders();
}

/// 文件夹的轻量投影。
///
/// 单独放一个类而不是直接依赖 Drift 的行对象，domain 层不感知数据库。
class FolderSummary {
  const FolderSummary({
    required this.id,
    required this.name,
    this.sortOrder = 0,
    this.trashedDeckIds = const <String>[],
  });

  final String id;
  final String name;
  final int sortOrder;
  final List<String> trashedDeckIds;
}
