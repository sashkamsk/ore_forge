import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/core/content/content_loader.dart';
import 'package:ore_forge/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('копание тратит выносливость и пишет лог', (tester) async {
    final content = await ContentLoader.load();
    await tester.pumpWidget(OreForgeApp(content: content));
    await tester.pumpAndSettle();

    expect(find.text('100 / 100 выносливость'), findsOneWidget);

    await tester.tap(find.textContaining('Копать'));
    await tester.pumpAndSettle();

    expect(find.text('95 / 100 выносливость'), findsOneWidget);
    expect(find.text('Последняя добыча'), findsOneWidget);
  });
}