import 'package:flutter_test/flutter_test.dart';
import 'package:placeme/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const PlaceMeApp());
    // Verify the app launches
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });
}
