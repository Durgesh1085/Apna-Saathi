import 'dart:convert';

class UserProfile {
  const UserProfile({
    this.name = '',
    this.age,
    this.gender = '',
    this.height,
    this.weight,
    this.lifestyle = '',
    this.foodAccess = const [],
    this.goal = '',
    this.foodPreference = '',
    this.tasteTags = const [],
    this.monthlyBudget,
    this.dailyBudget,
    this.allergies = const [],
    this.otherAllergy = '',
    this.onboardingCompleted = false,
    this.swipePreferences = const [],
    this.swipeGameCompleted = false,
    this.mealLogs = const [],
    this.todayConsumedProtein = 35,
    this.todaySpentAmount = 35,
    this.rawMessMenuText = '',
    this.parsedMessMenu = const [],
    this.messMenuLastUpdated,
    this.nextWeekProteinTarget,
    this.nextWeekBudgetTarget,
  });

  final String name;
  final int? age;
  final String gender;
  final double? height;
  final double? weight;
  final String lifestyle;
  final List<String> foodAccess;
  final String goal;
  final String foodPreference;
  final List<String> tasteTags;
  final int? monthlyBudget;
  final int? dailyBudget;
  final List<String> allergies;
  final String otherAllergy;
  final bool onboardingCompleted;
  final List<FoodSwipePreference> swipePreferences;
  final bool swipeGameCompleted;
  final List<MealLogEntry> mealLogs;
  final int todayConsumedProtein;
  final int todaySpentAmount;
  final String rawMessMenuText;
  final List<ParsedMessDay> parsedMessMenu;
  final DateTime? messMenuLastUpdated;
  final int? nextWeekProteinTarget;
  final int? nextWeekBudgetTarget;

  UserProfile copyWith({
    String? name,
    int? age,
    String? gender,
    double? height,
    double? weight,
    String? lifestyle,
    List<String>? foodAccess,
    String? goal,
    String? foodPreference,
    List<String>? tasteTags,
    int? monthlyBudget,
    int? dailyBudget,
    List<String>? allergies,
    String? otherAllergy,
    bool? onboardingCompleted,
    List<FoodSwipePreference>? swipePreferences,
    bool? swipeGameCompleted,
    List<MealLogEntry>? mealLogs,
    int? todayConsumedProtein,
    int? todaySpentAmount,
    String? rawMessMenuText,
    List<ParsedMessDay>? parsedMessMenu,
    DateTime? messMenuLastUpdated,
    bool clearMessMenuLastUpdated = false,
    int? nextWeekProteinTarget,
    int? nextWeekBudgetTarget,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      lifestyle: lifestyle ?? this.lifestyle,
      foodAccess: foodAccess ?? this.foodAccess,
      goal: goal ?? this.goal,
      foodPreference: foodPreference ?? this.foodPreference,
      tasteTags: tasteTags ?? this.tasteTags,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      dailyBudget: dailyBudget ?? this.dailyBudget,
      allergies: allergies ?? this.allergies,
      otherAllergy: otherAllergy ?? this.otherAllergy,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      swipePreferences: swipePreferences ?? this.swipePreferences,
      swipeGameCompleted: swipeGameCompleted ?? this.swipeGameCompleted,
      mealLogs: mealLogs ?? this.mealLogs,
      todayConsumedProtein:
          todayConsumedProtein ?? this.todayConsumedProtein,
      todaySpentAmount: todaySpentAmount ?? this.todaySpentAmount,
      rawMessMenuText: rawMessMenuText ?? this.rawMessMenuText,
      parsedMessMenu: parsedMessMenu ?? this.parsedMessMenu,
      messMenuLastUpdated: clearMessMenuLastUpdated
          ? null
          : messMenuLastUpdated ?? this.messMenuLastUpdated,
      nextWeekProteinTarget:
          nextWeekProteinTarget ?? this.nextWeekProteinTarget,
      nextWeekBudgetTarget: nextWeekBudgetTarget ?? this.nextWeekBudgetTarget,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'gender': gender,
      'height': height,
      'weight': weight,
      'lifestyle': lifestyle,
      'foodAccess': foodAccess,
      'goal': goal,
      'foodPreference': foodPreference,
      'tasteTags': tasteTags,
      'monthlyBudget': monthlyBudget,
      'dailyBudget': dailyBudget,
      'allergies': allergies,
      'otherAllergy': otherAllergy,
      'onboardingCompleted': onboardingCompleted,
      'swipePreferences':
          swipePreferences.map((preference) => preference.toMap()).toList(),
      'swipeGameCompleted': swipeGameCompleted,
      'mealLogs': mealLogs.map((log) => log.toMap()).toList(),
      'todayConsumedProtein': todayConsumedProtein,
      'todaySpentAmount': todaySpentAmount,
      'rawMessMenuText': rawMessMenuText,
      'parsedMessMenu': parsedMessMenu.map((day) => day.toMap()).toList(),
      'messMenuLastUpdated': messMenuLastUpdated?.toIso8601String(),
      'nextWeekProteinTarget': nextWeekProteinTarget,
      'nextWeekBudgetTarget': nextWeekBudgetTarget,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] as String? ?? '',
      age: map['age'] as int?,
      gender: map['gender'] as String? ?? '',
      height: (map['height'] as num?)?.toDouble(),
      weight: (map['weight'] as num?)?.toDouble(),
      lifestyle: map['lifestyle'] as String? ?? '',
      foodAccess: List<String>.from(map['foodAccess'] as List? ?? []),
      goal: map['goal'] as String? ?? '',
      foodPreference: map['foodPreference'] as String? ?? '',
      tasteTags: List<String>.from(map['tasteTags'] as List? ?? []),
      monthlyBudget: map['monthlyBudget'] as int?,
      dailyBudget: map['dailyBudget'] as int?,
      allergies: List<String>.from(map['allergies'] as List? ?? []),
      otherAllergy: map['otherAllergy'] as String? ?? '',
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
      swipePreferences: (map['swipePreferences'] as List? ?? [])
          .map(
            (preference) => FoodSwipePreference.fromMap(
              Map<String, dynamic>.from(preference as Map),
            ),
          )
          .toList(),
      swipeGameCompleted: map['swipeGameCompleted'] as bool? ?? false,
      mealLogs: (map['mealLogs'] as List? ?? [])
          .map(
            (log) => MealLogEntry.fromMap(
              Map<String, dynamic>.from(log as Map),
            ),
          )
          .toList(),
      todayConsumedProtein: map['todayConsumedProtein'] as int? ?? 35,
      todaySpentAmount: map['todaySpentAmount'] as int? ?? 35,
      rawMessMenuText: map['rawMessMenuText'] as String? ?? '',
      parsedMessMenu: (map['parsedMessMenu'] as List? ?? [])
          .map(
            (day) => ParsedMessDay.fromMap(
              Map<String, dynamic>.from(day as Map),
            ),
          )
          .toList(),
      messMenuLastUpdated: DateTime.tryParse(
        map['messMenuLastUpdated'] as String? ?? '',
      ),
      nextWeekProteinTarget: map['nextWeekProteinTarget'] as int?,
      nextWeekBudgetTarget: map['nextWeekBudgetTarget'] as int?,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory UserProfile.fromJson(String source) {
    return UserProfile.fromMap(jsonDecode(source) as Map<String, dynamic>);
  }
}

class ParsedMessDay {
  const ParsedMessDay({
    required this.day,
    required this.foodItems,
    required this.proteinEstimate,
    required this.nutritionStatus,
    required this.recommendation,
  });

  final String day;
  final List<String> foodItems;
  final int proteinEstimate;
  final String nutritionStatus;
  final String recommendation;

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'foodItems': foodItems,
      'proteinEstimate': proteinEstimate,
      'nutritionStatus': nutritionStatus,
      'recommendation': recommendation,
    };
  }

  factory ParsedMessDay.fromMap(Map<String, dynamic> map) {
    return ParsedMessDay(
      day: map['day'] as String? ?? '',
      foodItems: List<String>.from(map['foodItems'] as List? ?? []),
      proteinEstimate: map['proteinEstimate'] as int? ?? 0,
      nutritionStatus: map['nutritionStatus'] as String? ?? '',
      recommendation: map['recommendation'] as String? ?? '',
    );
  }
}

class FoodSwipePreference {
  const FoodSwipePreference({
    required this.foodId,
    required this.foodName,
    required this.action,
  });

  final String foodId;
  final String foodName;
  final String action;

  Map<String, dynamic> toMap() {
    return {
      'foodId': foodId,
      'foodName': foodName,
      'action': action,
    };
  }

  factory FoodSwipePreference.fromMap(Map<String, dynamic> map) {
    return FoodSwipePreference(
      foodId: map['foodId'] as String? ?? '',
      foodName: map['foodName'] as String? ?? '',
      action: map['action'] as String? ?? '',
    );
  }
}

class MealLogEntry {
  const MealLogEntry({
    required this.userInput,
    required this.parsedFoods,
    required this.protein,
    required this.calories,
    required this.cost,
    required this.budgetImpact,
    required this.suggestion,
    required this.timestamp,
    this.isRoughEstimate = false,
  });

  final String userInput;
  final List<String> parsedFoods;
  final int protein;
  final int calories;
  final int cost;
  final String budgetImpact;
  final String suggestion;
  final DateTime timestamp;
  final bool isRoughEstimate;

  Map<String, dynamic> toMap() {
    return {
      'userInput': userInput,
      'parsedFoods': parsedFoods,
      'protein': protein,
      'calories': calories,
      'cost': cost,
      'budgetImpact': budgetImpact,
      'suggestion': suggestion,
      'timestamp': timestamp.toIso8601String(),
      'isRoughEstimate': isRoughEstimate,
    };
  }

  factory MealLogEntry.fromMap(Map<String, dynamic> map) {
    return MealLogEntry(
      userInput: map['userInput'] as String? ?? '',
      parsedFoods: List<String>.from(map['parsedFoods'] as List? ?? []),
      protein: map['protein'] as int? ?? 0,
      calories: map['calories'] as int? ?? 0,
      cost: map['cost'] as int? ?? 0,
      budgetImpact: map['budgetImpact'] as String? ?? '',
      suggestion: map['suggestion'] as String? ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
      isRoughEstimate: map['isRoughEstimate'] as bool? ?? false,
    );
  }
}
