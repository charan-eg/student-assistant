# AI Student Assistant — Flutter Workshop

Two-day workshop project for building a cross-platform AI student assistant with Flutter, Firestore, and OpenRouter.

**Workshop demonstration only:** login queries plaintext passwords in
Firestore, following the Bus-Tracker example. Signup also writes plaintext
passwords and allows unauthenticated account creation. This is not Firebase
Authentication: it does not create an authenticated identity, and anyone
allowed to query the collection can retrieve its passwords. Use only a
disposable Firebase project and invented credentials; never use real or reused
passwords. Replace this login with Firebase Authentication as a challenge.

Messages are kept only in memory and disappear when the chat is closed, the
user signs out, or the app restarts. No chat history is stored in Firebase.

## Included workshop assets

- `complete_workshop.html` — complete two-day presentation, from theory to implementation and challenge
- `workshop_plan.html` — two-day workshop presentation
- `implementation_guide.html` — step-by-step implementation presentation
- `lib/` — starter/working application source

## Prerequisites

- Flutter stable SDK
- A Firebase project
- An OpenRouter API key
- Chrome for web development

## Run the app

```bash
flutter pub get
flutter run -d chrome
```

To enable AI calls:

```bash
flutter run -d chrome \
  --dart-define=OPENROUTER_API_KEY=your_key_here
```

The default model is `openrouter/free`, which selects an available free model.
An optional `--dart-define=AI_MODEL=...` overrides it and may select a paid model.

For mobile:

```bash
flutter run
```

## Configure Firebase

1. Use the workshop Firebase project `ckula-ai-student-asst-1` and create a
   Cloud Firestore database. Do not use a production project.
2. Register the Android app with package ID `student.assistant` and place its
   downloaded `google-services.json` in `android/app/`. For web, update the
   Firebase app configuration in `lib/firebase_config.dart`. For iOS, register the
   iOS app and add its `GoogleService-Info.plist` to the Runner target.

3. Use **Create account** in the app to create a dummy student account, or
   create a `students` document manually in the console with string fields
   `email` and `password`. Enter invented values only. Email matching is
   case-sensitive.
4. Configure Firestore rules for the isolated exercise. The client is
   unauthenticated, so signup requires public create access and login requires
   public read access to `students`. These rules expose all credentials and
   allow anyone to create accounts.
   Never use this setup for real users or data. Firestore may also prompt you
   to create a composite index for the email/password query.

For an **isolated disposable project only**, the following rules permit the
workshop login and signup, but deny updates and deletions. They publicly expose
every document in `students` and allow anyone to create accounts. They provide
no account security:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /students/{studentId} {
      allow read: if true;
      allow create: if request.resource.data.keys().hasAll(['email', 'password'])
        && request.resource.data.keys().hasOnly(['email', 'password'])
        && request.resource.data.email is string
        && request.resource.data.password is string
        && request.resource.data.email == studentId;
      allow update, delete: if false;
    }
  }
}
```

The login is local app state, not a Firebase session: signing out or restarting
requires signing in again. Firebase initialization errors appear in the app logs.

## API security

Do not commit API keys into source files or pass a production key through a browser build. This workshop uses `--dart-define` for setup convenience. For production, proxy AI requests through Firebase Functions or a backend that keeps the key server-side.
