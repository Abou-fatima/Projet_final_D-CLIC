import 'package:flutter/material.dart';
import 'package:edusmart/core/services/ai_service_local.dart'; // <-- Remplacer
import 'package:edusmart/data/models/ai_response.dart';
import 'package:edusmart/data/models/user_model.dart';

class AIProvider with ChangeNotifier {
  // Utiliser AIServiceLocal au lieu de AIService
  final AIServiceLocal _aiService = AIServiceLocal();

  AIResponse? _currentResponse;
  bool _isLoading = false;
  String? _error;
  List<AIResponse> _history = [];

  // Getters
  AIResponse? get currentResponse => _currentResponse;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<AIResponse> get history => _history;

  // Méthode pour poser une question
  Future<void> askQuestion({
    required String question,
    required String subject,
    required SchoolLevel level,
    SchoolOption? schoolOption,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Appel au service local
      final response = await _aiService.askQuestion(
        question: question,
        subject: subject,
        level: level,
        schoolOption: schoolOption,
      );

      _currentResponse = response;
      _history.insert(0, response);

      // Limiter l'historique à 100 éléments
      if (_history.length > 100) {
        _history.removeLast();
      }
    } catch (e) {
      _error = 'Erreur lors de la génération de la réponse: $e';
      _currentResponse = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Réinitialiser la réponse actuelle
  void clearResponse() {
    _currentResponse = null;
    notifyListeners();
  }

  // Réinitialiser l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }

  void setResponse(AIResponse response) {
  _currentResponse = response;
  _history.insert(0, response);

  if (_history.length > 100) {
    _history.removeLast();
  }

  notifyListeners();
}

}
