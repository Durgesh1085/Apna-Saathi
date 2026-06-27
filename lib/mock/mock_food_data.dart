import 'package:flutter/material.dart';

class MockMeal {
  const MockMeal({
    required this.title,
    required this.reason,
    required this.protein,
    required this.price,
  });

  final String title;
  final String reason;
  final int protein;
  final int price;
}

class MockAction {
  const MockAction({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

const mockMeals = [
  MockMeal(
    title: 'Paneer bhurji + 2 roti',
    reason: 'Protein solid, budget bhi manageable. Mess mein roti mil jaaye toh sorted.',
    protein: 28,
    price: 90,
  ),
  MockMeal(
    title: 'Egg rice bowl',
    reason: 'Fast, filling, gym day ke baad ka practical jugaad.',
    protein: 24,
    price: 75,
  ),
  MockMeal(
    title: 'Dal khichdi + curd',
    reason: 'Light scene, stomach-friendly, late night ke liye safe pick.',
    protein: 18,
    price: 60,
  ),
];

const mockActions = [
  MockAction(label: 'Upload Food Photo', icon: Icons.add_a_photo_outlined),
  MockAction(label: 'Voice Log', icon: Icons.mic_none_rounded),
  MockAction(label: 'Ask AI', icon: Icons.auto_awesome),
  MockAction(label: 'Notifications', icon: Icons.notifications_none_rounded),
  MockAction(label: 'Mess Photo Upload', icon: Icons.photo_camera_back_outlined),
  MockAction(label: 'Fitness Mode', icon: Icons.fitness_center_rounded),
  MockAction(label: 'Weekly Review', icon: Icons.insights_rounded),
];
