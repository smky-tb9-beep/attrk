import 'package:material_ui/material_ui.dart';

import '../labels.dart';
import '../repository.dart';
import 'form_bits.dart';

/// Pops true when the report was sent.
class ReportSheet extends StatefulWidget {
  const ReportSheet({
    super.key,
    required this.repository,
    required this.driverId,
  });
  final Repository repository;
  final String driverId;

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  final _form = GlobalKey<FormState>();
  final _message = TextEditingController();
  final _phone = TextEditingController();
  bool _sending = false;
  bool _failed = false;

  @override
  void dispose() {
    _message.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await widget.repository.reportDriver(
        widget.driverId,
        message: _message.text.trim(),
        phone: _phone.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TextFormField(
            controller: _message,
            maxLines: 4,
            maxLength: 500,
            decoration: InputDecoration(labelText: l10n.whatHappened),
            validator: (v) => (v ?? '').trim().isEmpty ? l10n.required : null,
          ),
          PhoneField(
            controller: _phone,
            label: l10n.yourPhone,
            help: l10n.phoneWhy,
          ),
          if (_failed) SaveError(),
          FilledButton(
            onPressed: _sending ? null : _send,
            child: Text(l10n.send),
          ),
        ],
      ),
    );
  }
}

class SaveError extends StatelessWidget {
  const SaveError({super.key});

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.saveError,
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  );
}
