import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:edusmart/presentation/providers/user_provider.dart';
import 'package:edusmart/data/models/user_model.dart';
import 'package:edusmart/app_config.dart';
import 'package:edusmart/presentation/screens/payment_screen.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _schoolController = TextEditingController();
  SchoolLevel? _selectedLevel;
  SchoolOption? _selectedOption;
  File? _profileImage;
  bool _isSaving = false;
  bool _isLoadingImage = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // Charger l'image après un court délai
    Timer(Duration(milliseconds: 100), () {
      _loadLocalProfileImage();
    });
  }

  void _loadUserData() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    
    if (user != null) {
      _nameController.text = user.fullName;
      _schoolController.text = user.schoolName ?? '';
      _selectedLevel = user.schoolLevel;
      _selectedOption = user.schoolOption;
    }
  }

  Future<void> _loadLocalProfileImage() async {
    try {
      setState(() {
        _isLoadingImage = true;
      });
      
      final appDir = await getApplicationDocumentsDirectory();
      
      // Chercher le fichier le plus récent qui commence par 'profile_image_'
      final directory = Directory(appDir.path);
      
      if (await directory.exists()) {
        final files = await directory.list().toList();
        File? latestImage;
        DateTime? latestDate;
        
        for (var file in files) {
          if (file is File) {
            final fileName = file.path.split('/').last;
            if (fileName.startsWith('profile_image_')) {
              try {
                final dateMatch = RegExp(r'profile_image_(\d+)').firstMatch(fileName);
                if (dateMatch != null) {
                  final timestamp = int.parse(dateMatch.group(1)!);
                  final fileDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                  
                  if (latestDate == null || fileDate.isAfter(latestDate)) {
                    latestDate = fileDate;
                    latestImage = file;
                  }
                }
              } catch (e) {
                print("⚠️ Erreur parsing filename: $fileName");
              }
            }
          }
        }
        
        if (latestImage != null && await latestImage.exists()) {
          setState(() {
            _profileImage = latestImage;
          });
          print("📸 Image locale chargée: ${latestImage.path}");
        } else {
          print("📸 Aucune image locale trouvée");
        }
      }
    } catch (e) {
      print("❌ Erreur lors du chargement de l'image locale: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingImage = false;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );
      
      if (pickedFile != null) {
        await _saveImageLocally(pickedFile.path);
      }
    } catch (e) {
      print("❌ Erreur lors de la sélection d'image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _takePhoto() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );
      
      if (pickedFile != null) {
        await _saveImageLocally(pickedFile.path);
      }
    } catch (e) {
      print("❌ Erreur lors de la prise de photo: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _saveImageLocally(String imagePath) async {
    try {
      // Obtenir le répertoire de l'application
      final appDir = await getApplicationDocumentsDirectory();
      
      // Créer un nom de fichier avec timestamp unique
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'profile_image_$timestamp.jpg';
      final savedImage = File('${appDir.path}/$fileName');
      
      // Copier l'image dans le répertoire de l'application
      await File(imagePath).copy(savedImage.path);
      
      // Supprimer les anciennes images
      await _deleteOldProfileImages(appDir.path);
      
      // Mettre à jour l'état
      if (mounted) {
        setState(() {
          _profileImage = savedImage;
        });
      }
      
      print("✅ Image sauvegardée localement: ${savedImage.path}");
      print("📁 Dossier: ${appDir.path}");
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Photo enregistrée avec succès'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print("❌ Erreur lors de la sauvegarde locale: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur lors de l\'enregistrement: $e'),
          duration: Duration(seconds: 3),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteOldProfileImages(String directoryPath) async {
    try {
      final dir = Directory(directoryPath);
      
      if (await dir.exists()) {
        final files = await dir.list().toList();
        List<FileSystemEntity> filesToDelete = [];
        
        for (var file in files) {
          if (file is File) {
            final fileName = file.path.split('/').last;
            if (fileName.startsWith('profile_image_')) {
              filesToDelete.add(file);
            }
          }
        }
        
        // Garder seulement les 3 images les plus récentes
        if (filesToDelete.length > 3) {
          // Trier par date de modification
          filesToDelete.sort((a, b) {
            try {
              final aStat = a.statSync();
              final bStat = b.statSync();
              return bStat.modified.compareTo(aStat.modified);
            } catch (e) {
              return 0;
            }
          });
          
          // Supprimer les plus anciennes
          for (int i = 3; i < filesToDelete.length; i++) {
            try {
              await filesToDelete[i].delete();
              print("🗑️ Ancienne image supprimée: ${filesToDelete[i].path}");
            } catch (e) {
              print("⚠️ Erreur lors de la suppression de ${filesToDelete[i].path}: $e");
            }
          }
        }
      }
    } catch (e) {
      print("⚠️ Erreur lors de la suppression des anciennes images: $e");
    }
  }

  Future<void> _deleteProfileImage() async {
    try {
      if (_profileImage != null && await _profileImage!.exists()) {
        await _profileImage!.delete();
        
        if (mounted) {
          setState(() {
            _profileImage = null;
          });
        }
        
        print("🗑️ Image supprimée avec succès");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🗑️ Photo supprimée'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      print("❌ Erreur lors de la suppression: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur lors de la suppression: $e'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _updateProfile() async {
    if (_selectedLevel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Veuillez sélectionner un niveau'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      
      await userProvider.updateProfile(
        fullName: _nameController.text,
        schoolLevel: _selectedLevel!,
        schoolOption: _selectedOption,
        schoolName: _schoolController.text.isEmpty ? null : _schoolController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Profil mis à jour avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print("❌ Erreur lors de la mise à jour du profil: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.signOut();
    
    Navigator.of(context).pushNamedAndRemoveUntil('/auth', (route) => false);
  }

  void _showImagePickerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Changer la photo de profil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Divider(height: 0, color: Colors.grey[300]),
              ListTile(
                leading: Icon(Icons.photo_library, color: Colors.blue),
                title: Text('Choisir depuis la galerie'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt, color: Colors.green),
                title: Text('Prendre une photo'),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              if (_profileImage != null)
                ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text('Supprimer la photo', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteProfileImage();
                  },
                ),
              SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileImageWidget() {
    if (_isLoadingImage) {
      return Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }
    
    if (_profileImage != null) {
      try {
        if (_profileImage!.existsSync()) {
          return ClipOval(
            child: Image.file(
              _profileImage!,
              fit: BoxFit.cover,
              width: 120,
              height: 120,
              cacheWidth: 240,
              cacheHeight: 240,
              errorBuilder: (context, error, stackTrace) {
                print("❌ Erreur d'affichage d'image: $error");
                return _buildDefaultProfileIcon();
              },
            ),
          );
        } else {
          print("⚠️ Le fichier n'existe plus: ${_profileImage!.path}");
          return _buildDefaultProfileIcon();
        }
      } catch (e) {
        print("❌ Exception lors de l'affichage de l'image: $e");
        return _buildDefaultProfileIcon();
      }
    } else {
      return _buildDefaultProfileIcon();
    }
  }

  Widget _buildDefaultProfileIcon() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppConfig.themeData.primaryColor,
      ),
      child: Icon(
        Icons.person,
        size: 60,
        color: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Mon Profil'),
        backgroundColor: AppConfig.themeData.primaryColor,
        actions: [
          if (_isSaving)
            Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: Icon(Icons.save, color: Colors.white),
              onPressed: _updateProfile,
              tooltip: 'Sauvegarder',
            ),
        ],
      ),
      body: user == null
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppConfig.themeData.primaryColor
                ),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  // Photo de profil
                  GestureDetector(
                    onTap: () => _showImagePickerModal(context),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[200],
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: _buildProfileImageWidget(),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: Icon(Icons.camera_alt, size: 20),
                              color: AppConfig.themeData.primaryColor,
                              onPressed: () => _showImagePickerModal(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 10),
                  Text(
                    'Touchez la photo pour la modifier',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  SizedBox(height: 20),
                  
                  // Informations utilisateur
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(
                              Icons.email,
                              color: AppConfig.themeData.primaryColor,
                            ),
                            title: Text(
                              'Email',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              user.email,
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ),
                          Divider(height: 0, color: Colors.grey[300]),
                          ListTile(
                            leading: Icon(
                              Icons.school,
                              color: AppConfig.themeData.primaryColor,
                            ),
                            title: Text(
                              'Niveau',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              _getLevelText(user.schoolLevel),
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ),
                          if (user.schoolOption != null) ...[
                            Divider(height: 0, color: Colors.grey[300]),
                            ListTile(
                              leading: Icon(
                                Icons.category,
                                color: AppConfig.themeData.primaryColor,
                              ),
                              title: Text(
                                'Option',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                _getOptionText(user.schoolOption!),
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            ),
                          ],
                          if (user.schoolName != null && user.schoolName!.isNotEmpty) ...[
                            Divider(height: 0, color: Colors.grey[300]),
                            ListTile(
                              leading: Icon(
                                Icons.business,
                                color: AppConfig.themeData.primaryColor,
                              ),
                              title: Text(
                                'Établissement',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                user.schoolName!,
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            ),
                          ],
                          Divider(height: 0, color: Colors.grey[300]),
                          ListTile(
                            leading: Icon(
                              Icons.calendar_today,
                              color: AppConfig.themeData.primaryColor,
                            ),
                            title: Text(
                              'Membre depuis',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Formulaire de modification
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Modifier le profil',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 20),
                          
                          TextField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: 'Nom complet',
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                          ),
                          
                          SizedBox(height: 16),
                          
                          DropdownButtonFormField<SchoolLevel>(
                            initialValue: _selectedLevel,
                            decoration: InputDecoration(
                              labelText: 'Niveau scolaire',
                              prefixIcon: Icon(Icons.school),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            hint: Text('Sélectionnez le niveau'),
                            items: [
                              DropdownMenuItem(
                                value: SchoolLevel.primary,
                                child: Text('Primaire'),
                              ),
                              DropdownMenuItem(
                                value: SchoolLevel.middle,
                                child: Text('Collège'),
                              ),
                              DropdownMenuItem(
                                value: SchoolLevel.high,
                                child: Text('Lycée'),
                              ),
                            ],
                            onChanged: (SchoolLevel? value) {
                              setState(() {
                                _selectedLevel = value;
                                if (value != SchoolLevel.high) {
                                  _selectedOption = null;
                                }
                              });
                            },
                          ),
                          
                          if (_selectedLevel == SchoolLevel.high) ...[
                            SizedBox(height: 16),
                            
                            DropdownButtonFormField<SchoolOption>(
                              initialValue: _selectedOption,
                              decoration: InputDecoration(
                                labelText: 'Option (Lycée)',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: SchoolOption.experimentalSciences,
                                  child: Text('Sciences Expérimentales'),
                                ),
                                DropdownMenuItem(
                                  value: SchoolOption.mathematics,
                                  child: Text('Mathématiques'),
                                ),
                                DropdownMenuItem(
                                  value: SchoolOption.social,
                                  child: Text('Social'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedOption = value;
                                });
                              },
                            ),
                          ],
                          
                          SizedBox(height: 16),
                          
                          TextField(
                            controller: _schoolController,
                            decoration: InputDecoration(
                              labelText: 'Établissement scolaire (optionnel)',
                              prefixIcon: Icon(Icons.business),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Boutons d'action
                  Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isSaving ? null : _updateProfile,
                        icon: _isSaving
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Icon(Icons.save),
                        label: Text(
                          _isSaving ? 'Enregistrement...' : 'Sauvegarder les modifications',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, 50),
                          backgroundColor: Colors.green,
                          disabledBackgroundColor: Colors.green.withValues(alpha: 0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      
                      SizedBox(height: 10),
                      
                     OutlinedButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaymentScreen()),
    );
  },
  icon: Icon(Icons.star, color: Colors.amber),
  label: Text(
    user.isPremium ? 'Abonnement Premium' : 'Passer à Premium',
    style: TextStyle(color: Colors.amber[700]),
  ),
  style: OutlinedButton.styleFrom(
    minimumSize: Size(double.infinity, 50),
    side: BorderSide(color: Colors.amber, width: 1.5),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  ),
),

                      
                      SizedBox(height: 10),
                      
                      OutlinedButton.icon(
                        onPressed: _isSaving ? null : _logout,
                        icon: Icon(Icons.logout, color: Colors.red),
                        label: Text(
                          'Déconnexion',
                          style: TextStyle(color: Colors.red),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(double.infinity, 50),
                          side: BorderSide(color: Colors.red, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          disabledForegroundColor: Colors.red.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
  
  String _getLevelText(SchoolLevel level) {
    switch (level) {
      case SchoolLevel.primary:
        return 'Primaire';
      case SchoolLevel.middle:
        return 'Collège';
      case SchoolLevel.high:
        return 'Lycée';
    }
  }
  
  String _getOptionText(SchoolOption option) {
    switch (option) {
      case SchoolOption.experimentalSciences:
        return 'Sciences Expérimentales';
      case SchoolOption.mathematics:
        return 'Mathématiques';
      case SchoolOption.social:
        return 'Social';
    }
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _schoolController.dispose();
    super.dispose();
  }
}