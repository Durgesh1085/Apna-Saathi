import '../core/models/user_profile.dart';

class WeeklyInsightsMock {
  const WeeklyInsightsMock({
    required this.weekRange,
    required this.overallScore,
    required this.summaryMessage,
    required this.proteinGoalHitDays,
    required this.budgetFollowedDays,
    required this.averageProtein,
    required this.totalSpend,
    required this.overspending,
    required this.mostConsumedFood,
    required this.weeklyBudget,
    required this.weeklyTips,
    required this.badges,
    required this.foodPatterns,
  });

  final String weekRange;
  final int overallScore;
  final String summaryMessage;
  final int proteinGoalHitDays;
  final int budgetFollowedDays;
  final int averageProtein;
  final int totalSpend;
  final int overspending;
  final String mostConsumedFood;
  final int weeklyBudget;
  final List<String> weeklyTips;
  final List<InsightBadgeMock> badges;
  final List<FoodPatternMock> foodPatterns;
}

class InsightBadgeMock {
  const InsightBadgeMock({
    required this.icon,
    required this.name,
    required this.description,
    required this.unlocked,
  });

  final String icon;
  final String name;
  final String description;
  final bool unlocked;
}

class FoodPatternMock {
  const FoodPatternMock({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final String icon;
}

class MockInsightsService {
  const MockInsightsService();

  // Replace with analytics/backend insights once real weekly data exists.
  WeeklyInsightsMock getWeeklyInsightsMock({UserProfile? profile}) {
    final logs = profile?.mealLogs ?? const <MealLogEntry>[];
    final hasLogs = logs.isNotEmpty;
    final averageProtein = hasLogs
        ? (logs.fold<int>(0, (total, log) => total + log.protein) / 7).round()
        : 87;
    final totalSpend = hasLogs
        ? logs
            .fold<int>(0, (total, log) => total + log.cost)
            .clamp(0, 9999)
            .toInt()
        : 690;
    final weeklyBudget =
        ((profile?.dailyBudget ?? 100) * 7).clamp(100, 9999).toInt();
    final overspending = (totalSpend - weeklyBudget).clamp(0, 9999).toInt();

    return WeeklyInsightsMock(
      weekRange: _weekRange(),
      overallScore: hasLogs ? _score(averageProtein, totalSpend, weeklyBudget) : 82,
      summaryMessage:
          'Great! Budget control strong hai, protein thoda aur improve ho sakta hai.',
      proteinGoalHitDays: hasLogs ? (averageProtein >= 85 ? 5 : 3) : 5,
      budgetFollowedDays: totalSpend <= weeklyBudget ? 6 : 4,
      averageProtein: averageProtein,
      totalSpend: totalSpend,
      overspending: overspending == 0 ? 80 : overspending,
      mostConsumedFood: _mostConsumedFood(logs),
      weeklyBudget: weeklyBudget,
      weeklyTips: const [
        'Low protein days par eggs/milk add karo.',
        'Samosa chai ko occasional rakho.',
        'Mess mein rajma/chole/paneer day miss mat karo.',
      ],
      badges: const [
        InsightBadgeMock(
          icon: 'P',
          name: 'Protein Streak',
          description: 'Hit protein goal for 5 days.',
          unlocked: true,
        ),
        InsightBadgeMock(
          icon: 'B',
          name: 'Budget Warrior',
          description: 'Stayed within budget for 6 days.',
          unlocked: true,
        ),
        InsightBadgeMock(
          icon: 'M',
          name: 'Mess Survivor',
          description: 'Used mess food smartly this week.',
          unlocked: true,
        ),
        InsightBadgeMock(
          icon: 'C',
          name: 'Consistency King',
          description: 'Logged meals across the week.',
          unlocked: false,
        ),
        InsightBadgeMock(
          icon: 'E',
          name: 'Egg Champion',
          description: 'Eggs helped your protein streak.',
          unlocked: true,
        ),
      ],
      foodPatterns: const [
        FoodPatternMock(label: 'Most eaten', value: 'Eggs', icon: 'E'),
        FoodPatternMock(label: 'Most expensive', value: 'Samosa + Tea', icon: 'S'),
        FoodPatternMock(label: 'Best protein food', value: 'Soya Chunks', icon: 'P'),
        FoodPatternMock(label: 'Budget saver', value: 'Mess Food', icon: 'M'),
      ],
    );
  }

  int _score(int averageProtein, int totalSpend, int weeklyBudget) {
    final proteinScore = averageProtein >= 90 ? 45 : 34;
    final budgetScore = totalSpend <= weeklyBudget ? 40 : 28;
    return (proteinScore + budgetScore + 7).clamp(0, 100).toInt();
  }

  String _mostConsumedFood(List<MealLogEntry> logs) {
    if (logs.isEmpty) {
      return 'Eggs';
    }

    final counts = <String, int>{};
    for (final log in logs) {
      for (final food in log.parsedFoods) {
        counts[food] = (counts[food] ?? 0) + 1;
      }
    }

    if (counts.isEmpty) {
      return 'Eggs';
    }

    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.first.key;
  }

  String _weekRange() {
    final now = DateTime.now();
    final end = now.subtract(Duration(days: now.weekday % 7));
    final start = end.subtract(const Duration(days: 6));
    return '${_month(start.month)} ${start.day} - ${_month(end.month)} ${end.day}';
  }

  String _month(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[month - 1];
  }
}
