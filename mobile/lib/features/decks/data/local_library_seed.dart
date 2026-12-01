import '../../../core/storage/app_database.dart';

/// 三个内置账号首次登录时写入各自本地库的预置卡片集（决策 D14）。
///
/// 为什么带 3 张卡而不是完全空集：卡片详情页没有「新增卡片」入口（本轮卡片
/// 来自导入），空集会让书架上只有一张点进去没内容的壳；三张卡足够演示
/// 「改卡 → 发布到社区」的整条链路。社区广场的两条占位仓库才是空的，别混淆。
///
/// 返回空列表 = 该用户不预置（非内置账号一律不写种子，避免污染真实用户数据）。
List<LocalSeedDeck> localLibrarySeedFor(String userId) {
  return switch (userId) {
    'community-test1' => _communityTest1Seeds,
    'community-test2' => _communityTest2Seeds,
    'test' => _defaultSeeds,
    _ => const <LocalSeedDeck>[],
  };
}

/// 预置封面取 `deck_detail_page.dart` 里 `_coverPalette` 的三个预设色，
/// `#RRGGBB` 与后端 `decks.color` 同口径。
const String _paletteGreen = '#10B981';
const String _paletteAmber = '#F59E0B';
const String _paletteViolet = '#8B5CF6';

const List<LocalSeedDeck> _communityTest1Seeds = <LocalSeedDeck>[
  LocalSeedDeck(
    id: 'seed-community-test1-n2-environment',
    title: 'N2 核心词汇 · 环境篇',
    description: '日语项目备考用：环境话题的常见词汇。',
    color: _paletteGreen,
    cards: <String>[
      '{"plaintext":"環境","ciphertext":"かんきょう ／ 环境，周围的状况","hint":"か行","question":"「環境」怎么读？是什么意思？"}',
      '{"plaintext":"資源","ciphertext":"しげん ／ 资源","hint":"さ行","question":"「資源」怎么读？是什么意思？"}',
      '{"plaintext":"汚染","ciphertext":"おせん ／ 污染","hint":"あ行","question":"「汚染」怎么读？是什么意思？"}',
    ],
  ),
];

const List<LocalSeedDeck> _communityTest2Seeds = <LocalSeedDeck>[
  LocalSeedDeck(
    id: 'seed-community-test2-n2-workplace',
    title: 'N2 核心词汇 · 职场篇',
    description: '日语项目备考用：求职与职场场景的常见词汇。',
    color: _paletteAmber,
    cards: <String>[
      '{"plaintext":"面接","ciphertext":"めんせつ ／ 面试","hint":"ま行","question":"「面接」怎么读？是什么意思？"}',
      '{"plaintext":"就職","ciphertext":"しゅうしょく ／ 就业，找到工作","hint":"さ行","question":"「就職」怎么读？是什么意思？"}',
      '{"plaintext":"給料","ciphertext":"きゅうりょう ／ 工资，薪水","hint":"か行","question":"「給料」怎么读？是什么意思？"}',
    ],
  ),
];

const List<LocalSeedDeck> _defaultSeeds = <LocalSeedDeck>[
  LocalSeedDeck(
    id: 'seed-test-kana',
    title: '五十音 · 清音入门',
    description: '日语项目入门用：平假名与片假名对照。',
    color: _paletteViolet,
    cards: <String>[
      '{"plaintext":"あ / ア","ciphertext":"a ／ 五十音第一行第一音","hint":"あ行","question":"「あ」和「ア」分别是什么假名？念什么？"}',
      '{"plaintext":"い / イ","ciphertext":"i ／ 五十音第一行第二音","hint":"あ行","question":"「い」和「イ」分别是什么假名？念什么？"}',
      '{"plaintext":"う / ウ","ciphertext":"u ／ 五十音第一行第三音","hint":"あ行","question":"「う」和「ウ」分别是什么假名？念什么？"}',
    ],
  ),
];
