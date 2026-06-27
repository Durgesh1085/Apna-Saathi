import 'package:flutter/material.dart';

import '../../mock/mock_food_service.dart';
import 'animated_background.dart';
import 'app_card.dart';
import 'coming_soon_modal.dart';

class PlaceholderScaffold extends StatelessWidget {
  const PlaceholderScaffold({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const mockFoodService = MockFoodService();
    final recommendedMeals = mockFoodService.getRecommendedMeals();
    final futureActions = mockFoodService.getFutureActions();

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor:
                        Theme.of(context).colorScheme.primary.withOpacity(0.14),
                    child: Icon(icon, color: Theme.of(context).colorScheme.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: textTheme.headlineMedium),
                        Text(subtitle, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AppCard(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Colors.amber.shade600,
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aaj ka smart pick',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.86),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      recommendedMeals.first.title,
                      style: textTheme.headlineMedium?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      recommendedMeals.first.reason,
                      style: textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withOpacity(0.92),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mock data zone', style: textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Backend aur AI ready nahi hain, so yahan sab placeholder data hai.',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: futureActions.map((action) {
                  return ActionChip(
                    avatar: Icon(action.icon, size: 18),
                    label: Text(action.label),
                    onPressed: () => ComingSoonModal.show(
                      context,
                      title: action.label,
                    ),
                  );
                }).toList(),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 18),
                ...actions,
              ],
              const SizedBox(height: 90),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ComingSoonModal.show(context, title: 'Ask AI'),
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Ask AI'),
      ),
    );
  }
}
