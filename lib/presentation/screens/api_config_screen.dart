import 'package:flutter/material.dart';
import 'package:edusmart/core/services/ai_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfigScreen extends StatefulWidget {
  const ApiConfigScreen({super.key});

  @override
  State<ApiConfigScreen> createState() => _ApiConfigScreenState();
}

class _ApiConfigScreenState extends State<ApiConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiKeyController = TextEditingController();
  bool _isLoading = false;
  bool _keyConfigured = false;
  String _maskedKey = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentKey();
  }

  Future<void> _loadCurrentKey() async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString('openai_api_key');

    setState(() {
      _keyConfigured = key != null && key.isNotEmpty;
      if (_keyConfigured) {
        // Masquer la clé pour la sécurité (montrer seulement les 8 derniers caractères)
        _maskedKey = '••••••••${key!.substring(key.length - 8)}';
      }
    });
  }

  Future<void> _saveApiKey() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final key = _apiKeyController.text.trim();

      try {
        await AIService.saveApiKey(key);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Clé API enregistrée avec succès !'),
            backgroundColor: Colors.green,
          ),
        );

        await _loadCurrentKey();
        _apiKeyController.clear();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }

      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteApiKey() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la clé API'),
        content:
            const Text('Êtes-vous sûr de vouloir supprimer votre clé API ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('openai_api_key');
      await AIService.saveApiKey(''); // Réinitialiser

      setState(() {
        _keyConfigured = false;
        _maskedKey = '';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🗑️ Clé API supprimée'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuration API'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statut actuel
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      _keyConfigured ? Icons.check_circle : Icons.warning,
                      color: _keyConfigured ? Colors.green : Colors.orange,
                      size: 30,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _keyConfigured
                                ? 'Clé API configurée'
                                : 'Clé API non configurée',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _keyConfigured
                                ? 'L\'assistant EduSmart est prêt à fonctionner.'
                                : 'Pour utiliser l\'assistant AI, configurez votre clé OpenAI.',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          if (_keyConfigured && _maskedKey.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Clé actuelle : $_maskedKey',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'monospace',
                                  backgroundColor: Colors.grey[100],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Formulaire
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Entrez votre clé OpenAI',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _apiKeyController,
                    decoration: InputDecoration(
                      labelText: 'Clé API OpenAI',
                      hintText: 'sk-...',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.vpn_key),
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre clé API';
                      }
                      if (!value.startsWith('sk-')) {
                        return 'Le format doit commencer par "sk-"';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveApiKey,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.save),
                                SizedBox(width: 10),
                                Text('ENREGISTRER LA CLÉ'),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Instructions
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Comment obtenir votre clé API :',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text('1. Allez sur platform.openai.com'),
                    Text('2. Créez un compte ou connectez-vous'),
                    Text('3. Allez dans "API Keys"'),
                    Text('4. Cliquez sur "Create new secret key"'),
                    Text('5. Copiez la clé et collez-la ici'),
                    SizedBox(height: 10),
                    Text(
                      '⚠️ Sécurité : Ne partagez jamais votre clé API.',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Bouton de suppression
            if (_keyConfigured)
              Center(
                child: TextButton.icon(
                  onPressed: _deleteApiKey,
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text(
                    'Supprimer la clé',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
