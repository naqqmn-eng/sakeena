import 'package:flutter/material.dart';
import 'package:sakeena/core/constants/app_constants.dart';
import 'package:sakeena/core/theme/app_colors.dart';
import 'package:sakeena/data/models/dhikr.dart';
import 'package:sakeena/features/adhkar/widgets/dhikr_form_dialog.dart';
import 'package:sakeena/features/adhkar/widgets/target_custom_dialog.dart';
import 'package:sakeena/features/counter/counter_controller.dart';

class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({
    super.key,
    required this.controller,
    this.onDhikrSelected,
  });

  final CounterController controller;
  final VoidCallback? onDhikrSelected;

  Future<void> _openAddDhikrDialog(BuildContext context) async {
    final DhikrFormResult? result = await showDialog<DhikrFormResult>(
      context: context,
      builder: (BuildContext _) => const DhikrFormDialog(),
    );
    if (result != null) {
      await controller.addCustomDhikr(
        text: result.text,
        description: result.description,
      );
    }
  }

  Future<void> _openEditDhikrDialog(BuildContext context, Dhikr dhikr) async {
    final DhikrFormResult? result = await showDialog<DhikrFormResult>(
      context: context,
      builder: (BuildContext _) => DhikrFormDialog(existingDhikr: dhikr),
    );
    if (result != null) {
      await controller.updateCustomDhikr(
        id: dhikr.id,
        text: result.text,
        description: result.description,
      );
    }
  }

  Future<void> _confirmDeleteDhikr(BuildContext context, Dhikr dhikr) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final AppColors colors = dialogContext.appColors;
        return AlertDialog(
          backgroundColor: colors.surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: colors.dividerColor),
          ),
          title: Text(
            'حذف الذكر المخصص',
            style: TextStyle(
              color: colors.textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'هل تريد حذف "${dhikr.text}" من قائمة الأذكار المخصصة؟',
            style: TextStyle(
              color: colors.secondaryTextColor,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'إلغاء',
                style: TextStyle(color: colors.secondaryTextColor),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                'حذف',
                style: TextStyle(
                  color: Theme.of(dialogContext).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await controller.deleteCustomDhikr(dhikr.id);
    }
  }

  Future<void> _openCustomTargetDialog(BuildContext context) async {
    final int? newTarget = await showDialog<int>(
      context: context,
      builder: (BuildContext _) =>
          TargetCustomDialog(currentTarget: controller.targetCount),
    );
    if (newTarget != null) {
      await controller.setTargetCount(newTarget);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final List<Dhikr> allAdhkar = controller.adhkar;
        final String selectedId = controller.selectedDhikr.id;
        final int currentTarget = controller.targetCount;
        final bool isCustomTarget =
            !AppConstants.predefinedTargets.contains(currentTarget);

        return Scaffold(
          appBar: AppBar(
            title: const Text('الأذكار والعداد'),
            actions: <Widget>[
              IconButton(
                key: const Key('add_custom_dhikr_button'),
                tooltip: 'إضافة ذكر مخصص',
                onPressed: () => _openAddDhikrDialog(context),
                icon: Icon(
                  Icons.add_rounded,
                  color: colors.primaryColor,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: <Widget>[
              Text(
                'الهدف اليومي للعداد',
                style: TextStyle(
                  color: colors.textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'عند تغيير الهدف يتم إعادة العداد الحالي إلى الصفر.',
                style: TextStyle(
                  color: colors.secondaryTextColor,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ...AppConstants.predefinedTargets.map((int target) {
                    final bool selected = currentTarget == target;
                    return ChoiceChip(
                      key: Key('target_chip_$target'),
                      label: Text('$target'),
                      selected: selected,
                      onSelected: (_) => controller.setTargetCount(target),
                      selectedColor: colors.primaryColor.withAlpha(45),
                      backgroundColor: colors.surfaceColor,
                      side: BorderSide(
                        color:
                            selected ? colors.primaryColor : colors.dividerColor,
                      ),
                      labelStyle: TextStyle(
                        color: selected ? colors.primaryColor : colors.textColor,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                      ),
                      showCheckmark: false,
                    );
                  }),
                  ChoiceChip(
                    key: const Key('target_chip_custom'),
                    label: Text(
                      isCustomTarget ? 'مخصص ($currentTarget)' : 'مخصص',
                    ),
                    selected: isCustomTarget,
                    onSelected: (_) => _openCustomTargetDialog(context),
                    selectedColor: colors.primaryColor.withAlpha(45),
                    backgroundColor: colors.surfaceColor,
                    side: BorderSide(
                      color: isCustomTarget
                          ? colors.primaryColor
                          : colors.dividerColor,
                    ),
                    labelStyle: TextStyle(
                      color:
                          isCustomTarget ? colors.primaryColor : colors.textColor,
                      fontWeight:
                          isCustomTarget ? FontWeight.w600 : FontWeight.w500,
                    ),
                    showCheckmark: false,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'قائمة الأذكار (${allAdhkar.length})',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _openAddDhikrDialog(context),
                    icon: Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: colors.primaryColor,
                    ),
                    label: Text(
                      'إضافة ذكر',
                      style: TextStyle(
                        color: colors.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...allAdhkar.map((Dhikr dhikr) {
                final bool isSelected = dhikr.id == selectedId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: colors.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      key: Key('dhikr_item_${dhikr.id}'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        await controller.selectDhikr(dhikr.id);
                        onDhikrSelected?.call();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? colors.primaryColor
                                : colors.dividerColor,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: isSelected
                                  ? colors.primaryColor
                                  : colors.secondaryTextColor,
                              size: 22,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    dhikr.text,
                                    style: TextStyle(
                                      color: colors.textColor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      height: 1.4,
                                    ),
                                  ),
                                  if (dhikr.description != null &&
                                      dhikr.description!
                                          .isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 4),
                                    Text(
                                      dhikr.description!,
                                      style: TextStyle(
                                        color: colors.secondaryTextColor,
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                  if (!dhikr.isBuiltIn) ...<Widget>[
                                    const SizedBox(height: 6),
                                    Text(
                                      'ذكر مخصص',
                                      style: TextStyle(
                                        color: colors.primaryColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (!dhikr.isBuiltIn) ...<Widget>[
                              IconButton(
                                key: Key('edit_dhikr_${dhikr.id}'),
                                tooltip: 'تعديل',
                                onPressed: () =>
                                    _openEditDhikrDialog(context, dhikr),
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 20,
                                  color: colors.secondaryTextColor,
                                ),
                              ),
                              IconButton(
                                key: Key('delete_dhikr_${dhikr.id}'),
                                tooltip: 'حذف',
                                onPressed: () =>
                                    _confirmDeleteDhikr(context, dhikr),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: colors.secondaryTextColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
