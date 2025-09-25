// lib/main.dart

import 'package:flutter/material.dart';
import 'package:todo/screens/splash_screen.dart'; // Import your SplashScreen

void main() {
  // Ensures that Flutter binding is initialized before running the app
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App',
      theme: ThemeData(
        primarySwatch: Colors.teal, // You can adjust this
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // Set SplashScreen as the initial screen
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false, // Set to true if you want to see the debug banner
    );
  }
}