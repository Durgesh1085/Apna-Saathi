import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/user_profile.dart';
import '../../core/providers/profile_provider.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/animated_background.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/coming_soon_modal.dart';
import '../../core/widgets/primary_button.dart';
import '../welcome/welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.themeController,
    super.key,
  });

  final ThemeController themeController;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _mealReminders = true;
  bool _budgetWarnings = true;
  bool _proteinReminders = false;
  bool _weeklyReviewReminder = true;

  final _goals = const [
    'Muscle Gain',
    'Fat Loss',
    'Weight Gain',
    'Maintain Weight',
    'General Health',
  ];

  final _foodPreferences = const [
    'Vegetarian',
    'Eggitarian',
    'Non-Vegetarian',
  ];

  final _lifestyles = const [
    'College Student',
    'Hostel Student',
    'PG Resident',
    'Working Professional',
    'Flat / Self-cooking',
  ];

  Future<void> _editProfile(UserProfile profile) async {
    final provider = context.read<ProfileProvider>();
    final name = TextEditingController(text: profile.name);
    final age = TextEditingController(text: profile.age?.toString() ?? '');
    final height =
        TextEditingController(text: profile.height?.round().toString() ?? '');
    final weight =
        TextEditingController(text: profile.weight?.round().toString() ?? '');
    final budget =
        TextEditingController(text: profile.monthlyBudget?.toString() ?? '');
    var lifestyle =
        profile.lifestyle.isEmpty ? _lifestyles.first : profile.lifestyle;
    var goal = profile.goal.isEmpty ? _goals.first : profile.goal;
    var preference = profile.foodPreference.isEmpty
        ? _foodPreferences.first
        : profile.foodPreference;
    String? nameError;
    String? ageError;
    String? heightError;
    String? weightError;
    String? budgetError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return _SheetFrame(
              title: 'Edit Profile',
              child: Column(
                children: [
                  _SheetTextField(
                    controller: name,
                    label: 'Name',
                    errorText: nameError,
                  ),
                  _TwoFields(
                    first: _SheetTextField(
                      controller: age,
                      label: 'Age',
                      hintText: 'Example: 21',
                      errorText: ageError,
                    ),
                    second: _SheetTextField(
                      controller: height,
                      label: 'Height (cm)',
                      hintText: 'Example: 170',
                      errorText: heightError,
                    ),
                  ),
                  _TwoFields(
                    first: _SheetTextField(
                      controller: weight,
                      label: 'Weight kg',
                      hintText: 'Example: 65',
                      errorText: weightError,
                    ),
                    second: _SheetTextField(
                      controller: budget,
                      label: 'Monthly budget',
                      hintText: 'Example: 3000',
                      errorText: budgetError,
                    ),
                  ),
                  _DropdownField(
                    label: 'Lifestyle',
                    value: lifestyle,
                    values: _lifestyles,
                    onChanged: (value) =>
                        setSheetState(() => lifestyle = value),
                  ),
                  _DropdownField(
                    label: 'Goal',
                    value: goal,
                    values: _goals,
                    onChanged: (value) => setSheetState(() => goal = value),
                  ),
                  _DropdownField(
                    label: 'Food preference',
                    value: preference,
                    values: _foodPreferences,
                    onChanged: (value) =>
                        setSheetState(() => preference = value),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Save Profile',
                    icon: Icons.check_rounded,
                    onPressed: () async {
                      FocusManager.instance.primaryFocus?.unfocus();

                      final parsedName = name.text.trim();
                      final parsedAge = int.tryParse(age.text.trim());
                      final parsedHeight = double.tryParse(height.text.trim());
                      final parsedWeight = double.tryParse(weight.text.trim());
                      final parsedBudget = int.tryParse(budget.text.trim());

                      final nextNameError = parsedName.isEmpty
                          ? 'Naam daal do, app personal lagega.'
                          : null;
                      final nextAgeError =
                          parsedAge == null || parsedAge < 10 || parsedAge > 100
                              ? 'Valid age daalo.'
                              : null;
                      final nextHeightError = parsedHeight == null ||
                              parsedHeight < 100 ||
                              parsedHeight > 250
                          ? 'Height cm mein daalo, example: 170'
                          : null;
                      final nextWeightError = parsedWeight == null ||
                              parsedWeight < 25 ||
                              parsedWeight > 250
                          ? 'Valid weight kg mein daalo.'
                          : null;
                      final nextBudgetError =
                          parsedBudget == null || parsedBudget <= 0
                              ? 'Monthly budget daalna zaroori hai.'
                              : null;

                      if (nextNameError != null ||
                          nextAgeError != null ||
                          nextHeightError != null ||
                          nextWeightError != null ||
                          nextBudgetError != null) {
                        setSheetState(() {
                          nameError = nextNameError;
                          ageError = nextAgeError;
                          heightError = nextHeightError;
                          weightError = nextWeightError;
                          budgetError = nextBudgetError;
                        });
                        return;
                      }

                      final budgetValue = parsedBudget!;
                      final navigator = Navigator.of(sheetContext);
                      final updatedProfile = provider.profile.copyWith(
                        name: parsedName,
                        age: parsedAge,
                        height: parsedHeight,
                        weight: parsedWeight,
                        lifestyle: lifestyle,
                        goal: goal,
                        foodPreference: preference,
                        monthlyBudget: budgetValue,
                        dailyBudget: (budgetValue / 30).round(),
                      );

                      navigator.pop();
                      await provider.saveProfile(updatedProfile);
                      if (!mounted) {
                        return;
                      }
                      _snack('Profile updated locally.');
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    name.dispose();
    age.dispose();
    height.dispose();
    weight.dispose();
    budget.dispose();
  }

  Future<void> _changeGoal(UserProfile profile) async {
    await _selectOptionSheet(
      title: 'Change Goal',
      options: _goals,
      selected: profile.goal,
      onSelected: (goal) async {
        final provider = context.read<ProfileProvider>();
        await provider.saveProfile(provider.profile.copyWith(goal: goal));
        _snack('Goal updated.');
      },
    );
  }

  Future<void> _editBudget(UserProfile profile) async {
    final monthly = TextEditingController(
      text: profile.monthlyBudget?.toString() ?? '',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final value = int.tryParse(monthly.text.trim());
            final daily = value == null ? 0 : (value / 30).round();
            return _SheetFrame(
              title: 'Edit Budget',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: monthly,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setSheetState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Monthly budget',
                      prefixIcon: const Icon(Icons.currency_rupee_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    daily > 0
                        ? 'Daily budget: \u20B9$daily/day'
                        : 'Daily budget auto calculate hoga.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Save Budget',
                    icon: Icons.check_rounded,
                    onPressed: value == null || value <= 0
                        ? null
                        : () async {
                            final provider = context.read<ProfileProvider>();
                            await provider.saveProfile(
                              provider.profile.copyWith(
                                monthlyBudget: value,
                                dailyBudget: daily,
                              ),
                            );
                            if (!mounted) {
                              return;
                            }
                            Navigator.of(sheetContext).pop();
                            _snack('Budget updated.');
                          },
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    monthly.dispose();
  }

  Future<void> _editFoodPreference(UserProfile profile) async {
    await _selectOptionSheet(
      title: 'Edit Food Preference',
      options: _foodPreferences,
      selected: profile.foodPreference,
      onSelected: (preference) async {
        final provider = context.read<ProfileProvider>();
        await provider.saveProfile(
          provider.profile.copyWith(foodPreference: preference),
        );
        _snack('Food preference updated.');
      },
    );
  }

  Future<void> _selectOptionSheet({
    required String title,
    required List<String> options,
    required String selected,
    required Future<void> Function(String value) onSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return _SheetFrame(
          title: title,
          child: Column(
            children: options.map((option) {
              final isSelected = option == selected;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SelectableOption(
                  label: option,
                  selected: isSelected,
                  onTap: () async {
                    await onSelected(option);
                    if (mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _clearMealLogs() async {
    if (!await _confirm(
        'Clear meal logs?', 'All local meal logs will be removed.')) {
      return;
    }
    final provider = context.read<ProfileProvider>();
    await provider.saveProfile(
      provider.profile.copyWith(
        mealLogs: const [],
        todayConsumedProtein: 35,
        todaySpentAmount: 35,
      ),
    );
    _snack('Meal logs cleared.');
  }

  Future<void> _resetSwipePreferences() async {
    if (!await _confirm(
      'Reset swipe preferences?',
      'Taste game likes/dislikes will be removed.',
    )) {
      return;
    }
    final provider = context.read<ProfileProvider>();
    await provider.saveProfile(
      provider.profile.copyWith(
        swipePreferences: const [],
        swipeGameCompleted: false,
      ),
    );
    _snack('Swipe preferences reset.');
  }

  Future<void> _resetFullAppData() async {
    if (!await _confirm(
      'Reset full app data?',
      'This clears all local mock data and takes you back to Welcome.',
    )) {
      return;
    }
    await context.read<ProfileProvider>().resetProfile();
    await widget.themeController.reset();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      WelcomeScreen.routeName,
      (route) => false,
    );
  }

  Future<bool> _confirm(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _snack(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
            children: [
              _AnimatedSettingsCard(
                index: 0,
                child: _ProfileHeader(profile: profile),
              ),
              const SizedBox(height: 16),
              _AnimatedSettingsCard(
                index: 1,
                child: _ProfileDetailsCard(
                  profile: profile,
                  onEdit: () => _editProfile(profile),
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedSettingsCard(
                index: 2,
                child: _GoalSettingsCard(
                  goal: profile.goal,
                  onChange: () => _changeGoal(profile),
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedSettingsCard(
                index: 3,
                child: _BudgetSettingsCard(
                  profile: profile,
                  onEdit: () => _editBudget(profile),
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedSettingsCard(
                index: 4,
                child: _FoodPreferenceCard(
                  profile: profile,
                  onEdit: () => _editFoodPreference(profile),
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedSettingsCard(
                index: 5,
                child:
                    _ThemeSettingsCard(themeController: widget.themeController),
              ),
              const SizedBox(height: 16),
              _AnimatedSettingsCard(
                index: 6,
                child: _NotificationSettingsCard(
                  mealReminders: _mealReminders,
                  budgetWarnings: _budgetWarnings,
                  proteinReminders: _proteinReminders,
                  weeklyReviewReminder: _weeklyReviewReminder,
                  onMealChanged: (value) =>
                      setState(() => _mealReminders = value),
                  onBudgetChanged: (value) =>
                      setState(() => _budgetWarnings = value),
                  onProteinChanged: (value) =>
                      setState(() => _proteinReminders = value),
                  onWeeklyChanged: (value) =>
                      setState(() => _weeklyReviewReminder = value),
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedSettingsCard(
                index: 7,
                child: _AppDataCard(
                  onClearLogs: _clearMealLogs,
                  onResetSwipe: _resetSwipePreferences,
                  onResetAll: _resetFullAppData,
                ),
              ),
              const SizedBox(height: 16),
              _AnimatedSettingsCard(
                index: 8,
                child: _AboutCard(
                  onViewData: () => ComingSoonModal.show(
                    context,
                    title: 'View Data Usage',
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

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final name = profile.name.trim().isEmpty ? 'Foodie Friend' : profile.name;
    final goal = profile.goal.isEmpty ? 'Goal not set' : profile.goal;
    final lifestyle =
        profile.lifestyle.isEmpty ? 'Lifestyle not set' : profile.lifestyle;
    final preference = profile.foodPreference.isEmpty
        ? 'Preference not set'
        : profile.foodPreference;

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
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    Text(
                      name,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Apni food journey customize karo.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withOpacity(0.92),
                ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _WhiteChip(text: goal),
              _WhiteChip(text: lifestyle),
              _WhiteChip(text: preference),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailsCard extends StatelessWidget {
  const _ProfileDetailsCard({
    required this.profile,
    required this.onEdit,
  });

  final UserProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Name', profile.name.isEmpty ? 'Not set' : profile.name),
      ('Age', profile.age?.toString() ?? 'Not set'),
      ('Gender', profile.gender.isEmpty ? 'Not set' : profile.gender),
      (
        'Height',
        profile.height == null ? 'Not set' : '${profile.height!.round()} cm'
      ),
      (
        'Weight',
        profile.weight == null ? 'Not set' : '${profile.weight!.round()} kg'
      ),
      ('Lifestyle', profile.lifestyle.isEmpty ? 'Not set' : profile.lifestyle),
      ('Goal', profile.goal.isEmpty ? 'Not set' : profile.goal),
      (
        'Food preference',
        profile.foodPreference.isEmpty ? 'Not set' : profile.foodPreference
      ),
      (
        'Monthly budget',
        profile.monthlyBudget == null
            ? 'Not set'
            : '\u20B9${profile.monthlyBudget}'
      ),
      (
        'Daily budget',
        profile.dailyBudget == null ? 'Not set' : '\u20B9${profile.dailyBudget}'
      ),
    ];

    return _SettingsCard(
      title: 'Profile Details',
      icon: Icons.badge_outlined,
      child: Column(
        children: [
          ...rows.map((row) => _InfoRow(label: row.$1, value: row.$2)),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Edit Profile',
            icon: Icons.edit_rounded,
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}

class _GoalSettingsCard extends StatelessWidget {
  const _GoalSettingsCard({
    required this.goal,
    required this.onChange,
  });

  final String goal;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      title: 'Goal Settings',
      icon: Icons.flag_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(goal.isEmpty ? 'Goal not set' : goal,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onChange,
            icon: const Icon(Icons.swap_horiz_rounded),
            label: const Text('Change Goal'),
          ),
        ],
      ),
    );
  }
}

class _BudgetSettingsCard extends StatelessWidget {
  const _BudgetSettingsCard({
    required this.profile,
    required this.onEdit,
  });

  final UserProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      title: 'Budget Settings',
      icon: Icons.account_balance_wallet_rounded,
      child: Column(
        children: [
          _InfoRow(
            label: 'Monthly budget',
            value: profile.monthlyBudget == null
                ? 'Not set'
                : '\u20B9${profile.monthlyBudget}',
          ),
          _InfoRow(
            label: 'Daily budget',
            value: profile.dailyBudget == null
                ? 'Not set'
                : '\u20B9${profile.dailyBudget}',
          ),
          _InfoRow(
              label: 'Today spent', value: '\u20B9${profile.todaySpentAmount}'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Edit Budget'),
          ),
        ],
      ),
    );
  }
}

class _FoodPreferenceCard extends StatelessWidget {
  const _FoodPreferenceCard({
    required this.profile,
    required this.onEdit,
  });

  final UserProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final likedCount = profile.swipePreferences
        .where((preference) => preference.action == 'like')
        .length;

    return _SettingsCard(
      title: 'Food Preference',
      icon: Icons.restaurant_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(
            label: 'Preference',
            value: profile.foodPreference.isEmpty
                ? 'Not set'
                : profile.foodPreference,
          ),
          _InfoRow(
            label: 'Liked foods',
            value: likedCount.toString(),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: profile.tasteTags.isEmpty
                ? [const Chip(label: Text('No taste tags yet'))]
                : profile.tasteTags
                    .map((tag) => Chip(label: Text(tag)))
                    .toList(),
          ),
          const SizedBox(height: 12),
          if (likedCount == 0) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color:
                      Theme.of(context).colorScheme.outline.withOpacity(0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.swipe_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No swipe likes yet. Play the Food Taste Game to build better preference hints.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.tune_rounded),
            label: const Text('Edit Food Preference'),
          ),
        ],
      ),
    );
  }
}

class _ThemeSettingsCard extends StatelessWidget {
  const _ThemeSettingsCard({required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      title: 'Theme Settings',
      icon: Icons.palette_outlined,
      child: AnimatedBuilder(
        animation: themeController,
        builder: (context, _) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.phone_android_rounded),
                ),
              ],
              selected: {themeController.themeMode},
              onSelectionChanged: (selection) {
                themeController.setThemeMode(selection.first);
              },
            ),
          );
        },
      ),
    );
  }
}

class _NotificationSettingsCard extends StatelessWidget {
  const _NotificationSettingsCard({
    required this.mealReminders,
    required this.budgetWarnings,
    required this.proteinReminders,
    required this.weeklyReviewReminder,
    required this.onMealChanged,
    required this.onBudgetChanged,
    required this.onProteinChanged,
    required this.onWeeklyChanged,
  });

  final bool mealReminders;
  final bool budgetWarnings;
  final bool proteinReminders;
  final bool weeklyReviewReminder;
  final ValueChanged<bool> onMealChanged;
  final ValueChanged<bool> onBudgetChanged;
  final ValueChanged<bool> onProteinChanged;
  final ValueChanged<bool> onWeeklyChanged;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      title: 'Notification Settings',
      icon: Icons.notifications_none_rounded,
      child: Column(
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Meal reminders'),
            value: mealReminders,
            onChanged: onMealChanged,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Budget warnings'),
            value: budgetWarnings,
            onChanged: onBudgetChanged,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Protein reminders'),
            value: proteinReminders,
            onChanged: onProteinChanged,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Weekly review reminder'),
            value: weeklyReviewReminder,
            onChanged: onWeeklyChanged,
          ),
          Text(
            'Notifications will connect later.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _AppDataCard extends StatelessWidget {
  const _AppDataCard({
    required this.onClearLogs,
    required this.onResetSwipe,
    required this.onResetAll,
  });

  final VoidCallback onClearLogs;
  final VoidCallback onResetSwipe;
  final VoidCallback onResetAll;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      title: 'App Data',
      icon: Icons.storage_rounded,
      child: Column(
        children: [
          _FullWidthButton(
            label: 'Clear Meal Logs',
            icon: Icons.cleaning_services_rounded,
            onTap: onClearLogs,
          ),
          _FullWidthButton(
            label: 'Reset Swipe Preferences',
            icon: Icons.swipe_rounded,
            onTap: onResetSwipe,
          ),
          _FullWidthButton(
            label: 'Reset Full App Data',
            icon: Icons.warning_amber_rounded,
            destructive: true,
            onTap: onResetAll,
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.onViewData});

  final VoidCallback onViewData;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      title: 'Privacy / About',
      icon: Icons.info_outline_rounded,
      child: Column(
        children: [
          const _InfoRow(label: 'App version', value: 'MVP 1.0'),
          const _InfoRow(label: 'Data mode', value: 'Local mock data'),
          const _InfoRow(label: 'Backend', value: 'Not connected yet'),
          const _InfoRow(label: 'AI', value: 'Mock parser only'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onViewData,
            icon: const Icon(Icons.privacy_tip_outlined),
            label: const Text('View Data Usage'),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    Theme.of(context).colorScheme.primary.withOpacity(0.12),
                child: Icon(icon, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child:
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _WhiteChip extends StatelessWidget {
  const _WhiteChip({required this.text});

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
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _SelectableOption extends StatelessWidget {
  const _SelectableOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline,
          width: selected ? 2 : 1,
        ),
      ),
      icon: Icon(
        selected ? Icons.check_circle_rounded : Icons.circle_outlined,
      ),
      label: Text(label),
    );
  }
}

class _FullWidthButton extends StatelessWidget {
  const _FullWidthButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? const Color(0xFFEF4444) : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onTap,
          style: color == null
              ? null
              : OutlinedButton.styleFrom(foregroundColor: color),
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _SheetTextField extends StatelessWidget {
  const _SheetTextField({
    required this.controller,
    required this.label,
    this.hintText,
    this.errorText,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType:
            label == 'Name' ? TextInputType.text : TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          errorText: errorText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
    );
  }
}

class _TwoFields extends StatelessWidget {
  const _TwoFields({
    required this.first,
    required this.second,
  });

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        ),
        items: values
            .map(
              (item) => DropdownMenuItem(
                value: item,
                child: Text(item, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: (value) {
          if (value != null) {
            onChanged(value);
          }
        },
      ),
    );
  }
}

class _AnimatedSettingsCard extends StatelessWidget {
  const _AnimatedSettingsCard({
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 360 + (index * 60)),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
