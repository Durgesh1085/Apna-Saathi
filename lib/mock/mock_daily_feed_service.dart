class DailyFeedMock {
  const DailyFeedMock({
    required this.proteinTarget,
    required this.consumedProtein,
    required this.spentToday,
    required this.timeline,
  });

  final int proteinTarget;
  final int consumedProtein;
  final int spentToday;
  final List<MealTimelineMock> timeline;
}

class MealRecommendationMock {
  const MealRecommendationMock({
    required this.food,
    required this.proteinGain,
    required this.estimatedCost,
    required this.reason,
  });

  final String food;
  final int proteinGain;
  final int estimatedCost;
  final String reason;
}

class MealTimelineMock {
  const MealTimelineMock({
    required this.mealName,
    required this.suggestedFood,
    required this.estimatedProtein,
    required this.estimatedCost,
    required this.status,
  });

  final String mealName;
  final String suggestedFood;
  final int estimatedProtein;
  final int estimatedCost;
  final String status;
}

class SmartWarningMock {
  const SmartWarningMock({
    required this.message,
    required this.state,
  });

  final String message;
  final SmartWarningState state;
}

enum SmartWarningState { safe, amber, warning }

class MockDailyFeedService {
  const MockDailyFeedService();

  DailyFeedMock getDailyFeedMock({
    int proteinTarget = 90,
    int spentToday = 35,
  }) {
    return DailyFeedMock(
      proteinTarget: proteinTarget,
      consumedProtein: 35,
      spentToday: spentToday,
      timeline: const [
        MealTimelineMock(
          mealName: 'Breakfast',
          suggestedFood: 'Milk + Banana',
          estimatedProtein: 9,
          estimatedCost: 40,
          status: 'Logged',
        ),
        MealTimelineMock(
          mealName: 'Lunch',
          suggestedFood: 'Rajma Rice',
          estimatedProtein: 15,
          estimatedCost: 55,
          status: 'Planned',
        ),
        MealTimelineMock(
          mealName: 'Snacks',
          suggestedFood: '2 Boiled Eggs + Banana',
          estimatedProtein: 15,
          estimatedCost: 22,
          status: 'Planned',
        ),
        MealTimelineMock(
          mealName: 'Dinner',
          suggestedFood: 'Dal Roti',
          estimatedProtein: 15,
          estimatedCost: 45,
          status: 'Planned',
        ),
      ],
    );
  }

  List<MealRecommendationMock> getMealRecommendationsMock() {
    return const [
      MealRecommendationMock(
        food: '2 Boiled Eggs + Banana',
        proteinGain: 15,
        estimatedCost: 22,
        reason: 'High protein and budget safe',
      ),
      MealRecommendationMock(
        food: 'Rajma Rice',
        proteinGain: 15,
        estimatedCost: 55,
        reason: 'Filling lunch, mess-friendly, protein decent',
      ),
      MealRecommendationMock(
        food: 'Dal Roti',
        proteinGain: 15,
        estimatedCost: 45,
        reason: 'Simple, affordable, stomach-friendly',
      ),
      MealRecommendationMock(
        food: 'Paneer Bhurji',
        proteinGain: 22,
        estimatedCost: 80,
        reason: 'Strong protein boost for gym days',
      ),
      MealRecommendationMock(
        food: 'Idli Sambhar',
        proteinGain: 10,
        estimatedCost: 45,
        reason: 'Light and reliable South Indian option',
      ),
      MealRecommendationMock(
        food: 'Soya Chunks Bowl',
        proteinGain: 26,
        estimatedCost: 35,
        reason: 'Very high protein without killing budget',
      ),
      MealRecommendationMock(
        food: 'Milk + Banana',
        proteinGain: 9,
        estimatedCost: 40,
        reason: 'Fast snack, easy to find near hostel',
      ),
      MealRecommendationMock(
        food: 'Chole Rice',
        proteinGain: 16,
        estimatedCost: 60,
        reason: 'Filling and good for a busy college day',
      ),
    ];
  }

  SmartWarningMock getSmartWarningMock({
    required int proteinTarget,
    required int consumedProtein,
    required int dailyBudget,
    required int spentToday,
  }) {
    final budgetRatio = dailyBudget <= 0 ? 0 : spentToday / dailyBudget;
    if (consumedProtein < proteinTarget * 0.45) {
      return const SmartWarningMock(
        message: 'Protein low hai. Eggs, milk ya soya chunks add karo.',
        state: SmartWarningState.warning,
      );
    }

    if (budgetRatio > 0.85) {
      return const SmartWarningMock(
        message: 'Aaj budget fast use ho raha hai. Mess food prefer karo.',
        state: SmartWarningState.warning,
      );
    }

    if (budgetRatio >= 0.60) {
      return SmartWarningMock(
        message: 'Budget thoda tight ho raha hai. Remaining ko smartly use karo.',
        state: SmartWarningState.amber,
      );
    }

    return SmartWarningMock(
      message: 'Budget safe hai. \u20B9${dailyBudget - spentToday} abhi bacha hai.',
      state: SmartWarningState.safe,
    );
  }
}
