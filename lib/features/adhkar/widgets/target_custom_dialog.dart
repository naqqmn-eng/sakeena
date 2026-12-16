import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sakeena/core/theme/app_colors.dart';

class TargetCustomDialog extends StatefulWidget {
  const TargetCustomDialog({
    super.key,
    required this.currentTarget,
  });

  final int currentTarget;

  @override
  State<TargetCustomDialog> createState() => _TargetCustomDialogState();
}

class _TargetCustomDialogState extends State<TargetCustomDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentTarget.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final int parsed = int.parse(_controller.text.trim());
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;

    return AlertDialog(
      backgroundColor: colors.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.dividerColor),
      ),
      title: Text(
        'تحديد هدف مخصص',
        style: TextStyle(
          color: colors.textColor,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('custom_target_field'),
          controller: _controller,
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          autofocus: true,
          style: TextStyle(color: colors.textColor),
          decoration: InputDecoration(
            labelText: 'العدد المطلوب',
            labelStyle: TextStyle(color: colors.secondaryTextColor),
            hintText: 'مثال: 70',
            hintStyle: TextStyle(color: colors.secondaryTextColor),
          ),
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) {
              return 'يرجى إدخال عدد صحيح';
            }
            final int? parsed = int.tryParse(value.trim());
            if (parsed == null || parsed <= 0) {
              return 'يجب أن يكون الهدف أكبر من الصفر';
            }
            if (parsed > 1000000) {
              return 'الحد الأقصى المسموح به هو 1,000,000';
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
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
          key: const Key('custom_target_save_button'),
          onPressed: _submit,
          child: Text(
            'تعيين',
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
