import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';

/// 输入一个名字的弹窗（新建卡片集 / 新建文件夹共用）。
///
/// 两处只有标题、占位提示和 Key 不同，所以收成一个弹窗：以后改长度上限或校验，
/// 不会出现「卡片集改了、文件夹忘了改」。
class NameInputDialog extends StatefulWidget {
  const NameInputDialog({
    required this.title,
    required this.hint,
    required this.fieldKey,
    required this.cancelKey,
    required this.confirmKey,
    super.key,
  });

  final String title;
  final String hint;

  /// 输入框 / 取消 / 确定的 Key：各页面自己指定，测试里点得到。
  final String fieldKey;
  final String cancelKey;
  final String confirmKey;

  @override
  State<NameInputDialog> createState() => _NameInputDialogState();
}

class _NameInputDialogState extends State<NameInputDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: ValueKey<String>(widget.fieldKey),
        controller: _controller,
        autofocus: true,
        // 30 字上限与卡片集一致：再长在瓦片里只会变成省略号。
        maxLength: 30,
        decoration: InputDecoration(hintText: widget.hint),
        onChanged: (_) => setState(() {}),
        onSubmitted: (String value) {
          if (_canSubmit) {
            Navigator.of(context).pop(value.trim());
          }
        },
      ),
      actions: <Widget>[
        TextButton(
          key: ValueKey<String>(widget.cancelKey),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: ValueKey<String>(widget.confirmKey),
          onPressed: _canSubmit ? () => Navigator.of(context).pop(_controller.text.trim()) : null,
          child: const Text(AppStrings.actionCreate),
        ),
      ],
    );
  }
}
