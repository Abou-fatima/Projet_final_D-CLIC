import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:edusmart/presentation/providers/user_provider.dart';
import 'package:edusmart/presentation/providers/ai_provider.dart';
import 'package:edusmart/data/models/ai_response.dart';
import 'package:edusmart/presentation/widgets/question_history_item.dart';
import 'package:edusmart/presentation/screens/quiz_selection_screen.dart';
import 'package:edusmart/presentation/screens/progress_screen.dart';
import 'package:edusmart/presentation/screens/profile_screen.dart';
import 'package:edusmart/presentation/screens/api_config_screen.dart';
// import 'package:edusmart/core/services/ai_service.dart';
import 'package:edusmart/core/services/ai_service_local.dart';
import 'package:edusmart/app_config.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _questionController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;
  String _selectedSubject = 'Mathématiques';
  List<String> _subjects = [
    'Mathématiques',
    'Physique-Chimie',
    'Français',
    'Anglais',
  ];
  bool _apiConfigured = true;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    // _checkApiConfiguration();
  }

  Future<void> _initSpeech() async {
    try {
      bool available = await _speech.initialize(
        onStatus: (status) {
          print('Speech status: $status');
          setState(() {
            _isListening = _speech.isListening;
          });
        },
        onError: (error) {
          print('Speech error: $error');
          setState(() {
            _isListening = false;
          });
        },
      );

      setState(() {
        _speechAvailable = available;
      });

      if (!available) {
        print('Speech recognition not available');
      }
    } catch (e) {
      print('Error initializing speech: $e');
      setState(() {
        _speechAvailable = false;
      });
    }
  }

  // Future<void> _checkApiConfiguration() async {
  //   try {
  //     final isConfigured = await AIServiceLocal.isApiKeyConfigured();
  //     setState(() {
  //       _apiConfigured = isConfigured;
  //     });
  //   } catch (e) {
  //     print('Error checking API configuration: $e');
  //   }
  // }

  Future<void> _startListening() async {
    if (!_speechAvailable) {
      await _initSpeech();
      if (!_speechAvailable) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reconnaissance vocale non disponible'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    if (_isListening) {
      await _stopListening();
      return;
    }

    try {
      bool available = await _speech.initialize();
      if (available) {
        await _speech.listen(
          onResult: (result) {
            setState(() {
              if (result.finalResult) {
                _questionController.text = result.recognizedWords;
              }
            });
          },
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 5),
          localeId: 'fr-FR',
          onSoundLevelChange: (level) {},
          partialResults: true,
          listenMode: stt.ListenMode.dictation, // remplace l'ancien options
        );

        setState(() => _isListening = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Impossible d\'accéder au microphone'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error starting speech: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _stopListening() async {
    try {
      await _speech.stop();
      setState(() => _isListening = false);
    } catch (e) {
      print('Error stopping speech: $e');
      setState(() => _isListening = false);
    }
  }

  void _showConfigDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configuration requise'),
        content: const Text(
          'Pour obtenir une réponse de l\'assistant EduSmart, '
          'vous devez d\'abord configurer votre clé OpenAI.\n\n'
          'Voulez-vous configurer maintenant ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Plus tard'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ApiConfigScreen()),
              ).then((_) async {
                // await _checkApiConfiguration();
              });
            },
            child: const Text('Configurer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConfig.themeData.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _askQuestion() async {
  if (_questionController.text.isEmpty) return;

  final aiService = AIServiceLocal();

  final response = await aiService.askQuestion(
    question: _questionController.text,
    level: Provider.of<UserProvider>(context, listen: false).user!.schoolLevel,
    subject: _selectedSubject,
  );

  print('Réponse IA: ${response.answer}');

  // Mettre à jour l'UI avec AIProvider
  final aiProvider = Provider.of<AIProvider>(context, listen: false);
  aiProvider.setResponse(response);

  _questionController.clear();
}


  @override
  Widget build(BuildContext context) {
    // final userProvider = Provider.of<UserProvider>(context);
    final aiProvider = Provider.of<AIProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('EduSmart Assistant'),
        elevation: 1.5,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.settings),
          //   onPressed: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //           builder: (context) => const ApiConfigScreen()),
          //     ).then((_) async {
          //       // await _checkApiConfiguration();
          //     });
          //   },
          //   tooltip: 'Paramètres API',
          // ),
          IconButton(
            icon: Icon(EvaIcons.barChart),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => ProgressScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Section de question
          _buildQuestionSection(),

          // Séparateur
          Container(height: 1, color: Colors.grey[200]),

          // Onglets
          _buildSubjectTabs(),

          // Contenu
          Expanded(child: _buildContent(aiProvider)),
        ],
      ),
      floatingActionButton: _apiConfigured
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (context) => QuizSelectionScreen()),
                );
              },
              child: Icon(Icons.quiz),
              backgroundColor: AppConfig.themeData.primaryColor,
            )
          : FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ApiConfigScreen()),
                ).then((_) async {
                  // await _checkApiConfiguration();
                });
              },
              backgroundColor: Colors.orange,
              icon: const Icon(Icons.vpn_key),
              label: const Text('Configurer API'),
            ),
    );
  }

  Widget _buildQuestionSection() {
    return Container(
      padding: EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          Text(
            'Comment puis-je vous aider ?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 16),

          // Message d'alerte si l'API n'est pas configurée
          if (!_apiConfigured) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vous pouvez poser votre question',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[800],
                          ),
                        ),
                        Text(
                          'Configurez l\'API pour obtenir une réponse',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ApiConfigScreen()),
                      ).then((_) async {
                        // await _checkApiConfiguration();
                      });
                    },
                    child: Text('Configurer',
                        style: TextStyle(color: Colors.orange)),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
          ],

          // Zone de saisie avec indicateur vocal
          Stack(
            children: [
              TextField(
                controller: _questionController,
                maxLines: 3,
                enabled: true,
                decoration: InputDecoration(
                  hintText: 'Posez votre question ici...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                  contentPadding: EdgeInsets.only(
                    left: 16,
                    top: 16,
                    bottom: 16,
                    right: 60, // Espace pour le bouton
                  ),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: GestureDetector(
                  onTap: _startListening,
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _isListening
                          ? Colors.red
                          : AppConfig.themeData.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isListening ? Icons.mic_off : Icons.mic,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Indicateur d'écoute
          if (_isListening) ...[
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mic, color: Colors.red, size: 16),
                SizedBox(width: 8),
                Text(
                  'Écoute en cours... Parlez maintenant',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],

          SizedBox(height: 16),

          // Boutons d'action
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedSubject,
                  items: _subjects.map((subject) {
                    return DropdownMenuItem(
                      value: subject,
                      child: Text(subject),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedSubject = value!;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Matière',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
              ),
              SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () {
                  if (_questionController.text.isNotEmpty) {
                    _askQuestion();
                  }
                },
                icon: Icon(Icons.send),
                label: Text('Demander'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(120, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: _questionController.text.isEmpty
                      ? Colors.grey[400]
                      : AppConfig.themeData.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectTabs() {
    return Container(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _subjects.length,
        itemBuilder: (context, index) {
          final subject = _subjects[index];
          final isSelected = _selectedSubject == subject;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedSubject = subject;
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              margin: EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppConfig.themeData.primaryColor
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  subject,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(AIProvider aiProvider) {
    // Message si l'API n'est pas configurée et qu'il n'y a pas de réponse
    if (!_apiConfigured && aiProvider.currentResponse == null) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.chat_bubble_outline,
                  size: 80, color: Colors.blueGrey[200]),
              SizedBox(height: 20),
              Text(
                'Posez votre première question',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'Utilisez le microphone ou tapez votre question.\n'
                  'Configurez l\'API pour obtenir des réponses.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              SizedBox(height: 20),
              // Indicateur pour le microphone
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(Icons.mic,
                          size: 40, color: AppConfig.themeData.primaryColor),
                      SizedBox(height: 10),
                      Text(
                        'Appuyez sur le bouton microphone pour dicter votre question',
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 10),
                      if (!_speechAvailable)
                        Text(
                          'Microphone non disponible',
                          style: TextStyle(color: Colors.red),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ApiConfigScreen()),
                  ).then((_) async {
                    // await _checkApiConfiguration();
                  });
                },
                icon: Icon(Icons.vpn_key),
                label: Text('Configurer l\'API'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (aiProvider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Analyse de votre question...'),
          ],
        ),
      );
    }

    if (aiProvider.currentResponse != null) {
      return _buildResponse(aiProvider.currentResponse!);
    }

    return _buildHistory();
  }

  Widget _buildResponse(AIResponse response) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Réponse principale
          Card(
            elevation: 3,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Réponse',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppConfig.themeData.primaryColor,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(response.answer, style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),

          SizedBox(height: 16),

          // Explication détaillée
          Card(
            elevation: 3,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explication',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppConfig.themeData.primaryColor,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(response.explanation, style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),

          if (response.relatedTopics.isNotEmpty) ...[
            SizedBox(height: 16),

            // Sujets connexes
            Card(
              elevation: 3,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sujets connexes',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppConfig.themeData.primaryColor,
                      ),
                    ),
                    SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: response.relatedTopics.map((topic) {
                        return Chip(
                          label: Text(topic),
                          backgroundColor: AppConfig.themeData.primaryColor
                              .withValues(alpha: 0.1),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],

          SizedBox(height: 20),

          // Boutons d'action
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Sauvegarder la réponse
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Réponse sauvegardée'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: Text('Sauvegarder'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Partager la réponse
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Fonctionnalité de partage bientôt disponible'),
                      ),
                    );
                  },
                  child: Text('Partager'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistory() {
    final userProvider = Provider.of<UserProvider>(context);
    final questions = userProvider.user?.recentQuestions ?? [];

    if (questions.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // question_answer
              // Utilisez le microphone ou tapez votre question pour commencer
              Icon(Icons.notification_important,
                  size: 60, color: const Color.fromARGB(255, 230, 11, 171)),
              SizedBox(height: 20),
              Text(
                'En cours de développement',
                style: TextStyle(
                    fontSize: 18,
                    color: const Color.fromARGB(255, 193, 150, 9)),
              ),
              SizedBox(height: 10),
              Text(
                'Pour le moment le chat est en cours de developpement par manque de paiement de l\'API de l\'IA!',
                textAlign: TextAlign.center,
                style: TextStyle(color: const Color.fromARGB(255, 166, 6, 6)),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: questions.length,
      itemBuilder: (context, index) {
        final question = questions[index];
        return QuestionHistoryItem(question: question);
      },
    );
  }

  @override
  void dispose() {
    _speech.stop();
    _questionController.dispose();
    super.dispose();
  }
}
