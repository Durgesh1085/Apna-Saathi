import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/user_profile.dart';
import '../../core/providers/profile_provider.dart';
import '../../core/widgets/animated_background.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/primary_button.dart';
import '../swipe/swipe_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const routeName = '/onboarding';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _stepCount = 7;

  final _pageController = PageController();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _budgetController = TextEditingController();
  final _otherAllergyController = TextEditingController();

  int _currentStep = 0;
  String _gender = '';
  String _lifestyle = '';
  String _goal = '';
  String _foodPreference = '';
  final Set<String> _foodAccess = {};
  final Set<String> _tasteTags = {};
  final Set<String> _allergies = {};

  final _lifestyles = const [
    'College Student',
    'Hostel Student',
    'PG Resident',
    'Working Professional',
    'Flat / Self-cooking',
  ];

  final _foodAccessOptions = const [
    'Mess available',
    'Can cook',
    'Egg shop nearby',
    'Milk available',
    'Grocery nearby',
    'Uses food delivery sometimes',
  ];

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

  final _tasteOptions = const [
    'Likes spicy food',
    'Likes street food',
    'Likes South Indian',
    'Likes homemade food',
    'Avoids oily food',
  ];

  final _allergyOptions = const [
    'Milk',
    'Peanut',
    'Soy',
    'Gluten',
    'Spicy food',
    'Paneer',
    'Egg',
    'Non-veg',
    'None',
  ];

  int get _dailyBudget {
    final monthly = int.tryParse(_budgetController.text.trim()) ?? 0;
    return monthly <= 0 ? 0 : (monthly / 30).round();
  }

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>().profile;
    _hydrate(profile);
    _budgetController.addListener(() => setState(() {}));
  }

  void _hydrate(UserProfile profile) {
    _nameController.text = profile.name;
    _ageController.text = profile.age?.toString() ?? '';
    _heightController.text = profile.height?.round().toString() ?? '';
    _weightController.text = profile.weight?.round().toString() ?? '';
    _budgetController.text = profile.monthlyBudget?.toString() ?? '';
    _otherAllergyController.text = profile.otherAllergy;
    _gender = profile.gender;
    _lifestyle = profile.lifestyle;
    _goal = profile.goal;
    _foodPreference = profile.foodPreference;
    _foodAccess.addAll(profile.foodAccess);
    _tasteTags.addAll(profile.tasteTags);
    _allergies.addAll(profile.allergies);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _budgetController.dispose();
    _otherAllergyController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_nameController.text.trim().isEmpty) {
          _showMessage('Naam daal do, app personal lagega.');
          return false;
        }
        final age = int.tryParse(_ageController.text.trim());
        if (age == null || age < 10 || age > 90) {
          _showMessage('Age valid daalo, phir plan smart banega.');
          return false;
        }
        final height = double.tryParse(_heightController.text.trim());
        if (height == null || height < 90 || height > 230) {
          _showMessage('Height cm mein valid daalo.');
          return false;
        }
        final weight = double.tryParse(_weightController.text.trim());
        if (weight == null || weight < 25 || weight > 220) {
          _showMessage('Weight kg mein valid daalo.');
          return false;
        }
        return true;
      case 1:
        if (_lifestyle.isEmpty) {
          _showMessage('Apna lifestyle select karo.');
          return false;
        }
        return true;
      case 3:
        if (_goal.isEmpty) {
          _showMessage('Apna goal select karo.');
          return false;
        }
        return true;
      case 4:
        if (_foodPreference.isEmpty) {
          _showMessage('Food preference select karo.');
          return false;
        }
        return true;
      case 5:
        final budget = int.tryParse(_budgetController.text.trim());
        if (budget == null || budget <= 0) {
          _showMessage('Monthly budget daalna zaroori hai.');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  Future<void> _goNext() async {
    if (!_validateCurrentStep()) {
      return;
    }

    if (_currentStep == _stepCount - 1) {
      await _finishOnboarding();
      return;
    }

    setState(() => _currentStep += 1);
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _goBack() async {
    if (_currentStep == 0) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _currentStep -= 1);
    await _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finishOnboarding() async {
    for (var step = 0; step < _stepCount; step++) {
      _currentStep = step;
      if (!_validateCurrentStep()) {
        setState(() {});
        _pageController.jumpToPage(step);
        return;
      }
    }

    final monthlyBudget = int.parse(_budgetController.text.trim());
    final allergies = {..._allergies};
    final otherAllergy = _otherAllergyController.text.trim();
    if (otherAllergy.isNotEmpty) {
      allergies.add(otherAllergy);
    }

    final profile = UserProfile(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      gender: _gender,
      height: double.parse(_heightController.text.trim()),
      weight: double.parse(_weightController.text.trim()),
      lifestyle: _lifestyle,
      foodAccess: _foodAccess.toList(),
      goal: _goal,
      foodPreference: _foodPreference,
      tasteTags: _tasteTags.toList(),
      monthlyBudget: monthlyBudget,
      dailyBudget: (monthlyBudget / 30).round(),
      allergies: allergies.toList(),
      otherAllergy: otherAllergy,
      onboardingCompleted: true,
    );

    await context.read<ProfileProvider>().saveProfile(profile);

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil(
      SwipeScreen.routeName,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: _goBack,
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Create your food plan',
                            style: textTheme.titleLarge,
                          ),
                        ),
                        Text(
                          '${_currentStep + 1}/$_stepCount',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: (_currentStep + 1) / _stepCount,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StepBody(
                      title: 'Basic Info',
                      subtitle: 'Thoda intro de do, suggestions personal feel karenge.',
                      child: _basicInfoStep(),
                    ),
                    _StepBody(
                      title: 'Lifestyle',
                      subtitle: 'Tumhara daily food scene kaisa hai?',
                      child: _singleSelectGrid(_lifestyles, _lifestyle, (value) {
                        setState(() => _lifestyle = value);
                      }),
                    ),
                    _StepBody(
                      title: 'Food Access',
                      subtitle: 'Jo available hai woh batao, app practical rahega.',
                      child: _multiChipWrap(_foodAccessOptions, _foodAccess),
                    ),
                    _StepBody(
                      title: 'Goal',
                      subtitle: 'Khaana goal ke hisaab se guide hoga.',
                      child: _singleSelectGrid(_goals, _goal, (value) {
                        setState(() => _goal = value);
                      }),
                    ),
                    _StepBody(
                      title: 'Food Preference',
                      subtitle: 'Taste aur restrictions ko respect karenge.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _singleSelectGrid(
                            _foodPreferences,
                            _foodPreference,
                            (value) => setState(() => _foodPreference = value),
                          ),
                          const SizedBox(height: 18),
                          const _SectionLabel('Taste tags'),
                          const SizedBox(height: 10),
                          _multiChipWrap(_tasteOptions, _tasteTags),
                        ],
                      ),
                    ),
                    _StepBody(
                      title: 'Budget',
                      subtitle: 'Monthly budget se daily food range calculate hoga.',
                      child: _budgetStep(),
                    ),
                    _StepBody(
                      title: 'Allergies / Avoid Food',
                      subtitle: 'Jo avoid karna hai, yahin mark kar do.',
                      child: _allergyStep(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: PrimaryButton(
                  label: _currentStep == _stepCount - 1
                      ? 'Create My Food Plan'
                      : 'Next',
                  icon: _currentStep == _stepCount - 1
                      ? Icons.check_circle_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: _goNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _basicInfoStep() {
    return Column(
      children: [
        _AppTextField(
          controller: _nameController,
          label: 'Name',
          icon: Icons.person_outline_rounded,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _AppTextField(
                controller: _ageController,
                label: 'Age',
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                value: _gender.isEmpty ? null : _gender,
                decoration: _inputDecoration(
                  context,
                  label: 'Gender',
                  icon: Icons.wc_rounded,
                ),
                items: const ['Male', 'Female', 'Other', 'Prefer not to say']
                    .map(
                      (gender) => DropdownMenuItem(
                        value: gender,
                        child: Text(
                          gender,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() => _gender = value ?? '');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _AppTextField(
                controller: _heightController,
                label: 'Height cm',
                icon: Icons.height_rounded,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AppTextField(
                controller: _weightController,
                label: 'Weight kg',
                icon: Icons.monitor_weight_outlined,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _budgetStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AppTextField(
          controller: _budgetController,
          label: 'Monthly food budget',
          icon: Icons.currency_rupee_rounded,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.all(16),
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.95),
              Colors.amber.shade600,
            ],
          ),
          child: Text(
            _dailyBudget > 0
                ? '₹${_budgetController.text.trim()}/month ≈ ₹$_dailyBudget/day'
                : 'Budget daalte hi daily estimate dikhega.',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [2000, 3000, 4000, 5000, 6000].map((amount) {
            final selected = _budgetController.text == amount.toString();
            return ChoiceChip(
              label: Text('₹$amount'),
              selected: selected,
              onSelected: (_) {
                _budgetController.text = amount.toString();
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _allergyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _multiChipWrap(
          _allergyOptions,
          _allergies,
          onToggle: (option) {
            setState(() {
              if (option == 'None') {
                _allergies
                  ..clear()
                  ..add('None');
                return;
              }

              _allergies.remove('None');
              if (_allergies.contains(option)) {
                _allergies.remove(option);
              } else {
                _allergies.add(option);
              }
            });
          },
        ),
        const SizedBox(height: 16),
        _AppTextField(
          controller: _otherAllergyController,
          label: 'Other',
          icon: Icons.edit_note_rounded,
        ),
      ],
    );
  }

  Widget _singleSelectGrid(
    List<String> options,
    String selectedValue,
    ValueChanged<String> onSelected,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: options.map((option) {
            final selected = option == selectedValue;
            return SizedBox(
              width: constraints.maxWidth > 420
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth,
              child: _SelectableCard(
                label: option,
                selected: selected,
                onTap: () => onSelected(option),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _multiChipWrap(
    List<String> options,
    Set<String> selectedValues, {
    ValueChanged<String>? onToggle,
  }) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((option) {
        return FilterChip(
          label: Text(option),
          selected: selectedValues.contains(option),
          onSelected: (_) {
            if (onToggle != null) {
              onToggle(option);
              return;
            }

            setState(() {
              if (selectedValues.contains(option)) {
                selectedValues.remove(option);
              } else {
                selectedValues.add(option);
              }
            });
          },
        );
      }).toList(),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.82),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }
}

class _StepBody extends StatelessWidget {
  const _StepBody({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(title, style: textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(subtitle, style: textTheme.bodyLarge),
        const SizedBox(height: 22),
        AppCard(child: child),
      ],
    );
  }
}

class _SelectableCard extends StatelessWidget {
  const _SelectableCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      child: Material(
        color: selected
            ? colorScheme.primary.withOpacity(0.14)
            : colorScheme.surface.withOpacity(0.90),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected
                    ? colorScheme.primary
                    : colorScheme.outline.withOpacity(0.45),
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.onSurface.withOpacity(0.42),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 17,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppTextField extends StatelessWidget {
  const _AppTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.82),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}
