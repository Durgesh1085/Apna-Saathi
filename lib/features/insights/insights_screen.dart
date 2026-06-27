import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/user_profile.dart';
import '../../core/providers/profile_provider.dart';
import '../../core/widgets/animated_background.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/coming_soon_modal.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../mock/mock_insights_service.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  static const _service = MockInsightsService();

  Future<void> _showGoalSheet(UserProfile profile) async {
    final proteinController = TextEditingController(
      text: (profile.nextWeekProteinTarget ?? 100).toString(),
    );
    final budgetController = TextEditingController(
      text: (profile.nextWeekBudgetTarget ?? ((profile.dailyBudget ?? 100) * 7))
          .toString(),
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
                'Set Next Week Goal',
                style: Theme.of(sheetContext).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                'Protein aur budget target locally save ho jayega.',
                style: Theme.of(sheetContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: proteinController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Protein target per day',
                  suffixText: 'g',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: budgetController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Weekly budget target',
                  prefixIcon: const Icon(Icons.currency_rupee_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Save Goal',
                icon: Icons.check_rounded,
                onPressed: () async {
                  final protein =
                      int.tryParse(proteinController.text.trim());
                  final budget = int.tryParse(budgetController.text.trim());
                  if (protein == null ||
                      protein <= 0 ||
                      budget == null ||
                      budget <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Valid protein aur budget target daalo.'),
                      ),
                    );
                    return;
                  }

                  final provider = context.read<ProfileProvider>();
                  await provider.saveProfile(
                    provider.profile.copyWith(
                      nextWeekProteinTarget: protein,
                      nextWeekBudgetTarget: budget,
                    ),
                  );

                  if (!mounted) {
                    return;
                  }

                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Next week goal saved.')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );

    proteinController.dispose();
    budgetController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final insights = _service.getWeeklyInsightsMock(profile: profile);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
            children: [
              const _InsightsHeader(),
              const SizedBox(height: 16),
              _AnimatedInsightCard(
                index: 0,
                child: _WeeklyHeroCard(insights: insights),
              ),
              const SizedBox(height: 16),
              _AnimatedInsightCard(
                index: 1,
                child: _StatsGrid(insights: insights),
              ),
              const SizedBox(height: 16),
              if (profile.mealLogs.isEmpty) ...[
                const _AnimatedInsightCard(
                  index: 2,
                  child: EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Using demo insights',
                    message:
                        'Log meals for a few days and this review can reflect your local food history.',
                  ),
                ),
                const SizedBox(height: 16),
              ],
              _AnimatedInsightCard(
                index: 3,
                child: _ProgressInsightCard(
                  title: 'Protein Progress',
                  icon: Icons.fitness_center_rounded,
                  color: const Color(0xFF10B981),
                  firstLabel: 'Target average',
                  firstValue: '100g/day',
                  secondLabel: 'Actual average',
                  secondValue: '${insights.averageProtein}g/day',
                  progress: insights.averageProtein / 100,
                  suggestion:
                      'Daily 1 glass milk + 2 eggs add karne se gap close ho sakta hai.',
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedInsightCard(
                index: 4,
                child: _ProgressInsightCard(
                  title: 'Budget Progress',
                  icon: Icons.account_balance_wallet_rounded,
                  color: insights.totalSpend <= insights.weeklyBudget
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                  firstLabel: 'Weekly budget',
                  firstValue: '\u20B9${insights.weeklyBudget}',
                  secondLabel: 'Spent',
                  secondValue: '\u20B9${insights.totalSpend}',
                  progress: insights.totalSpend / insights.weeklyBudget,
                  suggestion:
                      'Budget almost perfect. Delivery avoid karna continue rakho.',
                  footer:
                      'Remaining: \u20B9${(insights.weeklyBudget - insights.totalSpend).clamp(0, 9999).toInt()}',
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedInsightCard(
                index: 5,
                child: _FoodPatternSection(patterns: insights.foodPatterns),
              ),
              const SizedBox(height: 16),
              _AnimatedInsightCard(
                index: 6,
                child: _BadgeSection(badges: insights.badges),
              ),
              const SizedBox(height: 16),
              _AnimatedInsightCard(
                index: 7,
                child: _WeeklyTipsCard(tips: insights.weeklyTips),
              ),
              const SizedBox(height: 16),
              _AnimatedInsightCard(
                index: 8,
                child: _FutureInsightActions(
                  onExport: () => ComingSoonModal.show(
                    context,
                    title: 'Export Report',
                  ),
                  onShare: () => ComingSoonModal.show(
                    context,
                    title: 'Share Progress',
                  ),
                  onSetGoal: () {
                    _showGoalSheet(profile);
                  },
                  onAskAi: () => ComingSoonModal.show(
                    context,
                    title: 'Ask AI for Weekly Plan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InsightsHeader extends StatelessWidget {
  const _InsightsHeader();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Weekly Review', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('Is week ka food performance.', style: textTheme.bodyLarge),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            'Mock Insights',
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _WeeklyHeroCard extends StatelessWidget {
  const _WeeklyHeroCard({required this.insights});

  final WeeklyInsightsMock insights;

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
            insights.weekRange,
            style: textTheme.bodyLarge?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 850),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0, end: insights.overallScore.toDouble()),
            builder: (context, value, _) {
              return Text(
                '${value.round()}/100',
                style: textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 44,
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            insights.summaryMessage,
            style: textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.92),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.insights});

  final WeeklyInsightsMock insights;

  @override
  Widget build(BuildContext context) {
    final stats = [
      _StatItem('Protein goal hit', '${insights.proteinGoalHitDays}/7 days'),
      _StatItem('Budget followed', '${insights.budgetFollowedDays}/7 days'),
      _StatItem('Average protein', '${insights.averageProtein}g'),
      _StatItem('Weekly spend', '\u20B9${insights.totalSpend}'),
      _StatItem('Overspending', '\u20B9${insights.overspending}'),
      _StatItem('Most consumed', insights.mostConsumedFood),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Stats Grid', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.55,
            ),
            itemBuilder: (context, index) {
              final stat = stats[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(stat.label, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 6),
                    Text(
                      stat.value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 18,
                          ),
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

class _StatItem {
  const _StatItem(this.label, this.value);

  final String label;
  final String value;
}

class _ProgressInsightCard extends StatelessWidget {
  const _ProgressInsightCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.firstLabel,
    required this.firstValue,
    required this.secondLabel,
    required this.secondValue,
    required this.progress,
    required this.suggestion,
    this.footer,
  });

  final String title;
  final IconData icon;
  final Color color;
  final String firstLabel;
  final String firstValue;
  final String secondLabel;
  final String secondValue;
  final double progress;
  final String suggestion;
  final String? footer;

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
                backgroundColor: color.withOpacity(0.14),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _TinyStat(label: firstLabel, value: firstValue)),
              Expanded(child: _TinyStat(label: secondLabel, value: secondValue)),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 760),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0, end: safeProgress),
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 12,
                  color: color,
                  backgroundColor: color.withOpacity(0.14),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          if (footer != null) ...[
            Text(footer!, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
          ],
          Text(suggestion, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _TinyStat extends StatelessWidget {
  const _TinyStat({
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
        Text(value, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}

class _FoodPatternSection extends StatelessWidget {
  const _FoodPatternSection({required this.patterns});

  final List<FoodPatternMock> patterns;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Food Pattern', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          ...patterns.map(
            (pattern) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        Theme.of(context).colorScheme.primary.withOpacity(0.12),
                    child: Text(
                      pattern.icon,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      pattern.label,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      pattern.value,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 17,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeSection extends StatelessWidget {
  const _BadgeSection({required this.badges});

  final List<InsightBadgeMock> badges;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Achievement Badges', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          ...badges.map(
            (badge) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _BadgeCard(badge: badge),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge});

  final InsightBadgeMock badge;

  @override
  Widget build(BuildContext context) {
    final color =
        badge.unlocked ? const Color(0xFF10B981) : Theme.of(context).disabledColor;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(badge.unlocked ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.28)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.18),
            child: badge.unlocked
                ? Text(
                    badge.icon,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w900,
                    ),
                  )
                : Icon(Icons.lock_rounded, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  badge.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            badge.unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
            color: color,
          ),
        ],
      ),
    );
  }
}

class _WeeklyTipsCard extends StatelessWidget {
  const _WeeklyTipsCard({required this.tips});

  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: LinearGradient(
        colors: [
          Theme.of(context).colorScheme.primary.withOpacity(0.94),
          Colors.amber.shade600,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Tips',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 12),
          ...tips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.tips_and_updates_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tip,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withOpacity(0.92),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FutureInsightActions extends StatelessWidget {
  const _FutureInsightActions({
    required this.onExport,
    required this.onShare,
    required this.onSetGoal,
    required this.onAskAi,
  });

  final VoidCallback onExport;
  final VoidCallback onShare;
  final VoidCallback onSetGoal;
  final VoidCallback onAskAi;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Future Ready', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          _ActionButton(
            label: 'Export Report',
            icon: Icons.file_download_outlined,
            onTap: onExport,
          ),
          _ActionButton(
            label: 'Share Progress',
            icon: Icons.ios_share_rounded,
            onTap: onShare,
          ),
          _ActionButton(
            label: 'Set Next Week Goal',
            icon: Icons.flag_rounded,
            onTap: onSetGoal,
          ),
          _ActionButton(
            label: 'Ask AI for Weekly Plan',
            icon: Icons.auto_awesome_rounded,
            onTap: onAskAi,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    );
  }
}

class _AnimatedInsightCard extends StatelessWidget {
  const _AnimatedInsightCard({
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 380 + (index * 70)),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 26 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
