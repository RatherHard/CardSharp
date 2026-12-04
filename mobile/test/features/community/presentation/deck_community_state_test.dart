import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/l10n/app_strings.dart';
import 'package:cardsharp/core/theme/app_theme.dart';
import 'package:cardsharp/features/cards/data/fake_card_repository.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/domain/community_repo_draft.dart';
import 'package:cardsharp/features/decks/data/fake_deck_repository.dart';
import 'package:cardsharp/features/decks/domain/deck.dart';
import 'package:cardsharp/features/decks/presentation/deck_detail_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;

import '../support/fake_community_repository.dart';
import '../../../support/deck_actions.dart';

/// 社区入口三态在「＋」菜单里的样子。
///
/// 三个动作（导入封面 / 多选 / 社区）收进了详情页右上角的「＋」，
/// 所以这里每次都先 [openDeckActions] 再断言菜单项。
void main() {
  CommunityRepoDraft draft(String authorId, String sourceDeckId) => CommunityRepoDraft(
    authorId: authorId,
    authorName: authorId,
    title: '日语 N2 核心词汇',
    description: '备考用',
    color: '#10B981',
    cardType: 'memory',
    config: <String, dynamic>{},
    sourceDeckId: sourceDeckId,
    cards: const <CardFields>[
      CardFields(plaintext: '環境', ciphertext: 'かんきょう'),
      CardFields(plaintext: '資源', ciphertext: 'しげん'),
    ],
  );

  Future<FakeCommunityRepository> pumpDetail(
    WidgetTester tester, {
    FakeCommunityRepository? community,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final FakeCommunityRepository repo = community ?? FakeCommunityRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deckRepositoryProvider.overrideWithValue(
            FakeDeckRepository(<Deck>[const Deck(id: '1', title: '日语 N2 核心词汇')]),
          ),
          cardRepositoryProvider.overrideWithValue(
            FakeCardRepository(<String, List<Card>>{
              '1': <Card>[
                const Card(
                  id: 'c1',
                  deckId: '1',
                  fields: CardFields(plaintext: '環境', ciphertext: 'かんきょう'),
                ),
              ],
            }),
          ),
          communityRepositoryProvider.overrideWithValue(repo),
          communityUserIdProvider.overrideWithValue('test'),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const DeckDetailPage(deckId: '1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('本地未推送：菜单里是「发布到社区」，「导入封面」可用', (WidgetTester tester) async {
    await pumpDetail(tester);

    expect(find.byKey(const ValueKey<String>('deck_community_status')), findsOneWidget);
    expect(find.text(AppStringsCommunity.communityStatusLocal), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('deck_community_source')), findsNothing);

    await openDeckActions(tester);

    expect(find.text(AppStringsCommunity.communityPublishAction), findsOneWidget);
    expect(deckActionItem(tester, 'deck_action_community').onPressed, isNotNull);
    // 本地卡片集可以换封面（未从社区下载）。
    expect(find.byKey(const ValueKey<String>('deck_action_cover')), findsOneWidget);
  });

  testWidgets('已上传：菜单里是「推送更新」，且仍可换封面', (WidgetTester tester) async {
    final FakeCommunityRepository community = FakeCommunityRepository();
    await community.publishRepo(draft('test', '1'));
    await pumpDetail(tester, community: community);

    expect(find.text(AppStringsCommunity.communityStatusPublished(1)), findsOneWidget);

    await openDeckActions(tester);

    expect(find.text(AppStringsCommunity.communityPushAction), findsOneWidget);
    expect(deckActionItem(tester, 'deck_action_community').onPressed, isNotNull);
    expect(find.byKey(const ValueKey<String>('deck_action_cover')), findsOneWidget);
  });

  testWidgets('下载自他人：菜单项禁用并说明只能提 PR，不给换封面', (WidgetTester tester) async {
    final FakeCommunityRepository community = FakeCommunityRepository();
    final CommunityRepo repo = await community.publishRepo(draft('community-test2', 'their-deck'));
    await community.recordDownload(repo.id, userId: 'test', localDeckId: '1');
    await pumpDetail(tester, community: community);

    expect(find.text(AppStringsCommunity.communityStatusDownloadedOther), findsOneWidget);
    expect(
      find.text(AppStringsCommunity.communitySourceLine('日语 N2 核心词汇', 'community-test2')),
      findsOneWidget,
    );

    await openDeckActions(tester);

    expect(find.text(AppStringsCommunity.communityPushRequiresPr), findsOneWidget);
    expect(deckActionItem(tester, 'deck_action_community').onPressed, isNull);
    // 从社区下载的卡片集内容固定，不提供本地导入封面。
    expect(find.byKey(const ValueKey<String>('deck_action_cover')), findsNothing);
  });

  testWidgets('下载自自己的仓库：仍可推送更新，但不可换封面', (WidgetTester tester) async {
    final FakeCommunityRepository community = FakeCommunityRepository();
    final CommunityRepo repo = await community.publishRepo(draft('test', 'other-deck'));
    await community.recordDownload(repo.id, userId: 'test', localDeckId: '1');
    await pumpDetail(tester, community: community);

    expect(find.text(AppStringsCommunity.communityStatusDownloadedSelf), findsOneWidget);

    await openDeckActions(tester);

    expect(find.text(AppStringsCommunity.communityPushAction), findsOneWidget);
    expect(deckActionItem(tester, 'deck_action_community').onPressed, isNotNull);
    // 自己的仓库可以在本地改内容后推送，但仍不允许换封面。
    expect(find.byKey(const ValueKey<String>('deck_action_cover')), findsNothing);
  });
}
