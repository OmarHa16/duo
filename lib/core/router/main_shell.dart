import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/pairing/presentation/pair_required_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Branch indexes of the tabs that need a partner: Games, Map and AI.
const Set<int> _partnerBranches = {1, 2, 3};

/// The app frame: the five tabs and the bottom navigation bar.
///
/// Unpaired users can open every tab. The partner tabs show a pair-first
/// placeholder until the couple is linked, so a tap never lands on a dead end.
class MainShell extends ConsumerWidget {
  /// Creates the shell around the tab navigator.
  const MainShell({required this.navigationShell, super.key});

  /// The go_router navigator for the five tabs.
  final StatefulNavigationShell navigationShell;

  void _onSelected(int index) {
    navigationShell.goBranch(
      index,
      // Tapping the active tab returns it to its first page.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final index = navigationShell.currentIndex;
    final isPaired = ref.watch(coupleIdProvider) != null;
    final showGate = !isPaired && _partnerBranches.contains(index);

    return Scaffold(
      body: showGate
          ? PairRequiredView(
              title: l10n.pairGateTitle,
              onPair: () => context.push('/pairing'),
            )
          : navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: _onSelected,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.sports_esports_outlined),
            selectedIcon: const Icon(Icons.sports_esports),
            label: l10n.navGames,
          ),
          NavigationDestination(
            icon: const Icon(Icons.map_outlined),
            selectedIcon: const Icon(Icons.map),
            label: l10n.navMap,
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_fix_high_outlined),
            selectedIcon: const Icon(Icons.auto_fix_high),
            label: l10n.navAi,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
