import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/domain/round_access.dart';
import 'package:duo/features/games/presentation/games_gate_sheet.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/home/presentation/home_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Checks whether a round of [game] may start, offering the ad unlock when
/// it may not. Returns true when the round was recorded and can begin.
Future<bool> requestGameRound(
  BuildContext context,
  WidgetRef ref,
  GameId game,
) async {
  final l10n = AppLocalizations.of(context);
  final coupleId = ref.read(coupleIdProvider);
  final uid = ref.read(selfUidProvider);
  if (coupleId == null || uid == null) return false;

  final state = ref.read(gamesStateProvider).value ?? const GamesState();
  if (state.accessFor(game) == RoundAccess.needsUnlock) {
    final unlocked = await showGamesGate(context);
    if (!unlocked || !context.mounted) return false;
  }

  final day = dayKey(ref.read(clockProvider)());
  return await runHomeAction(
    context,
    l10n,
    () => ref
        .read(gamesBackendProvider)
        .startRound(coupleId: coupleId, uid: uid, game: game, day: day),
  );
}
