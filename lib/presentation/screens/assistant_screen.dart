import 'package:flutter/material.dart';
import 'package:edusmart/app_config.dart';
// import 'package:edusmart/core/services/ai_service.dart';
import 'package:edusmart/presentation/screens/api_config_screen.dart';
import 'package:edusmart/data/models/ai_response.dart';
import 'package:edusmart/data/models/user_model.dart';
import 'package:edusmart/core/services/ai_service_local.dart'; 

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _questionController = TextEditingController();
  String _selectedSubject = 'Mathématiques';
  final List<String> _subjects = [
    'Mathématiques',
    'Physique-Chimie',
    'Français'
  ];

  bool _isLoading = false;
  AIResponse? _lastResponse;
  bool _apiConfigured = false;

  @override
  void initState() {
    super.initState();
    _checkApiConfiguration();
  }

  Future<void> _checkApiConfiguration() async {
    // final isConfigured = await AIServiceLocal.isApiKeyConfigured();
    setState(() {
      // _apiConfigured = isConfigured;
    });
  }

  Future<void> _askQuestion() async {
    if (_questionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer une question')),
      );
      return;
    }

    if (!_apiConfigured) {
      _showConfigDialog();
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await AIServiceLocal().askQuestion(
        question: _questionController.text,
        level: SchoolLevel.high,
        subject: _selectedSubject,
      );

      setState(() {
        _lastResponse = response;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showConfigDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configuration requise'),
        content: const Text(
          'Pour utiliser l\'assistant EduSmart, '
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
                await _checkApiConfiguration();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EduSmart Assistant'),
        backgroundColor: AppConfig.themeData.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ApiConfigScreen()),
              ).then((_) async {
                await _checkApiConfiguration();
              });
            },
            tooltip: 'Paramètres',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Indicateur de statut API
            Card(
              color: _apiConfigured ? Colors.green[50] : Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      _apiConfigured ? Icons.check_circle : Icons.warning,
                      color: _apiConfigured ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _apiConfigured
                            ? 'Assistant prêt à répondre'
                            : 'Configurez votre clé API pour utiliser l\'assistant',
                        style: TextStyle(
                          color: _apiConfigured
                              ? Colors.green[800]
                              : Colors.orange[800],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (!_apiConfigured)
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const ApiConfigScreen()),
                          );
                        },
                        child: const Text('Configurer'),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // En-tête
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Comment puis-je vous aider ?',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Posez votre question ici...',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Sélection de matière
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Matière',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      children: _subjects.map((subject) {
                        return ChoiceChip(
                          label: Text(subject),
                          selected: _selectedSubject == subject,
                          onSelected: (selected) {
                            setState(() {
                              _selectedSubject = subject;
                            });
                          },
                          selectedColor: AppConfig.themeData.primaryColor,
                          labelStyle: TextStyle(
                            color: _selectedSubject == subject
                                ? Colors.white
                                : Colors.black,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _questionController,
              decoration: InputDecoration(
                labelText: 'Votre question',
                border: const OutlineInputBorder(),
                hintText: 'Ex: Comment résoudre une équation du second degré ?',
              ),
              maxLines: 3,
            ),

            const SizedBox(height: 20),

            // Bouton Demander
            ElevatedButton(
              onPressed: _isLoading ? null : _askQuestion,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppConfig.themeData.primaryColor,
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'DEMANDER',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),

            // Bouton de configuration (visible seulement si API non configurée)
            if (!_apiConfigured) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.orange[100],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.orange),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.warning, color: Colors.orange, size: 40),
                    const SizedBox(height: 10),
                    const Text(
                      'Configuration requise',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Pour utiliser l\'assistant, vous devez d\'abord configurer votre clé OpenAI.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const ApiConfigScreen()),
                          ).then((_) async {
                            await _checkApiConfiguration();
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'CONFIGURER L\'API MAINTENANT',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 30),

            // Réponse
            if (_lastResponse != null)
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Réponse',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Message d'erreur de configuration
                      if (_lastResponse!.answer
                          .contains('Configuration requise'))
                        Column(
                          children: [
                            const Icon(Icons.warning,
                                color: Colors.orange, size: 50),
                            const SizedBox(height: 15),
                            Text(
                              _lastResponse!.answer,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            const Divider(),
                            const SizedBox(height: 10),
                            Text(
                              _lastResponse!.explanation,
                              style: const TextStyle(fontSize: 16),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ApiConfigScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                minimumSize: const Size(double.infinity, 50),
                              ),
                              child: const Text(
                                'CONFIGURER MAINTENANT',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _lastResponse!.answer,
                              style: const TextStyle(fontSize: 16, height: 1.5),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Explication',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(_lastResponse!.explanation),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('Réponse sauvegardée')),
                                    );
                                  },
                                  icon: const Icon(Icons.save),
                                  label: const Text('Sauvegarder'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Fonctionnalité de partage à implémenter')),
                                    );
                                  },
                                  icon: const Icon(Icons.share),
                                  label: const Text('Partager'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 30),

            const Divider(),
            const SizedBox(height: 15),
            const Text(
              'Matières disponibles :',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 15,
              children: _subjects.map((subject) {
                return Chip(
                  label: Text(subject),
                  backgroundColor: Colors.grey[100],
                );
              }).toList(),
            ),
          ],
        ),
      ),

      floatingActionButton: _apiConfigured
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ApiConfigScreen()),
                ).then((_) async {
                  await _checkApiConfiguration();
                });
              },
              backgroundColor: Colors.orange,
              icon: const Icon(Icons.vpn_key),
              label: const Text('Configurer API'),
            ),
    );
  }
}