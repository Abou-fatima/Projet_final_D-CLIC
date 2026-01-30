import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:edusmart/data/models/ai_response.dart';
import 'package:edusmart/data/models/user_model.dart';
import 'package:edusmart/data/models/quiz_question.dart';

class AIService {
  // URL de l'API OpenAI
  static const String _openAIUrl = 'https://api.openai.com/v1/chat/completions';

  // Clé pour stocker dans SharedPreferences
  static const String _prefsKey =
      'REDACTED_OPENAI_KEY';

  // Variable pour stocker la clé en mémoire
  static String? _apiKey;

  // Initialiser la clé depuis les préférences partagées
  static Future<void> initApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString(_prefsKey);
  }

  // Sauvegarder la clé
  static Future<void> saveApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, key);
    _apiKey = key;
  }

  // Vérifier si la clé est configurée
  static Future<bool> isApiKeyConfigured() async {
    if (_apiKey == null) {
      await initApiKey();
    }
    return _apiKey != null && _apiKey!.isNotEmpty;
  }

  // Récupérer la clé (pour usage interne)
  static String? getApiKey() {
    return _apiKey;
  }

  Future<AIResponse> askQuestion({
    required String question,
    required SchoolLevel level,
    required String subject,
    SchoolOption? schoolOption,
  }) async {
    try {
      // Vérifier si la clé est configurée
      if (!await isApiKeyConfigured() || _apiKey == null) {
        return AIResponse(
          answer: 'Configuration requise',
          explanation:
              'Veuillez configurer votre clé OpenAI dans les paramètres de l\'application.',
          relatedTopics: [],
        );
      }

      // Construire le prompt
      final messages = [
        {
          "role": "system",
          "content": _buildSystemPrompt(level, subject, schoolOption),
        },
        {
          "role": "user",
          "content": question,
        },
      ];

      print('Envoi de la requête à OpenAI...');

      final response = await http.post(
        Uri.parse(_openAIUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "model": "gpt-3.5-turbo",
          "messages": messages,
          "max_tokens": 1500,
          "temperature": 0.7,
        }),
      );

      print('Code HTTP : ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['choices'] != null &&
            data['choices'].isNotEmpty &&
            data['choices'][0]['message'] != null) {
          final text = data['choices'][0]['message']['content'];

          return AIResponse(
            answer: text,
            explanation: text,
            relatedTopics: _extractRelatedTopics(text),
          );
        }
      }

      // Gestion des erreurs HTTP
      return _handleErrorResponse(response);
    } catch (e) {
      print('Erreur dans AIService : $e');
      return AIResponse(
        answer: 'Erreur de connexion',
        explanation: 'Veuillez vérifier votre connexion Internet et réessayer.',
        relatedTopics: [],
      );
    }
  }

  String _buildSystemPrompt(
    SchoolLevel level,
    String subject,
    SchoolOption? schoolOption,
  ) {
    final levelStr = _translateLevel(level);
    final optionStr =
        schoolOption != null ? 'Option : ${schoolOption.name}\n' : '';

    return """
Tu es EduSmart, un assistant pédagogique expert.
Niveau : $levelStr
Matière : $subject
$optionStr

Instructions :
1. Réponds en français uniquement
2. Sois pédagogique et encourageant
3. Adapte tes explications au niveau scolaire
4. Fournis toujours un exemple concret
5. Structure ta réponse avec des paragraphes clairs
6. Utilise un ton amical et professionnel
""";
  }

  AIResponse _handleErrorResponse(http.Response response) {
    final statusCode = response.statusCode;
    String errorMessage = 'Erreur inconnue';

    switch (statusCode) {
      case 401:
        errorMessage = 'Clé API invalide. Veuillez vérifier votre clé OpenAI.';
        break;
      case 429:
        errorMessage = 'Limite de requêtes atteinte. Réessayez plus tard.';
        break;
      case 500:
        errorMessage =
            'Erreur serveur OpenAI. Réessayez dans quelques instants.';
        break;
      default:
        errorMessage = 'Erreur ${response.statusCode} : ${response.body}';
    }

    return AIResponse(
      answer: 'Erreur technique',
      explanation: errorMessage,
      relatedTopics: [],
    );
  }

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

  Future<List<QuizQuestion>> generateQuiz({
    required String chapter,
    required String subject,
    required String level,
    required int questionCount,
  }) async {
    if (!await isApiKeyConfigured() || _apiKey == null) {
      throw Exception('Clé OpenAI non configurée');
    }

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

    final response = await http.post(
      Uri.parse(_openAIUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        "model": "gpt-3.5-turbo",
        "messages": [
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.7,
        "max_tokens": 2000,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur OpenAI: ${response.body}');
    }

    final data = jsonDecode(response.body);
    final content = data['choices'][0]['message']['content'];

    final List decoded = jsonDecode(content);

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
