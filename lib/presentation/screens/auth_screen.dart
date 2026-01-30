// lib/presentation/screens/auth_screen.dart - Version corrigée
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:edusmart/presentation/providers/user_provider.dart';
import 'package:edusmart/data/models/user_model.dart';
import 'package:edusmart/app_config.dart';
import 'package:edusmart/presentation/screens/home_screen.dart'; // IMPORT AJOUTÉ

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _schoolController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true; // true = Connexion, false = Inscription
  SchoolLevel _selectedLevel = SchoolLevel.primary;

  @override
  void initState() {
    super.initState();
    // Pour le débogage, pré-remplir les champs
    if (!_isLogin) {
      _emailController.text = "test@test.com";
      _passwordController.text = "123456";
      _confirmPasswordController.text = "123456";
      _fullNameController.text = "Test Utilisateur";
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    print("🔄 Début du processus d'inscription");

    if (!_formKey.currentState!.validate()) {
      print("❌ Validation du formulaire échouée");
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      print("❌ Les mots de passe ne correspondent pas");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Les mots de passe ne correspondent pas'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final userProvider = Provider.of<UserProvider>(context, listen: false);

    print("📝 Données d'inscription:");
    print("   Email: ${_emailController.text}");
    print("   Nom: ${_fullNameController.text}");
    print("   Niveau: $_selectedLevel");

    try {
      await userProvider.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _fullNameController.text.trim(),
        schoolLevel: _selectedLevel,
        schoolName: _schoolController.text.trim().isEmpty
            ? null
            : _schoolController.text.trim(),
      );

      // CORRECTION 1 : Gestion spéciale pour le message "mode local"
      if (userProvider.error != null) {
        // Vérifier si c'est le message "mode local" (qui n'est pas une vraie erreur)
        if (userProvider.error!.contains("mode local")) {
          print("⚠️ Mode local détecté - navigation autorisée");

          // Afficher en vert (c'est un succès, pas une erreur)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Inscription réussie (mode local)'),
              backgroundColor: Colors.green,
            ),
          );

          // Naviguer quand même
          if (userProvider.user != null) {
            print("✅ Navigation vers HomeScreen après inscription locale");
            await Future.delayed(Duration(milliseconds: 500));

            // CORRECTION 2 : Utiliser MaterialPageRoute au lieu de pushReplacementNamed
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => HomeScreen()),
            );
          }
        } else {
          // C'est une vraie erreur
          print("❌ Erreur lors de l'inscription: ${userProvider.error}");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(userProvider.error!),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else if (userProvider.user != null) {
        print(
            "✅ Inscription Firebase réussie! Navigation vers l'écran principal");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Inscription Firebase réussie!'),
            backgroundColor: Colors.green,
          ),
        );

        // Attendre un peu pour que l'utilisateur voie le message
        await Future.delayed(Duration(milliseconds: 500));

        // CORRECTION 2 : Utiliser MaterialPageRoute au lieu de pushReplacementNamed
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    } catch (e) {
      print("❌ Exception lors de l'inscription: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);

    try {
      await userProvider.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (userProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userProvider.error!),
            backgroundColor: Colors.red,
          ),
        );
      } else if (userProvider.user != null) {
        // CORRECTION : Utiliser MaterialPageRoute
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo personnalisé et titre
                SizedBox(height: 10),

                // VOTRE LOGO PERSONNALISÉ
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback si l'image ne charge pas
                        return Container(
                          color: AppConfig.themeData.primaryColor.withValues(
                            alpha: 0.1,
                          ),
                          child: Icon(
                            Icons.school,
                            size: 60,
                            color: AppConfig.themeData.primaryColor,
                          ),
                        );
                      },
                    ),
                  ),
                ),

                SizedBox(height: 20),

                Text(
                  'EduSmart',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Assistant Scolaire Intelligent',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),

                SizedBox(height: 40),

                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isLogin = true;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: _isLogin
                                  ? AppConfig.themeData.primaryColor
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                'Connexion',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _isLogin
                                      ? Colors.white
                                      : Colors.grey[700],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isLogin = false;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: !_isLogin
                                  ? AppConfig.themeData.primaryColor
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                'Inscription',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: !_isLogin
                                      ? Colors.white
                                      : Colors.grey[700],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 32),

                if (!_isLogin) ...[
                  _buildTextField(
                    controller: _fullNameController,
                    label: '1. Nom complet',
                    icon: EvaIcons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre nom complet';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                ],

                _buildTextField(
                  controller: _emailController,
                  label: _isLogin ? '1. Email' : '2. Email',
                  icon: EvaIcons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer votre email';
                    }
                    if (!value.contains('@')) {
                      return 'Email invalide';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 20),

                _buildTextField(
                  controller: _passwordController,
                  label: _isLogin ? '2. Mot de passe' : '3. Mot de passe',
                  icon: EvaIcons.lock,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer votre mot de passe';
                    }
                    if (value.length < 6) {
                      return 'Le mot de passe doit contenir au moins 6 caractères';
                    }
                    return null;
                  },
                ),

                if (!_isLogin) ...[
                  SizedBox(height: 20),
                  _buildTextField(
                    controller: _confirmPasswordController,
                    label: '4. Confirmez le mot de passe',
                    icon: EvaIcons.lock,
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez confirmer votre mot de passe';
                      }
                      return null;
                    },
                  ),
                ],

                if (!_isLogin) ...[
                  SizedBox(height: 30),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Niveau scolaire',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildLevelButton(
                              text: 'Primaire',
                              isSelected: _selectedLevel == SchoolLevel.primary,
                              onTap: () {
                                setState(() {
                                  _selectedLevel = SchoolLevel.primary;
                                });
                              },
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _buildLevelButton(
                              text: 'Collège',
                              isSelected: _selectedLevel == SchoolLevel.middle,
                              onTap: () {
                                setState(() {
                                  _selectedLevel = SchoolLevel.middle;
                                });
                              },
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _buildLevelButton(
                              text: 'Lycée',
                              isSelected: _selectedLevel == SchoolLevel.high,
                              onTap: () {
                                setState(() {
                                  _selectedLevel = SchoolLevel.high;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 30),
                  _buildTextField(
                    controller: _schoolController,
                    label: '5. Établissement scolaire (option)',
                    icon: EvaIcons.home,
                    optional: true,
                  ),
                ],

                SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: userProvider.isLoading
                        ? null
                        : () {
                            if (_isLogin) {
                              _signIn();
                            } else {
                              _signUp();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConfig.themeData.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: userProvider.isLoading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text(
                            _isLogin ? 'Se connecter' : 'S\'inscrire',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),

                SizedBox(height: 20),

                if (_isLogin) ...[
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Mot de passe oublié ?',
                      style: TextStyle(
                        color: AppConfig.themeData.primaryColor,
                      ),
                    ),
                  ),
                ],

                SizedBox(height: 40),

                // Lien pour changer de mode
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isLogin
                          ? 'Vous n\'avez pas de compte ? '
                          : 'Vous avez déjà un compte ? ',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isLogin = !_isLogin;
                        });
                      },
                      child: Text(
                        _isLogin ? 'S\'inscrire' : 'Se connecter',
                        style: TextStyle(
                          color: AppConfig.themeData.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                // Pour le débogage
                if (userProvider.error != null &&
                    !userProvider.error!.contains("mode local")) ...[
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Row(
                      children: [
                        Icon(EvaIcons.email, color: Colors.red),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            userProvider.error!,
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Avertissement mode local (afficher en orange)
                if (userProvider.error != null &&
                    userProvider.error!.contains("mode local")) ...[
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: Row(
                      children: [
                        Icon(EvaIcons.info, color: Colors.orange),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            userProvider.error!,
                            style: TextStyle(color: Colors.orange[800]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool optional = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.grey[600]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppConfig.themeData.primaryColor,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildLevelButton({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color:
              isSelected ? AppConfig.themeData.primaryColor : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppConfig.themeData.primaryColor
                : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.grey[700],
            ),
          ),
        ),
      ),
    );
  }
}
