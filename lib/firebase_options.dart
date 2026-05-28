import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyBxbKt2o0xuxWBmem27gk1PdFpMJh_t69U", 
    appId: "1:891152007789:android:269a82bca4920382f63564",
    messagingSenderId: "891152007789",
    projectId: "one-finger-heist",
    storageBucket: "one-finger-heist.firebasestorage.app",
  );
}
