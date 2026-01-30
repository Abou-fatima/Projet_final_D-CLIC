// lib/presentation/screens/quiz_screen.dart
import 'package:edusmart/data/models/quiz_question.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:edusmart/presentation/providers/quiz_provider.dart';
import 'package:edusmart/app_config.dart';

class QuizScreen extends StatefulWidget {
  final String chapter;
  final String? subject;

  const QuizScreen({
    Key? key,
    required this.chapter,
    this.subject = 'Mathématiques',
  }) : super(key: key);

  @override
  _QuizScreenState createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadQuiz();
    });
  }

  Future<void> _loadQuiz() async {
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);

    await quizProvider.generateQuiz(
      chapter: widget.chapter,
      subject: widget.subject!,
      level: 'intermediate',
      questionCount: 10,
    );
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Quiz: ${widget.chapter}'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            if (quizProvider.isQuizCompleted) {
              quizProvider.resetQuiz();
            }
            Navigator.of(context).pop();
          },
        ),
        actions: [
          if (!quizProvider.isQuizCompleted)
            Padding(
              padding: EdgeInsets.only(right: 16),
              child: Text(
                '${quizProvider.currentQuestionIndex + 1}/${quizProvider.totalQuestions}',
                style: TextStyle(fontSize: 16),
              ),
            ),
        ],
      ),
      body: _buildBody(quizProvider),
    );
  }

  Widget _buildBody(QuizProvider quizProvider) {
    if (quizProvider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Génération du quiz en cours...'),
          ],
        ),
      );
    }

    if (quizProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.red, size: 60),
            SizedBox(height: 20),
            Text(
              quizProvider.error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red),
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _loadQuiz, child: Text('Réessayer')),
          ],
        ),
      );
    }

    if (quizProvider.currentQuiz.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.quiz, color: Colors.grey, size: 60),
            SizedBox(height: 20),
            Text(
              'Aucune question disponible',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (quizProvider.isQuizCompleted) {
      return _buildResults(quizProvider);
    }

    return _buildQuestion(quizProvider);
  }

  Widget _buildQuestion(QuizProvider quizProvider) {
    final question =
        quizProvider.currentQuiz[quizProvider.currentQuestionIndex];
    final userAnswer =
        quizProvider.userAnswers[quizProvider.currentQuestionIndex];

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête de la question
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
color: AppConfig.themeData.primaryColor.withValues(
  alpha: 0.1,
),              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.help_outline,
                  color: AppConfig.themeData.primaryColor,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Question ${quizProvider.currentQuestionIndex + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppConfig.themeData.primaryColor,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getDifficultyColor(question.difficulty),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getDifficultyText(question.difficulty),
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Énoncé de la question
          Text(
            question.question,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),

          SizedBox(height: 30),

          // Options de réponse
          if (question.type == QuestionType.multipleChoice)
            ...question.options!.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final isSelected = userAnswer == option;

              return Container(
                margin: EdgeInsets.only(bottom: 10),
                child: ElevatedButton(
                  onPressed: () {
                    quizProvider.answerQuestion(
                      quizProvider.currentQuestionIndex,
                      option,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected
                        ? AppConfig.themeData.primaryColor
                        : Colors.grey[100],
                    foregroundColor: isSelected ? Colors.white : Colors.black,
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: isSelected
                            ? AppConfig.themeData.primaryColor
                            : Colors.grey[300]!,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? Colors.white : Colors.grey[300],
                        ),
                        child: Center(
                          child: Text(
                            String.fromCharCode(65 + index), // A, B, C, D
                            style: TextStyle(
                              color: isSelected
                                  ? AppConfig.themeData.primaryColor
                                  : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: Text(option, style: TextStyle(fontSize: 16)),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),

          SizedBox(height: 30),

          // Boutons de navigation
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: quizProvider.currentQuestionIndex > 0
                      ? () => quizProvider.previousQuestion()
                      : null,
                  child: Text('Précédent'),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: userAnswer != null
                      ? () {
                          if (quizProvider.currentQuestionIndex <
                              quizProvider.totalQuestions - 1) {
                            quizProvider.nextQuestion();
                          } else {
                            quizProvider.answerQuestion(
                              quizProvider.currentQuestionIndex,
                              userAnswer,
                            );
                          }
                        }
                      : null,
                  child: Text(
                    quizProvider.currentQuestionIndex <
                            quizProvider.totalQuestions - 1
                        ? 'Suivant'
                        : 'Terminer',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResults(QuizProvider quizProvider) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Score
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _getScoreColor(quizProvider.score),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                Text(
                  'Quiz Terminé !',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Votre score',
                  style: TextStyle(
                    fontSize: 16,
color: Colors.white.withAlpha((0.9 * 255).round()),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  '${quizProvider.score.toInt()}%',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10),
                LinearProgressIndicator(
                  value: quizProvider.score / 100,
backgroundColor: Colors.white.withAlpha((0.3 * 255).round()),
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 8,
                ),
                SizedBox(height: 5),
                Text(
                  '${quizProvider.userAnswers.values.where((answer) => answer != null).length} réponses sur ${quizProvider.totalQuestions}',
                  style: TextStyle(color: Colors.white.withAlpha((0.9 * 255).round())),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Boutons d'action
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    quizProvider.resetQuiz();
                  },
                  icon: Icon(Icons.replay),
                  label: Text('Recommencer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConfig.themeData.primaryColor,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: Icon(Icons.home),
                  label: Text('Accueil'),
                ),
              ),
            ],
          ),

          SizedBox(height: 20),

          // Détail des réponses
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Détail des réponses',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  ...quizProvider.currentQuiz.asMap().entries.map((entry) {
                    final index = entry.key;
                    final question = entry.value;
                    final userAnswer = quizProvider.userAnswers[index];
                    final isCorrect = userAnswer == question.correctAnswer;

                    return Container(
                      margin: EdgeInsets.only(bottom: 10),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? Colors.green.withAlpha((0.1 * 255).round())
                            : Colors.red.withAlpha((0.1 * 255).round()),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isCorrect ? Icons.check : Icons.close,
                            color: isCorrect ? Colors.green : Colors.red,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Q${index + 1}: ${question.question}',
                                  style: TextStyle(fontSize: 14),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Votre réponse: ${userAnswer ?? "Non répondue"}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                if (!isCorrect)
                                  Text(
                                    'Réponse correcte: ${question.correctAnswer}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.green[700],
                                    ),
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
            ),
          ),
        ],
      ),
    );
  }

  Color _getDifficultyColor(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return Colors.green;
      case Difficulty.medium:
        return Colors.orange;
      case Difficulty.hard:
        return Colors.red;
    }
  }

  String _getDifficultyText(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return 'Facile';
      case Difficulty.medium:
        return 'Moyen';
      case Difficulty.hard:
        return 'Difficile';
    }
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }
}
