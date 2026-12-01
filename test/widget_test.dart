import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/main.dart';

void main() {
  testWidgets('экран контента показывает руды', (tester) async {
    await tester.pumpWidget(const OreForgeApp());
    await tester.pumpAndSettle();

    expect(find.text('Медь'), findsOneWidget);
    expect(find.textContaining('Ошибка контента'), findsNothing);
  });
}