import 'package:flutter/material.dart';
import 'package:edusmart/core/services/ai_service.dart';
import 'package:edusmart/data/models/quiz_question.dart';

class QuizProvider with ChangeNotifier {
  final AIService _aiService;

  List<QuizQuestion> _currentQuiz = [];
  Map<int, String?> _userAnswers = {};
  int _currentQuestionIndex = 0;
  bool _isQuizCompleted = false;
  double _score = 0.0;
  bool _isLoading = false;
  String? _error;

  QuizProvider({required AIService aiService}) : _aiService = aiService;

  List<QuizQuestion> get currentQuiz => _currentQuiz;
  Map<int, String?> get userAnswers => _userAnswers;
  int get currentQuestionIndex => _currentQuestionIndex;
  bool get isQuizCompleted => _isQuizCompleted;
  double get score => _score;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalQuestions => _currentQuiz.length;

  Future<void> generateQuiz({
    required String chapter,
    required String subject,
    required String level,
    int questionCount = 10,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Pour l'instant, on crée des questions factices
      _currentQuiz = await _aiService.generateQuiz(
        chapter: chapter,
        subject: subject,
        level: level,
        questionCount: questionCount,
      );

      _resetQuiz();
    } catch (e) {
      _error = 'Erreur lors de la génération du quiz: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void answerQuestion(int questionIndex, String answer) {
    if (questionIndex >= 0 && questionIndex < _currentQuiz.length) {
      _userAnswers[questionIndex] = answer;

      // Si c'est la dernière question, calculer le score
      if (questionIndex == _currentQuiz.length - 1) {
        _calculateScore();
        _isQuizCompleted = true;
      } else {
        _currentQuestionIndex = questionIndex + 1;
      }

      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentQuestionIndex < _currentQuiz.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  void resetQuiz() {
    _resetQuiz();
    notifyListeners();
  }

  void _resetQuiz() {
    _userAnswers.clear();
    _currentQuestionIndex = 0;
    _isQuizCompleted = false;
    _score = 0.0;
  }

  void _calculateScore() {
    int correctAnswers = 0;

    for (int i = 0; i < _currentQuiz.length; i++) {
      final question = _currentQuiz[i];
      final userAnswer = _userAnswers[i];

      if (userAnswer == question.correctAnswer) {
        correctAnswers++;
      }
    }

    _score = (correctAnswers / _currentQuiz.length) * 100;
  }
}
