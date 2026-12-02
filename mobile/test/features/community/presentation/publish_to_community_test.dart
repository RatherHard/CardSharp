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

/// 卡片集详情页 → 社区：发布一次、再推送更新（决策 D3/D11 的端到端链路）。
void main() {
  const Deck deck = Deck(id: '1', title: '日语 N2 核心词汇', description: '备考用', color: '#10B981');
  final List<Card> cards = <Card>[
    const Card(
      id: 'c1',
      deckId: '1',
      sortOrder: 0,
      fields: CardFields(plaintext: '環境', ciphertext: 'かんきょう'),
    ),
    const Card(
      id: 'c2',
      deckId: '1',
      sortOrder: 1,
      fields: CardFields(plaintext: '資源', ciphertext: 'しげん'),
    ),
  ];

  Future<FakeCommunityRepository> pumpDetail(WidgetTester tester) async {
    final FakeCommunityRepository community = FakeCommunityRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deckRepositoryProvider.overrideWithValue(FakeDeckRepository(<Deck>[deck])),
          cardRepositoryProvider.overrideWithValue(
            FakeCardRepository(<String, List<Card>>{'1': cards}),
          ),
          communityRepositoryProvider.overrideWithValue(community),
          communityUserIdProvider.overrideWithValue('test'),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const DeckDetailPage(deckId: '1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return community;
  }

  testWidgets('未发布时点社区按钮：确认后发布，按钮变成推送', (WidgetTester tester) async {
    final FakeCommunityRepository community = await pumpDetail(tester);

    expect(
      tester.widget<IconButton>(find.byKey(const ValueKey<String>('deck_community_action'))).icon,
      isA<Icon>().having((Icon icon) => icon.icon, 'icon', Icons.public),
    );

    await tester.tap(find.byKey(const ValueKey<String>('deck_community_action')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('deck_community_confirm_ok')));
    await tester.pumpAndSettle();

    expect(community.repos, hasLength(1));
    expect(community.repos.single.title, '日语 N2 核心词汇');
    expect(community.repos.single.authorId, 'test');
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(AppStringsCommunity.communityPublishSuccess),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<IconButton>(find.byKey(const ValueKey<String>('deck_community_action'))).icon,
      isA<Icon>().having((Icon icon) => icon.icon, 'icon', Icons.cloud_upload_outlined),
    );
  });

  testWidgets('已发布后点社区按钮：推送更新让版本号 +1', (WidgetTester tester) async {
    final FakeCommunityRepository community = await pumpDetail(tester);
    final CommunityRepo published = await community.publishRepo(
      const CommunityRepoDraft(
        authorId: 'test',
        authorName: 'test',
        title: '日语 N2 核心词汇',
        description: '备考用',
        color: '#10B981',
        cardType: 'memory',
        config: <String, dynamic>{},
        sourceDeckId: '1',
        cards: <CardFields>[
          CardFields(plaintext: '環境', ciphertext: 'かんきょう'),
          CardFields(plaintext: '資源', ciphertext: 'しげん'),
        ],
      ),
    );
    // 重新挂载，让详情页读到「已发布」状态。
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await pumpDetailWith(tester, community);

    await tester.tap(find.byKey(const ValueKey<String>('deck_community_action')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('deck_community_confirm_ok')));
    await tester.pumpAndSettle();

    expect((await community.fetchRepo(published.id)).version, 2);
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(AppStringsCommunity.communityPushSuccess),
      ),
      findsOneWidget,
    );
  });
}

/// 用已存在的社区仓储重新挂载详情页（第二个用例复用发布后的共享库）。
Future<void> pumpDetailWith(WidgetTester tester, FakeCommunityRepository community) async {
  const Deck deck = Deck(id: '1', title: '日语 N2 核心词汇', description: '备考用', color: '#10B981');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deckRepositoryProvider.overrideWithValue(FakeDeckRepository(<Deck>[deck])),
        cardRepositoryProvider.overrideWithValue(
          FakeCardRepository(<String, List<Card>>{
            '1': <Card>[
              const Card(
                id: 'c1',
                deckId: '1',
                sortOrder: 0,
                fields: CardFields(plaintext: '環境', ciphertext: 'かんきょう'),
              ),
            ],
          }),
        ),
        communityRepositoryProvider.overrideWithValue(community),
        communityUserIdProvider.overrideWithValue('test'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const DeckDetailPage(deckId: '1'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
