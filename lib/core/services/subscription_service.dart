// lib/core/services/subscription_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SubscriptionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<bool> activatePremium(String subscriptionId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await _firestore.collection('users').doc(user.uid).update({
        'isPremium': true,
        'premiumActivatedAt': FieldValue.serverTimestamp(),
        'subscriptionId': subscriptionId,
        'premiumUntil': _calculatePremiumEndDate(),
      });

      return true;
    } catch (e) {
      print('Error activating premium: $e');
      return false;
    }
  }

  Future<bool> checkPremiumStatus(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();

      if (!doc.exists) return false;

      final data = doc.data() as Map<String, dynamic>;

      // Vérifier si l'utilisateur a un abonnement premium
      if (data['isPremium'] != true) return false;

      // Vérifier la date d'expiration
      final premiumUntil = data['premiumUntil'] as Timestamp?;
      if (premiumUntil == null) return false;

      return DateTime.now().isBefore(premiumUntil.toDate());
    } catch (e) {
      print('Error checking premium status: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> getSubscriptionInfo(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();

      if (!doc.exists) {
        return {
          'isPremium': false,
          'premiumUntil': null,
          'daysRemaining': 0,
        };
      }

      final data = doc.data() as Map<String, dynamic>;
      final isPremium = data['isPremium'] ?? false;
      final premiumUntil = data['premiumUntil'] as Timestamp?;

      int daysRemaining = 0;
      if (premiumUntil != null && isPremium) {
        final now = DateTime.now();
        final endDate = premiumUntil.toDate();
        daysRemaining = endDate.difference(now).inDays;
      }

      return {
        'isPremium': isPremium,
        'premiumUntil': premiumUntil?.toDate(),
        'daysRemaining': daysRemaining,
        'subscriptionId': data['subscriptionId'],
      };
    } catch (e) {
      print('Error getting subscription info: $e');
      return {
        'isPremium': false,
        'premiumUntil': null,
        'daysRemaining': 0,
      };
    }
  }

  Future<bool> cancelSubscription(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isPremium': false,
        'subscriptionId': FieldValue.delete(),
        'premiumUntil': FieldValue.delete(),
      });

      return true;
    } catch (e) {
      print('Error cancelling subscription: $e');
      return false;
    }
  }

  Timestamp _calculatePremiumEndDate() {
    final now = DateTime.now();
    final oneMonthLater = now.add(Duration(days: 30));
    return Timestamp.fromDate(oneMonthLater);
  }

  // Fonction pour simuler l'achat (à remplacer par un vrai système de paiement)
  Future<Map<String, dynamic>> purchasePremium() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Utilisateur non connecté');
      }

      // Générer un ID de souscription factice
      final subscriptionId = 'premium_${DateTime.now().millisecondsSinceEpoch}';

      // Activer le premium
      final success = await activatePremium(subscriptionId);

      if (success) {
        return {
          'success': true,
          'subscriptionId': subscriptionId,
          'message': 'Abonnement premium activé avec succès',
        };
      } else {
        return {
          'success': false,
          'message': 'Erreur lors de l\'activation de l\'abonnement',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur: $e',
      };
    }
  }
}
