import '../../domain/folder_repository.dart';

// 文件夹的四个用例：都是一层薄壳。
//
// 存在的意义与 `decks/application/use_cases/*` 一致：状态层只依赖用例，
// 换数据源（本地库 → 后端）时状态层零改动。

final class FetchFoldersUseCase {
  const FetchFoldersUseCase(this._repository);

  final FolderRepository _repository;

  Future<List<FolderSummary>> call() => _repository.fetchFolders();
}

final class CreateFolderUseCase {
  const CreateFolderUseCase(this._repository);

  final FolderRepository _repository;

  /// 名字为空的校验由调用方（弹窗）先拦一次，这里只去空格。
  Future<FolderSummary> call(String name) => _repository.createFolder(name.trim());
}

final class TrashFolderUseCase {
  const TrashFolderUseCase(this._repository);

  final FolderRepository _repository;

  Future<void> call(String id) => _repository.trashFolder(id);
}

final class ReorderFoldersUseCase {
  const ReorderFoldersUseCase(this._repository);

  final FolderRepository _repository;

  Future<void> call(List<String> orderedIds) => _repository.saveFolderOrder(orderedIds);
}
