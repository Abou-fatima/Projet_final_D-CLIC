import 'package:firebase_core/firebase_core.dart';

class FirebaseInit {
  static FirebaseApp? _app;
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      print("🔥 Initialisation de Firebase...");
      _app = await Firebase.initializeApp();
      _initialized = true;
      print("✅ Firebase initialisé avec succès");
    } catch (e) {
      print("❌ Erreur d'initialisation Firebase: $e");
      rethrow;
    }
  }

  static bool get isInitialized => _initialized;
  static FirebaseApp? get app => _app;
}