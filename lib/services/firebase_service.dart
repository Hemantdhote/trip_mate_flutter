import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

class FirebaseService {
  static bool get isInitialized => Firebase.apps.isNotEmpty;

  static Future<bool> initialize() async {
    if (isInitialized) return true;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return true;
    } catch (e) {
      debugPrint('Firebase initialization failed: $e');
      return false;
    }
  }

  static void ensureInitialized() {
    if (!isInitialized) {
      throw StateError(
        'Firebase is not configured yet. Run "flutterfire configure" first.',
      );
    }
  }
}
