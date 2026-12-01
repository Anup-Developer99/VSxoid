import 'package:flutter_test/flutter_test.dart';
import 'package:vsxoid/app/vsxoid_app.dart';

void main() {
  testWidgets('VSxoid opens its initial workspace', (tester) async {
    await tester.pumpWidget(const VSxoidApp());

    // The product name is intentionally shown in both the activity rail
    // and the workspace header on compact layouts.
    expect(find.text('VSxoid'), findsWidgets);
    expect(find.text('Your workspace starts here.'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);
  });
}
