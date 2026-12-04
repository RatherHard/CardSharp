import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../decks/application/deck_list_state.dart';
import '../../decks/application/decks_controller.dart';
import '../../decks/domain/deck.dart';
import '../../folders/application/folders_controller.dart';
import '../../folders/domain/folder_repository.dart';
import '../domain/search_hit.dart';
import '../domain/search_limits.dart';
import '../domain/search_results.dart';
import '../domain/search_service.dart';
import '../domain/search_source.dart';
import 'search_query.dart';
import 'use_cases/load_card_sources_use_case.dart';

/// 搜索输入状态。改关键词时把上限重置回默认值。
final searchQueryProvider = NotifierProvider<SearchQueryController, SearchQuery>(
  SearchQueryController.new,
);

class SearchQueryController extends Notifier<SearchQuery> {
  @override
  SearchQuery build() => const SearchQuery();

  void setKeyword(String keyword) => state = SearchQuery(keyword: keyword);

  void clear() => state = const SearchQuery();

  void showMore() => state = state.copyWith(hitLimit: state.hitLimit + kSearchHitLimitStep);
}

/// 书架页搜索：一次搜全部，结果按「文件夹 → 卡片集 → 卡片」分档。
///
/// 上级（文件夹）、同级（卡片集）、下级（卡片）各自带自己的命中总数，
/// UI 分三段渲染；三段都没有命中时 [ShelfSearchResults.isEmpty] 为 true，显示空态。
final shelfSearchResultsProvider = FutureProvider<ShelfSearchResults>((ref) async {
  final SearchQuery query = ref.watch(searchQueryProvider);
  if (!query.isActive) {
    return const ShelfSearchResults(
      folders: SearchOutcome<FolderSearchHit>(hits: <FolderSearchHit>[], totalMatches: 0),
      decks: SearchOutcome<DeckSearchHit>(hits: <DeckSearchHit>[], totalMatches: 0),
      cards: SearchOutcome<CardSearchHit>(hits: <CardSearchHit>[], totalMatches: 0),
    );
  }
  final DeckListState decks = await ref.watch(decksControllerProvider.future);
  final List<FolderSummary> folders = await ref.watch(folderListProvider.future);
  final Map<String, String> folderNames = await _folderNameMap(ref);

  final SearchService service = SearchService(hitLimit: query.hitLimit);
  return ShelfSearchResults(
    folders: service.searchFolders(<FolderSource>[
      for (final FolderSummary folder in folders) FolderSource(id: folder.id, name: folder.name),
    ], query.keyword),
    decks: service.searchDecks(<DeckSource>[
      for (final Deck deck in decks.decks)
        DeckSource(
          id: deck.id,
          title: deck.title,
          description: deck.description,
          cardCount: deck.cardCount,
          color: deck.color,
          folderName: _folderLabel(deck, folderNames),
        ),
    ], query.keyword),
    cards: await _searchCards(
      ref,
      decks: decks.decks,
      keyword: query.keyword,
      hitLimit: query.hitLimit,
      folderNames: folderNames,
    ),
  );
});

/// 文件夹页搜索的参数：文件夹 + 关键词 + 条数上限。
typedef FolderSearchArgs = ({String folderId, String keyword, int hitLimit});

/// 文件夹页搜索：只搜本文件夹里的卡片集与卡片（不搜文件夹自己）。
final folderSearchResultsProvider = FutureProvider.family<FolderSearchResults, FolderSearchArgs>((
  ref,
  args,
) async {
  if (args.keyword.trim().isEmpty) {
    return const FolderSearchResults(
      decks: SearchOutcome<DeckSearchHit>(hits: <DeckSearchHit>[], totalMatches: 0),
      cards: SearchOutcome<CardSearchHit>(hits: <CardSearchHit>[], totalMatches: 0),
    );
  }
  final DeckListState decks = await ref.watch(decksControllerProvider.future);
  final List<Deck> inFolder = <Deck>[
    for (final Deck deck in decks.decks)
      if (deck.folderId == args.folderId) deck,
  ];
  final Map<String, String> folderNames = await _folderNameMap(ref);

  final SearchService service = SearchService(hitLimit: args.hitLimit);
  return FolderSearchResults(
    decks: service.searchDecks(<DeckSource>[
      for (final Deck deck in inFolder)
        DeckSource(
          id: deck.id,
          title: deck.title,
          description: deck.description,
          cardCount: deck.cardCount,
          color: deck.color,
          folderName: _folderLabel(deck, folderNames),
        ),
    ], args.keyword),
    cards: await _searchCards(
      ref,
      decks: inFolder,
      keyword: args.keyword,
      hitLimit: args.hitLimit,
      folderNames: folderNames,
    ),
  );
});

/// 详情页搜索的参数：卡片集 + 关键词 + 条数上限。///
/// 详情页自带关键词（不像书架页用全局状态），避免两个页面的搜索互相干扰。
typedef DeckSearchArgs = ({String deckId, String keyword, int hitLimit});

/// 卡片集详情页搜索：同级（本集卡片）+ 上级（本卡片集自己）。
final deckSearchResultsProvider = FutureProvider.family<DeckSearchResults, DeckSearchArgs>((
  ref,
  args,
) async {
  if (args.keyword.trim().isEmpty) {
    return const DeckSearchResults(
      cards: SearchOutcome<CardSearchHit>(hits: <CardSearchHit>[], totalMatches: 0),
    );
  }
  final DeckListState decks = await ref.watch(decksControllerProvider.future);
  Deck? target;
  for (final Deck deck in decks.decks) {
    if (deck.id == args.deckId) {
      target = deck;
      break;
    }
  }
  if (target == null) {
    return const DeckSearchResults(
      cards: SearchOutcome<CardSearchHit>(hits: <CardSearchHit>[], totalMatches: 0),
    );
  }
  final Map<String, String> folderNames = await _folderNameMap(ref);

  final SearchService service = SearchService(hitLimit: args.hitLimit);
  final SearchOutcome<DeckSearchHit> self = service.searchDecks(<DeckSource>[
    DeckSource(
      id: target.id,
      title: target.title,
      description: target.description,
      cardCount: target.cardCount,
      color: target.color,
      folderName: _folderLabel(target, folderNames),
    ),
  ], args.keyword);
  return DeckSearchResults(
    cards: await _searchCards(
      ref,
      decks: <Deck>[target],
      keyword: args.keyword,
      hitLimit: args.hitLimit,
      folderNames: folderNames,
    ),
    deck: self.hits.isEmpty ? null : self.hits.first,
  );
});

/// 卡片集到「来源标签」的映射：null = 未分类（显示「首页」）；
/// 有归属但文件夹名读不到时给空串（只显示卡片集名，不硬说成「首页」）。
String? _folderLabel(Deck deck, Map<String, String> folderNames) {
  final String? folderId = deck.folderId;
  if (folderId == null) {
    return null;
  }
  return folderNames[folderId] ?? '';
}

/// 文件夹 id → 名字。读不出来时返回空表：搜索不该因为文件夹加载失败而整块失败，
/// 来源此时退化成「只显示卡片集名」（见 [_folderLabel] 的空串约定）。
Future<Map<String, String>> _folderNameMap(Ref ref) async {
  try {
    final List<FolderSummary> folders = await ref.watch(folderListProvider.future);
    return <String, String>{for (final FolderSummary folder in folders) folder.id: folder.name};
  } on Object {
    return const <String, String>{};
  }
}

Future<SearchOutcome<CardSearchHit>> _searchCards(
  Ref ref, {
  required List<Deck> decks,
  required String keyword,
  required int hitLimit,
  required Map<String, String> folderNames,
}) async {
  final List<CardSource> loaded = await ref
      .watch(loadCardSourcesUseCaseProvider)
      .call(decks: decks);
  // 卡片来源要标「文件夹·卡片集」：这里把每张卡片所属卡片集的文件夹名补进去。
  final Map<String, String?> folderOfDeck = <String, String?>{
    for (final Deck deck in decks) deck.id: _folderLabel(deck, folderNames),
  };
  final List<CardSource> sources = <CardSource>[
    for (final CardSource source in loaded)
      source.copyWith(folderName: folderOfDeck[source.deckId]),
  ];
  return SearchService(hitLimit: hitLimit).searchCards(sources, keyword);
}
