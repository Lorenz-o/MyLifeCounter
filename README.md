# My Life Counter

A Flutter life counter and game companion for **Magic: The Gathering**.

## Features

- Track life totals during a game.
- Track Commander damage and poison counters.
- Play Commander, Two-Headed Giant, Two-Headed Giant Commander, and custom games.
- Manage player profiles and assign players to teams.
- Resume a recoverable game session after restarting the app.
- Review completed games and player/format statistics.
- Browse and import card catalogue data.
- Use the app in English, Italian, German, Spanish, French, or Portuguese.

## Requirements

- Flutter with Dart SDK **3.14.3 or later**, as specified in `pubspec.yaml`.

## Run locally

```bash
flutter pub get
flutter gen-l10n
flutter run
```

## Validate

Run the same checks used by GitHub Actions:

```bash
flutter analyze
flutter test --reporter expanded
```

## Localization

Translations are maintained in `lib/l10n/app_*.arb`. After changing an ARB file, regenerate the localization classes with `flutter gen-l10n`.
