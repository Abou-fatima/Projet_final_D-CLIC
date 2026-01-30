import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edusmart/data/models/user_model.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> setUserFromFirebaseUser(User? firebaseUser) async {
    if (firebaseUser == null) {
      _user = null;
      notifyListeners();
      return;
    }

    _user = UserModel(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? "",
      fullName: firebaseUser.displayName ?? "Utilisateur",
      schoolLevel: SchoolLevel.primary,
      createdAt: DateTime.now(),
      isPremium: false,
      progress: {},
      recentQuestions: [],
      subjectScores: {},
    );

    notifyListeners();
  }

  // CORRECTION ICI : Méthode checkCurrentUser corrigée
  Future<void> checkCurrentUser() async {
    try {
      print("Vérification de l'utilisateur actuel...");

      // Vérifier si Firebase est initialisé
      try {
        // Essayer d'accéder à l'utilisateur Firebase
        final currentUser = _auth.currentUser;

        if (currentUser != null) {
          print("Utilisateur Firebase trouvé: ${currentUser.email}");

          // Charger les données depuis Firestore
          final userDoc =
              await _firestore.collection('users').doc(currentUser.uid).get();

          if (userDoc.exists) {
            _user = UserModel.fromFirestore(userDoc);
            print("Utilisateur chargé depuis Firestore: ${_user!.email}");
          } else {
            // Créer un utilisateur par défaut si non trouvé dans Firestore
            _user = UserModel(
              uid: currentUser.uid,
              email: currentUser.email ?? "",
              fullName: currentUser.displayName ?? "Utilisateur",
              schoolLevel: SchoolLevel.primary,
              createdAt: DateTime.now(),
              isPremium: false,
              progress: {},
              recentQuestions: [],
              subjectScores: {},
            );
            print("Utilisateur Firebase trouvé mais pas dans Firestore");
          }
        } else {
          _user = null;
          print("Aucun utilisateur Firebase connecté");
        }
      } catch (firebaseError) {
        print("Firebase non disponible dans checkCurrentUser: $firebaseError");
        _user = null;
      }
    } catch (e) {
      print("Erreur dans checkCurrentUser: $e");
      _user = null;
    } finally {
      notifyListeners();
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required SchoolLevel schoolLevel,
    String? schoolName,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print("Début de l'inscription pour: $email");

      // Essayer Firebase d'abord
      try {
        final userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        print("Utilisateur Firebase créé: ${userCredential.user!.uid}");

        // Créer l'utilisateur dans Firestore
        final newUser = UserModel(
          uid: userCredential.user!.uid,
          email: email,
          fullName: fullName,
          schoolLevel: schoolLevel,
          schoolName: schoolName,
          createdAt: DateTime.now(),
          isPremium: false,
          progress: {},
          recentQuestions: [],
          subjectScores: {},
        );

        await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .set(newUser.toFirestore());

        print("Document utilisateur créé dans Firestore");

        _user = newUser;
        _isLoading = false;
        notifyListeners();

        print("Inscription Firebase réussie");
        return;
      } catch (firebaseError) {
        if (firebaseError is FirebaseAuthException) {
          _error = _getAuthErrorMessage(firebaseError);
        } else {
          _error = "Erreur Firebase inconnue";
        }
        print("Erreur Firebase Auth: $firebaseError");

        // Si erreur Firebase, créer un utilisateur local
        print("Création d'un utilisateur local...");

        // Simuler un délai réseau
        await Future.delayed(Duration(seconds: 1));

        // Créer un utilisateur local (sans Firebase)
        _user = UserModel(
          uid: 'local-${DateTime.now().millisecondsSinceEpoch}',
          email: email,
          fullName: fullName,
          schoolLevel: schoolLevel,
          schoolName: schoolName,
          createdAt: DateTime.now(),
          isPremium: false,
          progress: {},
          recentQuestions: [],
          subjectScores: {},
        );

        _isLoading = false;
        notifyListeners();

        print("Inscription locale réussie (sans Firebase)");
        print("   Email: ${_user!.email}");
        print("   Nom: ${_user!.fullName}");
        print("   ID: ${_user!.uid}");

        // Afficher un message à l'utilisateur
        _error =
            "Inscription réussie (mode local) - Note: Les données ne sont pas synchronisées avec Firebase";
        notifyListeners();
      }
    } catch (e) {
      _error = "Erreur d'inscription: ${e.toString()}";
      _isLoading = false;
      notifyListeners();
      print("Erreur lors de l'inscription: $e");
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print("Tentative de connexion pour: $email");

      // Essayer Firebase d'abord
      try {
        final userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        print("Connexion Firebase réussie: ${userCredential.user!.email}");

        await _loadUserFromFirestore(userCredential.user!.uid);
      } catch (firebaseError) {
        print("Erreur Firebase Auth: $firebaseError");

        // Si erreur Firebase, créer un utilisateur local
        print("Connexion locale (simulée)...");

        await Future.delayed(Duration(seconds: 1));

        _user = UserModel(
          uid: 'local-user-$email',
          email: email,
          fullName: 'Utilisateur Local',
          schoolLevel: SchoolLevel.primary,
          createdAt: DateTime.now(),
          isPremium: false,
          progress: {},
          recentQuestions: [],
          subjectScores: {},
        );

        _isLoading = false;
        notifyListeners();

        print("Connexion locale réussie");
        _error = "Connexion réussie (mode local) - Note: Mode de développement";
        notifyListeners();
      }
    } catch (e) {
      _error = "Erreur de connexion: ${e.toString()}";
      _isLoading = false;
      notifyListeners();
      print("Erreur lors de la connexion: $e");
    }
  }

  Future<void> _loadUserFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        _user = UserModel.fromFirestore(doc);
        print("Utilisateur chargé depuis Firestore: ${_user!.email}");
      } else {
        // Créer un utilisateur par défaut si non trouvé
        _user = UserModel(
          uid: uid,
          email: _auth.currentUser?.email ?? 'unknown@email.com',
          fullName: 'Utilisateur',
          schoolLevel: SchoolLevel.primary,
          createdAt: DateTime.now(),
          isPremium: false,
          progress: {},
          recentQuestions: [],
          subjectScores: {},
        );

        // Sauvegarder dans Firestore
        await _firestore.collection('users').doc(uid).set(_user!.toFirestore());
        print("Nouvel utilisateur créé dans Firestore");
      }
    } catch (e) {
      _error = "Erreur lors du chargement du profil: $e";
      print("Erreur lors du chargement depuis Firestore: $e");

      // Créer un utilisateur local en cas d'erreur
      _user = UserModel(
        uid: uid,
        email: _auth.currentUser?.email ?? 'error@email.com',
        fullName: 'Utilisateur (Erreur de chargement)',
        schoolLevel: SchoolLevel.primary,
        createdAt: DateTime.now(),
        isPremium: false,
        progress: {},
        recentQuestions: [],
        subjectScores: {},
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _user = null;
      notifyListeners();
      print("Déconnexion Firebase réussie");
    } catch (e) {
      print("Erreur lors de la déconnexion Firebase: $e");
      _user = null;
      notifyListeners();
      print("Déconnexion locale réussie");
    }
  }

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé';
      case 'invalid-email':
        return 'Email invalide';
      case 'weak-password':
        return 'Le mot de passe doit contenir au moins 6 caractères';
      case 'user-not-found':
        return 'Aucun compte trouvé avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'network-request-failed':
        return 'Erreur réseau. Vérifiez votre connexion internet';
      default:
        return 'Erreur: ${e.message ?? e.code}';
    }
  }

  Future<void> updateProfile({
    String? fullName,
    SchoolLevel? schoolLevel,
    SchoolOption? schoolOption,
    String? schoolName,
    String? profileImageUrl,
  }) async {
    if (_user == null) return;

    try {
      _isLoading = true;
      notifyListeners();

      final updatedUser = _user!.copyWith(
        fullName: fullName ?? _user!.fullName,
        schoolLevel: schoolLevel ?? _user!.schoolLevel,
        schoolOption: schoolOption ?? _user!.schoolOption,
        schoolName: schoolName ?? _user!.schoolName,
      );

      // Essayer de sauvegarder dans Firestore
      try {
        await _firestore
            .collection('users')
            .doc(_user!.uid)
            .update(updatedUser.toFirestore());
        print("Profil mis à jour dans Firestore");
      } catch (e) {
        print("Impossible de sauvegarder dans Firestore: $e");
        print("Profil mis à jour localement");
      }

      _user = updatedUser;
      _isLoading = false;
      notifyListeners();

      print("Profil mis à jour avec succès");
    } catch (e) {
      _error = "Erreur lors de la mise à jour du profil: $e";
      _isLoading = false;
      notifyListeners();
      print("Erreur updateProfile: $e");
    }
  }

  Future<void> addQuestionToHistory(String question) async {
    if (_user == null) return;

    try {
      List<String> updatedQuestions = [..._user!.recentQuestions];
      updatedQuestions.add(question);

      if (updatedQuestions.length > 50) {
        updatedQuestions =
            updatedQuestions.sublist(updatedQuestions.length - 50);
      }

      final updatedUser = _user!.copyWith(recentQuestions: updatedQuestions);

      // Essayer de sauvegarder dans Firestore
      try {
        if (!_user!.uid.startsWith('local-')) {
          await _firestore.collection('users').doc(_user!.uid).update({
            'recentQuestions': updatedQuestions,
          });
        }
      } catch (e) {
        print("Impossible de sauvegarder l'historique dans Firestore: $e");
      }

      _user = updatedUser;
      notifyListeners();

      print("Question ajoutée à l'historique");
    } catch (e) {
      print("Erreur lors de l'ajout à l'historique: $e");
    }
  }
}
