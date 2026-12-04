import 'package:freezed_annotation/freezed_annotation.dart';

import 'search_hit.dart';

part 'search_results.freezed.dart';

/// 书架页一次搜索的结果，按层级分档。
///
/// 层级：
/// - [folders]：**上级**——文件夹名字命中（`decisions-folders.md` F17）；
/// - [decks]：**同级**——卡片集自己命中；
/// - [cards]：**下级**——卡片命中（卡片属于卡片集）。
@freezed
abstract class ShelfSearchResults with _$ShelfSearchResults {
  const factory ShelfSearchResults({
    required SearchOutcome<FolderSearchHit> folders,
    required SearchOutcome<DeckSearchHit> decks,
    required SearchOutcome<CardSearchHit> cards,
  }) = _ShelfSearchResults;

  const ShelfSearchResults._();

  bool get isEmpty => folders.hits.isEmpty && decks.hits.isEmpty && cards.hits.isEmpty;

  /// 卡片的命中总数（「更多」按卡片算，文件夹与卡片集一般不多）。
  int get cardTotal => cards.totalMatches;
}

/// 文件夹页一次搜索的结果：本文件夹里的卡片集 + 这些卡片集里的卡片。
///
/// 只两段（没有「文件夹」那一段）：文件夹页按名字搜文件夹没有意义
/// （当前就在某个文件夹里）。
@freezed
abstract class FolderSearchResults with _$FolderSearchResults {
  const factory FolderSearchResults({
    required SearchOutcome<DeckSearchHit> decks,
    required SearchOutcome<CardSearchHit> cards,
  }) = _FolderSearchResults;

  const FolderSearchResults._();

  bool get isEmpty => decks.hits.isEmpty && cards.hits.isEmpty;
}

/// 卡片集详情页一次搜索的结果，按层级分档。
///
/// - [cards]：**同级**——本集卡片命中；
/// - [deck]：**上级**——本卡片集自己在标题/简介里命中时给出一条，方便从集里跳出去看自己。
@freezed
abstract class DeckSearchResults with _$DeckSearchResults {
  const factory DeckSearchResults({
    required SearchOutcome<CardSearchHit> cards,
    DeckSearchHit? deck,
  }) = _DeckSearchResults;

  const DeckSearchResults._();

  bool get isEmpty => cards.hits.isEmpty && deck == null;
}
