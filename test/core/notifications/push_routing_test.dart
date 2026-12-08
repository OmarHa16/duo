import 'package:duo/core/notifications/push_routing.dart';
import 'package:duo/core/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a Same Brain invite push opens the Same Brain screen', () {
    expect(
      routeForPushData({'type': 'same_brain_invite', 'coupleId': 'c1'}),
      AppRoutes.sameBrain,
    );
  });

  test('a push of another type or none opens nothing', () {
    expect(routeForPushData({'type': 'something_else'}), isNull);
    expect(routeForPushData(const {}), isNull);
  });
}
