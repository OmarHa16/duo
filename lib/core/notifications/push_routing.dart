import 'package:duo/core/router/app_router.dart';

/// Push data type for a Same Brain invite. Matches `SAME_BRAIN_PUSH_TYPE` in
/// functions/src/push_logic.ts.
const String sameBrainInvitePushType = 'same_brain_invite';

/// The route a tapped push should open, or null when the push is not one this
/// app handles.
String? routeForPushData(Map<String, Object?> data) {
  return switch (data['type']) {
    sameBrainInvitePushType => AppRoutes.sameBrain,
    _ => null,
  };
}
