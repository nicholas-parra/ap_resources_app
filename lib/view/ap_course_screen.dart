import 'package:flutter/material.dart';

class APCourse {
  const APCourse({required this.name, this.units = const []});

  final String name;
  final List<CourseUnit> units;
}

class CourseUnit {
  const CourseUnit({
    required this.label,
    required this.title,
    required this.topics,
  });

  final String label;
  final String title;
  final List<String> topics;
}

class APCourseScreen extends StatelessWidget {
  const APCourseScreen({super.key, required this.course});

  final APCourse course;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(course.name)),
      body: course.units.isEmpty
          ? const Center(child: Text('No units available yet.'))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                for (final unit in course.units)
                  ListTile(
                    title: Text(unit.label),
                    subtitle: Text(unit.title),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _CourseUnitScreen(unit: unit),
                        ),
                      );
                    },
                  ),
              ],
            ),
    );
  }
}

class _CourseUnitScreen extends StatelessWidget {
  const _CourseUnitScreen({required this.unit});

  final CourseUnit unit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(unit.label)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ListTile(title: Text(unit.title)),
          for (final topic in unit.topics) ListTile(title: Text(topic)),
        ],
      ),
    );
  }
}
