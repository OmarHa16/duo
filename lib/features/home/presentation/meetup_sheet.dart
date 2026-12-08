import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/home/presentation/home_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Longest place name a meetup may have.
const int meetupPlaceMaxLength = 60;

/// Opens the sheet to suggest a meetup to the partner.
Future<void> showMeetupSheet(
  BuildContext context, {
  required String coupleId,
  required String selfUid,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _MeetupSheet(coupleId: coupleId, selfUid: selfUid),
  );
}

class _MeetupSheet extends ConsumerStatefulWidget {
  const _MeetupSheet({required this.coupleId, required this.selfUid});

  final String coupleId;
  final String selfUid;

  @override
  ConsumerState<_MeetupSheet> createState() => _MeetupSheetState();
}

class _MeetupSheetState extends ConsumerState<_MeetupSheet> {
  late DateTime _date;
  TimeOfDay _time = const TimeOfDay(hour: 19, minute: 0);
  final TextEditingController _place = TextEditingController();
  bool _placeInvalid = false;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _date = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
  }

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  Future<void> _save(AppLocalizations l10n) async {
    final place = _place.text.trim();
    final valid = place.isNotEmpty && place.length <= meetupPlaceMaxLength;
    setState(() => _placeInvalid = !valid);
    if (!valid) return;

    final dateTime = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    final saved = await runHomeAction(
      context,
      l10n,
      () => ref
          .read(duoBackendProvider)
          .proposeMeetup(
            coupleId: widget.coupleId,
            uid: widget.selfUid,
            dateTime: dateTime,
            locationLabel: place,
          ),
    );
    if (saved && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.meetupSheetTitle, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(
              '${l10n.meetupSheetDate}: '
              '${DateFormat.yMMMEd(locale).format(_date)}',
            ),
            onPressed: () => unawaited(_pickDate()),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.schedule),
            label: Text('${l10n.meetupSheetTime}: ${_time.format(context)}'),
            onPressed: () => unawaited(_pickTime()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _place,
            maxLength: meetupPlaceMaxLength,
            decoration: InputDecoration(
              labelText: l10n.meetupSheetPlace,
              hintText: l10n.meetupSheetPlaceHint,
              errorText: _placeInvalid ? l10n.meetupSheetPlaceError : null,
            ),
          ),
          const SizedBox(height: 20),
          DuoButton(
            label: l10n.meetupSheetSave,
            onPressed: () => unawaited(_save(l10n)),
          ),
        ],
      ),
    );
  }
}
