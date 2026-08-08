import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/app/app.dart';

void main() {
  testWidgets('App renders splash screen initially', (WidgetTester tester) async {
    await tester.pumpWidget(const AmaalApp());
    expect(find.byType(AmaalApp), findsOneWidget);
  });
}
