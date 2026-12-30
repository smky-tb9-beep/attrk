import 'package:material_ui/material_ui.dart';

import '../call_flow.dart';
import '../labels.dart';
import '../models.dart';
import '../repository.dart';
import 'form_bits.dart';
import 'report_sheet.dart';

class FeedbackSheet extends StatefulWidget {
  const FeedbackSheet({
    super.key,
    required this.repository,
    required this.followUp,
  });
  final Repository repository;
  final PendingFollowUp followUp;

  @override
  State<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<FeedbackSheet> {
  final _form = GlobalKey<FormState>();
  final _comment = TextEditingController();
  final _phone = TextEditingController();
  bool? _gotRide;
  int? _rating;
  bool _sending = false;
  bool _failed = false;

  @override
  void dispose() {
    _comment.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await widget.repository.submitFeedback(
        widget.followUp.callId,
        gotRide: _gotRide!,
        rating: _rating,
        comment: _rating == null ? null : _comment.text.trim(),
        phone: _rating == null ? null : _phone.text,
      );
      if (mounted) Navigator.pop(context);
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
    final text = Theme.of(context).textTheme;
    final ride = const {
      rickshaw,
      bike,
      car,
      bolan,
    }.contains(widget.followUp.serviceCode);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(l10n.aboutDriver(widget.followUp.driverName)),
          Text(ride ? l10n.gotRide : l10n.gotJob, style: text.titleLarge),
          SegmentedButton<bool>(
            emptySelectionAllowed: true,
            segments: [
              ButtonSegment(value: true, label: Text(l10n.yes)),
              ButtonSegment(value: false, label: Text(l10n.no)),
            ],
            selected: {?_gotRide},
            onSelectionChanged: (s) => setState(() => _gotRide = s.firstOrNull),
          ),
          if (_gotRide != null) ...[
            Text(l10n.rateDriver),
            Wrap(
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: l10n.starLabel('$i'),
                    isSelected: i == _rating,
                    onPressed: () =>
                        setState(() => _rating = i == _rating ? null : i),
                    icon: Icon(
                      i <= (_rating ?? 0) ? Icons.star : Icons.star_border,
                      size: 32,
                    ),
                    selectedIcon: const Icon(Icons.star, size: 32),
                  ),
              ],
            ),
          ],
          if (_rating != null) ...[
            TextFormField(
              controller: _comment,
              maxLines: 2,
              maxLength: 500,
              decoration: InputDecoration(labelText: l10n.comment),
            ),
            PhoneField(
              controller: _phone,
              label: l10n.yourPhone,
              help: l10n.phoneWhy,
            ),
          ],
          if (_failed) const SaveError(),
          FilledButton(
            onPressed: _gotRide == null || _sending ? null : _send,
            child: Text(l10n.done),
          ),
        ],
      ),
    );
  }
}
