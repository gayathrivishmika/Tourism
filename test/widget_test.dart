import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lanka_explorer/main.dart';
import 'package:lanka_explorer/providers/tour_provider.dart';

void main() {
  testWidgets('Lanka Explorer welcome screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TourProvider(),
        child: LankaExplorerApp(),
      ),
    );

    expect(find.text('Lanka Explorer'), findsOneWidget);
  });
}