import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/particle_background.dart';
import '../settings/settings_provider.dart';
import '../settings/settings_sheet.dart';
import '../setup/setup_screen.dart';

/// Landing screen: animated logo, hero CTA, how-to, settings, theme toggle.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: ParticleBackground(
        animate: settings.animationsOn,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: 'Toggle theme',
                        onPressed: () {
                          Haptics.selection();
                          ref.read(settingsProvider.notifier).toggleTheme();
                        },
                        icon: Icon(
                          settings.themeMode == ThemeMode.dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Animated logo mark.
                    Hero(
                      tag: 'impy-logo',
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: AppColors.heroGradient),
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryLight.withOpacity(0.5),
                              blurRadius: 40,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.theater_comedy, color: Colors.white, size: 56),
                      ),
                    )
                        .animate(onPlay: (c) => settings.animationsOn ? c.repeat(reverse: true) : null)
                        .scaleXY(begin: 1, end: 1.05, duration: 2.seconds, curve: Curves.easeInOut),
                    const Gap(28),
                    Text('Impy', style: theme.textTheme.displayLarge)
                        .animate()
                        .fadeIn(duration: 500.ms)
                        .slideY(begin: 0.3, curve: Curves.easeOutCubic),
                    const Gap(8),
                    Text(
                      "Who's the Imposter?",
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                        fontWeight: FontWeight.w500,
                      ),
                    ).animate(delay: 150.ms).fadeIn(duration: 500.ms).slideY(begin: 0.3),
                    const Spacer(),
                    AnimatedGradientButton(
                      label: 'Play',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SetupScreen()),
                      ),
                    ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.4, curve: Curves.easeOutCubic),
                    const Gap(14),
                    Row(
                      children: [
                        Expanded(
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            onTap: () {
                              Haptics.light();
                              _showHowToPlay(context);
                            },
                            child: const Center(child: Text('How to Play')),
                          ),
                        ),
                        const Gap(12),
                        Expanded(
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            onTap: () {
                              Haptics.light();
                              showSettingsSheet(context);
                            },
                            child: const Center(child: Text('Settings')),
                          ),
                        ),
                      ],
                    ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.4),
                    const Gap(32),
                    Text(
                      'Made for game nights',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ).animate(delay: 600.ms).fadeIn(),
                    const Gap(16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showHowToPlay(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(28, 8, 28, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How to Play', style: Theme.of(context).textTheme.headlineMedium),
            const Gap(20),
            const _Step(1, 'Add players and pick a category. One or more of you will secretly be the imposter.'),
            const _Step(2, 'Pass the phone around. Crewmates see the secret word. Imposters only see the category and a vague hint.'),
            const _Step(3, 'Take turns describing the word without saying it. Imposters must bluff and blend in.'),
            const _Step(4, 'Discuss, get suspicious, then vote. Catch the imposter and the crew wins. Escape the vote and the imposters win.'),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.text);

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: AppColors.heroGradient),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text('$number',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
          const Gap(14),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
