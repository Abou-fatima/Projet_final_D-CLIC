import 'package:flutter/material.dart';
import 'package:edusmart/app_config.dart';

class QuizSelectionScreen extends StatelessWidget {
  final List<String> subjects = ['Mathématiques', 'Physique-Chimie', 'Français', 'Anglais'];
  final Map<String, List<String>> chapters = {
    'Mathématiques': ['Algèbre', 'Géométrie', 'Calcul', 'Statistiques'],
    'Physique-Chimie': ['Mécanique', 'Électricité', 'Chimie organique', 'Thermodynamique'],
    'Français': ['Grammaire', 'Conjugaison', 'Orthographe', 'Littérature'],
    'Anglais': ['Grammaire', 'Vocabulaire', 'Conjugaison', 'Compréhension'],
  };
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sélectionner un Quiz'),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Text(
            'Choisissez une matière',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppConfig.themeData.primaryColor,
            ),
          ),
          SizedBox(height: 20),
          
          ...subjects.map((subject) {
            return Card(
              margin: EdgeInsets.only(bottom: 16),
              child: ExpansionTile(
                leading: Icon(
                  _getSubjectIcon(subject),
                  color: AppConfig.themeData.primaryColor,
                ),
                title: Text(
                  subject,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Chapitres disponibles:',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: chapters[subject]!.map((chapter) {
                            return ElevatedButton(
                              onPressed: () {
                              },
                              child: Text(chapter),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConfig.themeData.primaryColor,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
  
  IconData _getSubjectIcon(String subject) {
    switch (subject) {
      case 'Mathématiques':
        return Icons.calculate;
      case 'Physique-Chimie':
        return Icons.science;
      case 'Français':
        return Icons.menu_book;
      case 'Anglais':
        return Icons.language;
      default:
        return Icons.question_mark;
    }
  }
}