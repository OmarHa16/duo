import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:duo/features/home/domain/relative_time.dart';
import 'package:intl/intl.dart';

/// "Updated 2 hours ago" for a mood or affection entry. A null [at] means the
/// write is still pending on this device, so it reads as just now.
String updatedText(AppLocalizations l10n, DateTime? at, DateTime now) {
  if (at == null) return l10n.updatedJustNow;
  final age = relativeAge(since: at, now: now);
  return switch (age.unit) {
    RelativeUnit.justNow => l10n.updatedJustNow,
    RelativeUnit.minutes => l10n.updatedMinutesAgo(age.count),
    RelativeUnit.hours => l10n.updatedHoursAgo(age.count),
    RelativeUnit.days => l10n.updatedDaysAgo(age.count),
  };
}

/// A meetup time in the current locale, for example "Sat, 12 Dec, 7:30 PM".
String formatMeetupTime(String localeTag, DateTime dateTime) {
  return DateFormat.yMMMEd(localeTag).add_jm().format(dateTime);
}

/// The partner's first name for copy, or the generic fallback when unknown.
String partnerDisplayName(AppLocalizations l10n, UserProfile? partner) {
  final name = partner?.displayName.trim() ?? '';
  return name.isEmpty ? l10n.homePartnerFallback : name;
}
