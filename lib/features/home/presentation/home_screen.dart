import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/router/app_router.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/home/presentation/affection_section.dart';
import 'package:duo/features/home/presentation/meetup_card.dart';
import 'package:duo/features/home/presentation/mood_card.dart';
import 'package:duo/features/pairing/presentation/pair_required_view.dart';
import 'package:duo/features/settings/presentation/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The Home tab. Paired users see the meetup, mood and affection cards.
/// Unpaired users see a Pair action in their place.
class HomeScreen extends ConsumerWidget {
  /// Creates the home page.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isPaired = ref.watch(coupleIdProvider) != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            tooltip: l10n.paywallTitle,
            icon: const Icon(Icons.star_rounded),
            onPressed: () => context.push(AppRoutes.paywall),
          ),
          const ProfileAvatarAction(),
        ],
      ),
      body: isPaired
          ? TimeGradientBackground(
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
            )
          : PairRequiredView(
              title: l10n.pairHomeTitle,
              onPair: () => context.push(AppRoutes.pairing),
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
