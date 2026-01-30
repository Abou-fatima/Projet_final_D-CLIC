import 'package:flutter/foundation.dart';
import 'package:edusmart/data/models/quiz_question.dart';

@immutable
class AIResponse {
  final String answer;
  final String explanation;
  final List<String> relatedTopics;
  final List<QuizQuestion>? suggestedExercises;
  final bool requiresFollowUp;

  const AIResponse({
    required this.answer,
    required this.explanation,
    this.relatedTopics = const [],
    this.suggestedExercises,
    this.requiresFollowUp = false,
  });

  factory AIResponse.fromJson(Map<String, dynamic> json) {
    return AIResponse(
      answer: json['answer'],
      explanation: json['explanation'],
      relatedTopics: List<String>.from(json['relatedTopics'] ?? []),
      suggestedExercises: json['suggestedExercises'] != null
          ? (json['suggestedExercises'] as List)
                .map((e) => QuizQuestion.fromJson(e))
                .toList()
          : null,
      requiresFollowUp: json['requiresFollowUp'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'answer': answer,
      'explanation': explanation,
      'relatedTopics': relatedTopics,
      'suggestedExercises': suggestedExercises?.map((e) => e.toJson()).toList(),
      'requiresFollowUp': requiresFollowUp,
    };
  }
}
