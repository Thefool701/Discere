import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/session_screen.dart';

void main() {
  runApp(DiscereApp());
}

class DiscereApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Discere Tutoring App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: SplashScreen(), // <-- DO NOT REMOVE
      routes: {
        '/sessions': (context) => SessionsScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}