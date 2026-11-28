import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_apps/main.dart';

void main() {
  testWidgets('Pokemon home page loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('PokeDex'), findsOneWidget);
    expect(find.text('Search Pokemon'), findsOneWidget);
  });
}
