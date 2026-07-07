# Impy — Who's the Imposter?

Premium pass-the-phone party game. Flutter, Material 3, Riverpod.

## Run

```bash
flutter create . --platforms=android,ios   # generates android/ + ios/ shells
flutter pub get
flutter run
```

Requires Flutter 3.19+ (Dart ≥ 3.3).

## Structure

```
lib/
  main.dart              # entry, edge-to-edge chrome
  app.dart               # MaterialApp, theme mode from settings
  core/
    theme/               # AppColors, AppTheme (M3 + Inter)
    widgets/             # GlassCard, AnimatedGradientButton, ParticleBackground
    utils/               # Haptics helper
  models/models.dart     # WordEntry, GameCategory, Player, Role, GamePhase
  data/categories_data.dart  # 25 categories, 250 words with hints + difficulty
  features/
    home/                # landing screen
    setup/               # players, imposters, category picker
    game/                # GameController + reveal / discussion / voting
    results/             # winner banner, confetti, stats
    settings/            # SettingsNotifier (SharedPreferences) + sheet
```

## Rules implemented

- 3–20 players, 1–3 imposters (always < player count)
- Crewmates see the secret word; imposters see category + hint + role badge
- Reveal → discussion timer (30 s–5 min, configurable) → voting → results
- Crew wins if an imposter (co-)tops the vote; otherwise imposters win

## Notes

- Theme, haptics, sound, animations, timer length persist via SharedPreferences.
- Animations toggle freezes the particle background (reduced-motion friendly).
- Sound toggle is wired in settings; drop an audio package (e.g. `audioplayers`)
  and gate calls on `settings.soundOn` to add effects.
- Responsive: content constrained to 480–600 px, works in landscape and tablets.
