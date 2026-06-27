import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/user_profile.dart';
import '../../core/providers/profile_provider.dart';
import '../../core/widgets/animated_background.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../mock/swipe_food_data.dart';
import '../shell/app_shell.dart';

enum SwipeAction { like, dislike, skip }

class SwipeScreen extends StatefulWidget {
  const SwipeScreen({super.key});

  static const routeName = '/swipe';

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flyController;
  Animation<Offset>? _flyAnimation;

  int _currentIndex = 0;
  Offset _dragOffset = Offset.zero;
  bool _isAnimating = false;
  bool _showSummary = false;
  final List<FoodSwipePreference> _results = [];

  @override
  void initState() {
    super.initState();
    final savedResults = context.read<ProfileProvider>().profile.swipePreferences;
    _results.addAll(savedResults.take(swipeFoodItems.length));
    _currentIndex = math.min(_results.length, swipeFoodItems.length - 1);
    _showSummary = savedResults.length >= swipeFoodItems.length;

    _flyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 330),
    )..addListener(() {
        final animation = _flyAnimation;
        if (animation == null) {
          return;
        }
        setState(() => _dragOffset = animation.value);
      });
  }

  @override
  void dispose() {
    _flyController.dispose();
    super.dispose();
  }

  Future<void> _handleAction(SwipeAction action) async {
    if (_isAnimating || _showSummary || _currentIndex >= swipeFoodItems.length) {
      return;
    }

    final size = MediaQuery.sizeOf(context);
    final endOffset = switch (action) {
      SwipeAction.like => Offset(size.width * 1.35, _dragOffset.dy),
      SwipeAction.dislike => Offset(-size.width * 1.35, _dragOffset.dy),
      SwipeAction.skip => Offset(0, -size.height * 0.78),
    };

    await _flyOut(action, endOffset);
  }

  Future<void> _flyOut(SwipeAction action, Offset endOffset) async {
    setState(() => _isAnimating = true);

    _flyAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: endOffset,
    ).animate(
      CurvedAnimation(parent: _flyController, curve: Curves.easeOutCubic),
    );

    await _flyController.forward(from: 0);
    await _saveResult(action);

    if (!mounted) {
      return;
    }

    setState(() {
      _dragOffset = Offset.zero;
      _isAnimating = false;
      if (_currentIndex >= swipeFoodItems.length - 1) {
        _showSummary = true;
      } else {
        _currentIndex += 1;
      }
    });
  }

  Future<void> _saveResult(SwipeAction action) async {
    final food = swipeFoodItems[_currentIndex];
    final result = FoodSwipePreference(
      foodId: food.id,
      foodName: food.name,
      action: action.name,
    );
    _results.add(result);

    final provider = context.read<ProfileProvider>();
    await provider.saveProfile(
      provider.profile.copyWith(
        swipePreferences: List<FoodSwipePreference>.from(_results),
      ),
    );
  }

  Future<void> _continueToHome() async {
    final provider = context.read<ProfileProvider>();
    await provider.saveProfile(
      provider.profile.copyWith(
        swipePreferences: List<FoodSwipePreference>.from(_results),
        swipeGameCompleted: true,
      ),
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil(
      AppShell.routeName,
      (route) => false,
    );
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isAnimating || _showSummary) {
      return;
    }
    setState(() => _dragOffset += details.delta);
  }

  Future<void> _onPanEnd(DragEndDetails details) async {
    if (_isAnimating || _showSummary) {
      return;
    }

    const threshold = 92;
    if (_dragOffset.dx > threshold) {
      await _handleAction(SwipeAction.like);
    } else if (_dragOffset.dx < -threshold) {
      await _handleAction(SwipeAction.dislike);
    } else {
      setState(() => _dragOffset = Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _showSummary
                ? _TasteSummary(
                    key: const ValueKey('summary'),
                    results: _results,
                    onContinue: _continueToHome,
                  )
                : Column(
                    key: const ValueKey('game'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Food Taste Game',
                                    style: textTheme.headlineLarge,
                                  ),
                                ),
                                Text(
                                  '${_currentIndex + 1} / ${swipeFoodItems.length} foods',
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Swipe karke batao kya pasand hai.',
                              style: textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                minHeight: 8,
                                value: (_currentIndex + 1) /
                                    swipeFoodItems.length,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                if (_currentIndex + 1 < swipeFoodItems.length)
                                  _FoodCard(
                                    food: swipeFoodItems[_currentIndex + 1],
                                    scale: 0.92,
                                    opacity: 0.55,
                                  ),
                                GestureDetector(
                                  onPanUpdate: _onPanUpdate,
                                  onPanEnd: _onPanEnd,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 260),
                                    switchInCurve: Curves.easeOutCubic,
                                    transitionBuilder: (child, animation) {
                                      return FadeTransition(
                                        opacity: animation,
                                        child: ScaleTransition(
                                          scale: Tween<double>(
                                            begin: 0.96,
                                            end: 1,
                                          ).animate(animation),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: _SwipeCardTransform(
                                      key: ValueKey(
                                        swipeFoodItems[_currentIndex].id,
                                      ),
                                      offset: _dragOffset,
                                      child: _FoodCard(
                                        food: swipeFoodItems[_currentIndex],
                                        likeOpacity: (_dragOffset.dx / 130)
                                            .clamp(0, 1)
                                            .toDouble(),
                                        dislikeOpacity: (-_dragOffset.dx / 130)
                                            .clamp(0, 1)
                                            .toDouble(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                        child: Row(
                          children: [
                            Expanded(
                              child: _RoundActionButton(
                                label: 'Dislike',
                                icon: Icons.close_rounded,
                                color: const Color(0xFFEF4444),
                                onTap: () => _handleAction(
                                  SwipeAction.dislike,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _RoundActionButton(
                                label: 'Skip',
                                icon: Icons.keyboard_double_arrow_up_rounded,
                                color: Colors.amber.shade700,
                                onTap: () => _handleAction(SwipeAction.skip),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _RoundActionButton(
                                label: 'Like',
                                icon: Icons.favorite_rounded,
                                color: const Color(0xFF10B981),
                                onTap: () => _handleAction(SwipeAction.like),
                              ),
                            ),
                          ],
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

class _SwipeCardTransform extends StatelessWidget {
  const _SwipeCardTransform({
    required this.offset,
    required this.child,
    super.key,
  });

  final Offset offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final angle = (offset.dx / 420).clamp(-0.28, 0.28).toDouble();

    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: angle,
        child: child,
      ),
    );
  }
}

class _FoodCard extends StatelessWidget {
  const _FoodCard({
    required this.food,
    this.scale = 1,
    this.opacity = 1,
    this.likeOpacity = 0,
    this.dislikeOpacity = 0,
  });

  final SwipeFoodItem food;
  final double scale;
  final double opacity;
  final double likeOpacity;
  final double dislikeOpacity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return AnimatedScale(
      duration: const Duration(milliseconds: 220),
      scale: scale,
      curve: Curves.easeOutCubic,
      child: Opacity(
        opacity: opacity,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390, maxHeight: 520),
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            theme.colorScheme.primary.withOpacity(0.95),
                            Colors.amber.shade600,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    left: 18,
                    child: _SwipeBadge(
                      text: 'LIKE',
                      color: const Color(0xFF10B981),
                      opacity: likeOpacity,
                    ),
                  ),
                  Positioned(
                    top: 18,
                    right: 18,
                    child: _SwipeBadge(
                      text: 'DISLIKE',
                      color: const Color(0xFFEF4444),
                      opacity: dislikeOpacity,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.center,
                              child: Text(
                                food.emoji,
                                style: const TextStyle(fontSize: 92),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              food.name,
                              style: textTheme.headlineLarge?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Category: ${food.category}',
                              style: textTheme.titleLarge?.copyWith(
                                color: Colors.white.withOpacity(0.92),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _MetricPill(
                                    label: 'Protein',
                                    value: '${food.proteinGrams}g',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _MetricPill(
                                    label: 'Cost',
                                    value: '\u20B9${food.costRupees}',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.22),
                                ),
                              ),
                              child: Text(
                                food.tag,
                                textAlign: TextAlign.center,
                                style: textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.20)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.78),
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
        ],
      ),
    );
  }
}

class _SwipeBadge extends StatelessWidget {
  const _SwipeBadge({
    required this.text,
    required this.color,
    required this.opacity,
  });

  final String text;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity.toDouble(),
        child: Transform.rotate(
          angle: text == 'LIKE' ? -math.pi / 18 : math.pi / 18,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.92),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.55)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _TasteSummary extends StatelessWidget {
  const _TasteSummary({
    required this.results,
    required this.onContinue,
    super.key,
  });

  final List<FoodSwipePreference> results;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final likedResults = results.where((result) => result.action == 'like');
    final dislikedResults =
        results.where((result) => result.action == 'dislike');
    final likedFoods = likedResults
        .map(
          (result) => swipeFoodItems.firstWhere(
            (food) => food.id == result.foodId,
          ),
        )
        .toList();

    final categoryCounts = <String, int>{};
    for (final food in likedFoods) {
      categoryCounts[food.category] = (categoryCounts[food.category] ?? 0) + 1;
    }

    final favoriteCategories = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final categoryText = favoriteCategories.isEmpty
        ? 'Abhi clear category preference nahi dikhi.'
        : favoriteCategories
            .take(2)
            .map((entry) => entry.key)
            .join(' + ');

    final budgetLikes = likedFoods
        .where(
          (food) => food.tag == 'Budget Friendly' || food.costRupees <= 30,
        )
        .length;
    final proteinLikes = likedFoods
        .where(
          (food) => food.tag == 'High Protein' || food.proteinGrams >= 10,
        )
        .length;

    final budgetNote = budgetLikes >= 3
        ? 'Budget-friendly foods tumhe kaafi suit kar rahe hain.'
        : 'Budget mix flexible lag raha hai, strict low-cost preference nahi.';
    final proteinNote = proteinLikes >= 3
        ? 'Nice! You seem to prefer high-protein and budget-friendly foods.'
        : 'Protein preference moderate hai. Recommendations balanced rakh sakte hain.';

    return ListView(
      key: key,
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Taste Profile Summary',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 10),
        Text(
          'Game complete. Ab recommendations thodi zyada personal feel karengi.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        AppCard(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary,
              Colors.amber.shade600,
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryRow(
                label: 'Liked foods',
                value: likedResults.length.toString(),
              ),
              const SizedBox(height: 12),
              _SummaryRow(
                label: 'Disliked foods',
                value: dislikedResults.length.toString(),
              ),
              const SizedBox(height: 12),
              _SummaryRow(
                label: 'Favorite categories',
                value: categoryText,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                budgetNote,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Text(
                proteinNote,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        PrimaryButton(
          label: 'Continue to Home',
          icon: Icons.home_rounded,
          onPressed: onContinue,
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withOpacity(0.82),
                ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
        ),
      ],
    );
  }
}
