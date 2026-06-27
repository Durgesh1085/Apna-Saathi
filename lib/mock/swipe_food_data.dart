class SwipeFoodItem {
  const SwipeFoodItem({
    required this.id,
    required this.emoji,
    required this.name,
    required this.category,
    required this.proteinGrams,
    required this.costRupees,
    required this.tag,
  });

  final String id;
  final String emoji;
  final String name;
  final String category;
  final int proteinGrams;
  final int costRupees;
  final String tag;
}

const swipeFoodItems = [
  SwipeFoodItem(
    id: 'boiled_egg',
    emoji: '🥚',
    name: 'Boiled Egg',
    category: 'Protein',
    proteinGrams: 6,
    costRupees: 7,
    tag: 'High Protein',
  ),
  SwipeFoodItem(
    id: 'paneer',
    emoji: '🧀',
    name: 'Paneer',
    category: 'Protein',
    proteinGrams: 18,
    costRupees: 70,
    tag: 'High Protein',
  ),
  SwipeFoodItem(
    id: 'rajma',
    emoji: '🫘',
    name: 'Rajma',
    category: 'Meal',
    proteinGrams: 15,
    costRupees: 55,
    tag: 'Budget Friendly',
  ),
  SwipeFoodItem(
    id: 'dal',
    emoji: '🍲',
    name: 'Dal',
    category: 'Meal',
    proteinGrams: 12,
    costRupees: 35,
    tag: 'Mess Common',
  ),
  SwipeFoodItem(
    id: 'roti',
    emoji: '🫓',
    name: 'Roti',
    category: 'Staple',
    proteinGrams: 3,
    costRupees: 8,
    tag: 'Budget Friendly',
  ),
  SwipeFoodItem(
    id: 'rice',
    emoji: '🍚',
    name: 'Rice',
    category: 'Staple',
    proteinGrams: 4,
    costRupees: 25,
    tag: 'Mess Common',
  ),
  SwipeFoodItem(
    id: 'idli',
    emoji: '🍽️',
    name: 'Idli',
    category: 'South Indian',
    proteinGrams: 6,
    costRupees: 30,
    tag: 'Budget Friendly',
  ),
  SwipeFoodItem(
    id: 'dosa',
    emoji: '🥞',
    name: 'Dosa',
    category: 'South Indian',
    proteinGrams: 7,
    costRupees: 45,
    tag: 'Street Food',
  ),
  SwipeFoodItem(
    id: 'samosa',
    emoji: '🥟',
    name: 'Samosa',
    category: 'Snack',
    proteinGrams: 4,
    costRupees: 15,
    tag: 'Street Food',
  ),
  SwipeFoodItem(
    id: 'milk',
    emoji: '🥛',
    name: 'Milk',
    category: 'Protein',
    proteinGrams: 8,
    costRupees: 30,
    tag: 'High Protein',
  ),
  SwipeFoodItem(
    id: 'banana',
    emoji: '🍌',
    name: 'Banana',
    category: 'Fruit',
    proteinGrams: 1,
    costRupees: 10,
    tag: 'Budget Friendly',
  ),
  SwipeFoodItem(
    id: 'soya_chunks',
    emoji: '🌱',
    name: 'Soya Chunks',
    category: 'Protein',
    proteinGrams: 26,
    costRupees: 25,
    tag: 'High Protein',
  ),
];
