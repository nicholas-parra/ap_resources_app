import 'package:flutter/material.dart';

import 'ap_course_screen.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  static const _sampleCourses = [
    APCourse(
      name: 'AP Biology',
      units: [
        CourseUnit(
          label: 'Unit 1',
          title: 'Chemistry of Life',
          topics: ['Topic 1.1 \u00B7 Structure of Water and Hydrogen Bonding'],
        ),
      ],
    ),
    APCourse(name: 'AP U.S. History'),
    APCourse(name: 'AP Computer Science A'),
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
          for (final course in _sampleCourses)
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(course.name),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => APCourseScreen(course: course),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
