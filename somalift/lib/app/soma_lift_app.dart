import 'package:flutter/material.dart';

import 'soma_theme.dart';
import 'screens/home_screen.dart';

/// Root widget for the SomaLift app.
/// Dark mode is the default; a toggle in the AppBar switches to light.
class SomaLiftApp extends StatefulWidget {
  const SomaLiftApp({super.key});

  @override
  State<SomaLiftApp> createState() => _SomaLiftAppState();
}

class _SomaLiftAppState extends State<SomaLiftApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SomaLift',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: _themeMode,
      home: HomeScreen(
        onToggleTheme: _toggleTheme,
        isDark: _themeMode == ThemeMode.dark,
      ),
    );
  }
}
