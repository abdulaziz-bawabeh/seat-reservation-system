import 'package:flutter_test/flutter_test.dart';
import 'package:projectweb/app.dart';

void main() {
  testWidgets('Venezia app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const VeneziaApp());
    expect(find.byType(VeneziaApp), findsOneWidget);
  });
}