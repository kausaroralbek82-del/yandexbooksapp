# TaskFlow

Flutter to-do app backed by Firebase Authentication and Cloud Firestore.

## Project Structure

```text
lib/
  main.dart
  src/
    app.dart
    core/
      constants/
      firebase/
      theme/
    features/
      auth/
        data/
        presentation/
      tasks/
        data/
        domain/
        presentation/
```

## Features

- Email/password authentication
- Google Sign-In
- User-scoped Firestore task collections
- Starter tasks for new accounts
- Add, complete, filter, and delete tasks
- Backward-compatible task reads for both `done` and `isCompleted` fields

## Run

```bash
flutter pub get
flutter run
```

The Android Firebase config is stored in `android/app/google-services.json`.
Enable Email/Password and Google providers in Firebase Authentication before
testing sign-in.
