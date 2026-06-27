import 'mock_food_data.dart';

class MockFoodService {
  const MockFoodService();

  List<MockMeal> getRecommendedMeals() => mockMeals;

  List<MockAction> getFutureActions() => mockActions;
}
