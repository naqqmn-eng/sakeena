import 'package:flutter/material.dart';
import 'package:sakeena/core/theme/app_colors.dart';
import 'package:sakeena/data/models/dhikr.dart';

class DhikrFormResult {
  const DhikrFormResult({
    required this.text,
    this.description,
  });

  final String text;
  final String? description;
}

class DhikrFormDialog extends StatefulWidget {
  const DhikrFormDialog({
    super.key,
    this.existingDhikr,
  });

  final Dhikr? existingDhikr;

  @override
  State<DhikrFormDialog> createState() => _DhikrFormDialogState();
}

class _DhikrFormDialogState extends State<DhikrFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _textController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _textController =
        TextEditingController(text: widget.existingDhikr?.text ?? '');
    _descriptionController =
        TextEditingController(text: widget.existingDhikr?.description ?? '');
  }

  @override
  void dispose() {
    _textController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final String text = _textController.text.trim();
    final String desc = _descriptionController.text.trim();
    Navigator.of(context).pop(
      DhikrFormResult(
        text: text,
        description: desc.isEmpty ? null : desc,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final bool isEditing = widget.existingDhikr != null;

    return AlertDialog(
      backgroundColor: colors.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.dividerColor),
      ),
      title: Text(
        isEditing ? 'تعديل الذكر' : 'إضافة ذكر مخصص',
        style: TextStyle(
          color: colors.textColor,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                key: const Key('dhikr_text_field'),
                controller: _textController,
                maxLines: 3,
                minLines: 1,
                textInputAction: TextInputAction.next,
                style: TextStyle(color: colors.textColor),
                decoration: InputDecoration(
                  labelText: 'نص الذكر',
                  labelStyle: TextStyle(color: colors.secondaryTextColor),
                  hintText: 'مثال: سبحان الله وبحمده',
                  hintStyle: TextStyle(color: colors.secondaryTextColor),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال نص الذكر';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('dhikr_description_field'),
                controller: _descriptionController,
                maxLines: 2,
                minLines: 1,
                textInputAction: TextInputAction.done,
                style: TextStyle(color: colors.textColor),
                decoration: InputDecoration(
                  labelText: 'وصف أو مصدر مختصر (اختياري)',
                  labelStyle: TextStyle(color: colors.secondaryTextColor),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'إلغاء',
            style: TextStyle(color: colors.secondaryTextColor),
          ),
        ),
        TextButton(
          key: const Key('dhikr_save_button'),
          onPressed: _submit,
          child: Text(
            isEditing ? 'حفظ التعديل' : 'إضافة',
            style: TextStyle(
              color: colors.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
