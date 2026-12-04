import 'package:cardsharp/features/folders/domain/folder_repository.dart';
import 'package:cardsharp/features/folders/domain/trashed_folder.dart';

/// 内存版文件夹仓储，供界面测试用（真实现是 Drift 的 `LocalFolderRepository`）。
///
/// 只实现界面会用到的那几件事；`trashFolder` 记录被移回首页的卡片集 id，
/// 让「删除时记住归属」这条语义在测试里也能验。
class FakeFolderRepository implements FolderRepository {
  FakeFolderRepository([List<FolderSummary> seed = const <FolderSummary>[]])
    : _folders = List<FolderSummary>.of(seed);

  final List<FolderSummary> _folders;

  /// 置 true 后 `fetchFolders` 抛错，用来验「文件夹加载失败」这条支路。
  bool failFetch = false;

  /// 被软删除的文件夹 → 删除时记下的卡片集 id。
  final Map<String, List<String>> trashed = <String, List<String>>{};

  int _seq = 0;

  List<FolderSummary> get folders => List<FolderSummary>.unmodifiable(_folders);

  @override
  Future<List<FolderSummary>> fetchFolders() async {
    if (failFetch) {
      throw StateError('fetchFolders 失败（测试）');
    }
    final List<FolderSummary> sorted = List<FolderSummary>.of(_folders)
      ..sort((FolderSummary a, FolderSummary b) => a.sortOrder.compareTo(b.sortOrder));
    return sorted;
  }

  @override
  Future<FolderSummary> createFolder(String name) async {
    final FolderSummary created = FolderSummary(
      id: 'folder-test-${_seq++}',
      name: name.trim(),
      sortOrder: _folders.length,
    );
    _folders.add(created);
    return created;
  }

  /// 删除时「这个文件夹里有哪些卡片集」由调用方注入（假仓储看不到卡片集表）。
  ///
  /// 真实现（`LocalFolderRepository`）是自己在同一个事务里查的，不受分页影响。
  List<String> Function(String folderId)? decksInFolder;

  @override
  Future<void> trashFolder(String id) async {
    final int index = _folders.indexWhere((FolderSummary folder) => folder.id == id);
    final FolderSummary? removed = index < 0 ? null : _folders.removeAt(index);
    trashed[id] = List<String>.of(decksInFolder?.call(id) ?? const <String>[]);
    if (removed != null) {
      trashedFolders.add(TrashedFolder(folder: removed, deletedAt: DateTime.now()));
    }
  }

  @override
  Future<List<String>> restoreFolder(String id) async {
    trashedFolders.removeWhere((TrashedFolder item) => item.folder.id == id);
    return trashed.remove(id) ?? const <String>[];
  }

  @override
  Future<void> purgeFolder(String id) async {
    _folders.removeWhere((FolderSummary folder) => folder.id == id);
    trashedFolders.removeWhere((TrashedFolder item) => item.folder.id == id);
    trashed.remove(id);
  }

  @override
  Future<void> saveFolderOrder(List<String> orderedIds) async {
    final Map<String, FolderSummary> byId = <String, FolderSummary>{
      for (final FolderSummary folder in _folders) folder.id: folder,
    };
    final List<FolderSummary> next = <FolderSummary>[];
    for (final String id in orderedIds) {
      final FolderSummary? folder = byId.remove(id);
      if (folder != null) {
        next.add(folder);
      }
    }
    next.addAll(byId.values);
    _folders
      ..clear()
      ..addAll(<FolderSummary>[
        // 排序号跟着新顺序重写，fetchFolders 才排得出同样的结果。
        for (int index = 0; index < next.length; index++)
          FolderSummary(
            id: next[index].id,
            name: next[index].name,
            sortOrder: index,
            trashedDeckIds: next[index].trashedDeckIds,
          ),
      ]);
  }

  @override
  Future<List<TrashedFolder>> fetchTrashedFolders() async => trashedFolders;

  /// 回收站里的文件夹（真实现从库里查；测试里由 `trashFolder` 或手动塞入）。
  final List<TrashedFolder> trashedFolders = <TrashedFolder>[];
}
