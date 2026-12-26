import 'package:duo/core/router/app_router.dart';

/// Push data type for a Same Brain invite. Matches `SAME_BRAIN_PUSH_TYPE` in
/// functions/src/push_logic.ts.
const String sameBrainInvitePushType = 'same_brain_invite';

/// Push data type for a long-distance Would You Rather invite. Matches
/// `WYR_PUSH_TYPE` in functions/src/push_logic.ts.
const String wyrInvitePushType = 'would_you_rather_invite';

/// Push data type for a long-distance Guess My Day invite. Matches
/// `GUESS_PUSH_TYPE` in functions/src/push_logic.ts.
const String guessInvitePushType = 'guess_my_day_invite';

/// The route a tapped push should open, or null when the push is not one this
/// app handles.
String? routeForPushData(Map<String, Object?> data) {
  return switch (data['type']) {
    sameBrainInvitePushType => AppRoutes.sameBrain,
    guessInvitePushType => '${AppRoutes.guessMyDay}?mode=long',
    wyrInvitePushType => '${AppRoutes.wouldYouRather}?mode=long',
    _ => null,
  };
}
