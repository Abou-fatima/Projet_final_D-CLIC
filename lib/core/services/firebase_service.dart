import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:edusmart/data/models/user_model.dart';

class FirebaseService {
  static late FirebaseAuth _auth;
  static late FirebaseFirestore _firestore;
  static late FirebaseStorage _storage;

  static Future<void> initialize() async {
    print("Initialisation des services Firebase...");

    try {
      await Firebase.initializeApp();
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
      _storage = FirebaseStorage.instance;

      print("Services Firebase initialisés avec succès");
    } catch (e) {
      print("Erreur critique lors de l'initialisation Firebase: $e");
      rethrow;
    }
  }

  // === INSCRIPTION SIMPLIFIÉE ===
  static Future<UserModel?> signUpUser({
    required String email,
    required String password,
    required String fullName,
    required SchoolLevel schoolLevel,
    SchoolOption? schoolOption,
    String? schoolName,
  }) async {
    try {
      print("Début du processus d'inscription");
      print("Email: $email");
      print("Nom complet: $fullName");
      print("Niveau: ${schoolLevel.toString().split('.').last}");

      // Étape 1: Créer l'utilisateur
      UserCredential userCredential;
      try {
        userCredential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        print("Compte Auth créé avec succès");
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          print("Email déjà utilisé: $email");
          throw FirebaseAuthException(
            code: 'email-already-in-use',
            message: 'Cet email est déjà utilisé',
          );
        } else {
          print("Erreur Firebase Auth: ${e.code} - ${e.message}");
          rethrow;
        }
      }

      // Étape 2: Obtenir l'UID
      String uid = userCredential.user!.uid;
      print("UID obtenu: $uid");

      // Étape 3: Créer le modèle utilisateur
      final userModel = UserModel(
        uid: uid,
        email: email,
        fullName: fullName,
        schoolLevel: schoolLevel,
        schoolOption: schoolOption,
        schoolName: schoolName,
        createdAt: DateTime.now(),
        isPremium: false,
        progress: {},
        recentQuestions: [],
        subjectScores: {},
      );

      // Étape 4: Sauvegarder dans Firestore
      await _saveUserToFirestore(userModel);

      print("INSCRIPTION RÉUSSIE !");
      return userModel;
    } catch (e) {
      print("Erreur lors de l'inscription: $e");
      rethrow;
    }
  }

  // === SAUVEGARDE DANS FIRESTORE ===
  static Future<void> _saveUserToFirestore(UserModel user) async {
    try {
      print("Sauvegarde dans Firestore...");

      // Utiliser la méthode toFirestore() de votre modèle
      final userData = user.toFirestore();

      await _firestore.collection('users').doc(user.uid).set(userData);

      print("Données sauvegardées dans Firestore");

      // Vérification
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        print("Document vérifié: ${doc.id}");
      }
    } catch (e) {
      print("Erreur lors de la sauvegarde Firestore: $e");
      rethrow;
    }
  }

  // === VÉRIFICATION DES DONNÉES ===
  static Future<void> verifyUserData(String uid, String email) async {
    print("Vérification des données...");

    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        print("Utilisateur trouvé dans Firestore!");
        final data = doc.data();
        print("Résumé:");
        print("UID: ${data?['uid']}");
        print("Email: ${data?['email']}");
        print("Nom: ${data?['fullName']}");
        print("Niveau: ${data?['schoolLevel']}");
      } else {
        print("Document non trouvé!");
      }
    } catch (e) {
      print("Erreur lors de la vérification: $e");
    }
  }

  // === GET CURRENT USER ===
  static Future<UserModel?> getCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print("Aucun utilisateur connecté");
        return null;
      }

      print("Récupération de l'utilisateur: ${user.uid}");

      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (userDoc.exists) {
        print("Utilisateur trouvé dans Firestore");
        return UserModel.fromFirestore(userDoc);
      } else {
        print("Utilisateur non trouvé dans Firestore");
        return UserModel(
          uid: user.uid,
          email: user.email ?? "",
          fullName: user.displayName ?? "Utilisateur",
          schoolLevel: SchoolLevel.primary,
          createdAt: DateTime.now(),
          isPremium: false,
          progress: {},
          recentQuestions: [],
          subjectScores: {},
        );
      }
    } catch (e) {
      print("Erreur lors de la récupération de l'utilisateur: $e");
      return null;
    }
  }

  // === VÉRIFIER SI EMAIL EXISTE (NOUVELLE MÉTHODE) ===
  static Future<bool> checkEmailExists(String email) async {
    try {
      // Méthode alternative sans fetchSignInMethodsForEmail
      // On tente de se connecter avec un faux mot de passe
      try {
        await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: "fakepassword123!",
        );
        // Si on arrive ici, c'est que l'email existe (mais le mot de passe est faux)
        // On déconnecte immédiatement
        await _auth.signOut();
        return true;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') {
          // L'utilisateur n'existe pas
          return false;
        } else if (e.code == 'wrong-password') {
          // L'utilisateur existe mais le mot de passe est faux
          return true;
        } else {
          // Autre erreur, on considère que l'email n'existe pas
          return false;
        }
      }
    } catch (e) {
      print("Erreur lors de la vérification de l'email: $e");
      return false;
    }
  }

  // === MÉTHODE DE TEST ===
  static Future<void> testFirestoreConnection() async {
    print("Test de connexion Firestore...");

    try {
      await _firestore.collection('test').doc('test_connection').set({
        'message': 'Test réussi',
        'timestamp': Timestamp.now(),
      });

      print("Écriture test réussie");

      // Lire le test
      final doc =
          await _firestore.collection('test').doc('test_connection').get();
      if (doc.exists) {
        print("Lecture test réussie");
        print("Données: ${doc.data()}");
      }
    } catch (e) {
      print("Échec du test: $e");
    }
  }

  // === CONVERSION UTILES ===
  static SchoolLevel? stringToSchoolLevel(String level) {
    try {
      return SchoolLevel.values.firstWhere(
        (e) => e.toString().split('.').last == level.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  static SchoolOption? stringToSchoolOption(String option) {
    try {
      return SchoolOption.values.firstWhere(
        (e) => e.toString().split('.').last == option.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  // === LISTER LES UTILISATEURS ===
  static Future<void> listAllUsers() async {
    print("Liste des utilisateurs...");

    try {
      final snapshot = await _firestore.collection('users').get();

      if (snapshot.docs.isEmpty) {
        print("Aucun utilisateur trouvé");
      } else {
        print("${snapshot.docs.length} utilisateur(s):");
        for (var doc in snapshot.docs) {
          final data = doc.data();
          print("   - ${doc.id}: ${data['email']} (${data['fullName']})");
        }
      }
    } catch (e) {
      print("Erreur: $e");
    }
  }

  // Getters
  static FirebaseFirestore get firestore => _firestore;
  static FirebaseAuth get auth => _auth;
  static FirebaseStorage get storage => _storage;
}
