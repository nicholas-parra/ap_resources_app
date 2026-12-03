import 'package:flutter/material.dart';

import 'courses_screen.dart';
import 'records_demo_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AP Resources')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Home', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CoursesScreen()),
              );
            },
            child: const Text('Courses'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RecordsDemoScreen(),
                ),
              );
            },
            child: const Text('Records Demo'),
          ),
        ],
      ),
    );
  }
}
