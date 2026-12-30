import 'package:flutter_test/flutter_test.dart';
import 'package:kora/main.dart';

void main() {
  testWidgets('Kora renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const KoraApp());
    expect(find.text('Kora'), findsOneWidget);
  });
}