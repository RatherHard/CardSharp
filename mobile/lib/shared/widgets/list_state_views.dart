import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';

/// 列表的「空」状态：图标 + 一句话，必要时补一句说明。
///
/// 书架、文件夹页、搜索结果都用这一套，避免每处各画一遍图标与间距。
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({required this.icon, required this.title, this.subtitle, super.key});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? hint = subtitle;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(title, style: theme.textTheme.titleMedium),
          if (hint != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              hint,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// 列表的「加载失败」状态：图标 + 说明 + 重试按钮。
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    required this.title,
    required this.onRetry,
    required this.retryKey,
    super.key,
  });

  final String title;
  final VoidCallback onRetry;

  /// 重试按钮的 Key：各页面自己指定，测试里点得到。
  final String retryKey;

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
            key: ValueKey<String>(retryKey),
            onPressed: onRetry,
            child: const Text(AppStrings.actionRetry),
          ),
        ],
      ),
    );
  }
}

/// 页内一条「某一块加载失败」的提示条：不打黑整页，只给一句话和一个重试。
///
/// 用在「主体内容能看、只有附加内容失败」的场合（例如首页的文件夹列表）。
class InlineErrorBar extends StatelessWidget {
  const InlineErrorBar({
    required this.message,
    required this.retryKey,
    required this.onRetry,
    super.key,
  });

  final String message;
  final String retryKey;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline, size: 18, color: theme.colorScheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ),
          TextButton(
            key: ValueKey<String>(retryKey),
            onPressed: onRetry,
            child: const Text(AppStrings.actionRetry),
          ),
        ],
      ),
    );
  }
}
