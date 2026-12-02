import 'package:flutter_test/flutter_test.dart';
import 'package:qkind/main.dart';

void main() {
  testWidgets('QKind app can be displayed', (WidgetTester tester) async {
    await tester.pumpWidget(const QKindApp());

    expect(find.text('QKind App'), findsOneWidget);
  });
}
