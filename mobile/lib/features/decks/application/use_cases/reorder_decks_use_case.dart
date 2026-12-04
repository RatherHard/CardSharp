import '../../domain/deck_repository.dart';

/// 保存拖动后的卡片集顺序。
///
/// 与其它用例一样只是一层薄壳：真正的写库逻辑在仓储里，
/// 这里存在的意义是让状态层只依赖用例，换数据源时不用改状态层。
final class ReorderDecksUseCase {
  const ReorderDecksUseCase(this._repository);

  final DeckRepository _repository;

  Future<void> call(List<String> orderedIds) => _repository.saveDeckOrder(orderedIds);
}
