import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Initializes Firebase using web options or the native platform configuration.
Future<FirebaseApp> initializeFirebase() => Firebase.initializeApp(
      options: kIsWeb
          ? const FirebaseOptions(
              apiKey: 'AIzaSyA4AKpUoSOCE7yyaZX0Saa6rw7a-rwfEKg',
              authDomain: 'ckula-ai-student-asst-1.firebaseapp.com',
              projectId: 'ckula-ai-student-asst-1',
              storageBucket: 'ckula-ai-student-asst-1.firebasestorage.app',
              messagingSenderId: '576605860353',
              appId: '1:576605860353:web:949ae0e434ffd8b3144600',
            )
          : null,
    );
