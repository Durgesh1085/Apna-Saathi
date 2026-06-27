import '../core/models/user_profile.dart';

class MockMessParserService {
  const MockMessParserService();

  // Replace with backend/AI mess parsing once the real service is available.
  List<ParsedMessDay> parseMessMenuMock(String input) {
    final lines = input
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (lines.isEmpty) {
      return const [];
    }

    return lines.map(_parseLine).toList();
  }

  String todayStrategy(List<ParsedMessDay> days) {
    if (days.isEmpty) {
      return 'Menu parse karo, phir aaj ka mess strategy yahan dikhega.';
    }

    final today = days.first;
    final foods = today.foodItems.join(', ').toLowerCase();
    if (_hasAny(foods, const ['rajma', 'chole'])) {
      return 'Mess mein rajma/chole type protein hai. Rice normal rakho, gravy extra lo. Evening mein 2 eggs add kar sakte ho.';
    }
    if (_hasAny(foods, const ['paneer', 'soya'])) {
      return 'Aaj protein ka scene strong hai. Paneer/soya skip mat karna, roti-rice balanced rakhna.';
    }
    if (_hasAny(foods, const ['dal', 'curd', 'milk'])) {
      return 'Medium protein day hai. Dal/curd pakka lo, snack mein milk ya banana add kar sakte ho.';
    }
    return 'High-carb mess day lag raha hai. Portion smart rakho aur protein add-on plan karo.';
  }

  ParsedMessDay _parseLine(String line) {
    final parts = line.split(':');
    final day = parts.first.trim().isEmpty ? 'Day' : parts.first.trim();
    final foodText = parts.length > 1 ? parts.sublist(1).join(':') : line;
    final foods = foodText
        .split(',')
        .map((food) => food.trim())
        .where((food) => food.isNotEmpty)
        .toList();
    final normalized = foods.join(' ').toLowerCase();

    final hasGoodProtein = _hasAny(
      normalized,
      const ['rajma', 'chole', 'paneer', 'soya'],
    );
    final hasMediumProtein = _hasAny(normalized, const ['dal']);
    final hasSupportiveProtein = _hasAny(normalized, const ['curd', 'milk']);
    final hasHighCarb = _hasAny(
      normalized,
      const ['kadhi', 'rice', 'aloo', 'poori', 'paratha'],
    );

    if (hasGoodProtein) {
      final protein = normalized.contains('paneer') ? 22 : 18;
      return ParsedMessDay(
        day: day,
        foodItems: foods,
        proteinEstimate: protein,
        nutritionStatus: 'Good protein day',
        recommendation: _goodProteinRecommendation(normalized),
      );
    }

    if (hasMediumProtein || hasSupportiveProtein) {
      return ParsedMessDay(
        day: day,
        foodItems: foods,
        proteinEstimate: hasSupportiveProtein ? 12 : 14,
        nutritionStatus: 'Medium protein day',
        recommendation: hasSupportiveProtein
            ? 'Curd/milk helpful hai. Extra dal ya eggs mil sake toh add karo.'
            : 'Dal skip mat karna. Extra dal lo aur rice portion normal rakho.',
      );
    }

    if (hasHighCarb) {
      return ParsedMessDay(
        day: day,
        foodItems: foods,
        proteinEstimate: 8,
        nutritionStatus: 'Low protein day',
        recommendation: 'Milk, eggs ya soya chunks add karo.',
      );
    }

    return ParsedMessDay(
      day: day,
      foodItems: foods.isEmpty ? ['Menu item not recognized'] : foods,
      proteinEstimate: 10,
      nutritionStatus: 'Needs balance',
      recommendation: 'Protein unclear hai. Dal, paneer, eggs ya milk add karna smart rahega.',
    );
  }

  String _goodProteinRecommendation(String normalized) {
    if (normalized.contains('rajma')) {
      return 'Rajma skip mat karna. Extra rajma lo.';
    }
    if (normalized.contains('chole')) {
      return 'Chole extra lo, rice normal rakho.';
    }
    if (normalized.contains('paneer')) {
      return 'Paneer extra mile toh best.';
    }
    return 'Soya ka portion strong rakho. Budget-friendly protein win.';
  }

  bool _hasAny(String input, List<String> keywords) {
    return keywords.any((keyword) => input.contains(keyword));
  }
}
