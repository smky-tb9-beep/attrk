import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../driver_rules.dart';
import '../labels.dart';
import '../theme.dart';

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
    this.art,
    this.height = 130,
  });
  final String? path;

  /// A drawing to show instead of [icon] when there is no photo.
  final String? art;
  final double height;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final empty = Center(
      child: art == null
          ? Icon(icon, size: 48, color: colors.onSurfaceVariant)
          : Padding(
              padding: const EdgeInsets.all(12),
              child: Image.asset(art!),
            ),
    );
    return Semantics(
      label: label,
      image: true,
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: path == null
            ? empty
            : Image(
                image: path!.startsWith('assets/')
                    ? AssetImage(path!)
                    : FileImage(File(path!)) as ImageProvider,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, _, _) => empty,
              ),
      ),
    );
  }
}

/// A round driver photo. The green dot means live; text always says so too.
class DriverAvatar extends StatelessWidget {
  const DriverAvatar({super.key, required this.path, required this.live});
  final String? path;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: colors.primaryContainer,
          foregroundImage: path == null ? null : FileImage(File(path!)),
          onForegroundImageError: path == null ? null : (_, _) {},
          child: Icon(Icons.person, color: colors.onPrimaryContainer),
        ),
        if (live)
          const PositionedDirectional(
            end: 0,
            bottom: 0,
            child: CircleAvatar(
              radius: 8,
              backgroundColor: Colors.white,
              child: CircleAvatar(radius: 6, backgroundColor: liveGreen),
            ),
          ),
      ],
    );
  }
}
