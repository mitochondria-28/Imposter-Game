import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/particle_background.dart';
import '../../models/models.dart';
import '../results/results_screen.dart';
import '../settings/settings_provider.dart';
import 'discussion_screen.dart';
import 'game_controller.dart';
import 'reveal_screen.dart';
import 'voting_screen.dart';

/// Hosts the whole round. Phases cross-fade inside one route,
/// so passing the phone never triggers jarring navigation.
class GameFlowScreen extends ConsumerWidget {
  const GameFlowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(gameProvider.select((s) => s.phase));
    final settings = ref.watch(settingsProvider);

    final body = switch (phase) {
      GamePhase.reveal => const RevealScreen(key: ValueKey('reveal')),
      GamePhase.discussion => const DiscussionScreen(key: ValueKey('discussion')),
      GamePhase.voting => const VotingScreen(key: ValueKey('voting')),
      GamePhase.results => const ResultsScreen(key: ValueKey('results')),
      GamePhase.idle => const SizedBox.shrink(key: ValueKey('idle')),
    };

    return PopScope(
      canPop: phase == GamePhase.results || phase == GamePhase.idle,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _confirmExit(context, ref);
      },
      child: Scaffold(
        body: ParticleBackground(
          animate: settings.animationsOn,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(animation),
                child: child,
              ),
            ),
            child: body,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmExit(BuildContext context, WidgetRef ref) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave the round?'),
        content: const Text('The current round will be lost.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Stay')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Leave')),
        ],
      ),
    );
    if (leave == true && context.mounted) {
      ref.read(gameProvider.notifier).resetToIdle();
      Navigator.of(context).pop();
    }
  }
}
