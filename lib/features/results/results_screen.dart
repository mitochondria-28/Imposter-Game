import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../models/models.dart';
import '../game/game_controller.dart';

/// Round outcome: winner banner, confetti, imposters, word, vote stats.
class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3))..play();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);
    final theme = Theme.of(context);
    final crewWon = game.winner == Winner.crew;
    final gradient = crewWon ? AppColors.crewGradient : AppColors.imposterGradient;
    final sortedByVotes = [...game.players]..sort((a, b) => b.votes.compareTo(a.votes));

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                children: [
                  // Winner banner.
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: gradient),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: gradient.first.withOpacity(0.45),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          crewWon ? Icons.emoji_events : Icons.theater_comedy,
                          color: Colors.white,
                          size: 56,
                        ),
                        const Gap(10),
                        Text(
                          crewWon ? 'Crew Wins!' : 'Imposters Win!',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          crewWon ? 'The imposter was caught red-handed.' : 'The bluff worked perfectly.',
                          style: TextStyle(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                  ).animate().scale(begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack).fadeIn(),
                  const Gap(20),
                  // Word + imposter reveal.
                  GlassCard(
                    child: Column(
                      children: [
                        Text(
                          'The secret word was',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                        const Gap(6),
                        Text(
                          game.word?.title ?? '—',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        Text(
                          game.category?.name ?? '',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                        const Divider(height: 32),
                        Text(
                          game.imposters.length == 1 ? 'The imposter was' : 'The imposters were',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                        const Gap(10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final imposter in game.imposters)
                              Chip(
                                avatar: const Icon(Icons.visibility_off, size: 18, color: Colors.white),
                                label: Text(imposter.name),
                                labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                backgroundColor: AppColors.error,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),
                  const Gap(20),
                  // Vote statistics.
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Votes', style: theme.textTheme.titleLarge),
                        const Gap(12),
                        for (final player in sortedByVotes)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 110,
                                  child: Text(
                                    player.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: player.isImposter ? FontWeight.w800 : FontWeight.w500,
                                      color: player.isImposter ? AppColors.error : null,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween(
                                        end: sortedByVotes.first.votes == 0
                                            ? 0
                                            : player.votes / max(1, sortedByVotes.first.votes),
                                      ),
                                      duration: const Duration(milliseconds: 800),
                                      curve: Curves.easeOutCubic,
                                      builder: (context, value, _) => LinearProgressIndicator(
                                        value: value,
                                        minHeight: 8,
                                        color: player.isImposter
                                            ? AppColors.error
                                            : theme.colorScheme.primary,
                                        backgroundColor:
                                            theme.colorScheme.onSurface.withOpacity(0.06),
                                      ),
                                    ),
                                  ),
                                ),
                                const Gap(10),
                                Text('${player.votes}',
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ).animate(delay: 350.ms).fadeIn().slideY(begin: 0.2),
                  const Gap(24),
                  AnimatedGradientButton(
                    label: 'Play Again',
                    icon: Icons.replay,
                    onPressed: controller.playAgain,
                  ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.3),
                  const Gap(12),
                  TextButton.icon(
                    onPressed: () {
                      controller.resetToIdle();
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('Return Home'),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Confetti burst from the top.
        ConfettiWidget(
          confettiController: _confetti,
          blastDirection: pi / 2,
          emissionFrequency: 0.04,
          numberOfParticles: 18,
          maxBlastForce: 24,
          minBlastForce: 8,
          gravity: 0.25,
          colors: const [...AppColors.heroGradient, AppColors.success, AppColors.warning],
        ),
      ],
    );
  }
}
