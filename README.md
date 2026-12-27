# Ammel

A Flutter app for autistic children that connects their parents with doctors. Bachelor's project, in English and French.

## The three sides

- **Child**: picture cards to say a feeling or a wish, a picture plan of the day with stars, a matching game and a breathing circle.
- **Parent**: the child's feelings and answers, the daily plan, messages to the doctor and visit requests.
- **Doctor**: patients, advice for the parent, messages and visits to confirm.

What one side does shows up on the others. A parent PIN stops the child from leaving the child side.

This is a demo version: it starts with sample children and accounts, and everything is kept in memory until the app closes. The sample PIN is `1234`, and the parent can change it in the profile.

## Run it

```
flutter pub get
flutter run -d chrome
flutter test
```

To run it on Android or iPhone, first create the platform folders with `flutter create --platforms=android,ios .`

## Code

| File | What is in it |
| --- | --- |
| `lib/main.dart` | Start screen, login and sign up |
| `lib/data.dart` | The data the three sides share |
| `lib/child.dart`, `lib/parent.dart`, `lib/doctor.dart` | One file for each side |
| `lib/shared.dart` | Messages, visits and profile |
| `lib/pin.dart` | The parent PIN |
| `lib/ui.dart` | Small pieces used on every screen |

`WelcomeBackScreen.dart` is the first version of the app, kept for reference.
