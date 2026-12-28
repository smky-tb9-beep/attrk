import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../driver_rules.dart';
import '../labels.dart';

/// A bottom sheet that stays above the keyboard.
Future<T?> showFormSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: child,
      ),
    );

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Checks the form and scrolls to the first problem.
bool validateForm(GlobalKey<FormState> form) {
  final invalid = form.currentState!.validateGranularly();
  if (invalid.isEmpty) return true;
  Scrollable.ensureVisible(invalid.first.context, alignment: 0.2);
  return false;
}

String? requiredText(BuildContext context, String? v) =>
    (v ?? '').trim().isEmpty ? context.l10n.required : null;

class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    required this.label,
    this.help,
  });
  final TextEditingController controller;
  final String label;
  final String? help;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.phone,
    // Otherwise Urdu shows the digit groups in reverse order.
    textDirection: TextDirection.ltr,
    decoration: InputDecoration(
      labelText: label,
      helperText: help,
      helperMaxLines: 3,
      errorMaxLines: 3,
    ),
    validator: (v) =>
        normalizePhone(v ?? '') == null ? context.l10n.invalidPhone : null,
  );
}

/// A driver or vehicle photo, or an icon when there is none.
class ListingPhoto extends StatelessWidget {
  const ListingPhoto({
    super.key,
    required this.path,
    required this.icon,
    required this.label,
  });
  final String? path;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final empty = Center(
      child: Icon(icon, size: 48, color: colors.onSurfaceVariant),
    );
    return Semantics(
      label: label,
      image: true,
      child: Container(
        height: 130,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: path == null
            ? empty
            : Image.file(
                File(path!),
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, _, _) => empty,
              ),
      ),
    );
  }
}
