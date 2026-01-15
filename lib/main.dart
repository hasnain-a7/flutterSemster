import 'package:flutter/material.dart';
import '../../Screens/login_screen.dart';
import '../../Screens/decorations/onboard.dart';
import '../../Screens/profile_screen.dart';

void main() {
  runApp(const MyApp()); //runapp is the main function to run the class
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Welcome Screen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          bodyMedium: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      ),
      routes: {
        '/login': (context) => LoginScreen(),
        '/profile': (context) => ProfileScreen(),
        // Add other screens here
      },
      home: SplashScreen(), // Initial screen
    );
  }
}
