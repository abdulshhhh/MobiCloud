import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'splash_screen.dart';
import 'auth_screen.dart';
import 'dashboard_screen.dart';
import 'upload_screen.dart';
import 'my_files_screen.dart';
import 'download_screen.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with proper configuration
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('🔥 Firebase initialized successfully!');
    print('📱 Project: mobicloud-app');
    
    // Initialize Firebase service and sign in anonymously
    final firebaseService = FirebaseService();
    if (firebaseService.currentUser == null) {
      final user = await firebaseService.signInAnonymously();
      if (user != null) {
        print('👤 Anonymous user signed in: ${user.uid}');
      }
    }
  } catch (e) {
    print('❌ Firebase initialization failed: $e');
    print('📱 Running app without Firebase');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mobiCloud',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/auth': (context) => const AuthScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/upload': (context) => const UploadScreen(),
        '/myfiles': (context) => const MyFilesScreen(),
        '/download': (context) => const DownloadScreen(),
      },
    );
  }
}
