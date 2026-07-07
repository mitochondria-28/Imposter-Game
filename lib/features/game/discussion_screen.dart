import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../settings/settings_provider.dart';
import 'game_controller.dart';

/// Discussion phase: circular countdown, pause/resume, jump to voting.
class DiscussionScreen extends ConsumerStatefulWidget {
  const DiscussionScreen({super.key});

  @override
  ConsumerState<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends ConsumerState<DiscussionScreen> {
  Timer? _timer;
  late int _totalSeconds;
  late int _remaining;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _totalSeconds = ref.read(settingsProvider).discussionSeconds;
    _remaining = _totalSeconds;
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_paused) return;
      setState(() => _remaining = max(0, _remaining - 1));
      if (_remaining <= 5 && _remaining > 0) Haptics.light();
      if (_remaining == 0) {
        _timer?.cancel();
        Haptics.heavy();
        ref.read(gameProvider.notifier).goToVoting();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _clock =>
      '${(_remaining ~/ 60)}:${(_remaining % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final urgent = _remaining <= 10;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const Gap(32),
                Text('Discussion', style: theme.textTheme.headlineMedium)
                    .animate()
                    .fadeIn()
                    .slideY(begin: 0.2),
                const Gap(8),
                Text(
                  'Take turns describing the word. Watch for bluffing.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const Spacer(),
                // Countdown ring.
                SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: _remaining / _totalSeconds),
                        duration: const Duration(milliseconds: 900),
                        builder: (context, value, _) => SizedBox(
                          width: 240,
                          height: 240,
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 12,
                            strokeCap: StrokeCap.round,
                            backgroundColor: theme.colorScheme.onSurface.withOpacity(0.08),
                            color: urgent ? AppColors.error : theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _clock,
                            style: theme.textTheme.displayLarge?.copyWith(
                              fontSize: 56,
                              color: urgent ? AppColors.error : null,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          if (_paused)
                            Text('Paused', style: TextStyle(color: AppColors.warning)),
                        ],
                      ),
                    ],
                  ),
                )
                    .animate(target: urgent && !_paused ? 1 : 0)
                    .shake(hz: 2, offset: const Offset(2, 0), duration: 600.ms),
                const Gap(28),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onTap: () {
                    Haptics.selection();
                    setState(() => _paused = !_paused);
                  },
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_paused ? Icons.play_arrow : Icons.pause),
                        const Gap(8),
                        Text(_paused ? 'Resume' : 'Pause'),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                AnimatedGradientButton(
                  label: 'Go to Voting',
                  icon: Icons.how_to_vote,
                  onPressed: () {
                    _timer?.cancel();
                    ref.read(gameProvider.notifier).goToVoting();
                  },
                ),
                const Gap(28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
