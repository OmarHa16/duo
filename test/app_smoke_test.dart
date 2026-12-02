import 'package:duo/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('launches to the themed splash screen', (tester) async {
    await tester.pumpWidget(await buildTestApp());
    // Let the entrance animations finish (Lottie repeats, so no pumpAndSettle).
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Closer, even apart.'), findsOneWidget);
    expect(find.text('loveCo-op'), findsOneWidget);
    // The DEV badge only shows in the development flavor.
    expect(find.text('DEV'), findsOneWidget);
  });

  testWidgets('hides the DEV badge in the prod flavor', (tester) async {
    await tester.pumpWidget(await buildTestApp(flavor: Flavor.prod));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('DEV'), findsNothing);
  });
}
