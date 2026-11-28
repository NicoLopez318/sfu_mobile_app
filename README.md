# SFU student mobile frontend

A separate Flutter project based on the seven supplied SFU mobile SVG designs. SLU and CVU are separate projects.

## Run

Open this folder (the one containing pubspec.yaml) in VS Code. Use Flutter with Dart compatible with ^3.13.2; developed with Flutter 3.47.2 / Dart 3.13.2.

```sh
flutter pub get
flutter run
```

Select an Android emulator or connected phone, then press F5. For iOS builds, use macOS and Xcode.

Use any valid-looking email and a password with at least six characters. For example: student@example.com / sample123. Sign-up also checks username and matching passwords. Login and sign-up open Dashboard directly, as requested for this frontend stage.

## Screens and interactions

- Login / sign-up, password visibility, validation, logout.
- Dashboard: tuition summary, active scholarship, achievement rank, scholarship details.
- Tuition Discount: read-only fee breakdown calculated from shared sample figures.
- Profile: personal information editing, read-only academic information, rank display.
- Settings: toggle preferences, save or cancel changes for this session.
- Drawer navigation connecting all four portal screens.

## Scope

This is a frontend prototype. No actual authentication, account approval, student verification, Google sign-in, email sending, notifications, financial records, or backend is connected. Account approval will gate Dashboard in a future phase. On Android, Change Photo opens the system image picker and updates the avatar for this session (JPG, PNG, or WebP up to 10 MB); cancelling preserves the existing photo. Photo selection on iOS, password recovery, and security changes are not connected yet. Profile edits and preferences reset when the app restarts. The Remember me control is visual only at this stage.

The staff portal screenshots guide the scholarship status flow; staff administration screens are not part of this student app. No in-app application form or payment flow is included.

Sample tuition: original PHP 28,500, discount 30% (PHP 8,550), remaining PHP 19,950. The references contain conflicting totals; this prototype consistently calculates the amount from the fee rows. The third fee row is labeled Other fees to distinguish it from tuition. Scholarship rank and 85% achievement are sample design data, not a defined calculation rule.

## Source map

- lib/main.dart: application entry point
- lib/src/auth.dart: login and sign-up frontend
- lib/src/portal.dart: dashboard, tuition, profile, settings
- lib/src/style.dart: shared theme and card widgets
- assets/ui: provided logo, avatar, Google icon, extracted rank artwork
- assets/fonts: fonts and their license files
- test/widget_test.dart: functional and responsive checks
- tool/render_preview_test.dart: render the seven screens to build/previews

```sh
flutter analyze
flutter test
flutter test tool/render_preview_test.dart
flutter build apk --debug
```
