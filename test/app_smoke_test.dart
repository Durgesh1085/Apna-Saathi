import 'package:ai_food_companion/app.dart';
import 'package:ai_food_companion/core/providers/profile_provider.dart';
import 'package:ai_food_companion/core/theme/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('app opens splash and reaches welcome screen', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProfileProvider(),
        child: AIFoodCompanionApp(themeController: ThemeController()),
      ),
    );

    expect(find.text('AI Food Companion'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(
        find.text('Aaj kya khana hai? Let AI decide smartly.'), findsOneWidget);
  });
}
