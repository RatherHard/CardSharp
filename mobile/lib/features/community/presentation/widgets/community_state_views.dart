import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';

/// 社区列表的空态：图标 + 标题 + 副标题，与书架空态保持同一视觉语言。
class CommunityEmptyState extends StatelessWidget {
  const CommunityEmptyState({required this.title, required this.subtitle, super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.forum_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// 社区列表的错误态：默认标题「社区加载失败」，重试按钮由调用方给 Key。
class CommunityErrorState extends StatelessWidget {
  const CommunityErrorState({
    required this.onRetry,
    required this.retryKey,
    this.title = AppStringsCommunity.communityLoadErrorTitle,
    super.key,
  });

  final VoidCallback onRetry;
  final Key retryKey;
  final String title;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.cloud_off, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 12),
          Text(title),
          const SizedBox(height: 12),
          FilledButton.tonal(
            key: retryKey,
            onPressed: onRetry,
            child: const Text(AppStringsCommunity.communityLoadErrorRetry),
          ),
        ],
      ),
    );
  }
}
