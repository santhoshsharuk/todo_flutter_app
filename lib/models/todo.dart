// lib/models/todo.dart

import 'package:uuid/uuid.dart';
import 'package:todo/models/icon_type.dart'; // Import the IconType enum

var uuid = const Uuid();

class Todo {
  final String id;
  String title;
  DateTime createdAt;
  DateTime? dueDateTime;
  bool isCompleted;
  IconType iconType; // New property for the icon type

  Todo({
    required this.title,
    DateTime? createdAt,
    this.dueDateTime,
    this.isCompleted = false,
    this.iconType = IconType.none, // Default to no icon
  }) : id = uuid.v4(),
       createdAt = createdAt ?? DateTime.now();
}