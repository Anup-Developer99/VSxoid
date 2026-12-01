import 'package:flutter_test/flutter_test.dart';
import 'package:vsxoid/app/vsxoid_app.dart';

void main() {
  testWidgets('VSxoid opens the IDE workspace', (tester) async {
    await tester.pumpWidget(const VSxoidApp());
    expect(find.text('VSxoid'), findsOneWidget);
    expect(find.text('EXPLORER'), findsOneWidget);
    expect(find.text('NO OPEN EDITORS'), findsOneWidget);
    expect(find.text('VSxoid Editor'), findsOneWidget);
  });
}
