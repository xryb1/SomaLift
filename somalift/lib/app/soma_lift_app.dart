import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

/// Root widget for the SomaLift app.
class SomaLiftApp extends StatelessWidget {
  const SomaLiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SomaLift',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blueGrey, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
