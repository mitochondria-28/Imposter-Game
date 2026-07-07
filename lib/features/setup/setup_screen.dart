import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/particle_background.dart';
import '../../data/categories_data.dart';
import '../../models/models.dart';
import '../game/game_controller.dart';
import '../game/game_flow_screen.dart';
import '../settings/settings_provider.dart';

/// Pre-game setup: players (3–20), imposters (1–3), category picker.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Game Setup')),
      extendBodyBehindAppBar: true,
      body: ParticleBackground(
        animate: settings.animationsOn,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                children: [
                  _SectionTitle('Players', trailing: '${game.players.length} / 20'),
                  const Gap(10),
                  GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        for (final player in game.players)
                          _PlayerTile(
                            key: ValueKey(player.id),
                            player: player,
                            canRemove: game.players.length > 3,
                            onRemove: () {
                              Haptics.light();
                              controller.removePlayer(player.id);
                            },
                            onRename: (name) => controller.renamePlayer(player.id, name),
                          ).animate().fadeIn(duration: 250.ms).slideX(begin: 0.1),
                        const Gap(8),
                        TextButton.icon(
                          onPressed: game.players.length >= 20
                              ? null
                              : () {
                                  Haptics.light();
                                  controller.addPlayer();
                                },
                          icon: const Icon(Icons.person_add_alt_1),
                          label: const Text('Add player'),
                        ),
                      ],
                    ),
                  ),
                  const Gap(28),
                  _SectionTitle('Imposters'),
                  const Gap(10),
                  GlassCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (var count = 1; count <= 3; count++)
                          _ImposterChip(
                            count: count,
                            selected: game.imposterCount == count,
                            enabled: count < game.players.length,
                            onTap: () {
                              Haptics.selection();
                              controller.setImposterCount(count);
                            },
                          ),
                      ],
                    ),
                  ),
                  const Gap(28),
                  _SectionTitle(
                    'Category',
                    trailing: game.selectedCategoryIds.isEmpty
                        ? 'Mixed'
                        : '${game.selectedCategoryIds.length} selected',
                  ),
                  const Gap(10),
                  SizedBox(
                    height: 150,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _CategoryCard(
                          title: 'Mixed',
                          subtitle: 'All ${allCategories.length} packs',
                          icon: Icons.shuffle,
                          gradient: AppColors.heroGradient,
                          selected: game.selectedCategoryIds.isEmpty,
                          onTap: () {
                            Haptics.selection();
                            controller.selectMixed();
                          },
                        ),
                        for (final category in allCategories)
                          _CategoryCard(
                            title: category.name,
                            subtitle: category.subtitle,
                            icon: category.icon,
                            gradient: category.gradient,
                            selected: game.selectedCategoryIds.contains(category.id),
                            onTap: () {
                              Haptics.selection();
                              controller.toggleCategory(category.id);
                            },
                          ),
                      ],
                    ),
                  ),
                  const Gap(8),
                  Text(
                    'Tip: tap multiple packs to combine them. No selection means everything is fair game.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: AnimatedGradientButton(
            label: 'Start Game',
            icon: Icons.rocket_launch,
            onPressed: game.canStart
                ? () {
                    controller.startGame();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const GameFlowScreen()),
                    );
                  }
                : null,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        if (trailing != null)
          Text(
            trailing!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({
    super.key,
    required this.player,
    required this.canRemove,
    required this.onRemove,
    required this.onRename,
  });

  final Player player;
  final bool canRemove;
  final VoidCallback onRemove;
  final ValueChanged<String> onRename;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
        child: Text(
          player.name.characters.first.toUpperCase(),
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      title: Text(player.name),
      onTap: () => _editName(context),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => _editName(context)),
          IconButton(
            icon: Icon(Icons.remove_circle_outline, size: 20, color: canRemove ? AppColors.error : null),
            onPressed: canRemove ? onRemove : null,
          ),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context) async {
    final textController = TextEditingController(text: player.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename player'),
        content: TextField(
          controller: textController,
          autofocus: true,
          maxLength: 16,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Player name'),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(textController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty) onRename(name);
  }
}

class _ImposterChip extends StatelessWidget {
  const _ImposterChip({
    required this.count,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final int count;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        width: 84,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: AppColors.imposterGradient) : null,
          color: selected ? null : Theme.of(context).colorScheme.surface.withOpacity(0.4),
          borderRadius: BorderRadius.circular(20),
          boxShadow: selected
              ? [BoxShadow(color: AppColors.error.withOpacity(0.4), blurRadius: 18, offset: const Offset(0, 6))]
              : null,
        ),
        child: Opacity(
          opacity: enabled ? 1 : 0.35,
          child: Column(
            children: [
              Icon(Icons.visibility_off, color: selected ? Colors.white : null),
              const Gap(6),
              Text(
                '$count',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: selected ? Colors.white : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.03 : 1,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 160,
          margin: const EdgeInsets.only(right: 12, bottom: 6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient.map((c) => c.withOpacity(selected ? 1 : 0.55)).toList(),
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? Colors.white.withOpacity(0.9) : Colors.transparent,
              width: 2,
            ),
            boxShadow: selected
                ? [BoxShadow(color: gradient.first.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 8))]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: Colors.white, size: 28),
                  if (selected) const Icon(Icons.check_circle, color: Colors.white, size: 20),
                ],
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const Gap(2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
