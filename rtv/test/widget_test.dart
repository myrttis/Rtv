import 'package:flutter_test/flutter_test.dart';

import 'package:rtv/main.dart';

void main() {
  testWidgets('RTV app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const RTVApp());
    expect(find.text('Rtv'), findsOneWidget);
  });
}
