import 'dart:math';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/gradient_button.dart';
import '../../models/models.dart';
import 'game_controller.dart';

/// Pass-the-phone reveal. Card flips in 3D on tap.
/// Crewmates see the secret word; imposters see category + hint + badge.
class RevealScreen extends ConsumerWidget {
  const RevealScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);
    final theme = Theme.of(context);
    final player = game.currentPlayer;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const Gap(20),
                Text(
                  'Player ${game.revealIndex + 1} of ${game.players.length}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
                const Gap(6),
                // Animated progress across players.
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: (game.revealIndex + 1) / game.players.length),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(value: value, minHeight: 6),
                  ),
                ),
                const Spacer(),
                Text(
                  game.cardRevealed ? 'Memorize it, then hide!' : 'Pass the phone to',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const Gap(8),
                AutoSizeText(
                  player.name,
                  maxLines: 1,
                  style: theme.textTheme.headlineMedium,
                ).animate(key: ValueKey('name-${player.id}')).fadeIn().slideY(begin: 0.2),
                const Gap(28),
                _FlipCard(
                  key: ValueKey('card-${player.id}'),
                  revealed: game.cardRevealed,
                  player: player,
                  word: game.word!,
                  category: game.category!,
                  onFlip: () {
                    Haptics.heavy();
                    controller.revealCard();
                  },
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: game.cardRevealed
                      ? AnimatedGradientButton(
                          key: const ValueKey('hide'),
                          label: game.isLastReveal ? 'Hide & Start Discussion' : 'Hide & Pass Phone',
                          icon: Icons.visibility_off,
                          onPressed: controller.hideAndNext,
                        )
                      : Text(
                          'Tap the card when you are ready',
                          key: const ValueKey('hint'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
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

/// 3D Y-axis flip card. Front: mystery cover. Back: role content.
class _FlipCard extends StatelessWidget {
  const _FlipCard({
    super.key,
    required this.revealed,
    required this.player,
    required this.word,
    required this.category,
    required this.onFlip,
  });

  final bool revealed;
  final Player player;
  final WordEntry word;
  final GameCategory category;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: revealed ? null : onFlip,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: revealed ? pi : 0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
        builder: (context, angle, _) {
          final showBack = angle > pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi),
                    child: _CardBack(player: player, word: word, category: category),
                  )
                : const _CardFront(),
          );
        },
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 380,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.heroGradient,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryLight.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.touch_app, color: Colors.white, size: 64)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1, end: 1.15, duration: 1.seconds, curve: Curves.easeInOut),
          const Gap(20),
          const Text(
            'Tap to Reveal',
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const Gap(8),
          Text(
            'For your eyes only',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({required this.player, required this.word, required this.category});

  final Player player;
  final WordEntry word;
  final GameCategory category;

  @override
  Widget build(BuildContext context) {
    final isImposter = player.isImposter;
    final gradient = isImposter ? AppColors.imposterGradient : AppColors.crewGradient;

    return Container(
      width: 300,
      height: 380,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: gradient.first.withOpacity(0.45), blurRadius: 30, offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Role badge.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.25),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isImposter ? Icons.visibility_off : Icons.verified_user,
                    color: Colors.white, size: 18),
                const Gap(8),
                Text(
                  isImposter ? 'IMPOSTER' : 'CREWMATE',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          const Gap(28),
          Text(
            isImposter ? 'Category' : 'The secret word is',
            style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 14),
          ),
          const Gap(8),
          AutoSizeText(
            isImposter ? category.name : word.title,
            maxLines: 2,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800),
          ),
          if (isImposter) ...[
            const Gap(20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Text('Hint', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                  const Gap(4),
                  Text(
                    word.hint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const Gap(12),
            Text(
              'Blend in. Don\'t get caught.',
              style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
            ),
          ] else ...[
            const Gap(16),
            Text(
              'Describe it without saying it.',
              style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}
