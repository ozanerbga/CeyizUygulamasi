import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/main_screen.dart';


void main() async {

  WidgetsFlutterBinding.ensureInitialized(); 
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CeyizApp());
}

class CeyizApp extends StatelessWidget {
  const CeyizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Özge & Ozan Evlilik Kasası',
      debugShowCheckedModeBanner: false, 
      
      // IŞIK TEMA (Light Mode) 
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.light),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white, 
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark), 
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
      ),
      
      themeMode: ThemeMode.dark,
      home: const MainScreen(), 
    );
  }
}