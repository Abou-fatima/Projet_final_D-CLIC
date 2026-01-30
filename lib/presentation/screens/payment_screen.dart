import 'package:flutter/material.dart';
import 'package:edusmart/app_config.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Abonnement Premium'),
        backgroundColor: AppConfig.themeData.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // En-tête
            _buildHeader(),
            SizedBox(height: 30),
            
            // Plans d'abonnement
            Text(
              'Choisissez votre forfait',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16),
            
            // Carte mensuelle
            _buildPlanCard(
              context,
              title: 'Mensuel',
              price: '5 000 FCFA',
              period: '/mois',
              features: [
                'Accès à tous les cours',
                'Support prioritaire',
                'Téléchargement de contenu',
                'Certificats de complétion',
              ],
              isPopular: false,
            ),
            SizedBox(height: 16),
            
            // Carte annuelle (offre populaire)
            _buildPlanCard(
              context,
              title: 'Annuel',
              price: '50 000 FCFA',
              period: '/an',
              originalPrice: '60 000 FCFA',
              features: [
                'Tout le forfait mensuel',
                'Économisez 10 000 FCFA',
                'Mises à jour gratuites',
                'Accès anticipé aux nouveaux cours',
              ],
              isPopular: true,
            ),
            SizedBox(height: 16),
            
            // Carte trimestrielle
            _buildPlanCard(
              context,
              title: 'Trimestriel',
              price: '12 000 FCFA',
              period: '/3 mois',
              features: [
                'Accès à tous les cours',
                'Support prioritaire',
                'Téléchargement de contenu',
              ],
              isPopular: false,
            ),
            SizedBox(height: 30),
            
            // Bouton pour passer au paiement
            ElevatedButton(
              onPressed: () {
                _navigateToPayment(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 55),
                backgroundColor: AppConfig.themeData.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
              ),
              child: Text(
                'Choisir ce forfait',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConfig.themeData.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppConfig.themeData.primaryColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.star,
            size: 60,
            color: AppConfig.themeData.primaryColor,
          ),
          SizedBox(height: 16),
          Text(
            'Passez à Premium',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Débloquez toutes les fonctionnalités exclusives et accédez à du contenu premium',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context, {
    required String title,
    required String price,
    required String period,
    String? originalPrice,
    required List<String> features,
    required bool isPopular,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isPopular 
              ? AppConfig.themeData.primaryColor 
              : Colors.grey[300]!,
          width: isPopular ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bannière "Populaire" si applicable
            if (isPopular)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppConfig.themeData.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'POPULAIRE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (isPopular) SizedBox(height: 12),
            
            // Titre et prix
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (originalPrice != null)
                      Text(
                        originalPrice,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          price,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppConfig.themeData.primaryColor,
                          ),
                        ),
                        SizedBox(width: 4),
                        Text(
                          period,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 20),
            
            // Liste des fonctionnalités
            ...features.map((feature) => Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  void _navigateToPayment(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(),
      ),
    );
  }
}

// Votre écran de paiement existant (légèrement modifié)
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  void _handlePayment(BuildContext context, String method) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Paiement via $method en cours...'),
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(Duration(seconds: 2), () {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Abonnement Premium activé !'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
      Navigator.pop(context); // Retour à l'écran principal
    });
  }

  Widget _buildPaymentButton(BuildContext context, String label, Color color, IconData icon) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        trailing: Radio<String>(
          value: label,
          groupValue: 'MTN Mobile Money', // Valeur présélectionnée
          onChanged: (value) {
            _handlePayment(context, label);
          },
          activeColor: AppConfig.themeData.primaryColor,
        ),
        onTap: () => _handlePayment(context, label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Méthode de paiement'),
        backgroundColor: AppConfig.themeData.primaryColor,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Résumé de l'abonnement
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Récapitulatif',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Forfait Annuel', style: TextStyle(fontSize: 16)),
                        Text(
                          '50 000 FCFA',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppConfig.themeData.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Divider(),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total', style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        )),
                        Text(
                          '50 000 FCFA',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppConfig.themeData.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 30),
            
            Text(
              'Choisissez votre méthode de paiement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16),
            
            // Méthodes de paiement
            _buildPaymentButton(context, 'Orange Money', Colors.orange, Icons.phone_iphone),
            SizedBox(height: 12),
            _buildPaymentButton(context, 'MTN Mobile Money', Colors.yellow[800]!, Icons.mobile_friendly),
            SizedBox(height: 12),
            _buildPaymentButton(context, 'Carte Bancaire', Colors.blue, Icons.credit_card),
            SizedBox(height: 12),
            _buildPaymentButton(context, 'PayPal', Colors.indigo, Icons.account_balance_wallet),
            
            Spacer(),
            
            // Informations de sécurité
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock, color: Colors.green, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Paiement sécurisé - Vos données sont protégées',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



