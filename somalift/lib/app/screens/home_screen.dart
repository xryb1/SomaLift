import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../features/dashboard/dashboard_screen.dart';
import '../../features/exercises/exercises_screen.dart';
import '../../features/recovery/recovery_screen.dart';
import '../../features/workouts/workouts_screen.dart';

/// Main shell: bottom navigation across Workouts, Exercises, Recovery.
/// Receives [onToggleTheme] and [isDark] from the app root so the AppBar
/// toggle always works without needing a separate state management package.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  final VoidCallback onToggleTheme;
  final bool isDark;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    DashboardScreen(),
    WorkoutsScreen(),
    ExercisesScreen(),
    RecoveryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isDark = widget.isDark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('SomaLift'),
            const SizedBox(width: 10),
            Text(
              'Olympic WL',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: colors.onSurface.withAlpha(100),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 20,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              widget.onToggleTheme();
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(child: _screens[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Workouts',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Exercises',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: 'Recovery',
          ),
        ],
      ),
    );
  }
}
