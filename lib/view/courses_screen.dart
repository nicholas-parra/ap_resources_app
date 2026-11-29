import 'package:flutter/material.dart';

import 'biology_screen.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  static const _sampleCourses = [
    'AP U.S. History',
    'AP Computer Science A',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Your AP Courses',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('AP Biology'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const BiologyScreen()),
              );
            },
          ),
          for (final course in _sampleCourses)
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(course),
            ),
        ],
      ),
    );
  }
}
