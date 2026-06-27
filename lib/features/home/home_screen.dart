import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/user_profile.dart';
import '../../core/providers/profile_provider.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/animated_background.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/coming_soon_modal.dart';
import '../../core/widgets/primary_button.dart';
import '../../mock/mock_daily_feed_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.themeController,
    required this.onSelectTab,
    super.key,
  });

  final ThemeController themeController;
  final ValueChanged<int> onSelectTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _feedService = MockDailyFeedService();

  int _suggestionIndex = 0;

  String _greetingName(UserProfile profile) {
    final name = profile.name.trim();
    return name.isEmpty ? 'Friend' : name.split(' ').first;
  }

  String _greetingPrefix() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    }
    if (hour < 17) {
      return 'Good Afternoon';
    }
    return 'Good Evening';
  }

  int _proteinTarget(UserProfile profile) {
    if (profile.goal == 'Muscle Gain') {
      return 110;
    }
    if (profile.goal == 'Fat Loss') {
      return 100;
    }
    return 90;
  }

  Future<void> _showBudgetSheet(UserProfile profile) async {
    final controller = TextEditingController(
      text: (profile.dailyBudget ?? 100).toString(),
    );

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            8,
            24,
            24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit Daily Budget',
                style: Theme.of(sheetContext).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                'Daily budget update kar do. Monthly budget automatically estimate ho jayega.',
                style: Theme.of(sheetContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Daily budget',
                  prefixIcon: const Icon(Icons.currency_rupee_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Save Budget',
                icon: Icons.check_rounded,
                onPressed: () async {
                  final dailyBudget = int.tryParse(controller.text.trim());
                  if (dailyBudget == null || dailyBudget <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Valid budget daalo, warna math sad ho jayega.',
                        ),
                      ),
                    );
                    return;
                  }

                  final provider = context.read<ProfileProvider>();
                  await provider.saveProfile(
                    provider.profile.copyWith(
                      dailyBudget: dailyBudget,
                      monthlyBudget: dailyBudget * 30,
                    ),
                  );

                  if (!mounted) {
                    return;
                  }

                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Budget updated locally.')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );

    controller.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _logBestMeal(MealRecommendationMock meal) async {
    final provider = context.read<ProfileProvider>();
    await provider.saveProfile(
      provider.profile.copyWith(
        todayConsumedProtein:
            provider.profile.todayConsumedProtein + meal.proteinGain,
        todaySpentAmount: provider.profile.todaySpentAmount + meal.estimatedCost,
      ),
    );
    if (!mounted) {
      return;
    }
    _showSnack('${meal.food} logged. Nice, protein progress badh gaya.');
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final savedDailyBudget = profile.dailyBudget ?? 100;
    final dailyBudget = savedDailyBudget <= 0 ? 100 : savedDailyBudget;
    final proteinTarget = _proteinTarget(profile);
    final feed = _feedService.getDailyFeedMock(
      proteinTarget: proteinTarget,
      spentToday: profile.todaySpentAmount,
    );
    final consumedProtein = profile.todayConsumedProtein;
    final spentToday = feed.spentToday;
    final recommendations = _feedService.getMealRecommendationsMock();
    final bestMeal = recommendations[_suggestionIndex % recommendations.length];
    final warning = _feedService.getSmartWarningMock(
      proteinTarget: proteinTarget,
      consumedProtein: consumedProtein,
      dailyBudget: dailyBudget,
      spentToday: spentToday,
    );

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
            children: [
              _AnimatedFeedCard(
                index: 0,
                child: _HomeHeader(
                  title: '${_greetingPrefix()}, ${_greetingName(profile)}',
                  themeController: widget.themeController,
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedFeedCard(
                index: 1,
                child: _ProgressCard(
                  title: 'Protein Progress',
                  icon: Icons.fitness_center_rounded,
                  accentColor: const Color(0xFF10B981),
                  targetLabel: 'Target',
                  targetValue: '${feed.proteinTarget}g',
                  consumedLabel: 'Consumed',
                  consumedValue: '${consumedProtein}g',
                  remainingLabel: 'Remaining',
                  remainingValue:
                      '${(feed.proteinTarget - consumedProtein).clamp(0, 999)}g',
                  progress: consumedProtein / feed.proteinTarget,
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedFeedCard(
                index: 2,
                child: _ProgressCard(
                  title: 'Budget Progress',
                  icon: Icons.account_balance_wallet_rounded,
                  accentColor: _budgetColor(spentToday, dailyBudget),
                  targetLabel: 'Budget',
                  targetValue: '\u20B9$dailyBudget',
                  consumedLabel: 'Spent',
                  consumedValue: '\u20B9$spentToday',
                  remainingLabel: 'Remaining',
                  remainingValue: '\u20B9${(dailyBudget - spentToday).clamp(0, 9999)}',
                  progress: spentToday / dailyBudget,
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedFeedCard(
                index: 3,
                child: _BestMealCard(
                  meal: bestMeal,
                  onLog: () => _logBestMeal(bestMeal),
                  onChange: () {
                    setState(() => _suggestionIndex += 1);
                    _showSnack('Suggestion changed.');
                  },
                  onSave: () => _showSnack('Saved for later locally.'),
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedFeedCard(
                index: 4,
                child: _MealTimelineSection(
                  meals: feed.timeline,
                  onLog: (meal) => _showSnack('${meal.mealName} logged.'),
                  onReplace: (meal) => _showSnack(
                    '${meal.mealName} suggestion replaced with another mock option.',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedFeedCard(
                index: 5,
                child: _WarningCard(warning: warning),
              ),
              const SizedBox(height: 16),
              _AnimatedFeedCard(
                index: 6,
                child: _QuickActionsGrid(
                  onLogFood: () => widget.onSelectTab(1),
                  onAddMess: () => widget.onSelectTab(2),
                  onWeeklyReview: () => widget.onSelectTab(3),
                  onEditBudget: () => _showBudgetSheet(profile),
                  onComingSoon: (title) => ComingSoonModal.show(
                    context,
                    title: title,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _budgetColor(int spentToday, int dailyBudget) {
    final ratio = dailyBudget <= 0 ? 0 : spentToday / dailyBudget;
    if (ratio > 0.85) {
      return const Color(0xFFEF4444);
    }
    if (ratio >= 0.60) {
      return Colors.amber.shade700;
    }
    return const Color(0xFF10B981);
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.title,
    required this.themeController,
  });

  final String title;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Aaj smart khana choose karte hain.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'Mock Data Mode',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AnimatedBuilder(
          animation: themeController,
          builder: (context, _) {
            return IconButton.filledTonal(
              tooltip: 'Toggle theme',
              onPressed: () => themeController.setDarkMode(
                !themeController.isDarkMode,
              ),
              icon: Icon(
                themeController.isDarkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.targetLabel,
    required this.targetValue,
    required this.consumedLabel,
    required this.consumedValue,
    required this.remainingLabel,
    required this.remainingValue,
    required this.progress,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final String targetLabel;
  final String targetValue;
  final String consumedLabel;
  final String consumedValue;
  final String remainingLabel;
  final String remainingValue;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final safeProgress = progress.clamp(0, 1).toDouble();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: accentColor.withOpacity(0.14),
                child: Icon(icon, color: accentColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 750),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0, end: safeProgress),
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  minHeight: 12,
                  value: value,
                  color: accentColor,
                  backgroundColor: accentColor.withOpacity(0.14),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _StatText(label: targetLabel, value: targetValue)),
              Expanded(child: _StatText(label: consumedLabel, value: consumedValue)),
              Expanded(child: _StatText(label: remainingLabel, value: remainingValue)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatText extends StatelessWidget {
  const _StatText({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
        ),
      ],
    );
  }
}

class _BestMealCard extends StatelessWidget {
  const _BestMealCard({
    required this.meal,
    required this.onLog,
    required this.onChange,
    required this.onSave,
  });

  final MealRecommendationMock meal;
  final VoidCallback onLog;
  final VoidCallback onChange;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Theme.of(context).colorScheme.primary,
          Colors.amber.shade600,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Best Next Meal',
            style: textTheme.bodyLarge?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            meal.food,
            style: textTheme.headlineMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _WhitePill(text: '+${meal.proteinGain}g protein'),
              _WhitePill(text: '\u20B9${meal.estimatedCost} cost'),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Why: ${meal.reason}',
            style: textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.92),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onLog,
                icon: const Icon(Icons.add_task_rounded),
                label: const Text('Log this meal'),
              ),
              OutlinedButton.icon(
                onPressed: onChange,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Change'),
              ),
              TextButton.icon(
                onPressed: onSave,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.bookmark_border_rounded),
                label: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WhitePill extends StatelessWidget {
  const _WhitePill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _MealTimelineSection extends StatelessWidget {
  const _MealTimelineSection({
    required this.meals,
    required this.onLog,
    required this.onReplace,
  });

  final List<MealTimelineMock> meals;
  final ValueChanged<MealTimelineMock> onLog;
  final ValueChanged<MealTimelineMock> onReplace;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Meal Timeline', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          ...meals.map(
            (meal) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MealTimelineCard(
                meal: meal,
                onLog: () => onLog(meal),
                onReplace: () => onReplace(meal),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealTimelineCard extends StatelessWidget {
  const _MealTimelineCard({
    required this.meal,
    required this.onLog,
    required this.onReplace,
  });

  final MealTimelineMock meal;
  final VoidCallback onLog;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (meal.status) {
      'Logged' => const Color(0xFF10B981),
      'Missed' => const Color(0xFFEF4444),
      _ => Colors.amber.shade700,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.70),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meal.mealName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                      ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  meal.status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(meal.suggestedFood, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              Chip(label: Text('${meal.estimatedProtein}g protein')),
              Chip(label: Text('\u20B9${meal.estimatedCost}')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onLog,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Log'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReplace,
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: const Text('Replace'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.warning});

  final SmartWarningMock warning;

  @override
  Widget build(BuildContext context) {
    final color = switch (warning.state) {
      SmartWarningState.safe => const Color(0xFF10B981),
      SmartWarningState.amber => Colors.amber.shade700,
      SmartWarningState.warning => const Color(0xFFEF4444),
    };

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.14),
            child: Icon(Icons.tips_and_updates_rounded, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Warning',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(warning.message, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.onLogFood,
    required this.onAddMess,
    required this.onWeeklyReview,
    required this.onEditBudget,
    required this.onComingSoon,
  });

  final VoidCallback onLogFood;
  final VoidCallback onAddMess;
  final VoidCallback onWeeklyReview;
  final VoidCallback onEditBudget;
  final ValueChanged<String> onComingSoon;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickAction('Log Food', Icons.edit_note_rounded, onLogFood),
      _QuickAction('Add Mess Menu', Icons.restaurant_menu_rounded, onAddMess),
      _QuickAction('Edit Budget', Icons.currency_rupee_rounded, onEditBudget),
      _QuickAction(
        'Ask AI',
        Icons.auto_awesome_rounded,
        () => onComingSoon('Ask AI'),
      ),
      _QuickAction(
        'Upload Food Photo',
        Icons.add_a_photo_outlined,
        () => onComingSoon('Upload Food Photo'),
      ),
      _QuickAction(
        'Voice Log',
        Icons.mic_none_rounded,
        () => onComingSoon('Voice Log'),
      ),
      _QuickAction('Weekly Review', Icons.insights_rounded, onWeeklyReview),
      _QuickAction(
        'Fitness Mode',
        Icons.fitness_center_rounded,
        () => onComingSoon('Fitness Mode'),
      ),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.65,
            ),
            itemBuilder: (context, index) {
              final action = actions[index];
              return OutlinedButton(
                onPressed: action.onTap,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(action.icon),
                    const SizedBox(height: 6),
                    Text(
                      action.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuickAction {
  const _QuickAction(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _AnimatedFeedCard extends StatelessWidget {
  const _AnimatedFeedCard({
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 420 + (index * 70)),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 28 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
