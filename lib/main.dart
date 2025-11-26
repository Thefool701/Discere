import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/session_screen.dart';
import 'auth/auth.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // DEV helper: force sign-out on startup so the auth flow shows every
  // time while testing. Set to `false` to restore persistent login.
  const bool kForceLogoutOnStart = true;
  if (kForceLogoutOnStart) {
    await AuthService.signOut();
  }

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
      // Use the SplashScreen as the startup screen. SplashScreen will
      // check auth state and navigate to the proper page after the
      // short loading period.
      home: SplashScreen(),
      routes: {
        '/sessions': (context) => SessionsScreen(),
        '/welcome': (context) => WelcomeScreen(),
        '/login': (context) => LoginScreen(),
        '/signup': (context) => SignUpScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
