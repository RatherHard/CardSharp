import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/widgets/community_plaza_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

CommunityRepo _repo() {
  return CommunityRepo(
    id: 'repo-1',
    authorId: 'community-test1',
    authorName: 'community-test1',
    title: 'N2 核心词汇 · 环境篇',
    description: '环境话题的常见词汇。',
    color: '#10B981',
    cardCount: 3,
    version: 1,
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );
}

void main() {
  testWidgets('点作者名只触发进作者主页，不触发整行与收藏', (WidgetTester tester) async {
    int rowTaps = 0;
    int authorTaps = 0;
    int starTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommunityPlazaRow(
            repo: _repo(),
            onTap: () => rowTaps++,
            onToggleStar: () => starTaps++,
            onTapAuthor: () => authorTaps++,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('community_author_community-test1')));
    await tester.pump();

    expect(authorTaps, 1);
    expect(rowTaps, 0);
    expect(starTaps, 0);

    await tester.tap(find.byKey(const ValueKey<String>('community_star_button_repo-1')));
    await tester.pump();

    expect(starTaps, 1);
    expect(authorTaps, 1);
  });
}
