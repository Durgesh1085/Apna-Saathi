import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/providers/profile_provider.dart';
import 'core/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeController = ThemeController();
  final profileProvider = ProfileProvider();
  await themeController.load();
  await profileProvider.load();

  runApp(
    ChangeNotifierProvider.value(
      value: profileProvider,
      child: AIFoodCompanionApp(themeController: themeController),
    ),
  );
}
