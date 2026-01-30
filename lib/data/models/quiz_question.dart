import 'package:flutter/foundation.dart';

@immutable
class QuizQuestion {
  final String id;
  final String question;
  final String? imageUrl;
  final QuestionType type;
  final List<String>? options;
  final String correctAnswer;
  final String explanation;
  final String subject;
  final String chapter;
  final Difficulty difficulty;
  final int points;

  const QuizQuestion({
    required this.id,
    required this.question,
    this.imageUrl,
    required this.type,
    this.options,
    required this.correctAnswer,
    required this.explanation,
    required this.subject,
    required this.chapter,
    required this.difficulty,
    this.points = 10,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'],
      question: json['question'],
      imageUrl: json['imageUrl'],
      type: QuestionType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      options: json['options'] != null 
          ? List<String>.from(json['options'])
          : null,
      correctAnswer: json['correctAnswer'],
      explanation: json['explanation'],
      subject: json['subject'],
      chapter: json['chapter'],
      difficulty: Difficulty.values.firstWhere(
        (e) => e.toString().split('.').last == json['difficulty'],
      ),
      points: json['points'] ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'imageUrl': imageUrl,
      'type': type.toString().split('.').last,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
      'subject': subject,
      'chapter': chapter,
      'difficulty': difficulty.toString().split('.').last,
      'points': points,
    };
  }
}

enum QuestionType { multipleChoice, trueFalse, fillBlank, matching }
enum Difficulty { easy, medium, hard }