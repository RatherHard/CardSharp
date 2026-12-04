import '../../domain/deck_repository.dart';

/// 把卡片集移进某个文件夹；[folderId] 为 null 表示移回首页（未分类）。
final class MoveDeckToFolderUseCase {
  const MoveDeckToFolderUseCase(this._repository);

  final DeckRepository _repository;

  Future<void> call(String deckId, String? folderId) =>
      _repository.moveDeckToFolder(deckId, folderId);
}
