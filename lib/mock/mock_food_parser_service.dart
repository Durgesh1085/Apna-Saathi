import '../core/models/user_profile.dart';

class MockFoodParserService {
  const MockFoodParserService();

  // Replace with backend/AI parsing once the real service is available.
  MealLogEntry parseMealMock(String input) {
    final normalized = input.toLowerCase();
    final matchedFoods = <_FoodEstimate>[];

    void addIfMatched(List<String> keywords, _FoodEstimate estimate) {
      String? matchedKeyword;
      for (final keyword in keywords) {
        if (normalized.contains(keyword)) {
          matchedKeyword = keyword;
          break;
        }
      }
      if (matchedKeyword != null) {
        final quantity = _quantityFor(normalized, matchedKeyword);
        matchedFoods.add(estimate.withQuantity(quantity));
      }
    }

    addIfMatched(['egg', 'eggs'], const _FoodEstimate('Boiled Egg', 6, 70, 7));
    addIfMatched(['samosa'], const _FoodEstimate('Samosa', 3, 150, 10));
    addIfMatched(['tea', 'chai'], const _FoodEstimate('Tea', 1, 90, 8));
    addIfMatched(['milk'], const _FoodEstimate('Milk', 8, 150, 30));
    addIfMatched(['banana'], const _FoodEstimate('Banana', 1, 105, 10));
    addIfMatched(['dal'], const _FoodEstimate('Dal', 12, 220, 35));
    addIfMatched(['roti'], const _FoodEstimate('Roti', 3, 110, 8));
    addIfMatched(['rice'], const _FoodEstimate('Rice', 4, 260, 25));
    addIfMatched(['paneer'], const _FoodEstimate('Paneer', 18, 300, 70));
    addIfMatched(['idli'], const _FoodEstimate('Idli', 6, 160, 30));
    addIfMatched(['dosa'], const _FoodEstimate('Dosa', 7, 240, 45));
    addIfMatched(['rajma'], const _FoodEstimate('Rajma', 15, 320, 55));
    addIfMatched(['chole'], const _FoodEstimate('Chole', 16, 340, 60));
    addIfMatched(['soya'], const _FoodEstimate('Soya Chunks', 26, 210, 25));

    if (matchedFoods.isEmpty) {
      return MealLogEntry(
        userInput: input,
        parsedFoods: const ['Food not fully recognized'],
        protein: 8,
        calories: 300,
        cost: 45,
        budgetImpact: 'Rough estimate. Cost may vary.',
        suggestion:
            'Food not fully recognized. This is a rough estimate. Add protein later if needed.',
        timestamp: DateTime.now(),
        isRoughEstimate: true,
      );
    }

    final protein = matchedFoods.fold<int>(
      0,
      (total, food) => total + food.totalProtein,
    );
    final calories = matchedFoods.fold<int>(
      0,
      (total, food) => total + food.totalCalories,
    );
    final cost = matchedFoods.fold<int>(
      0,
      (total, food) => total + food.totalCost,
    );

    return MealLogEntry(
      userInput: input,
      parsedFoods: matchedFoods.map((food) => food.displayName).toList(),
      protein: protein,
      calories: calories,
      cost: cost,
      budgetImpact: _budgetImpact(cost, protein),
      suggestion: _suggestion(matchedFoods, protein, cost),
      timestamp: DateTime.now(),
    );
  }

  String _budgetImpact(int cost, int protein) {
    if (cost <= 35 && protein >= 10) {
      return 'Great. Budget safe and protein decent.';
    }
    if (cost <= 60) {
      return 'Okay, but protein balance check karna.';
    }
    return 'Thoda costly hai. Next meal mein mess ya low-cost protein try karo.';
  }

  String _suggestion(List<_FoodEstimate> foods, int protein, int cost) {
    final names = foods.map((food) => food.name.toLowerCase()).join(' ');
    if (names.contains('samosa') || names.contains('tea')) {
      return 'Add milk or eggs later to balance protein.';
    }
    if (protein >= 20 && cost <= 50) {
      return 'Solid pick. High protein and budget friendly.';
    }
    if (protein < 10) {
      return 'Protein low hai. Soya, dal, eggs ya milk add kar sakte ho.';
    }
    return 'Good enough. Dinner mein light aur protein-friendly option rakhna.';
  }

  int _quantityFor(String input, String keyword) {
    if (input.contains('3 $keyword') || input.contains('three $keyword')) {
      return 3;
    }
    if (input.contains('2 $keyword') || input.contains('two $keyword')) {
      return 2;
    }
    return 1;
  }
}

class _FoodEstimate {
  const _FoodEstimate(
    this.name,
    this.protein,
    this.calories,
    this.cost, {
    this.quantity = 1,
  });

  final String name;
  final int protein;
  final int calories;
  final int cost;
  final int quantity;

  String get displayName => quantity > 1 ? '$quantity $name' : name;

  int get totalProtein => protein * quantity;

  int get totalCalories => calories * quantity;

  int get totalCost => cost * quantity;

  _FoodEstimate withQuantity(int value) {
    return _FoodEstimate(
      name,
      protein,
      calories,
      cost,
      quantity: value,
    );
  }
}
