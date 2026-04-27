import 'package:flutter_test/flutter_test.dart';
import 'package:psycham_mobile/main.dart';

void main() {
  testWidgets('PSYCHAM app starts', (tester) async {
    await tester.pumpWidget(const PsychamApp());
    expect(find.text('PSYCHAM'), findsOneWidget);
  });
}
