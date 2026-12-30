import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_fpl_app/main.dart';

void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    await tester.pumpWidget(const FplApp());
    expect(find.byType(FplApp), findsOneWidget);
  });
}
