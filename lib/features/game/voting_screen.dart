import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import 'game_controller.dart';

/// Vote tally. Tap a card to add a vote; long-press to remove one.
class VotingScreen extends ConsumerWidget {
  const VotingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);
    final theme = Theme.of(context);
    final totalVotes = game.players.fold(0, (sum, p) => sum + p.votes);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              const Gap(24),
              Text('Who is the imposter?', style: theme.textTheme.headlineMedium)
                  .animate()
                  .fadeIn()
                  .slideY(begin: 0.2),
              const Gap(6),
              Text(
                'Tap to add a vote · long-press to remove',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
              const Gap(16),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: game.players.length,
                  itemBuilder: (context, index) {
                    final player = game.players[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onLongPress: () {
                          Haptics.medium();
                          controller.vote(player.id, delta: -1);
                        },
                        child: GlassCard(
                          onTap: () {
                            Haptics.selection();
                            controller.vote(player.id);
                          },
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          borderColor: player.votes > 0
                              ? theme.colorScheme.primary.withOpacity(0.6)
                              : null,
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: theme.colorScheme.primary.withOpacity(0.15),
                                child: Text(
                                  player.name.characters.first.toUpperCase(),
                                  style: TextStyle(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Gap(14),
                              Expanded(
                                child: Text(player.name, style: theme.textTheme.titleMedium),
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(scale: anim, child: child),
                                child: Container(
                                  key: ValueKey(player.votes),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    gradient: player.votes > 0
                                        ? const LinearGradient(colors: AppColors.imposterGradient)
                                        : null,
                                    color: player.votes > 0
                                        ? null
                                        : theme.colorScheme.onSurface.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${player.votes}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: player.votes > 0 ? Colors.white : null,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate(delay: (60 * index).ms).fadeIn(duration: 350.ms).slideX(begin: 0.15),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: AnimatedGradientButton(
                  label: totalVotes == 0 ? 'Cast votes to continue' : 'Reveal Results',
                  icon: Icons.gavel,
                  onPressed: totalVotes == 0 ? null : controller.finishVoting,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
