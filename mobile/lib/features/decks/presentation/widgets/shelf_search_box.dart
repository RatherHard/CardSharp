import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';

/// 首页与文件夹页共用的搜索框（圆角容器 + 放大镜 + 单行输入 + 清除）。
///
/// 两页原来各写一份同样的容器；这里收口后只差提示语与 Key。
/// 提示文字用 12 号、强制一行：整句提示在 360dp 窄屏也要完整显示，不折行。
class ShelfSearchBox extends StatelessWidget {
  const ShelfSearchBox({
    required this.controller,
    required this.focusNode,
    required this.fieldKey,
    required this.clearKey,
    required this.hintText,
    required this.hasKeyword,
    required this.onChanged,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// 输入框与清除按钮的 Key 由页面给（测试按页区分）。
  final Key fieldKey;
  final Key clearKey;

  final String hintText;
  final bool hasKeyword;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: <Widget>[
          const SizedBox(width: 10),
          Icon(Icons.search, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              key: fieldKey,
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: hintText,
                hintMaxLines: 1,
                hintStyle: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                isDense: true,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (hasKeyword)
            IconButton(
              key: clearKey,
              tooltip: AppStrings.actionClear,
              onPressed: onClear,
              icon: const Icon(Icons.close, size: 18),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
