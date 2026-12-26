import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('launches to the themed splash screen', (tester) async {
    await tester.pumpWidget(await buildTestApp());
    // Let the entrance animations finish (Lottie repeats, so no pumpAndSettle).
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Closer, even apart.'), findsOneWidget);
    expect(find.text('Duo'), findsOneWidget);
  });
}
