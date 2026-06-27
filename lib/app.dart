import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell/app_shell.dart';
import 'features/splash/splash_screen.dart';
import 'features/swipe/swipe_screen.dart';
import 'features/welcome/welcome_screen.dart';

class AIFoodCompanionApp extends StatelessWidget {
  const AIFoodCompanionApp({
    required this.themeController,
    super.key,
  });

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'AI Food Companion',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeController.themeMode,
          initialRoute: SplashScreen.routeName,
          routes: {
            SplashScreen.routeName: (_) => const SplashScreen(),
            WelcomeScreen.routeName: (_) =>
                WelcomeScreen(themeController: themeController),
            OnboardingScreen.routeName: (_) => const OnboardingScreen(),
            SwipeScreen.routeName: (_) => const SwipeScreen(),
            AppShell.routeName: (_) =>
                AppShell(themeController: themeController),
          },
        );
      },
    );
  }
}
