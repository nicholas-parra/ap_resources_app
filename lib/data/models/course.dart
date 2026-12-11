// enum Time { am, pm }

import 'package:ap_resources_app/data/models/unit.dart';

class Course {
  const Course({
    required this.id, // PK
    required this.name, // alternative for PK
    required this.description,
    required this.timePeriod,
    this.units
  }) : assert(timePeriod == '8:00 AM' || timePeriod == '12:00 PM');

  final String id;
  final String name;
  final String description;
  final String timePeriod;
  final List<Unit>? units;
}