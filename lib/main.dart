import 'package:flutter/material.dart';
import 'package:tanusha_chat/screens/chat_screen.dart';
import 'package:tanusha_chat/screens/login_screen.dart';
import 'package:tanusha_chat/services/auth_service.dart';
import 'package:tanusha_chat/theme/app_theme.dart';
import 'package:tanusha_chat/services/gemma_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Local Brain Listener
  GemmaService.initializeListener();

  // Firebase disabled for "Offline" fix
  bool firebaseInitialized = false; 

  bool loggedIn = await AuthService.isLoggedIn();
  runApp(TanushaApp(isFirebaseAvailable: firebaseInitialized, isLoggedIn: loggedIn));
}

class TanushaApp extends StatelessWidget {
  final bool isFirebaseAvailable;
  final bool isLoggedIn;
  
  const TanushaApp({Key? key, required this.isFirebaseAvailable, required this.isLoggedIn}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tanusha Chat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: isLoggedIn ? ChatScreen(isFirebaseAvailable: isFirebaseAvailable) : LoginScreen(),
    );
  }
}
