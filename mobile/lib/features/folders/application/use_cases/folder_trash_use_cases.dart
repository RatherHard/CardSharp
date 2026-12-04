import '../../domain/folder_repository.dart';
import '../../domain/trashed_folder.dart';

/// 回收站里的文件夹列表（按删除时间倒序）。
final class FetchTrashedFoldersUseCase {
  const FetchTrashedFoldersUseCase(this._repository);

  final FolderRepository _repository;

  Future<List<TrashedFolder>> call() => _repository.fetchTrashedFolders();
}

/// 从回收站恢复文件夹，返回要归还归属的卡片集 id。
final class RestoreFolderUseCase {
  const RestoreFolderUseCase(this._repository);

  final FolderRepository _repository;

  Future<List<String>> call(String id) => _repository.restoreFolder(id);
}

/// 永久删除文件夹（卡片集保持未分类，不跟着删）。
final class PurgeFolderUseCase {
  const PurgeFolderUseCase(this._repository);

  final FolderRepository _repository;

  Future<void> call(String id) => _repository.purgeFolder(id);
}
