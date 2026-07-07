import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import 'settings_provider.dart';

/// Opens the settings bottom sheet.
void showSettingsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
          const Gap(12),
          SwitchListTile(
            title: const Text('Dark theme'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: settings.themeMode == ThemeMode.dark,
            onChanged: (_) => notifier.toggleTheme(),
          ),
          SwitchListTile(
            title: const Text('Haptic feedback'),
            secondary: const Icon(Icons.vibration),
            value: settings.hapticsOn,
            onChanged: notifier.setHaptics,
          ),
          SwitchListTile(
            title: const Text('Sound effects'),
            secondary: const Icon(Icons.volume_up_outlined),
            value: settings.soundOn,
            onChanged: notifier.setSound,
          ),
          SwitchListTile(
            title: const Text('Animations'),
            secondary: const Icon(Icons.animation),
            value: settings.animationsOn,
            onChanged: notifier.setAnimations,
          ),
          const Gap(8),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Discussion time'),
            trailing: Text(
              '${settings.discussionSeconds ~/ 60}:${(settings.discussionSeconds % 60).toString().padLeft(2, '0')}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Slider(
            min: 30,
            max: 300,
            divisions: 9,
            value: settings.discussionSeconds.toDouble(),
            label: '${settings.discussionSeconds} s',
            onChanged: (v) => notifier.setDiscussionSeconds(v.round()),
          ),
        ],
      ),
    );
  }
}
