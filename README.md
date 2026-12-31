# Tripfee

A basic Flutter application with a clean, feature-first project structure.

## Project Structure

```text
tripfee/
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart
│   │   └── theme/
│   │       └── app_theme.dart
│   ├── features/
│   │   └── home/
│   │       ├── data/
│   │       │   └── models/
│   │       │       └── trip_expense.dart
│   │       └── presentation/
│   │           ├── screens/
│   │           │   └── home_screen.dart
│   │           └── widgets/
│   │               └── expense_card.dart
│   ├── app.dart
│   └── main.dart
├── test/
│   └── widget_test.dart
├── analysis_options.yaml
└── pubspec.yaml
```

## Getting Started

1. Ensure the [Flutter SDK](https://docs.flutter.dev/get-started/install) is installed and on your `PATH`.
2. Run `flutter pub get` inside the `tripfee/` directory.
3. Run `flutter run` to launch the app.
