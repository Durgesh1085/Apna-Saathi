import 'package:flutter/material.dart';

import 'primary_button.dart';

class ComingSoonModal extends StatelessWidget {
  const ComingSoonModal({
    required this.title,
    this.message = 'Feature abhi prep mode mein hai. Mock UI only for now.',
    super.key,
  });

  final String title;
  final String message;

  static Future<void> show(
    BuildContext context, {
    required String title,
    String? message,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => ComingSoonModal(
        title: title,
        message:
            message ?? 'Feature abhi prep mode mein hai. Mock UI only for now.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0.96, end: 1),
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          8,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Colors.amber.shade600,
                  ],
                ),
              ),
              child: const Icon(
                Icons.hourglass_top_rounded,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text(message, style: textTheme.bodyLarge),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Theek hai',
              icon: Icons.check_rounded,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
