import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Runs a home-page write. Returns true when it succeeded. On failure it
/// shows the localized save error and returns false.
Future<bool> runHomeAction(
  BuildContext context,
  AppLocalizations l10n,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } on Exception {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.homeSaveError)));
    }
    return false;
  }
}
