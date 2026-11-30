import 'package:flutter/material.dart';

/// Main landing screen where users start workouts or log recovery.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SomaLift')),
      body: const Center(child: Text('Welcome to SomaLift')),
    );
  }
}
