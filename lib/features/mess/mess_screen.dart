import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/user_profile.dart';
import '../../core/providers/profile_provider.dart';
import '../../core/widgets/animated_background.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/coming_soon_modal.dart';
import '../../core/widgets/empty_state.dart';
import '../../mock/mock_mess_parser_service.dart';

class MessScreen extends StatefulWidget {
  const MessScreen({super.key});

  @override
  State<MessScreen> createState() => _MessScreenState();
}

class _MessScreenState extends State<MessScreen> {
  static const _parser = MockMessParserService();
  static const _sampleMenu = '''Monday: Rajma, Rice, Roti, Aloo Gobi
Tuesday: Kadhi, Rice, Roti
Wednesday: Dal, Rice, Bhindi
Thursday: Paneer Sabzi, Roti, Rice
Friday: Chole, Rice, Salad
Saturday: Aloo Paratha, Curd
Sunday: Poori, Sabzi, Halwa''';

  final _menuController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _menuController.text = context.read<ProfileProvider>().profile.rawMessMenuText;
    _menuController.addListener(_onMenuTextChanged);
  }

  @override
  void dispose() {
    _menuController.removeListener(_onMenuTextChanged);
    _menuController.dispose();
    super.dispose();
  }

  void _onMenuTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _parseMenu({bool saveAfterParse = false}) async {
    final rawText = _menuController.text.trim();
    if (rawText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mess menu paste/type kar do pehle.')),
      );
      return;
    }

    final parsedMenu = _parser.parseMessMenuMock(rawText);
    final provider = context.read<ProfileProvider>();
    await provider.saveProfile(
      provider.profile.copyWith(
        rawMessMenuText: rawText,
        parsedMessMenu: parsedMenu,
        messMenuLastUpdated: DateTime.now(),
      ),
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saveAfterParse ? 'Mess menu saved locally.' : 'Menu parsed with mock AI.',
        ),
      ),
    );
  }

  Future<void> _saveMenu() async {
    await _parseMenu(saveAfterParse: true);
  }

  void _useSampleMenu() {
    _menuController.text = _sampleMenu;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sample hostel menu added.')),
    );
  }

  Future<void> _clearMenu() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear menu?'),
          content: const Text(
            'Saved mess menu aur parsed cards clear ho jayenge.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (shouldClear != true || !mounted) {
      return;
    }

    _menuController.clear();
    final provider = context.read<ProfileProvider>();
    await provider.saveProfile(
      provider.profile.copyWith(
        rawMessMenuText: '',
        parsedMessMenu: const [],
        clearMessMenuLastUpdated: true,
      ),
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mess menu cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final parsedMenu = profile.parsedMessMenu;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
            children: [
              const _MessHeader(),
              const SizedBox(height: 16),
              _WeeklyMenuInputCard(
                controller: _menuController,
                onParse: () {
                  _parseMenu();
                },
                onSave: () {
                  _saveMenu();
                },
                onPhoto: () => ComingSoonModal.show(
                  context,
                  title: 'Upload Mess Photo',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _useSampleMenu,
                icon: const Icon(Icons.auto_fix_high_rounded),
                label: const Text('Use Sample Hostel Menu'),
              ),
              const SizedBox(height: 16),
              if (parsedMenu.isNotEmpty) ...[
                _AnimatedMessSection(
                  child: _TodayStrategyCard(
                    text: _parser.todayStrategy(parsedMenu),
                  ),
                ),
                const SizedBox(height: 16),
                _AnimatedMessSection(
                  child: _ParsedWeeklyMenuSection(days: parsedMenu),
                ),
                const SizedBox(height: 16),
              ] else ...[
                EmptyState(
                  icon: Icons.restaurant_menu_rounded,
                  title: 'No mess menu parsed yet',
                  message:
                      'Paste your weekly mess menu or use the sample hostel menu to see day-wise guidance.',
                  actionLabel: 'Use sample menu',
                  onAction: _useSampleMenu,
                ),
                const SizedBox(height: 16),
              ],
              _FutureMessActions(
                onPhoto: () => ComingSoonModal.show(
                  context,
                  title: 'Upload Mess Photo',
                ),
                onAskAi: () => ComingSoonModal.show(
                  context,
                  title: 'Ask AI About Mess',
                ),
                onShare: () => ComingSoonModal.show(
                  context,
                  title: 'Share Menu with Friends',
                ),
                onEdit: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Edit day menu coming in next phase.'),
                    ),
                  );
                },
                onClear: parsedMenu.isEmpty && _menuController.text.trim().isEmpty
                    ? null
                    : _clearMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessHeader extends StatelessWidget {
  const _MessHeader();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Mess Menu', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Mess food ko smartly use karte hain.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            'Mock Mess Intelligence',
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _WeeklyMenuInputCard extends StatelessWidget {
  const _WeeklyMenuInputCard({
    required this.controller,
    required this.onParse,
    required this.onSave,
    required this.onPhoto,
  });

  final TextEditingController controller;
  final VoidCallback onParse;
  final VoidCallback onSave;
  final VoidCallback onPhoto;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weekly Menu Input', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            minLines: 5,
            maxLines: 9,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: 'Example: Monday: Rajma, Rice, Roti, Aloo Gobi',
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onParse,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const Text('Parse with AI'),
              ),
              OutlinedButton.icon(
                onPressed: onSave,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Menu'),
              ),
              TextButton.icon(
                onPressed: onPhoto,
                icon: const Icon(Icons.photo_camera_back_outlined),
                label: const Text('Upload Mess Photo'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodayStrategyCard extends StatelessWidget {
  const _TodayStrategyCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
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
          Text(
            'Today\u2019s Mess Strategy',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withOpacity(0.82),
                ),
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
        ],
      ),
    );
  }
}

class _ParsedWeeklyMenuSection extends StatelessWidget {
  const _ParsedWeeklyMenuSection({required this.days});

  final List<ParsedMessDay> days;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Parsed Weekly Menu', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          ...days.map(
            (day) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MessDayCard(day: day),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessDayCard extends StatelessWidget {
  const _MessDayCard({required this.day});

  final ParsedMessDay day;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(day.nutritionStatus);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.38)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  day.day,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                      ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  day.nutritionStatus,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: day.foodItems
                .map(
                  (food) => Chip(
                    avatar: const Icon(Icons.restaurant_rounded, size: 16),
                    label: Text(food),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.fitness_center_rounded, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                'Protein: ~${day.proteinEstimate}g',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            day.recommendation,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    if (status.contains('Good')) {
      return const Color(0xFF10B981);
    }
    if (status.contains('Medium')) {
      return Colors.amber.shade700;
    }
    return const Color(0xFFEF4444);
  }
}

class _FutureMessActions extends StatelessWidget {
  const _FutureMessActions({
    required this.onPhoto,
    required this.onAskAi,
    required this.onShare,
    required this.onEdit,
    required this.onClear,
  });

  final VoidCallback onPhoto;
  final VoidCallback onAskAi;
  final VoidCallback onShare;
  final VoidCallback onEdit;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _MessAction('Upload Mess Photo', Icons.photo_camera_back_outlined, onPhoto),
      _MessAction('Ask AI About Mess', Icons.auto_awesome_rounded, onAskAi),
      _MessAction('Share Menu', Icons.ios_share_rounded, onShare),
      _MessAction('Edit Day Menu', Icons.edit_calendar_rounded, onEdit),
      _MessAction('Clear Menu', Icons.delete_outline_rounded, onClear),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Future Ready Actions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          ...actions.map(
            (action) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: action.onTap,
                  icon: Icon(action.icon),
                  label: Text(action.label),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessAction {
  const _MessAction(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
}

class _AnimatedMessSection extends StatelessWidget {
  const _AnimatedMessSection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 360),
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
