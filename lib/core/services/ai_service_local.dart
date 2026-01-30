import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:edusmart/data/models/ai_response.dart';
import 'package:edusmart/data/models/user_model.dart';
import 'package:edusmart/data/models/quiz_question.dart';

class AIServiceLocal {
  // URL du serveur Python local
  static const String _localAIUrl = 'https://edusmartai.onrender.com/chat';

  /// Pose une question à l'IA locale
  Future<AIResponse> askQuestion({
    required String question,
    required SchoolLevel level,
    required String subject,
    SchoolOption? schoolOption,
  }) async {
    try {
      final prompt = _buildPrompt(question, level, subject, schoolOption);
      print('Prompt envoyé au serveur local: $prompt');

      // Envoi de la requête POST au serveur local
      final response = await http.post(
        Uri.parse(_localAIUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"message": prompt}),
      );

      print('Status code reçu: ${response.statusCode}');
      print('Body reçu: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Data décodée: $data');

        return AIResponse(
          answer: data['response'] ?? 'Votre essaie gratuit est epuisé , Rendez-vous dans https://platform.openai.com/account/usage pour prendre un abonnement.',
          explanation: data['response'] ?? 'Votre essaie gratuit est epuisé , Rendez-vous dans https://platform.openai.com/account/usage pour prendre un abonnement.',
          relatedTopics: _extractRelatedTopics(data['response'] ?? ''),
        );
      } else {
        print(
            'Erreur serveur: status ${response.statusCode}, body: ${response.body}');
        return AIResponse(
          answer: 'Erreur serveur localement',
          explanation:
              'Statut ${response.statusCode}: ${response.body}', // Affiche le détail
          relatedTopics: [],
        );
      }
    } catch (e, stack) {
      print('Exception attrapée dans askQuestion: $e');
      print(stack);

      return AIResponse(
        answer: 'Erreur de connexion',
        explanation: e.toString(),
        relatedTopics: [],
      );
    }
  }

  /// Construit le prompt pédagogique pour TinyLLaMA
  String _buildPrompt(
    String question,
    SchoolLevel level,
    String subject,
    SchoolOption? schoolOption,
  ) {
    final levelStr = _translateLevel(level);

    return """
Tu es un professeur de $subject.
Niveau : $levelStr.

Réponds clairement et simplement à la question suivante :

$question
""";
  }

  /// Traduit le niveau scolaire en texte
  String _translateLevel(SchoolLevel level) {
    switch (level) {
      case SchoolLevel.primary:
        return 'Primaire (6-11 ans)';
      case SchoolLevel.middle:
        return 'Collège (11-15 ans)';
      case SchoolLevel.high:
        return 'Lycée (15-18 ans)';
    }
  }

  /// Extrait les sujets liés dans la réponse
  List<String> _extractRelatedTopics(String answer) {
    final keywords = {
      'mathématiques': [
        'équation',
        'calcul',
        'géométrie',
        'algèbre',
        'théorème',
        'fraction'
      ],
      'physique': ['force', 'énergie', 'mouvement', 'circuit', 'onde', 'atome'],
      'chimie': [
        'molécule',
        'réaction',
        'élément',
        'composé',
        'tableau périodique'
      ],
      'français': [
        'grammaire',
        'conjugaison',
        'orthographe',
        'syntaxe',
        'littérature'
      ],
    };

    final answerLower = answer.toLowerCase();
    final List<String> topics = [];

    keywords.forEach((subject, words) {
      for (final word in words) {
        if (answerLower.contains(word)) {
          topics.add(word);
          if (topics.length >= 3) return;
        }
      }
    });

    return topics.isNotEmpty
        ? topics.sublist(0, min(3, topics.length))
        : ['apprentissage'];
  }

  int min(int a, int b) => a < b ? a : b;

  /// Génération de quiz (optionnel)
  Future<List<QuizQuestion>> generateQuiz({
    required String chapter,
    required String subject,
    required String level,
    required int questionCount,
  }) async {
    final prompt = """
Génère $questionCount questions à choix multiples pour un quiz scolaire.

Chapitre : $chapter
Matière : $subject
Niveau : $level

Format STRICT JSON :
[
  {
    "question": "...",
    "options": ["A", "B", "C", "D"],
    "correctAnswer": "A",
    "explanation": "..."
  }
]
""";

    print('Prompt quiz: $prompt');

    final response = await http.post(
      Uri.parse(_localAIUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"prompt": prompt}),
    );

    print('Status code quiz: ${response.statusCode}');
    print('Body quiz: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Erreur serveur local: ${response.body}');
    }

    final data = jsonDecode(response.body)['response'];
    final List decoded = jsonDecode(data);

    return decoded.asMap().entries.map((entry) {
      final index = entry.key;
      final q = entry.value;

      return QuizQuestion(
        id: '${chapter}_$index',
        question: q['question'],
        type: QuestionType.multipleChoice,
        options: List<String>.from(q['options']),
        correctAnswer: q['correctAnswer'],
        explanation: q['explanation'],
        subject: subject,
        chapter: chapter,
        difficulty: Difficulty.medium,
        points: 10,
      );
    }).toList();
  }
}
