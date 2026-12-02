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

/// 卡片集详情页的社区状态行与社区按钮：
/// 本地未推送 / 已上传 / 从社区下载（他人→只能 PR，自己→可推送）。
void main() {
  const Deck deck = Deck(id: '1', title: '五十音 · 清音入门', description: '入门用', color: '#8B5CF6');
  final List<Card> cards = <Card>[
    const Card(
      id: 'c1',
      deckId: '1',
      sortOrder: 0,
      fields: CardFields(plaintext: 'あ', ciphertext: 'ア'),
    ),
  ];

  CommunityRepoDraft draft(String authorId, String sourceDeckId) => CommunityRepoDraft(
    authorId: authorId,
    authorName: authorId,
    title: '五十音 · 清音入门',
    description: '入门用',
    color: '#8B5CF6',
    cardType: 'memory',
    config: const <String, dynamic>{},
    sourceDeckId: sourceDeckId,
    cards: const <CardFields>[CardFields(plaintext: 'あ', ciphertext: 'ア')],
  );

  Future<FakeCommunityRepository> pumpDetail(
    WidgetTester tester, {
    FakeCommunityRepository? community,
  }) async {
    final FakeCommunityRepository repo = community ?? FakeCommunityRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deckRepositoryProvider.overrideWithValue(FakeDeckRepository(<Deck>[deck])),
          cardRepositoryProvider.overrideWithValue(
            FakeCardRepository(<String, List<Card>>{'1': cards}),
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

  IconButton communityButton(WidgetTester tester) =>
      tester.widget<IconButton>(find.byKey(const ValueKey<String>('deck_community_action')));

  testWidgets('本地未推送：状态行显示「本地未推送」，按钮是发布', (WidgetTester tester) async {
    await pumpDetail(tester);

    expect(find.byKey(const ValueKey<String>('deck_community_status')), findsOneWidget);
    expect(find.text(AppStringsCommunity.communityStatusLocal), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('deck_community_source')), findsNothing);
    expect(communityButton(tester).onPressed, isNotNull);
    expect(
      communityButton(tester).icon,
      isA<Icon>().having((Icon i) => i.icon, 'icon', Icons.public),
    );
    // 本地卡片集可以换封面（未从社区下载）。
    expect(find.byKey(const ValueKey<String>('deck_cover_import')), findsOneWidget);
  });

  testWidgets('已上传：状态行显示版本号，按钮是推送更新', (WidgetTester tester) async {
    final FakeCommunityRepository community = FakeCommunityRepository();
    await community.publishRepo(draft('test', '1'));
    await pumpDetail(tester, community: community);

    expect(find.text(AppStringsCommunity.communityStatusPublished(1)), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('deck_community_source')), findsNothing);
    expect(
      communityButton(tester).icon,
      isA<Icon>().having((Icon i) => i.icon, 'icon', Icons.cloud_upload_outlined),
    );
    // 自己的仓库内容还会变，可以换封面。
    expect(find.byKey(const ValueKey<String>('deck_cover_import')), findsOneWidget);
  });

  testWidgets('下载自他人：显示来源与作者，按钮禁用并提示只能 PR', (WidgetTester tester) async {
    final FakeCommunityRepository community = FakeCommunityRepository();
    final CommunityRepo repo = await community.publishRepo(draft('community-test2', 'their-deck'));
    await community.recordDownload(repo.id, userId: 'test', localDeckId: '1');
    await pumpDetail(tester, community: community);

    expect(find.text(AppStringsCommunity.communityStatusDownloadedOther), findsOneWidget);
    expect(
      find.text(AppStringsCommunity.communitySourceLine('五十音 · 清音入门', 'community-test2')),
      findsOneWidget,
    );
    expect(communityButton(tester).onPressed, isNull);
    expect(
      communityButton(tester).icon,
      isA<Icon>().having((Icon i) => i.icon, 'icon', Icons.cloud_off_outlined),
    );
    // 从社区下载的卡片集内容固定，不提供本地导入封面。
    expect(find.byKey(const ValueKey<String>('deck_cover_import')), findsNothing);
  });

  testWidgets('下载自自己的仓库：仍可推送更新', (WidgetTester tester) async {
    final FakeCommunityRepository community = FakeCommunityRepository();
    final CommunityRepo repo = await community.publishRepo(draft('test', 'other-deck'));
    await community.recordDownload(repo.id, userId: 'test', localDeckId: '1');
    await pumpDetail(tester, community: community);

    expect(find.text(AppStringsCommunity.communityStatusDownloadedSelf), findsOneWidget);
    expect(communityButton(tester).onPressed, isNotNull);
    expect(
      communityButton(tester).icon,
      isA<Icon>().having((Icon i) => i.icon, 'icon', Icons.cloud_upload_outlined),
    );
    // 自己的仓库可以在本地改内容后推送，但仍不允许换封面。
    expect(find.byKey(const ValueKey<String>('deck_cover_import')), findsNothing);
  });
}
