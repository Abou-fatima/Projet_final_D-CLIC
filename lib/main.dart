import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'presentation/providers/user_provider.dart';
import 'presentation/providers/ai_provider.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/auth_screen.dart';
// import 'presentation/screens/home_screen.dart';
import 'presentation/screens/assistant_screen.dart';
import 'core/services/ai_service.dart';
import 'presentation/screens/api_config_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await AIService.initApiKey();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) =>  AIProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'EduSmart',
        
        // Définissez les routes nommées
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => SplashScreen(),
          '/auth': (context) => AuthScreen(),
          '/home': (context) => AssistantScreen(),
          '/api_config': (context) => ApiConfigScreen(),
        },
      ),
    );
  }
}