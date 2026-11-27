import 'package:flutter/material.dart';
import 'package:learnova/presentation/screens/splash/splash_screen.dart';
<<<<<<< Updated upstream
=======
import 'package:learnova/presentation/screens/student/student_home_screen.dart';
>>>>>>> Stashed changes

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
<<<<<<< Updated upstream
      home: SplashScreen(),
=======
      home: const SplashScreen(),
>>>>>>> Stashed changes
    );
  }
}
