import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/user_profile.dart';
import '../../core/providers/profile_provider.dart';
import '../../core/widgets/animated_background.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/coming_soon_modal.dart';
import '../../mock/mock_food_parser_service.dart';

class LoggerScreen extends StatefulWidget {
  const LoggerScreen({super.key});

  @override
  State<LoggerScreen> createState() => _LoggerScreenState();
}

class _LoggerScreenState extends State<LoggerScreen> {
  static const _parser = MockFoodParserService();

  final _inputController = TextEditingController();
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMealLog() async {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kya khaya woh type kar do.')),
      );
      return;
    }

    final parsedLog = _parser.parseMealMock(input);
    final provider = context.read<ProfileProvider>();
    final profile = provider.profile;
    final updatedLogs = [...profile.mealLogs, parsedLog];

    await provider.saveProfile(
      profile.copyWith(
        mealLogs: updatedLogs,
        todayConsumedProtein:
            profile.todayConsumedProtein + parsedLog.protein,
        todaySpentAmount: profile.todaySpentAmount + parsedLog.cost,
      ),
    );

    _inputController.clear();
    _focusNode.requestFocus();
    _scrollToBottom();
  }

  Future<void> _clearChat() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear chat?'),
          content: const Text(
            'Meal logs clear ho jayenge. This only affects local mock data.',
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

    final provider = context.read<ProfileProvider>();
    await provider.saveProfile(
      provider.profile.copyWith(
        mealLogs: const [],
        todayConsumedProtein: 35,
        todaySpentAmount: 35,
      ),
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chat cleared locally.')),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final logs = context.watch<ProfileProvider>().profile.mealLogs;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              _LoggerHeader(onClear: logs.isEmpty ? null : _clearChat),
              _QuickLoggerActions(
                onTextLog: () => _focusNode.requestFocus(),
                onImageLog: () => ComingSoonModal.show(
                  context,
                  title: 'Image Log',
                ),
                onVoiceLog: () => ComingSoonModal.show(
                  context,
                  title: 'Voice Log',
                ),
                onClear: logs.isEmpty ? null : _clearChat,
              ),
              Expanded(
                child: logs.isEmpty
                    ? const _EmptyLoggerState()
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                        itemCount: logs.length,
                        itemBuilder: (context, index) {
                          final log = logs[index];
                          return _ChatLogPair(
                            key: ValueKey('${log.timestamp.toIso8601String()}-$index'),
                            log: log,
                            index: index,
                          );
                        },
                      ),
              ),
              _InputBar(
                controller: _inputController,
                focusNode: _focusNode,
                onSend: _sendMealLog,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoggerHeader extends StatelessWidget {
  const _LoggerHeader({required this.onClear});

  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Food Logger', style: textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Type what you ate. AI will estimate macros + cost.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'Mock AI Parser',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Clear Chat',
            onPressed: onClear,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}

class _QuickLoggerActions extends StatelessWidget {
  const _QuickLoggerActions({
    required this.onTextLog,
    required this.onImageLog,
    required this.onVoiceLog,
    required this.onClear,
  });

  final VoidCallback onTextLog;
  final VoidCallback onImageLog;
  final VoidCallback onVoiceLog;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        children: [
          _ActionChipButton(
            label: 'Text Log',
            icon: Icons.edit_note_rounded,
            onTap: onTextLog,
          ),
          _ActionChipButton(
            label: 'Image Log',
            icon: Icons.add_a_photo_outlined,
            onTap: onImageLog,
          ),
          _ActionChipButton(
            label: 'Voice Log',
            icon: Icons.mic_none_rounded,
            onTap: onVoiceLog,
          ),
          _ActionChipButton(
            label: 'Clear Chat',
            icon: Icons.cleaning_services_rounded,
            onTap: onClear,
          ),
        ],
      ),
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  const _ActionChipButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ActionChip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        onPressed: onTap,
      ),
    );
  }
}

class _EmptyLoggerState extends StatelessWidget {
  const _EmptyLoggerState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                size: 42,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 14),
              Text(
                'Start with something simple',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Try: "Ate 2 samosas and chai" or "Had dal roti and rice".',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatLogPair extends StatelessWidget {
  const _ChatLogPair({
    required this.log,
    required this.index,
    super.key,
  });

  final MealLogEntry log;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AnimatedBubble(
          fromRight: true,
          delay: index * 40,
          child: _UserBubble(text: log.userInput),
        ),
        const SizedBox(height: 10),
        _AnimatedBubble(
          fromRight: false,
          delay: 120 + (index * 40),
          child: _AiBubble(log: log),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _AnimatedBubble extends StatelessWidget {
  const _AnimatedBubble({
    required this.child,
    required this.fromRight,
    required this.delay,
  });

  final Widget child;
  final bool fromRight;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 260 + delay.clamp(0, 180).toInt()),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset((fromRight ? 36 : -36) * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(6),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _AiBubble extends StatelessWidget {
  const _AiBubble({required this.log});

  final MealLogEntry log;

  @override
  Widget build(BuildContext context) {
    final budgetColor = log.cost <= 40
        ? const Color(0xFF10B981)
        : log.cost <= 70
            ? Colors.amber.shade700
            : const Color(0xFFEF4444);

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.86,
        ),
        child: AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor:
                        Theme.of(context).colorScheme.primary.withOpacity(0.14),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      log.isRoughEstimate
                          ? 'Rough mock estimate'
                          : 'Mock AI parsed this',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 17,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Parsed:', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              ...log.parsedFoods.map(
                (food) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '- $food',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _MetricChip(
                    label: 'Protein',
                    value: '${log.protein}g',
                    color: const Color(0xFF10B981),
                  ),
                  _MetricChip(
                    label: 'Calories',
                    value: '~${log.calories} kcal',
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  _MetricChip(
                    label: 'Cost',
                    value: '\u20B9${log.cost}',
                    color: budgetColor,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _InfoStrip(
                icon: Icons.account_balance_wallet_rounded,
                label: 'Budget Impact',
                text: log.budgetImpact,
                color: budgetColor,
              ),
              const SizedBox(height: 10),
              _InfoStrip(
                icon: Icons.tips_and_updates_rounded,
                label: 'Suggestion',
                text: log.suggestion,
                color: Colors.amber.shade700,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 16,
                ),
          ),
        ],
      ),
    );
  }
}

class _InfoStrip extends StatelessWidget {
  const _InfoStrip({
    required this.icon,
    required this.label,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 2),
                Text(text, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    hintText: 'Ate 2 samosas and tea',
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Send',
                onPressed: onSend,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
