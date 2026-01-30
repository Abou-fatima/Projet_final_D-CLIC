import 'package:edusmart/data/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:edusmart/presentation/providers/user_provider.dart';
import 'package:edusmart/app_config.dart';

class ProgressScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Progression')),
        body: Center(child: Text('Connectez-vous pour voir votre progression')),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Ma Progression'),
        actions: [
          IconButton(
            icon: Icon(Icons.share),
            onPressed: () {
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsCard(user),
            
            SizedBox(height: 20),
            
            _buildSubjectChart(user),
            
            SizedBox(height: 20),
            
            _buildRecentActivities(user),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatsCard(UserModel user) {
    final totalQuestions = user.progress['totalQuestions'] ?? 0;
    final quizzesCompleted = user.progress['quizzesCompleted'] ?? 0;
    final averageScore = user.progress['averageScore']?.toDouble() ?? 0.0;
    
    return Card(
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Statistiques Globales',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  title: 'Questions',
                  value: totalQuestions.toString(),
                  icon: Icons.question_answer,
                ),
                _buildStatItem(
                  title: 'Quiz',
                  value: quizzesCompleted.toString(),
                  icon: Icons.quiz,
                ),
                _buildStatItem(
                  title: 'Score Moyen',
                  value: '${averageScore.toStringAsFixed(1)}%',
                  icon: Icons.star,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatItem({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
color: AppConfig.themeData.primaryColor.withValues(
  alpha: 0.1,
),            borderRadius: BorderRadius.circular(30),
          ),
          child: Icon(
            icon,
            size: 30,
            color: AppConfig.themeData.primaryColor,
          ),
        ),
        SizedBox(height: 10),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
  
  Widget _buildSubjectChart(UserModel user) {
    final subjects = user.subjectScores.keys.toList();
    final scores = user.subjectScores.values.toList();
    
    if (subjects.isEmpty) {
      return Card(
        elevation: 3,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: Text(
              'Aucune donnée de score disponible',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }
    
    return Card(
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scores par matière',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Container(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < subjects.length) {
                            return Padding(
                              padding: EdgeInsets.only(top: 5),
                              child: Text(
                                subjects[index],
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 10),
                              ),
                            );
                          }
                          return Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}%');
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(subjects.length, (index) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: scores[index],
                          color: _getColorForIndex(index),
                          width: 20,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRecentActivities(UserModel user) {
    final activities = [
      {'date': 'Aujourd\'hui', 'action': 'Quiz Maths complété', 'score': '85%'},
      {'date': 'Hier', 'action': 'Question Physique posée', 'score': ''},
      {'date': '2 jours', 'action': 'Quiz Français complété', 'score': '92%'},
      {'date': '3 jours', 'action': 'Révision Anglais', 'score': ''},
    ];
    
    return Card(
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Activités récentes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Column(
              children: activities.map((activity) {
                return ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppConfig.themeData.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      activity['score']!.isEmpty 
                          ? Icons.question_answer 
                          : Icons.quiz,
                      color: AppConfig.themeData.primaryColor,
                    ),
                  ),
                  title: Text(activity['action']!),
                  subtitle: Text(activity['date']!),
                  trailing: activity['score']!.isNotEmpty
                      ? Chip(
                          label: Text(activity['score']!),
                          backgroundColor: AppConfig.themeData.primaryColor.withValues(alpha: 0.1),
                        )
                      : null,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
  
  Color _getColorForIndex(int index) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
    ];
    return colors[index % colors.length];
  }
}