import 'dart:math';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:flutter/material.dart';

/// Emoji and color shown with each mood (spec §2.3).
class MoodStyle {
  /// Creates a style.
  const MoodStyle({required this.emoji, required this.color});

  /// The mood's emoji.
  final String emoji;

  /// The mood's accent color.
  final Color color;
}

/// The style for [mood]. Exhaustive, so a new mood must get one.
MoodStyle moodStyle(Mood mood) => switch (mood) {
  Mood.ecstatic => const MoodStyle(emoji: '🤩', color: Color(0xFFFF9F1C)),
  Mood.happy => const MoodStyle(emoji: '😊', color: Color(0xFFFFD166)),
  Mood.calm => const MoodStyle(emoji: '😌', color: Color(0xFF8ECAE6)),
  Mood.neutral => const MoodStyle(emoji: '😐', color: Color(0xFFB8B8C0)),
  Mood.tired => const MoodStyle(emoji: '🥱', color: Color(0xFF9A8FB8)),
  Mood.stressed => const MoodStyle(emoji: '😣', color: Color(0xFFF4845F)),
  Mood.sad => const MoodStyle(emoji: '😢', color: Color(0xFF5B8DEF)),
  Mood.anxious => const MoodStyle(emoji: '😰', color: Color(0xFF7BC4B8)),
  Mood.angry => const MoodStyle(emoji: '😠', color: Color(0xFFE63946)),
  Mood.lonely => const MoodStyle(emoji: '🥺', color: Color(0xFF6D6A9C)),
  Mood.sick => const MoodStyle(emoji: '🤒', color: Color(0xFF8BC34A)),
  Mood.excited => const MoodStyle(emoji: '🤗', color: Color(0xFFFF6B8A)),
};

/// The localized name of [mood].
String moodLabel(AppLocalizations l10n, Mood mood) => switch (mood) {
  Mood.ecstatic => l10n.moodEcstatic,
  Mood.happy => l10n.moodHappy,
  Mood.calm => l10n.moodCalm,
  Mood.neutral => l10n.moodNeutral,
  Mood.tired => l10n.moodTired,
  Mood.stressed => l10n.moodStressed,
  Mood.sad => l10n.moodSad,
  Mood.anxious => l10n.moodAnxious,
  Mood.angry => l10n.moodAngry,
  Mood.lonely => l10n.moodLonely,
  Mood.sick => l10n.moodSick,
  Mood.excited => l10n.moodExcited,
};

const List<Color> _affectionColors = [
  Color(0xFFA78BFA),
  Color(0xFFC084FC),
  Color(0xFFF472B6),
  Color(0xFFFB7185),
  Color(0xFFFF6B8A),
];

/// Color for an affection [level]: calm lavender at 1, warm rose at 5.
Color affectionColor(int level) {
  final clamped = max(affectionMinLevel, min(level, affectionMaxLevel));
  return _affectionColors[clamped - affectionMinLevel];
}

/// The localized description of an affection [level] (spec §2.3 labels).
String affectionLabel(AppLocalizations l10n, int level) => switch (level) {
  1 => l10n.affectionLevel1,
  2 => l10n.affectionLevel2,
  3 => l10n.affectionLevel3,
  4 => l10n.affectionLevel4,
  _ => l10n.affectionLevel5,
};
