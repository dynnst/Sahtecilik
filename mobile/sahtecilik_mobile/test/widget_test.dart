import 'package:flutter_test/flutter_test.dart';
import 'package:sahtecilik_mobile/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SahtecilikMobileApp());
    expect(find.text('Pasaport İnceleme'), findsOneWidget);
  });
}
