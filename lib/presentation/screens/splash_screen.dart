import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:edusmart/presentation/providers/user_provider.dart';
import 'package:edusmart/presentation/screens/auth_screen.dart';
import 'package:edusmart/presentation/screens/home_screen.dart';
import 'package:edusmart/app_config.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _initializationComplete = false;
  bool _firebaseInitialized = false;
  String _errorMessage = '';

  // Animation
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();

    // Initialiser l'animation de rebondissement
    _initBounceAnimation();

    // Démarrer l'initialisation de Firebase
    _initializeFirebaseAndApp();
  }

  void _initBounceAnimation() {
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1200), // Doux et lent
      vsync: this,
    );

    _bounceAnimation = Tween<double>(begin: 0, end: -30).animate(
      CurvedAnimation(
        parent: _bounceController,
        curve: Curves.easeInOut,
      ),
    );

    // Lancer l'animation en boucle
    _bounceController.repeat(reverse: true);
  }

  Future<void> _initializeFirebaseAndApp() async {
    try {
      print("🔥 Initialisation de l'application...");

      // Vérifier si Firebase est déjà initialisé
      try {
        Firebase.app();
        print("✅ Firebase déjà initialisé");
        _firebaseInitialized = true;
      } catch (e) {
        print("⚠️ Initialisation de Firebase...");
        await Firebase.initializeApp();
        _firebaseInitialized = true;
        print("✅ Firebase initialisé");
      }

      // Attendre un court moment pour l'animation
      await Future.delayed(const Duration(milliseconds: 1500));

      if (mounted) {
        setState(() {
          _initializationComplete = true;
        });

        // Arrêter l'animation si besoin après init
        //_bounceController.stop();
      }
    } catch (e) {
      print("❌ Erreur lors de l'initialisation: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Erreur: ${e.toString()}";
        });
      }
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Navigation automatique après initialisation
    if (_initializationComplete && _errorMessage.isEmpty) {
      Future.microtask(() => _checkAuthAndNavigate(context));
    }

    return Scaffold(
      backgroundColor: AppConfig.themeData.primaryColor,
      body: _errorMessage.isNotEmpty ? _buildErrorScreen() : _buildSplashScreen(),
    );
  }

  Future<void> _checkAuthAndNavigate(BuildContext context) async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        await userProvider.setUserFromFirebaseUser(currentUser);

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) =>  HomeScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) =>  AuthScreen()),
        );
      }
    } catch (e) {
      print("❌ Erreur lors de la vérification de l'auth: $e");
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) =>  AuthScreen()),
      );
    }
  }

  Widget _buildSplashScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo avec animation douce
          AnimatedBuilder(
            animation: _bounceAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _bounceAnimation.value),
                child: child,
              );
            },
            child: Hero(
              tag: 'app-logo',
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.school,
                        size: 60,
                        color: AppConfig.themeData.primaryColor,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          // Titre
          const Text(
            'EduSmart',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 10),

          // Sous-titre
          const Text(
            'Assistant Scolaire Intelligent',
            style: TextStyle(fontSize: 16, color: Colors.white70),
          ),

          const SizedBox(height: 50),

          if (!_firebaseInitialized || !_initializationComplete)
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 3,
            ),

          const SizedBox(height: 20),

          Text(
            _getLoadingText(),
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  String _getLoadingText() {
    if (!_firebaseInitialized) return 'Initialisation de Firebase...';
    if (!_initializationComplete) return 'Chargement de l\'application...';
    return 'Redirection...';
  }

  Widget _buildErrorScreen() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 60),
            const SizedBox(height: 20),
            const Text(
              'Erreur d\'initialisation',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _errorMessage = '';
                  _firebaseInitialized = false;
                  _initializationComplete = false;
                });
                _initializeFirebaseAndApp();
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: AppConfig.themeData.primaryColor,
                backgroundColor: Colors.white,
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
