import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/state/data_revision.dart';
import '../domain/folder_repository.dart';
import 'use_cases/folder_use_cases.dart';

// ---------------------------------------------------------------- 用例注入点
//
// 与 `decks_controller.dart` 一致：状态层只依赖用例，不直接读仓储端口
// （`AGENTS.md`「控制器只经 UseCase 取数」）。
final fetchFoldersUseCaseProvider = Provider<FetchFoldersUseCase>(
  (Ref ref) => FetchFoldersUseCase(ref.watch(folderRepositoryProvider)),
);
final createFolderUseCaseProvider = Provider<CreateFolderUseCase>(
  (Ref ref) => CreateFolderUseCase(ref.watch(folderRepositoryProvider)),
);
final trashFolderUseCaseProvider = Provider<TrashFolderUseCase>(
  (Ref ref) => TrashFolderUseCase(ref.watch(folderRepositoryProvider)),
);
final reorderFoldersUseCaseProvider = Provider<ReorderFoldersUseCase>(
  (Ref ref) => ReorderFoldersUseCase(ref.watch(folderRepositoryProvider)),
);

/// 首页文件夹列表。新建/删除后 invalidate 即可刷新。
///
/// 端口本身（`folderRepositoryProvider`）声明在 `core/di/repository_providers.dart`，
/// 与其他仓储一致：页面与状态层只依赖接口，实现由组合根注入。
final folderListProvider = FutureProvider<List<FolderSummary>>(
  (Ref ref) => ref.watch(fetchFoldersUseCaseProvider).call(),
);

class FoldersController {
  FoldersController(this._ref);

  final Ref _ref;

  Future<void> create(String name) async {
    await _ref.read(createFolderUseCaseProvider).call(name);
    _ref.invalidate(folderListProvider);
  }

  /// 删除文件夹：卡片集清单由仓储自己去查（不受列表分页影响），
  /// 仓储负责把它们移回首页并记下来，恢复时归还（F12/F13）。
  Future<void> trash(String id) async {
    await _ref.read(trashFolderUseCaseProvider).call(id);
    _ref.invalidate(folderListProvider);
    // 回收站列表与角标读的是 `dataRevisionProvider`：不 bump 的话，
    // 刚删掉的文件夹要等到下一次别的写操作（比如再删一个卡片集）才出现在回收站里。
    _ref.read(dataRevisionProvider.notifier).bump();
  }

  /// 保存拖动后的文件夹顺序（第一个排最前）。
  Future<void> reorder(List<String> orderedIds) async {
    await _ref.read(reorderFoldersUseCaseProvider).call(orderedIds);
    _ref.invalidate(folderListProvider);
  }
}

final Provider<FoldersController> foldersControllerProvider = Provider<FoldersController>(
  (Ref ref) => FoldersController(ref),
);
