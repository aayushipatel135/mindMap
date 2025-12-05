import 'package:flutter/material.dart';
import 'package:mindmap/screens/analytics_screen.dart';
import 'package:mindmap/screens/journal_screen.dart';
import 'package:mindmap/screens/mood_entry_screen.dart';
import 'package:mindmap/screens/recommendations_screen.dart';
import 'package:mindmap/screens/relaxation_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final _screens = [
    const MoodEntryScreen(),
    const RecommendationsScreen(),
    RelaxationScreen(),
    const AnalyticsScreen(),
    const JournalScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: 'Mood'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'Care'),
          NavigationDestination(icon: Icon(Icons.spa), label: 'Relax'),
          NavigationDestination(icon: Icon(Icons.analytics), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.book), label: 'Journal'),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: _screens,
      ),
    );
  }
}
