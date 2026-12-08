import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/router/app_router.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/home/presentation/affection_section.dart';
import 'package:duo/features/home/presentation/meetup_card.dart';
import 'package:duo/features/home/presentation/mood_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The home page for paired users: meetup countdown, mood and affection
/// cards (spec §2.3). Each card listens to its own live stream.
class HomeScreen extends ConsumerWidget {
  /// Creates the home page.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            tooltip: l10n.aiTitle,
            icon: const Icon(Icons.auto_fix_high_outlined),
            onPressed: () => context.push(AppRoutes.aiFixer),
          ),
          IconButton(
            tooltip: l10n.locationTitle,
            icon: const Icon(Icons.map_outlined),
            onPressed: () => context.push(AppRoutes.location),
          ),
          IconButton(
            tooltip: l10n.gamesTitle,
            icon: const Icon(Icons.sports_esports_outlined),
            onPressed: () => context.push(AppRoutes.games),
          ),
          IconButton(
            tooltip: l10n.homeOpenSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: TimeGradientBackground(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: const [
              MeetupCard(),
              SizedBox(height: 16),
              MoodCard(),
              SizedBox(height: 16),
              AffectionSection(),
            ],
          ),
        ),
      ),
    );
  }

  /// Restarts every home stream, then gives the cards a moment to reload.
  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(coupleProvider)
      ..invalidate(selfProfileProvider)
      ..invalidate(partnerProfileProvider)
      ..invalidate(moodsProvider)
      ..invalidate(affectionProvider);
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }
}
