// lib/core/services/analytics_service.dart
import 'package:edusmart/data/models/user_model.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  
  void logQuestionAsked(String subject, SchoolLevel level) {
    _analytics.logEvent(
      name: 'question_asked',
      parameters: {
        'subject': subject,
        'level': level.toString(),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }
  
  void logQuizCompleted(double score, String chapter) {
    _analytics.logEvent(
      name: 'quiz_completed',
      parameters: {
        'score': score,
        'chapter': chapter,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }
}