import 'package:flutter/material.dart';

import '../theme/theme_controller.dart';

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({
    required this.themeController,
    super.key,
  });

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        return SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Dark mode',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          subtitle: Text(
            'Raat ke cravings ke liye softer screen.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          value: themeController.isDarkMode,
          onChanged: themeController.setDarkMode,
        );
      },
    );
  }
}
