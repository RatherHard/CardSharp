import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/storage/app_database.dart';
import '../domain/folder_repository.dart';
import '../domain/trashed_folder.dart';

/// 基于 Drift 的文件夹仓储。
class LocalFolderRepository implements FolderRepository {
  LocalFolderRepository(this._db);

  final AppDatabase _db;

  /// 同一毫秒内连续新建时区分 id。
  static int _seq = 0;

  @override
  Future<List<FolderSummary>> fetchFolders() async {
    final List<LocalFolder> rows =
        await (_db.select(_db.localFolders)
              ..where((LocalFolders t) => t.deletedAt.isNull())
              ..orderBy(<OrderingTerm Function(LocalFolders)>[
                (LocalFolders t) => OrderingTerm.asc(t.sortOrder),
                (LocalFolders t) => OrderingTerm.asc(t.createdAt),
              ]))
            .get();
    return <FolderSummary>[for (final LocalFolder row in rows) _toSummary(row)];
  }

  @override
  Future<FolderSummary> createFolder(String name) async {
    final String normalized = name.trim();
    final int now = DateTime.now().millisecondsSinceEpoch;
    final Expression<int> countExpr = _db.localFolders.id.count();
    final int nextOrder =
        (await (_db.selectOnly(_db.localFolders)
                  ..addColumns(<Expression<Object>>[countExpr])
                  ..where(_db.localFolders.deletedAt.isNull()))
                .getSingle())
            .read(countExpr) ??
        0;
    final LocalFolder row = LocalFolder(
      id: 'folder-$now-${_seq++}',
      name: normalized,
      sortOrder: nextOrder,
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
      trashedDeckIds: '[]',
    );
    await _db.into(_db.localFolders).insert(row);
    return _toSummary(row);
  }

  @override
  Future<void> trashFolder(String id) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      // 自己查这个文件夹下的所有可见卡片集（不受列表分页影响），
      // 否则第 21 个以后会留在已删除的文件夹上，恢复时也带不回来。
      final List<LocalDeck> inside = await (_db.select(
        _db.localDecks,
      )..where((LocalDecks t) => t.folderId.equals(id) & t.deletedAt.isNull())).get();
      final List<String> deckIds = <String>[for (final LocalDeck deck in inside) deck.id];

      await (_db.update(_db.localFolders)..where((LocalFolders t) => t.id.equals(id))).write(
        LocalFoldersCompanion(
          deletedAt: Value<int>(now),
          updatedAt: Value<int>(now),
          trashedDeckIds: Value<String>(jsonEncode(deckIds)),
        ),
      );
      if (deckIds.isNotEmpty) {
        // 内容移回首页：只清归属，不删卡片集（F12）。
        await (_db.update(_db.localDecks)..where((LocalDecks t) => t.id.isIn(deckIds))).write(
          LocalDecksCompanion(folderId: const Value<String?>(null), updatedAt: Value<int>(now)),
        );
      }
    });
  }

  @override
  Future<List<String>> restoreFolder(String id) async {
    final LocalFolder? row = await (_db.select(
      _db.localFolders,
    )..where((LocalFolders t) => t.id.equals(id) & t.deletedAt.isNotNull())).getSingleOrNull();
    if (row == null) {
      return const <String>[];
    }
    final List<String> deckIds = _decodeIds(row.trashedDeckIds);
    final int now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await (_db.update(_db.localFolders)..where((LocalFolders t) => t.id.equals(id))).write(
        LocalFoldersCompanion(
          deletedAt: const Value<int?>(null),
          updatedAt: Value<int>(now),
          trashedDeckIds: const Value<String>('[]'),
        ),
      );
      if (deckIds.isNotEmpty) {
        await (_db.update(_db.localDecks)..where((LocalDecks t) => t.id.isIn(deckIds))).write(
          LocalDecksCompanion(folderId: Value<String?>(id), updatedAt: Value<int>(now)),
        );
      }
    });
    return deckIds;
  }

  @override
  Future<void> purgeFolder(String id) async {
    await (_db.delete(_db.localFolders)..where((LocalFolders t) => t.id.equals(id))).go();
  }

  @override
  Future<void> saveFolderOrder(List<String> orderedIds) async {
    if (orderedIds.isEmpty) {
      return;
    }
    final int now = DateTime.now().millisecondsSinceEpoch;
    // 一个事务写完，避免中途失败留下「一半新顺序」。
    await _db.transaction(() async {
      for (int index = 0; index < orderedIds.length; index++) {
        await (_db.update(_db.localFolders)
              ..where((LocalFolders t) => t.id.equals(orderedIds[index])))
            .write(LocalFoldersCompanion(sortOrder: Value<int>(index), updatedAt: Value<int>(now)));
      }
    });
  }

  @override
  Future<List<TrashedFolder>> fetchTrashedFolders() async {
    final List<LocalFolder> rows =
        await (_db.select(_db.localFolders)
              ..where((LocalFolders t) => t.deletedAt.isNotNull())
              ..orderBy(<OrderingTerm Function(LocalFolders)>[
                (LocalFolders t) => OrderingTerm.desc(t.deletedAt),
              ]))
            .get();
    return <TrashedFolder>[
      for (final LocalFolder row in rows)
        TrashedFolder(
          folder: _toSummary(row),
          deletedAt: DateTime.fromMillisecondsSinceEpoch(row.deletedAt!),
        ),
    ];
  }

  FolderSummary _toSummary(LocalFolder row) => FolderSummary(
    id: row.id,
    name: row.name,
    sortOrder: row.sortOrder,
    trashedDeckIds: _decodeIds(row.trashedDeckIds),
  );

  List<String> _decodeIds(String raw) {
    if (raw.isEmpty) {
      return const <String>[];
    }
    final Object? decoded = jsonDecode(raw);
    return decoded is List
        ? <String>[
            for (final Object? item in decoded)
              if (item is String) item,
          ]
        : const <String>[];
  }
}
