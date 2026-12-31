// Configuration Firebase du projet edulycee-8cc9f.
// Android : valeurs reprises de android/app/google-services.json.
// Web (Chrome) : mêmes clés du projet, en attendant `flutterfire configure`,
// qui régénère ce fichier avec une vraie application web, iOS, etc.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError(
      'Firebase est configuré pour Android et le web. '
      'Lancez `flutterfire configure` pour les autres plateformes.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCNnQy4Dxm-DAetqYQwY93aQ4kGt5o9HaA',
    appId: '1:102683092086:android:bf875b795d3bf506d6ab57',
    messagingSenderId: '102683092086',
    projectId: 'edulycee-8cc9f',
    authDomain: 'edulycee-8cc9f.firebaseapp.com',
    storageBucket: 'edulycee-8cc9f.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCNnQy4Dxm-DAetqYQwY93aQ4kGt5o9HaA',
    appId: '1:102683092086:android:bf875b795d3bf506d6ab57',
    messagingSenderId: '102683092086',
    projectId: 'edulycee-8cc9f',
    storageBucket: 'edulycee-8cc9f.firebasestorage.app',
  );
}
